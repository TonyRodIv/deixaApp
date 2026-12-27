import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:http/http.dart' as http;

import 'nuvem.dart';

enum MotivoDrive {
  /// Sem conexão, ou ela caiu no meio.
  semInternet,

  /// A pessoa tirou a permissão ou a conta saiu do celular. Só entrando de novo.
  semAcesso,

  /// O Google recusou ou está fora do ar.
  recusou,
}

class FalhaNoDrive implements Exception {
  const FalhaNoDrive(this.motivo, [this.detalhe = '']);
  final MotivoDrive motivo;
  final String detalhe;

  @override
  String toString() => 'FalhaNoDrive(${motivo.name}) $detalhe';
}

/// Integração com o Google Drive, na pasta privada do app (`appDataFolder`).
///
/// O escopo é só `drive.appdata`: o app enxerga apenas os arquivos que ele
/// mesmo guardou, nada mais do Drive da pessoa. É um escopo NÃO sensível,
/// então o app OAuth pode ser publicado para todo mundo sem a verificação
/// pesada do Google (sem lista de testadores). Nunca trocar por `drive` ou
/// `drive.readonly`: são escopos restritos e exigem auditoria anual cara.
/// Passo a passo do cadastro: docs/drive.md.
abstract final class Drive {
  static const escopo = 'https://www.googleapis.com/auth/drive.appdata';

  /// ID do cliente OAuth do tipo "Web" do projeto no Google Cloud.
  /// Do projeto `deixa-app`. Ver docs/drive.md.
  /// Não é segredo: pode ir no código.
  static const clienteWeb =
      '883521131858-l3ironterhv3qjcb20qd4cn0ka2m1s4s.apps.googleusercontent.com';

  static Future<void>? _inicio;
  static String? _email;
  static String? _token;
  static Future<String>? _buscando;

  static bool get conectado => _email != null;
  static String? get email => _email;

  /// Nome e endereço da foto, de quem acabou de entrar.
  static ({String nome, String foto})? _dono;

  /// O plugin só aceita ser iniciado uma vez.
  static Future<void> _inicia() async {
    try {
      await (_inicio ??= GoogleSignIn.instance.initialize(
        serverClientId: clienteWeb.isEmpty ? null : clienteWeb,
      ));
    } catch (_) {
      _inicio = null;
      rethrow;
    }
  }

