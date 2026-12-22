import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:deixa_app/base/pecas/cortar.dart';
import 'package:deixa_app/base/tema/tema.dart';
import 'package:deixa_app/dados/banco.dart' show Banco;
import 'package:deixa_app/dados/bloco.dart';
import 'package:deixa_app/dados/repositorio.dart';
import 'package:deixa_app/dados/transferir.dart';
import 'package:deixa_app/funcoes/notas/modelos.dart';
import 'package:deixa_app/funcoes/notas/tema_nota.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// O banco como ele era até a 1.0.2.
const _versao1 = [
  'CREATE TABLE categorias (id TEXT NOT NULL, nome TEXT NOT NULL, icone TEXT NOT NULL, ordem INTEGER NOT NULL, PRIMARY KEY (id))',
  "CREATE TABLE lembretes (id TEXT NOT NULL, titulo TEXT NOT NULL, dia TEXT NOT NULL, hora INTEGER NOT NULL, avisar INTEGER NOT NULL DEFAULT 10, repetir TEXT NOT NULL DEFAULT '', local TEXT NOT NULL DEFAULT '', lat REAL NULL, lon REAL NULL, nota_id TEXT NULL, icone TEXT NOT NULL DEFAULT '', fotos TEXT NOT NULL DEFAULT '', mudou_em INTEGER NOT NULL, PRIMARY KEY (id))",
  'CREATE TABLE feitos (lembrete_id TEXT NOT NULL, quando INTEGER NOT NULL, pulado INTEGER NOT NULL DEFAULT 0 CHECK (pulado IN (0, 1)), PRIMARY KEY (lembrete_id, quando))',
  "CREATE TABLE notas (id TEXT NOT NULL, titulo TEXT NOT NULL, corpo TEXT NOT NULL, categoria TEXT NOT NULL DEFAULT 'ideias', fixada INTEGER NOT NULL DEFAULT 0 CHECK (fixada IN (0, 1)), capa TEXT NOT NULL DEFAULT '', icone TEXT NOT NULL DEFAULT '', criada_em INTEGER NOT NULL, mudou_em INTEGER NOT NULL, PRIMARY KEY (id))",
  'CREATE TABLE ajustes (chave TEXT NOT NULL, valor TEXT NOT NULL, PRIMARY KEY (chave))',
  "INSERT INTO categorias VALUES ('ideias', 'Ideias', 'ideias', 0)",
  "INSERT INTO notas VALUES ('a', 'Feira', '[{\"t\":\"check\",\"x\":\"Tomate\",\"f\":true}]', 'ideias', 1, 'capa.jpg', '', 1700000000, 1700000100)",
  "INSERT INTO notas VALUES ('b', '', '[{\"t\":\"texto\",\"x\":\"Oi\"}]', 'pessoal', 0, '', 'casa', 1700000200, 1700000300)",
  "INSERT INTO lembretes (id, titulo, dia, hora, nota_id, mudou_em) VALUES ('l', 'Ir na feira', '2026-12-24', 540, 'a', 1700000000)",
  "INSERT INTO ajustes VALUES ('nome', 'Tony')",
  'PRAGMA user_version = 1',
];

