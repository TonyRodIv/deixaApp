import 'dart:io';
import 'dart:typed_data';

import 'package:deixa_app/dados/banco.dart';
import 'package:deixa_app/dados/drive.dart';
import 'package:deixa_app/dados/nuvem.dart';
import 'package:deixa_app/dados/repositorio.dart';
import 'package:deixa_app/dados/sincroniza.dart';
import 'package:deixa_app/funcoes/notas/versoes.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// O Drive de mentira, igual pros dois celulares.
class _Pasta implements Nuvem {
  final m = <String, Uint8List>{};
  final apagados = <String>[];
  int envios = 0;

  /// Falha no envio de número tal.
  int? quebraNo;

  @override
  bool get conectada => true;
  @override
  Future<List<ArquivoNaNuvem>> lista() async => [
    for (final e in m.entries)
      (nome: e.key, mudouEm: DateTime(2026), marca: marcaDe(e.value)),
  ];
  @override
  Future<Uint8List> baixa(String nome) async => m[nome]!;
  @override
  Future<void> envia(String nome, Uint8List bytes) async {
    if (++envios == quebraNo) {
      throw const FalhaNoDrive(MotivoDrive.semInternet);
    }
    m[nome] = bytes;
  }

  @override
  Future<void> apaga(String nome) async {
    apagados.add(nome);
    m.remove(nome);
  }

  @override
  Future<void> apagaTudo() async => m.clear();
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late _Pasta drive;
  late Repositorio a, b;
  late Directory pastaA, pastaB;

  setUp(() {
    drive = _Pasta();
    a = Repositorio(Banco(NativeDatabase.memory()));
    b = Repositorio(Banco(NativeDatabase.memory()));
    pastaA = Directory.systemTemp.createTempSync('deixa_a');
    pastaB = Directory.systemTemp.createTempSync('deixa_b');
    NotasAbertas.ids.clear();
  });
  tearDown(() async {
    await a.b.close();
    await b.b.close();
    pastaA.deleteSync(recursive: true);
    pastaB.deleteSync(recursive: true);
  });

  Future<Sincronizador> passa(Repositorio r, {bool fotos = true}) async {
    Fotos.pasta = (identical(r, a) ? pastaA : pastaB).path;
    final s = Sincronizador(r, drive, fotos: fotos);
    await s.roda();
    return s;
  }

  var minuto = 0;
  Nota nota(String id, String texto, {String capa = '', String tema = ''}) =>
      Nota(
        id: id,
        titulo: texto,
        corpo: '[]',
        categoria: '',
        fixada: false,
        capa: capa,
        icone: '',
        tema: tema,
        criadaEm: DateTime(2026),
        mudouEm: DateTime(2026, 12, 1).add(Duration(minutes: ++minuto)),
      );
  Lembrete lembrete(String id, String titulo) => Lembrete(
    id: id,
    titulo: titulo,
    dia: '2026-12-26',
    hora: 540,
    repetir: 'dia',
    avisar: 0,
    local: '',
    anotacao: '',
    fotos: '',
    icone: '',
    mudouEm: DateTime(2026, 12, 1).add(Duration(minutes: ++minuto)),
    avisaLocal: 'chegar',
    modoAviso: '',
  );
  Future<String?> titulo(Repositorio r, String id) async =>
      (await r.nota(id))?.titulo;
  Future<List<Sincronia>> conflitos(Repositorio r) async => [
    for (final s in await r.b.select(r.b.sincronias).get())
      if (s.conflito.isNotEmpty) s,
  ];
  Future<int> quantas(Repositorio r) async =>
      (await r.b.select(r.b.notas).get()).length;

  test('o que se escreve em um aparece no outro', () async {
    await a.salvaNota(nota('n', 'Feira'));
    await a.salvaLembrete(lembrete('l', 'Regar'));
    await passa(a);
    await passa(b);
    expect(await titulo(b, 'n'), 'Feira');
    expect((await b.lembrete('l'))!.titulo, 'Regar');

    await b.salvaNota(nota('n', 'Feira de sábado'));
    await passa(b);
    await passa(a);
    expect(await titulo(a, 'n'), 'Feira de sábado');
  });