  /// Abre o seletor de conta do Google e pede a permissão da pasta privada.
  /// Devolve o e-mail, ou null se a pessoa desistir. Também serve pra trocar
  /// de conta: desistindo no meio, a de antes continua valendo.
  static Future<String?> entra() async {
    await _inicia();
    try {
      final conta = await GoogleSignIn.instance.authenticate(
        scopeHint: const [escopo],
      );
      final autorizacao = await conta.authorizationClient.authorizeScopes(
        const [escopo],
      );
      _buscando = null;
      _token = autorizacao.accessToken;
      _dono = (nome: conta.displayName ?? '', foto: conta.photoUrl ?? '');
      return _email = conta.email;
    } on GoogleSignInException catch (e) {
      // Cadastro errado no Google Cloud também chega como "cancelado". Sem
      // isto no log, parece que o botão não faz nada.
      debugPrint('Google: ${e.code.name} ${e.description ?? ''}');
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  /// Volta pra conta guardada, na abertura do app. Não abre tela nem usa a
  /// internet: o acesso só é buscado na hora de falar com o Drive.
  ///
  /// Nada de `attemptLightweightAuthentication` aqui: no Android ele mostra a
  /// janela de escolher conta pra quem nunca entrou.
  static void volta(String email) {
    if (email.isEmpty || email == _email) return;
    _email = email;
    _token = null;
    _dono = null;
    _buscando = null;
  }

  /// Vale mesmo sem internet. O que está no Drive continua lá.
  static Future<void> sai() async {
    _email = null;
    _token = null;
    _dono = null;
    _buscando = null;
    try {
      await _inicia();
      await GoogleSignIn.instance.signOut();
    } catch (e) {
      debugPrint('Google: não saiu de todo. $e');
    }
  }

  /// Vários pedidos ao mesmo tempo esperam a mesma busca.
  static Future<String> token() async {
    if (_token case final t?) return t;
    final busca = _buscando ??= _busca();
    try {
      return await busca;
    } finally {
      if (identical(_buscando, busca)) _buscando = null;
    }
  }

  static Future<String> _busca() async {
    final email = _email;
    if (email == null) throw const FalhaNoDrive(MotivoDrive.semAcesso);
    final ClientAuthorizationTokenData? r;
    try {
      await _inicia();
      // Direto na plataforma por causa do e-mail: sem ele, com duas contas no
      // celular, o acesso pode vir da errada.
      r = await GoogleSignInPlatform.instance
          .clientAuthorizationTokensForScopes(
            ClientAuthorizationTokensForScopesParameters(
              request: AuthorizationRequestDetails(
                scopes: const [escopo],
                userId: null,
                email: email,
                promptIfUnauthorized: false,
              ),
            ),
          );
    } on GoogleSignInException catch (e) {
      // O Google não separa "sem internet" do resto.
      throw FalhaNoDrive(MotivoDrive.semInternet, '${e.description}');
    }
    if (r == null) throw const FalhaNoDrive(MotivoDrive.semAcesso);
    // Trocou de conta enquanto esperava: este acesso é da outra.
    if (email != _email) throw const FalhaNoDrive(MotivoDrive.semAcesso);
    return _token = r.accessToken;
  }

  /// Tira o acesso vencido também da memória do Google. Sem isso, ele devolve
  /// o mesmo de novo.
  static Future<void> _expirou(String token) async {
    if (_token == token) _token = null;
    try {
      await GoogleSignInPlatform.instance.clearAuthorizationToken(
        ClearAuthorizationTokenParams(accessToken: token),
      );
    } catch (e) {
      debugPrint('Google: não limpou o acesso vencido. $e');
    }
  }
}

/// A [Nuvem] de verdade: arquivos na pasta privada do app no Drive.
/// Os nomes seguem o [Pacote] (`notas/<id>.json` etc.); no Drive eles são
/// guardados com o nome inteiro, sem pastas.
typedef EspacoNoDrive = ({int usado, int? total, int deixa});

class DriveNuvem implements Nuvem {
  DriveNuvem({http.Client? cliente, this.pausa = const Duration(seconds: 1)})
    : _http = cliente ?? http.Client();

  final http.Client _http;

  /// Espera antes de tentar de novo. Dobra a cada vez.
  final Duration pausa;

  /// De quem é esta nuvem. Trocou de conta, ela não vale mais.
  final String? _dono = Drive.email;

  /// Nome e foto da conta. Quem entrou agora já trouxe os dois; de quem voltou
  /// na abertura, o Drive conta.
  Future<({String nome, Uint8List? foto})> quem() async {
    var (:nome, :foto) = Drive._dono ?? (nome: '', foto: '');
    if (nome.isEmpty) {
      final r = await _pede(
        (c) => _http.get(
          Uri.parse('$_api/about?fields=user(displayName,photoLink)'),
          headers: c,
        ),
      );
      final u =
          (jsonDecode(r.body) as Map<String, dynamic>)['user']
              as Map<String, dynamic>? ??
          const {};
      nome = u['displayName'] as String? ?? '';
      foto = u['photoLink'] as String? ?? '';
    }
    Uint8List? bytes;
    if (foto.startsWith('https://')) {
      try {
        // Vem pequena. O fim do endereço diz o tamanho.
        final r = await _http
            .get(
              Uri.parse(foto.replaceFirst(RegExp(r'=s\d+(-c)?$'), '=s256-c')),
            )
            .timeout(_prazo);
        if (r.statusCode == 200) bytes = r.bodyBytes;
      } catch (e) {
        debugPrint('Google: sem a foto da conta. $e');
      }
    }
    return (nome: nome, foto: bytes);
  }

  int? _usado;

  /// Em bytes. Sem [total], o espaço da conta não tem limite.
  Future<EspacoNoDrive> espaco() async {
    final r = await _pede(
      (c) => _http.get(
        Uri.parse('$_api/about?fields=storageQuota(limit,usage)'),
        headers: c,
      ),
    );
    final q =
        (jsonDecode(r.body) as Map<String, dynamic>)['storageQuota']
            as Map<String, dynamic>;
    if (_usado == null) await lista();
    return (
      usado: int.parse(q['usage'] as String? ?? '0'),
      total: int.tryParse(q['limit'] as String? ?? ''),
      deixa: _usado!,
    );
  }

  final _ids = <String, String>{};

  /// Os mais velhos de nome igual. Saem junto, senão voltariam no lugar dele.
  final _repetidos = <String, List<String>>{};
  bool _listou = false;

  static const _api = 'https://www.googleapis.com/drive/v3';
  static const _upload = 'https://www.googleapis.com/upload/drive/v3';
  static const _prazo = Duration(seconds: 60);

  void fecha() => _http.close();

  @override
  bool get conectada => Drive.conectado;

  Future<http.Response> _pede(
    Future<http.Response> Function(Map<String, String> cabecalho) faz, {
    bool aceita404 = false,
  }) async {
    var renovou = false;
    for (var vez = 0; ; vez++) {
      if (_dono != Drive.email) {
        throw const FalhaNoDrive(MotivoDrive.semAcesso, 'Trocou de conta');
      }
      final token = await Drive.token();
      final http.Response r;
      try {
        r = await faz({'Authorization': 'Bearer $token'}).timeout(_prazo);
      } on TimeoutException {
        throw const FalhaNoDrive(MotivoDrive.semInternet, 'Demorou demais');
      } on http.ClientException catch (e) {
        throw FalhaNoDrive(MotivoDrive.semInternet, e.message);
      } on IOException catch (e) {
        throw FalhaNoDrive(MotivoDrive.semInternet, '$e');
      }
      final codigo = r.statusCode;
      if (codigo < 400 || (codigo == 404 && aceita404)) return r;
      if (codigo == 401) {
        await Drive._expirou(token);
        if (renovou) throw const FalhaNoDrive(MotivoDrive.semAcesso);
        renovou = true;
        continue;
      }
      final ocupado =
          codigo == 429 ||
          codigo >= 500 ||
          (codigo == 403 && r.body.contains('ateLimitExceeded'));
      if (!ocupado || vez >= 3) {
        throw FalhaNoDrive(MotivoDrive.recusou, '$codigo: ${r.body}');
      }
      await Future<void>.delayed(pausa * pow(2, vez).toInt());
    }
  }

  /// Todos os arquivos, até os de nome repetido. Dois aparelhos criando a
  /// mesma coisa ao mesmo tempo deixam dois.
  Future<List<({String id, ArquivoNaNuvem arquivo})>> _todos() async {
    final todos = <({String id, ArquivoNaNuvem arquivo})>[];
    var usado = 0;
    String? pagina;
    do {
      final uri = Uri.parse('$_api/files').replace(
        queryParameters: {
          'spaces': 'appDataFolder',
          'fields':
              'nextPageToken,files(id,name,modifiedTime,md5Checksum,size)',
          'pageSize': '1000',
          'pageToken': ?pagina,
        },
      );
      final r = await _pede((c) => _http.get(uri, headers: c));
      final corpo = jsonDecode(r.body) as Map<String, dynamic>;
      for (final f in corpo['files'] as List<dynamic>) {
        final a = f as Map<String, dynamic>;
        usado += int.tryParse(a['size'] as String? ?? '') ?? 0;
        todos.add((
          id: a['id'] as String,
          arquivo: (
            nome: a['name'] as String,
            mudouEm: DateTime.parse(a['modifiedTime'] as String),
            marca: a['md5Checksum'] as String? ?? a['modifiedTime'] as String,
          ),
        ));
      }
      pagina = corpo['nextPageToken'] as String?;
    } while (pagina != null);
    _usado = usado;
    return todos;
  }

  /// Com nome repetido, vale o mais novo.
  @override
  Future<List<ArquivoNaNuvem>> lista() async {
    final todos = await _todos()
      ..sort((a, b) => a.arquivo.mudouEm.compareTo(b.arquivo.mudouEm));
    final porNome = {for (final t in todos) t.arquivo.nome: t};
    _ids
      ..clear()
      ..addAll({for (final t in porNome.values) t.arquivo.nome: t.id});
    _repetidos.clear();
    for (final t in todos) {
      final n = t.arquivo.nome;
      if (_ids[n] != t.id) (_repetidos[n] ??= []).add(t.id);
    }
    _listou = true;
    return [for (final t in porNome.values) t.arquivo];
  }

  Future<String?> _idDe(String nome) async {
    if (!_listou) await lista();
    return _ids[nome];
  }

  @override
  Future<Uint8List> baixa(String nome) async {
    final id = await _idDe(nome);
    if (id == null) throw StateError('Não achei $nome no Drive');
    final r = await _pede(
      (c) => _http.get(Uri.parse('$_api/files/$id?alt=media'), headers: c),
    );
    return r.bodyBytes;
  }

  @override
  Future<void> envia(String nome, Uint8List bytes) async {
    final id = await _idDe(nome);
    if (id != null) {
      final r = await _pede(
        aceita404: true,
        (c) => _http.patch(
          Uri.parse('$_upload/files/$id?uploadType=media'),
          headers: {...c, 'Content-Type': 'application/octet-stream'},
          body: bytes,
        ),
      );
      if (r.statusCode != 404) return;
      // Outro aparelho apagou: cria de novo.
      _ids.remove(nome);
    }
    // Multipart: metadados (nome + pasta privada) e o conteúdo.
    const fronteira = 'deixa-fronteira';
    final corpo = BytesBuilder()
      ..add(
        utf8.encode(
          '--$fronteira\r\n'
          'Content-Type: application/json; charset=UTF-8\r\n\r\n'
          '${jsonEncode({
            'name': nome,
            'parents': ['appDataFolder'],
          })}\r\n'
          '--$fronteira\r\n'
          'Content-Type: application/octet-stream\r\n\r\n',
        ),
      )
      ..add(bytes)
      ..add(utf8.encode('\r\n--$fronteira--'));
    final r = await _pede(
      (c) => _http.post(
        Uri.parse('$_upload/files?uploadType=multipart&fields=id'),
        headers: {
          ...c,
          'Content-Type': 'multipart/related; boundary=$fronteira',
        },
        body: corpo.toBytes(),
      ),
    );
    _ids[nome] = (jsonDecode(r.body) as Map<String, dynamic>)['id'] as String;
  }

  /// Já não estar lá também serve.
  Future<void> _apagaId(String id) => _pede(
    aceita404: true,
    (c) => _http.delete(Uri.parse('$_api/files/$id'), headers: c),
  );

  @override
  Future<void> apaga(String nome) async {
    final id = await _idDe(nome);
    if (id == null) return;
    for (final velho in _repetidos.remove(nome) ?? const <String>[]) {
      await _apagaId(velho);
    }
    await _apagaId(id);
    _ids.remove(nome);
  }

  /// Aos poucos, pra não passar do limite do Google. Se parar no meio, é só
  /// chamar de novo.
  @override
  Future<void> apagaTudo() async {
    final todos = await _todos();
    _ids.clear();
    _listou = false;
    // A marca sai primeiro. Parando no meio, o outro aparelho vê que a pasta
    // foi limpa e não que apagaram as notas uma a uma.
    for (final t in todos.where((t) => t.arquivo.nome == 'marca.json')) {
      await _apagaId(t.id);
    }
    todos.removeWhere((t) => t.arquivo.nome == 'marca.json');
    for (var i = 0; i < todos.length; i += 5) {
      await Future.wait([
        for (final t in todos.skip(i).take(5)) _apagaId(t.id),
      ]);
    }
  }
}
