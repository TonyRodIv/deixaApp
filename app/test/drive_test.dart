import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:deixa_app/dados/banco.dart';
import 'package:deixa_app/dados/drive.dart';
import 'package:deixa_app/dados/nuvem.dart';
import 'package:deixa_app/dados/repositorio.dart';
import 'package:deixa_app/dados/transferir.dart' hide Pacote;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// O Google de mentira. Guarda o acesso em memória, como o de verdade.
class _Google extends GoogleSignInPlatform {
  int validos = 1, buscas = 0;
  bool permitido = true, desiste = false;
  String conta = 'ana@gmail.com';
  final pediuPara = <String?>[];
  bool abriuTela = false;

  @override
  Future<void> init(InitParameters params) async {}

  @override
  Future<AuthenticationResults?>? attemptLightweightAuthentication(
    AttemptLightweightAuthenticationParameters params,
  ) {
    abriuTela = true;
    return null;
  }

  @override
  bool supportsAuthenticate() => true;

  @override
  Future<AuthenticationResults> authenticate(AuthenticateParameters p) async {
    if (desiste) {
      throw const GoogleSignInException(
        code: GoogleSignInExceptionCode.canceled,
      );
    }
    return AuthenticationResults(
      user: GoogleSignInUserData(email: conta, id: conta),
      authenticationTokens: const AuthenticationTokenData(idToken: 'x'),
    );
  }

  @override
  bool authorizationRequiresUserInteraction() => false;

  @override
  Future<ClientAuthorizationTokenData?> clientAuthorizationTokensForScopes(
    ClientAuthorizationTokensForScopesParameters params,
  ) async {
    buscas++;
    pediuPara.add(params.request.email);
    abriuTela |= params.request.promptIfUnauthorized;
    await Future<void>.delayed(Duration.zero);
    return permitido
        ? ClientAuthorizationTokenData(accessToken: 'acesso$validos')
        : null;
  }

  @override
  Future<ServerAuthorizationTokenData?> serverAuthorizationTokensForScopes(
    ServerAuthorizationTokensForScopesParameters params,
  ) async => null;

  @override
  Future<void> clearAuthorizationToken(
    ClearAuthorizationTokenParams params,
  ) async {
    if (params.accessToken == 'acesso$validos') validos++;
  }

  @override
  Future<void> signOut(SignOutParams params) async {}

  @override
  Future<void> disconnect(DisconnectParams params) async {}
}

/// A pasta privada de mentira.
class _Pasta {
  final arquivos = <String, (String, Uint8List, DateTime)>{};
  final pedidos = <String>[];
  String aceita = 'acesso1';
  int _n = 0;

  void poe(String nome, String texto, [DateTime? em]) => arquivos['id${_n++}'] =
      (nome, utf8.encode(texto), em ?? DateTime.utc(2026, 12, 1 + _n));

  late final cliente = MockClient((r) async {
    pedidos.add(r.method);
    if (r.headers['Authorization'] != 'Bearer $aceita') {
      return http.Response('', 401);
    }
    final id = r.url.pathSegments.last;
    switch (r.method) {
      case 'GET' when id == 'files':
        expect(r.url.queryParameters['spaces'], 'appDataFolder');
        return http.Response(
          jsonEncode({
            'files': [
              for (final e in arquivos.entries)
                {
                  'id': e.key,
                  'name': e.value.$1,
                  'modifiedTime': e.value.$3.toIso8601String(),
                },
            ],
          }),
          200,
        );
      case 'GET':
        return http.Response.bytes(arquivos[id]!.$2, 200);
      case 'POST':
        final nome = RegExp('"name":"([^"]+)"').firstMatch(r.body)![1]!;
        poe(nome, 'novo');
        return http.Response('{"id":"id${_n - 1}"}', 200);
      default:
        if (!arquivos.containsKey(id)) return http.Response('', 404);
        if (r.method == 'DELETE') {
          arquivos.remove(id);
          return http.Response('', 204);
        }
        arquivos[id] = (arquivos[id]!.$1, r.bodyBytes, DateTime.utc(2027));
        return http.Response('{}', 200);
    }
  });
}

/// Para no meio da gravação.
class _Quebra extends Repositorio {
  _Quebra(super.b);
  @override
  Future<void> salvaNota(Nota n) => n.id == 'ruim'
      ? Future.error(StateError('disco cheio'))
      : super.salvaNota(n);
}

Matcher _falha(MotivoDrive m) =>
    throwsA(isA<FalhaNoDrive>().having((f) => f.motivo, 'motivo', m));

