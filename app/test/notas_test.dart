import 'package:deixa_app/base/icones/icone_duotone.dart';
import 'package:deixa_app/base/pecas/forma_viva.dart';
import 'package:deixa_app/base/pecas/transicoes.dart';
import 'package:deixa_app/base/tema/tema.dart';
import 'package:deixa_app/dados/banco.dart' show Banco;
import 'package:deixa_app/dados/bloco.dart';
import 'package:deixa_app/dados/repositorio.dart';
import 'package:deixa_app/funcoes/notas/tema_nota.dart';
import 'package:deixa_app/funcoes/notas/blocos.dart';
import 'package:deixa_app/funcoes/notas/controle.dart';
import 'package:deixa_app/funcoes/notas/etiqueta_categoria.dart';
import 'package:deixa_app/funcoes/notas/tela_nota.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _tela = Size(384, 832);

Future<void> _abre(WidgetTester t) async {
  t.view
    ..physicalSize = _tela
    ..devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final b = Banco(NativeDatabase.memory());
  addTearDown(() => t.runAsync(b.close));
  await t.pumpWidget(
    ProviderScope(
      overrides: [bancoProvider.overrideWithValue(b)],
      child: MaterialApp(
        theme: temaClaro,
        home: const Material(child: TelaNota(titulo: 'Ideias')),
      ),
    ),
  );
  await _anda(t);
}

Future<void> _anda(WidgetTester t) async {
  for (var i = 0; i < 5; i++) {
    await t.pump(const Duration(milliseconds: 200));
  }
}

/// O que o teclado manda. Sem [cursor], ele vem certo, no fim.
Future<void> _teclado(WidgetTester t, String texto, [int? cursor]) async {
  final v = '$inicioInvisivel$texto';
  t.testTextInput.updateEditingValue(
    TextEditingValue(
      text: v,
      selection: TextSelection.collapsed(offset: cursor ?? v.length),
    ),
  );
  await _anda(t);
}

List<LinhaNota> _linhas(WidgetTester t) => [
  for (final b in t.widgetList<BlocoDeTexto>(
    find.byType(BlocoDeTexto, skipOffstage: false),
  ))
    b.linha,
];

LinhaNota _ativa(WidgetTester t) =>
    _linhas(t).singleWhere((l) => l.foco.hasFocus);

Rect _cursor(WidgetTester t) {
  final e = t.state<EditableTextState>(
    find.descendant(
      of: find.byWidgetPredicate(
        (w) => w is BlocoDeTexto && w.linha.foco.hasFocus,
      ),
      matching: find.byType(EditableText),
    ),
  );
  final r = e.renderEditable;
  final c = r.getLocalRectForCaret(e.textEditingValue.selection.extent);
  return r.localToGlobal(c.topLeft) & c.size;
}

Future<void> _fecha(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(minutes: 2));
}