  test('sem mudança, nada é enviado', () async {
    await a.salvaNota(nota('n', 'Feira'));
    await passa(a);
    await passa(b);
    final antes = drive.envios;
    await passa(a);
    await passa(b);
    await passa(a);
    expect(drive.envios, antes);
  });

  test('apagar em um apaga no outro', () async {
    await a.salvaNota(nota('n', 'Feira'));
    await passa(a);
    await passa(b);
    await a.excluiNota('n');
    await passa(a);
    await passa(b);
    expect(await titulo(b, 'n'), isNull);
  });

  test('apagada em um e editada no outro: a editada fica', () async {
    await a.salvaNota(nota('n', 'Feira'));
    await passa(a);
    await passa(b);
    await a.excluiNota('n');
    await b.salvaNota(nota('n', 'Feira nova'));
    await passa(a);
    await passa(b);
    await passa(a);
    expect(await titulo(a, 'n'), 'Feira nova');
    expect(await titulo(b, 'n'), 'Feira nova');
  });

  group('mudou nos dois', () {
    setUp(() async {
      await a.salvaNota(nota('n', 'Feira'));
      await passa(a);
      await passa(b);
      await a.salvaNota(nota('n', 'Do A'));
      await b.salvaNota(nota('n', 'Do B'));
      await passa(a);
      await passa(b);
    });

    test('guarda as duas até a escolha', () async {
      expect(await titulo(b, 'n'), 'Do B');
      final c = (await conflitos(b)).single;
      expect(Pacote.abreNota(c.conflito.codeUnits.toBytes()).titulo, 'Do A');
      await passa(b);
      await passa(a);
      expect(await titulo(a, 'n'), 'Do A');
      expect(await conflitos(b), hasLength(1));
    });

    test('ficar com a deste celular leva pro outro', () async {
      await resolveConflito(b, 'n', minha: true);
      await passa(b);
      await passa(a);
      expect(await titulo(a, 'n'), 'Do B');
      expect(await conflitos(b), isEmpty);
      expect(await conflitos(a), isEmpty);
    });

    test('ficar com a do outro aparelho', () async {
      await resolveConflito(b, 'n', minha: false);
      expect(await titulo(b, 'n'), 'Do A');
      await passa(b);
      await passa(a);
      expect(await titulo(a, 'n'), 'Do A');
      expect(await conflitos(b), isEmpty);
    });
  });

  test('mudou só a cor nos dois: vale a mais nova, sem pergunta', () async {
    await a.salvaNota(nota('n', 'Feira'));
    await passa(a);
    await passa(b);
    await a.salvaNota(nota('n', 'Feira', tema: 'verde/pontos'));
    await b.salvaNota(nota('n', 'Feira', tema: 'azul/pontos'));
    await passa(a);
    await passa(b);
    await passa(a);
    expect(await conflitos(b), isEmpty);
    expect((await a.nota('n'))!.tema, 'azul/pontos');
    expect((await b.nota('n'))!.tema, 'azul/pontos');
  });

  test('o que foi concluído em qualquer um continua concluído', () async {
    await a.salvaLembrete(lembrete('l', 'Regar'));
    await passa(a);
    await passa(b);
    await a.conclui((await a.lembrete('l'))!, DateTime(2026, 12, 26, 9));
    await b.conclui((await b.lembrete('l'))!, DateTime(2026, 12, 27, 9));
    await passa(a);
    await passa(b);
    await passa(a);
    for (final r in [a, b]) {
      expect((await r.b.select(r.b.feitos).get()), hasLength(2));
    }
  });

  test('a nota aberta não é trocada por baixo', () async {
    await a.salvaNota(nota('n', 'Feira'));
    await passa(a);
    await passa(b);
    await a.salvaNota(nota('n', 'Nova'));
    await passa(a);
    NotasAbertas.ids.add('n');
    expect((await passa(b)).sobrou, isTrue);
    expect(await titulo(b, 'n'), 'Feira');
    NotasAbertas.ids.clear();
    await passa(b);
    expect(await titulo(b, 'n'), 'Nova');
  });