void main() {
  test('trocar de tema não estraga a cor da nota, e a sugestão dá pra ler', () {
    const azul = TemaDaNota(cor: CorDaNota.azul);
    final meio = Cores.noturno.lerp(Cores.claro, .75);
    azul.cores(meio);
    expect(azul.cores(Cores.claro).textPrimary, Cores.claro.textPrimary);
    expect(azul.cores(Cores.claro).accentPrimary, Cores.claro.accentPrimary);
    for (final base in [Cores.claro, Cores.noturno]) {
      for (final cor in CorDaNota.values) {
        final t = TemaDaNota(cor: cor);
        final d = t.destaque(t.cores(base));
        for (final x in [d.texto, d.dia, d.hora]) {
          expect(contraste(x, d.fundo), greaterThanOrEqualTo(4.5));
        }
      }
    }
  });

  test('o banco antigo ganha o tema e não perde nada', () async {
    final pasta = await Directory.systemTemp.createTemp('deixa');
    addTearDown(() => pasta.delete(recursive: true));
    final arquivo = File('${pasta.path}/deixa.sqlite');
    var nova = true;
    Banco abre() => Banco(
      NativeDatabase(
        arquivo,
        setup: (db) {
          if (nova) _versao1.forEach(db.execute);
          nova = false;
        },
      ),
    );
    for (var vez = 0; vez < 2; vez++) {
      final b = abre();
      final notas = await b.select(b.notas).get();
      expect(notas.map((n) => n.id), ['a', 'b']);
      final a = notas.first;
      expect(a.titulo, 'Feira');
      expect(a.blocos.single.texto, 'Tomate');
      expect(a.blocos.single.feito, isTrue);
      expect((a.fixada, a.capa, a.categoria), (true, 'capa.jpg', 'ideias'));
      expect(a.criadaEm.millisecondsSinceEpoch, 1700000000000);
      expect(a.mudouEm.millisecondsSinceEpoch, 1700000100000);
      expect(notas.last.icone, 'casa');
      expect(notas.last.tema, '');
      expect((await b.select(b.lembretes).getSingle()).notaId, 'a');
      expect((await b.select(b.ajustes).getSingle()).valor, 'Tony');
      expect(await b.select(b.categorias).get(), hasLength(1));
      // Na segunda abertura, o tema guardado na primeira continua.
      expect(a.tema, vez == 0 ? '' : 'azul/pontos');
      await Repositorio(b).salvaNota(a.copyWith(tema: 'azul/pontos'));
      await b.close();
    }
  });

  final nota = Nota(
    id: 'n',
    titulo: 'Oi',
    corpo: '[]',
    categoria: 'ideias',
    fixada: false,
    capa: '',
    icone: '',
    tema: 'roxo/linhas',
    criadaEm: DateTime(2026),
    mudouEm: DateTime(2026),
  );

  test('exportar leva o tema e a cópia antiga continua entrando', () async {
    final p = await exporta(
      formato: Formato.markdown,
      notas: [nota],
      lembretes: const [],
      fotos: false,
    );
    expect(leArquivos([(p.nome, p.bytes)]).notas.single.tema, 'roxo/linhas');
    final json = ZipDecoder()
        .decodeBytes(p.bytes)
        .files
        .firstWhere((f) => f.name == 'deixa.json');
    final j = jsonDecode(utf8.decode(json.readBytes()!)) as Map;
    ((j['notas'] as List).single as Map).remove('tema');
    final antigo = Uint8List.fromList(utf8.encode(jsonEncode(j)));
    expect(leArquivos([('deixa.json', antigo)]).notas.single.tema, '');
  });

  test('o tema vai e volta, e texto estranho vira o padrão', () {
    for (final cor in CorDaNota.values) {
      for (final fundo in FundoDaNota.values) {
        final t = TemaDaNota(cor: cor, fundo: fundo);
        expect(TemaDaNota.le(t.escreve()), t);
      }
    }
    expect(const TemaDaNota().escreve(), '');
    expect(TemaDaNota.le('xadrez'), const TemaDaNota());
  });

  test('dá pra ler em toda cor de nota, nos dois temas', () {
    for (final base in [Cores.claro, Cores.noturno]) {
      final claro = base == Cores.claro;
      for (final cor in CorDaNota.values) {
        final t = TemaDaNota(cor: cor);
        final c = t.cores(base);
        void le(Color frente, Color fundo, String o, [double minimo = 4.5]) =>
            expect(
              contraste(frente, fundo),
              greaterThanOrEqualTo(minimo),
              reason: '${cor.name}, ${claro ? 'claro' : 'noturno'}: $o',
            );
        for (final fundo in [c.surfaceCard, c.surfaceContainer]) {
          le(c.textPrimary, fundo, 'texto');
        }
        le(c.textSecondary, c.surfaceCard, 'apoio na folha');
        le(t.apoioNaCaixa(c), c.surfaceContainer, 'apoio na caixa');
        le(c.textPrimary, cor.bolinha(base), 'check da bolinha', 3);
        le(base.feedbackOnDanger, base.surfaceContainer, 'excluir');
        if (cor == CorDaNota.nenhuma) continue;
        for (final x
            in claro
                ? [Paleta.blue700, Paleta.orange700]
                : [Paleta.blue300, Paleta.orange300]) {
          le(corNaFolha(c, x), c.surfaceCard, 'trecho');
          le(corNaFolha(c, x), c.surfaceContainer, 'trecho na caixa');
        }
        le(t.corDoIcone(c)!, c.surfaceCard, 'ícone na folha', 3);
        le(t.corDoIcone(c)!, c.surfaceContainer, 'ícone na caixa', 3);
      }
    }
  });

  test('Lista de compras vem com os itens', () {
    final b = modelos.first.blocos();
    expect(
      [
        for (final x in b)
          if (x.tipo == TipoBloco.subtitulo) x.texto,
      ],
      ['Hortifrúti', 'Mercearia', 'Geladeira', 'Limpeza'],
    );
    expect(b.where((x) => x.tipo == TipoBloco.check), hasLength(11));
    expect(b[1].texto, 'Banana');
  });

  testWidgets('girar e cortar pegam o pedaço certo', (t) async {
    await t.runAsync(() async {
      // Em cima vermelho e verde, embaixo azul e branco.
      const cores = [
        Color(0xFFFF0000),
        Color(0xFF00FF00),
        Color(0xFF0000FF),
        Color(0xFFFFFFFF),
      ];
      final g = ui.PictureRecorder();
      final tela = Canvas(g);
      for (final (i, c) in cores.indexed) {
        tela.drawRect(
          Rect.fromLTWH(i % 2 * 20, i ~/ 2 * 10, 20, 10),
          Paint()..color = c,
        );
      }
      final foto = await g.endRecording().toImage(40, 20);
      Future<Color> cor(int giros, Rect de) async {
        final r = await recorta(foto, giros, de);
        expect((r.width, r.height), (de.width.round(), de.height.round()));
        final b = (await r.toByteData())!;
        final o = (r.height ~/ 2 * r.width + r.width ~/ 2) * 4;
        return Color.fromARGB(
          255,
          b.getUint8(o),
          b.getUint8(o + 1),
          b.getUint8(o + 2),
        );
      }

      // O que vai pro alto à esquerda em cada volta.
      expect(await cor(0, const Rect.fromLTWH(2, 2, 14, 6)), cores[0]);
      expect(await cor(1, const Rect.fromLTWH(2, 2, 6, 14)), cores[2]);
      expect(await cor(2, const Rect.fromLTWH(2, 2, 14, 6)), cores[3]);
      expect(await cor(3, const Rect.fromLTWH(2, 2, 6, 14)), cores[1]);
      expect(await cor(1, const Rect.fromLTWH(12, 2, 6, 14)), cores[0]);
    });
  });
}