void main() {
  testWidgets('categoria some sozinha, e fica quando escolhida', (t) async {
    await _abre(t);
    expect(find.text('Categoria'), findsOneWidget);
    expect(find.byType(LugarDoIcone), findsOneWidget);
    await t.pump(const Duration(seconds: 21));
    await _anda(t);
    expect(find.text('Categoria'), findsNothing);

    await _fecha(t);
    await _abre(t);
    final forma = find.ancestor(
      of: find.text('Categoria'),
      matching: find.byType(FormaViva),
    );
    expect(t.getSize(forma.first).width, lessThan(200));
    await t.tap(find.text('Categoria'));
    await _anda(t);
    await t.tap(find.text('Projetos'));
    await _anda(t);
    await t.pump(const Duration(seconds: 25));
    await _anda(t);
    expect(find.text('Projetos'), findsOneWidget);
    expect(find.byType(LugarDoIcone), findsNothing);
    await _fecha(t);
  });

  testWidgets('Enter desce de linha, até com o cursor atrasado', (t) async {
    await _abre(t);
    expect(_ativa(t), _linhas(t).first);
    await _teclado(t, 'Um');
    await _teclado(t, 'Um\n');
    expect(_linhas(t), hasLength(2));
    expect(_ativa(t), _linhas(t)[1]);
    await _teclado(t, 'Dois');
    // Aqui o teclado manda o Enter, mas esquece de andar com o cursor.
    await _teclado(t, 'Dois\n', 5);
    expect(_linhas(t), hasLength(3));
    expect(_ativa(t), _linhas(t)[2]);
    expect([for (final l in _linhas(t)) l.controle!.limpo], ['Um', 'Dois', '']);
    expect(t.takeException(), isNull);
    await _fecha(t);
  });

  testWidgets('tocar embaixo do texto cria a linha seguinte', (t) async {
    await _abre(t);
    await _teclado(t, 'Um');
    await t.tapAt(const Offset(180, 560));
    await _anda(t);
    expect(_linhas(t), hasLength(2));
    expect(_ativa(t), _linhas(t)[1]);
    // Vazia, ela serve: não cria outra.
    await t.tapAt(const Offset(180, 560));
    await _anda(t);
    expect(_linhas(t), hasLength(2));
    // O toque no vão entre as linhas também vale.
    final um = t.getRect(find.byType(BlocoDeTexto).first);
    await t.tapAt(Offset(um.left - 10, um.center.dy));
    await _anda(t);
    expect(_ativa(t), _linhas(t)[0]);
    await _fecha(t);
  });

  testWidgets('a linha do cursor aparece com o teclado aberto', (t) async {
    await _abre(t);
    for (var i = 0; i < 24; i++) {
      await _teclado(t, 'Linha $i\n');
    }
    expect(_cursor(t).bottom, lessThan(_tela.height - 70));
    // O teclado sobe aos poucos, como no Android.
    for (var k = 60.0; k <= 320; k += 65) {
      t.view.viewInsets = FakeViewPadding(bottom: k);
      await t.pump(const Duration(milliseconds: 16));
    }
    await _anda(t);
    expect(_cursor(t).bottom, lessThan(_tela.height - 320 - 70));
    expect(_cursor(t).top, greaterThan(70));
    // E segue visível enquanto a pessoa escreve.
    for (var i = 0; i < 4; i++) {
      await _teclado(t, 'Mais $i\n');
      expect(_cursor(t).bottom, lessThan(_tela.height - 320 - 70));
    }
    expect(t.takeException(), isNull);
    await _fecha(t);
  });

  testWidgets('com linhas no fundo, o texto cai em cima delas', (t) async {
    await _abre(t);
    await t.tap(find.bySemanticsLabel('Mais opções'));
    await _anda(t);
    await t.tap(find.text('Tema'));
    await _anda(t);
    await t.tap(find.bySemanticsLabel('Fundo de linhas'));
    await _anda(t);
    await t.binding.handlePopRoute();
    await _anda(t);
    // Um título no meio não tira o parágrafo de baixo do lugar.
    _linhas(t).first.bloco.tipo = TipoBloco.titulo;
    await t.tap(find.byType(BlocoDeTexto).first);
    await _anda(t);
    await _teclado(t, 'Um\nDois\n${'texto comprido ' * 8}\nFim');
    final topos = [
      for (final e in find.byType(BlocoDeTexto).evaluate())
        t.getRect(find.byWidget(e.widget)),
    ];
    expect(topos, hasLength(4));
    expect(topos[1].height, closeTo(32, .01));
    expect(topos[2].height, greaterThan(50));
    final papel = t.getTopLeft(find.byType(NaPauta).first).dy;
    for (final r in topos.skip(1)) {
      final linhas = (r.top - papel) / 32;
      expect(linhas, closeTo(linhas.roundToDouble(), .01));
    }
    expect(t.takeException(), isNull);
    await _fecha(t);
  });

  testWidgets('ligar o fundo não tira nada do lugar', (t) async {
    await _abre(t);
    await _teclado(t, 'Título\nSub\nArroz\nFeijão\nItem\nCitação\nFim');
    for (final (i, tipo) in const [
      TipoBloco.titulo,
      TipoBloco.subtitulo,
      TipoBloco.check,
      TipoBloco.check,
      TipoBloco.lista,
      TipoBloco.citacao,
    ].indexed) {
      _linhas(t)[i].bloco.tipo = tipo;
    }
    await t.tap(find.byType(BlocoDeTexto).first);
    await _anda(t);
    List<Rect> lugares() => [
      for (final e in find.byType(EditableText).evaluate())
        t.getRect(find.byWidget(e.widget)),
    ];
    final liso = lugares();
    for (final e in find.byType(NaPauta).evaluate()) {
      final n = e.size!.height / 32;
      expect(n, closeTo(n.roundToDouble(), .001));
    }
    for (final fundo in ['linhas', 'quadriculado', 'pontos']) {
      await t.tap(find.bySemanticsLabel('Mais opções'));
      await _anda(t);
      await t.tap(find.text('Tema'));
      await _anda(t);
      await t.tap(
        find.bySemanticsLabel(
          fundo == 'quadriculado' ? 'Fundo quadriculado' : 'Fundo de $fundo',
        ),
      );
      await _anda(t);
      await t.binding.handlePopRoute();
      await _anda(t);
      expect(lugares(), liso, reason: fundo);
    }
    expect(t.takeException(), isNull);
    await _fecha(t);
  });

  testWidgets('a barra de formatos fecha no X e no voltar', (t) async {
    await _abre(t);
    await _teclado(t, 'Um');
    for (final fecha in [
      () => t.tap(find.bySemanticsLabel('Fechar formatos')),
      () => t.binding.handlePopRoute(),
    ]) {
      await t.tap(find.bySemanticsLabel('Formatar'));
      await _anda(t);
      expect(find.bySemanticsLabel('Fechar formatos'), findsOneWidget);
      await fecha();
      await _anda(t);
      expect(find.bySemanticsLabel('Fechar formatos'), findsNothing);
      expect(find.bySemanticsLabel('Formatar'), findsOneWidget);
      // Continua escrevendo na mesma linha.
      expect(_ativa(t), _linhas(t).first);
    }
    expect(t.takeException(), isNull);
    await _fecha(t);
  });

  testWidgets('trocar de lista inteira leva as linhas junto', (t) async {
    Widget lista(String n, int lado) => MaterialApp(
      theme: temaClaro,
      home: CustomScrollView(
        slivers: [
          TrocaLista(
            grupo: n,
            sentido: lado,
            sliver: TrocaLista(
              key: ValueKey(n),
              grupo: 0,
              sliver: SliverToBoxAdapter(child: NaOnda(0, child: Text(n))),
            ),
          ),
        ],
      ),
    );
    await t.pumpWidget(lista('agenda', -1));
    await t.pumpWidget(lista('notas', 1));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(t.getTopLeft(find.text('agenda')).dx, lessThan(-1));
    await t.pump(const Duration(milliseconds: 60));
    expect(t.getTopLeft(find.text('notas')).dx, greaterThan(1));
    await _anda(t);
    expect(t.getTopLeft(find.text('notas')).dx, 0);
    expect(t.takeException(), isNull);
  });

  testWidgets('o ícone perde a cor e ela volta', (t) async {
    Future<bool> mostra(bool feito) async {
      await t.pumpWidget(
        MaterialApp(
          theme: temaClaro,
          home: SemCor(se: feito, child: const IconeDuotone(Duotone.agenda)),
        ),
      );
      await _anda(t);
      return t.widget<ImageFiltered>(find.byType(ImageFiltered).first).enabled;
    }

    // Com cor não há filtro nenhum pra pesar na lista.
    expect(await mostra(false), isFalse);
    expect(await mostra(true), isTrue);
    expect(await mostra(false), isFalse);
    final branco = IconeDuotone.pinta(
      Duotone.natal,
      Cores.noturno,
      Paleta.neutral0,
    );
    expect(RegExp('#[0-9a-f]{6}').allMatches(branco).map((m) => m[0]).toSet(), {
      '#ffffff',
    });
  });

  testWidgets('trocar de dia: a lista velha sai e a nova entra', (t) async {
    Widget dia(int n) => MaterialApp(
      theme: temaClaro,
      home: CustomScrollView(
        slivers: [
          TrocaLista(
            grupo: n,
            sentido: 1,
            sliver: ListaViva(
              itens: ['$n-a', '$n-b'],
              chave: (i) => i,
              construtor: (_, i, _) => Text(i),
            ),
          ),
        ],
      ),
    );
    await t.pumpWidget(dia(1));
    await t.pumpWidget(dia(2));
    await t.pump(const Duration(milliseconds: 100));
    // Pra frente no tempo: a velha vai pra esquerda e a nova vem da direita.
    expect(t.getTopLeft(find.text('1-a')).dx, lessThan(-1));
    await t.pump(const Duration(milliseconds: 60));
    expect(find.text('1-a'), findsNothing);
    expect(t.getTopLeft(find.text('2-a')).dx, greaterThan(1));
    await _anda(t);
    expect(t.getTopLeft(find.text('2-a')).dx, 0);
    await t.pumpWidget(dia(3));
    await _anda(t);
    expect(find.text('3-b'), findsOneWidget);
    expect(find.text('1-a'), findsNothing);
    expect(find.text('2-a'), findsNothing);
    expect(t.takeException(), isNull);
  });
}