  test('Drive limpo não apaga o celular', () async {
    await a.salvaNota(nota('n', 'Feira'));
    await passa(a);
    drive.m.clear();
    await passa(a);
    expect(await titulo(a, 'n'), 'Feira');
    expect(drive.m.keys, contains('notas/n.json'));
  });

  test('celular zerado que entra de novo não apaga o Drive', () async {
    await a.salvaNota(nota('n', 'Feira'));
    await passa(a);
    await a.b.recomeca();
    await passa(a);
    expect(await titulo(a, 'n'), 'Feira');
    expect(drive.apagados, isEmpty);
  });

  test('parada no meio, não toca em mais nada', () async {
    for (var i = 0; i < 9; i++) {
      await a.salvaNota(nota('n$i', 'Nota $i'));
    }
    Fotos.pasta = pastaA.path;
    final s = Sincronizador(a, drive)..segue = false;
    await expectLater(s.roda(), throwsA(isA<FalhaNoDrive>()));
    expect(drive.m.keys.where((n) => n.startsWith('notas/')), isEmpty);
    expect(drive.apagados, isEmpty);
  });

  test('caiu a internet no meio: a próxima termina', () async {
    for (var i = 0; i < 9; i++) {
      await a.salvaNota(nota('n$i', 'Nota $i'));
    }
    drive.quebraNo = 5;
    await expectLater(passa(a), throwsA(isA<FalhaNoDrive>()));
    await passa(a);
    await passa(b);
    expect(await quantas(b), 9);
    expect(await conflitos(b), isEmpty);
  });

  test('foto chega no outro e sai do Drive quando ninguém usa', () async {
    Fotos.pasta = pastaA.path;
    await Fotos.guardaComo('f.jpg', [1, 2, 3]);
    await a.salvaNota(nota('n', 'Com capa', capa: 'f.jpg'));
    await passa(a);
    await passa(b);
    expect(File('${pastaB.path}/f.jpg').readAsBytesSync(), [1, 2, 3]);
    await b.salvaNota(nota('n', 'Sem capa'));
    await passa(b);
    expect(drive.m.keys.where((n) => n.startsWith('fotos/')), isEmpty);
  });

  test('sem incluir fotos, elas ficam', () async {
    Fotos.pasta = pastaA.path;
    await Fotos.guardaComo('f.jpg', [1]);
    await a.salvaNota(nota('n', 'Com capa', capa: 'f.jpg'));
    await passa(a, fotos: false);
    expect(drive.m.keys.where((n) => n.startsWith('fotos/')), isEmpty);
    expect(drive.m.keys, contains('notas/n.json'));
  });

  test('nota de um Deixa mais novo não some nem trava o resto', () async {
    await a.salvaNota(nota('n', 'Feira'));
    await passa(a);
    drive.m['notas/z.json'] = Uint8List.fromList(
      '{"versao":2,"dados":{}}'.codeUnits,
    );
    final s = await passa(b);
    expect(s.deOutraVersao, 1);
    expect(await titulo(b, 'n'), 'Feira');
    expect(drive.m.keys, contains('notas/z.json'));
  });

  test('12 horas sem conseguir', () {
    final agora = DateTime(2026, 12, 26, 20);
    Escolhas foi(int horas, [Map<String, String> m = const {}]) => Escolhas({
      'sincronizou':
          '${agora.subtract(Duration(hours: horas)).millisecondsSinceEpoch}',
      ...m,
    });
    const falhou = EstadoSinc(FaseSinc.falhou, falha: MotivoDrive.semInternet);
    expect(semSincronizar(falhou, foi(13), agora), isNotNull);
    expect(semSincronizar(falhou, foi(11), agora), isNull);
    expect(
      semSincronizar(const EstadoSinc(FaseSinc.parada), foi(40), agora),
      isNull,
    );
    expect(
      semSincronizar(falhou, foi(40, {'sincSozinho': 'nao'}), agora),
      isNull,
    );
  });

  test('mostra só o que difere', () {
    expect(soEm(nota('n', 'A'), nota('n', 'A')), isEmpty);
    expect(soEm(nota('n', 'A'), nota('n', 'B')), ['A']);
  });
}

extension on List<int> {
  Uint8List toBytes() => Uint8List.fromList(this);
}