void main() {
  late _Google google;
  late _Pasta pasta;

  setUp(() async {
    GoogleSignInPlatform.instance = google = _Google();
    pasta = _Pasta();
    await Drive.sai();
  });

  DriveNuvem nuvem([http.Client? c]) =>
      DriveNuvem(cliente: c ?? pasta.cliente, pausa: Duration.zero);

  test('voltar pra conta guardada não abre tela nem busca acesso', () async {
    Drive.volta('ana@gmail.com');
    expect(Drive.conectado, isTrue);
    expect(google.buscas, 0);
    await nuvem().lista();
    expect(google.pediuPara, ['ana@gmail.com']);
    expect(google.abriuTela, isFalse);
  });

  test('desistir de trocar deixa a conta de antes', () async {
    expect(await Drive.entra(), 'ana@gmail.com');
    google.desiste = true;
    expect(await Drive.entra(), isNull);
    expect(Drive.email, 'ana@gmail.com');
    google
      ..desiste = false
      ..conta = 'bia@gmail.com';
    expect(await Drive.entra(), 'bia@gmail.com');
    expect(Drive.email, 'bia@gmail.com');
  });

  test('acesso vencido é trocado e o pedido repetido', () async {
    Drive.volta('ana@gmail.com');
    pasta
      ..aceita = 'acesso2'
      ..poe('notas/a.json', 'oi');
    expect(await nuvem().lista(), hasLength(1));
    expect(google.validos, 2);
  });

  test('acesso que nunca serve para na segunda vez', () async {
    Drive.volta('ana@gmail.com');
    pasta.aceita = 'nenhum';
    await expectLater(nuvem().lista(), _falha(MotivoDrive.semAcesso));
    expect(pasta.pedidos, hasLength(2));
  });

  test('permissão tirada pede pra entrar de novo', () async {
    Drive.volta('ana@gmail.com');
    google.permitido = false;
    await expectLater(nuvem().lista(), _falha(MotivoDrive.semAcesso));
  });

  test('vários pedidos juntos buscam o acesso uma vez só', () async {
    Drive.volta('ana@gmail.com');
    await Future.wait([for (var i = 0; i < 5; i++) Drive.token()]);
    expect(google.buscas, 1);
  });

  test('sem internet a conta continua conectada', () async {
    Drive.volta('ana@gmail.com');
    final c = MockClient((_) => throw const SocketException('caiu'));
    await expectLater(nuvem(c).lista(), _falha(MotivoDrive.semInternet));
    expect(Drive.conectado, isTrue);
  });

  test('Google ocupado: tenta de novo e depois desiste', () async {
    Drive.volta('ana@gmail.com');
    var vezes = 0;
    final volta = MockClient(
      (_) async => ++vezes < 3
          ? http.Response('', 503)
          : http.Response('{"files":[]}', 200),
    );
    expect(await nuvem(volta).lista(), isEmpty);
    final nunca = MockClient((_) async => http.Response('', 503));
    await expectLater(nuvem(nunca).lista(), _falha(MotivoDrive.recusou));
  });

  test('nome repetido: vale o mais novo', () async {
    Drive.volta('ana@gmail.com');
    pasta
      ..poe('notas/a.json', 'nova', DateTime.utc(2026, 12, 20))
      ..poe('notas/a.json', 'velha', DateTime.utc(2026, 12, 10));
    final n = nuvem();
    expect(await n.lista(), hasLength(1));
    expect(utf8.decode(await n.baixa('notas/a.json')), 'nova');
  });

  test('apagado em outro aparelho: envia cria de novo', () async {
    Drive.volta('ana@gmail.com');
    pasta.poe('notas/a.json', 'oi');
    final n = nuvem();
    await n.lista();
    pasta.arquivos.clear();
    await n.envia('notas/a.json', utf8.encode('x'));
    expect(pasta.arquivos.values.single.$1, 'notas/a.json');
  });

  test('apagar tudo leva até os repetidos', () async {
    Drive.volta('ana@gmail.com');
    for (var i = 0; i < 12; i++) {
      pasta.poe('notas/${i ~/ 2}.json', '$i');
    }
    await nuvem().apagaTudo();
    expect(pasta.arquivos, isEmpty);
  });

  test('trocou de conta: a nuvem antiga não mexe na nova', () async {
    Drive.volta('ana@gmail.com');
    final n = nuvem();
    pasta.poe('notas/a.json', 'da bia');
    Drive.volta('bia@gmail.com');
    await expectLater(n.apagaTudo(), _falha(MotivoDrive.semAcesso));
    expect(pasta.arquivos, hasLength(1));
  });

  test('a conta guardada volta na abertura', () async {
    final b = Banco(NativeDatabase.memory());
    addTearDown(b.close);
    final caixa = ProviderContainer(
      overrides: [bancoRealProvider.overrideWithValue(b)],
    );
    addTearDown(caixa.dispose);
    await voltaConta(caixa);
    expect(caixa.read(nuvemProvider).conectada, isFalse);
    await Repositorio(b).ajusta({contaGuardada: 'ana@gmail.com'});
    await voltaConta(caixa);
    expect(caixa.read(nuvemProvider).conectada, isTrue);
    expect(Drive.email, 'ana@gmail.com');
  });

  group('substituir ao importar', () {
    late Banco b;
    late Repositorio repo;
    final quando = DateTime(2026, 12, 26);
    Nota nota(String id) => Nota(
      id: id,
      titulo: 'Nota $id',
      corpo: '[]',
      categoria: 'ideias',
      fixada: false,
      capa: '',
      icone: '',
      tema: '',
      criadaEm: quando,
      mudouEm: quando,
    );

    setUp(() async {
      b = Banco(NativeDatabase.memory());
      repo = Repositorio(b);
      await repo.salvaNota(nota('minha'));
      await b
          .into(b.lembretes)
          .insert(
            LembretesCompanion.insert(
              id: 'l',
              titulo: 'Mercado',
              dia: '2026-12-26',
              hora: 540,
              notaId: const Value('minha'),
              mudouEm: quando,
            ),
          );
    });
    tearDown(() => b.close());

    test('arquivo só com notas não mexe nos lembretes', () async {
      final t = Trazido()..notas.add(nota('nova'));
      expect(await substituiPeloTrazido(repo, t, fotos: true), (1, 0));
      expect((await b.select(b.notas).get()).single.id, 'nova');
      expect((await b.select(b.lembretes).get()).single.notaId, isNull);
    });

    test('se der errado no meio, nada muda', () async {
      final t = Trazido()..notas.addAll([nota('nova'), nota('ruim')]);
      await expectLater(
        substituiPeloTrazido(_Quebra(b), t, fotos: true),
        throwsStateError,
      );
      expect((await b.select(b.notas).get()).single.id, 'minha');
      expect((await b.select(b.lembretes).get()).single.notaId, 'minha');
    });
  });
}
