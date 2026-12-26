import 'dart:io';
import 'dart:ui' as ui;

import 'package:deixa_app/app.dart';
import 'package:deixa_app/base/janela.dart';
import 'package:deixa_app/base/pecas/painel.dart';
import 'package:deixa_app/dados/banco.dart';
import 'package:deixa_app/dados/exemplo.dart';
import 'package:deixa_app/dados/repositorio.dart';
import 'package:deixa_app/funcoes/agenda/linha.dart';
import 'package:deixa_app/funcoes/busca/tela_busca.dart';
import 'package:deixa_app/funcoes/calendario/tela_calendario.dart';
import 'package:deixa_app/funcoes/casa/casa_larga.dart';
import 'package:deixa_app/funcoes/casa/paineis.dart';
import 'package:deixa_app/funcoes/inicio/tela_inicio.dart';
import 'package:deixa_app/funcoes/lembretes/lembrete_aberto.dart';
import 'package:deixa_app/funcoes/notas/barra_formatos.dart';
import 'package:deixa_app/funcoes/notas/card.dart';
import 'package:deixa_app/funcoes/notas/tela_nota.dart';
import 'package:deixa_app/funcoes/perfil/novidades.dart';
import 'package:deixa_app/funcoes/perfil/tela_perfil.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _tabletDeitado = Size(1194, 834);
const _tabletEmPe = Size(834, 1194);
const _pc = Size(1440, 900);

/// Com a variável TELAS, cada passo vira uma foto nessa pasta.
final _pasta = Platform.environment['TELAS'];
final _tudo = GlobalKey();

Future<void> _anda(WidgetTester t, [int vezes = 5]) async {
  for (var i = 0; i < vezes; i++) {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await t.pump(const Duration(milliseconds: 300));
  }
}

Future<void> _foto(WidgetTester t, String nome) async {
  expect(t.takeException(), isNull, reason: nome);
  if (_pasta == null) return;
  await t.runAsync(() async {
    final r =
        _tudo.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final i = await r.toImage();
    final d = await i.toByteData(format: ui.ImageByteFormat.png);
    await File('$_pasta/$nome.png').writeAsBytes(d!.buffer.asUint8List());
  });
}

Future<void> _monta(
  WidgetTester t,
  Size s, {
  String tema = 'claro',
  bool novo = false,
}) async {
  t.view
    ..devicePixelRatio = 1
    ..physicalSize = s;
  const borda = FakeViewPadding(top: 24, bottom: 16);
  t.view
    ..viewPadding = borda
    ..padding = borda;
  addTearDown(t.view.reset);
  final b = Banco(NativeDatabase.memory());
  addTearDown(() => t.runAsync(b.close));
  if (!novo)
    await t.runAsync(
      () => enche(
        b,
        DateTime.now(),
        ajustes: {
          'tema': tema,
          'comecou': 'sim',
          'nome': 'Gabriel',
          'novidades': novidades.first.$1,
        },
        foto: '',
      ),
    );
  await t.pumpWidget(
    RepaintBoundary(
      key: _tudo,
      child: ProviderScope(
        overrides: [bancoProvider.overrideWithValue(b)],
        child: const DeixaApp(),
      ),
    ),
  );
  await _anda(t, 8);
}

Future<void> _fecha(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(minutes: 2));
}

Finder _naDireita(Type o) =>
    find.descendant(of: find.byKey(painelDireito), matching: find.byType(o));

void main() {
  setUpAll(() async {
    for (final (nome, arquivo) in [
      ('Google Sans Flex', 'GoogleSansFlex'),
      ('Google Sans Code', 'GoogleSansCode'),
    ]) {
      await (FontLoader(
        nome,
      )..addFont(rootBundle.load('assets/fontes/$arquivo.ttf'))).load();
    }
    await (FontLoader('packages/flutter_lucide/lucide')..addFont(
          rootBundle.load('packages/flutter_lucide/lib/fonts/lucide.ttf'),
        ))
        .load();
  });

  test('o formato sai da janela, não do aparelho', () {
    expect(formatoDoTamanho(const Size(384, 832)), Formato.celular);
    expect(formatoDoTamanho(const Size(915, 412)), Formato.celular);
    expect(formatoDoTamanho(_tabletEmPe), Formato.emPe);
    expect(formatoDoTamanho(const Size(924, 1480)), Formato.emPe);
    expect(formatoDoTamanho(const Size(640, 960)), Formato.celular);
    expect(formatoDoTamanho(const Size(960, 600)), Formato.deitado);
    expect(formatoDoTamanho(_tabletDeitado), Formato.deitado);
    expect(formatoDoTamanho(_pc), Formato.deitado);
    expect(formatoDoTamanho(const Size(400, 900)), Formato.celular);
  });

  for (final (nome, tamanho, tema) in [
    ('deitado', _tabletDeitado, 'claro'),
    ('empe', _tabletEmPe, 'escuro'),
    ('pc', _pc, 'escuro'),
  ]) {
    testWidgets('o caminho inteiro: $nome', (t) async {
      await _monta(t, tamanho, tema: tema);
      expect(find.byType(CasaLarga), findsOneWidget);
      expect(find.byType(TelaInicio), findsNothing);
      expect(_naDireita(PainelDoInicio), findsOneWidget);
      await _foto(t, '$nome-1-agenda');

      // O lembrete abre na direita e a lista passa pra esquerda.
      await t.tap(_naDireita(Tocavel).first);
      await _anda(t);
      await _foto(t, '$nome-2-lembrete');
      expect(_naDireita(LembreteAberto), findsOneWidget);
      // Em pé é uma coluna só: o item cobre a lista.
      final duas = nome != 'empe';
      expect(
        find.byWidgetPredicate((w) => w is PainelDoInicio && w.compacto),
        duas ? findsOneWidget : findsNothing,
      );
      if (duas) {
        expect(find.byType(PainelDoInicio), findsOneWidget);
        // De novo no mesmo: não abre outro por cima.
        await t.tap(find.byType(Tocavel).first);
        await _anda(t);
        expect(painelDireito.currentState!.canPop(), isTrue);
      }
      await t.binding.handlePopRoute();
      await _anda(t);
      expect(find.byType(LembreteAberto), findsNothing);

      // Notas, com a barra em pé e a tela inteira.
      await t.tap(find.bySemanticsLabel('Notas').last);
      await _anda(t);
      await _foto(t, '$nome-3-notas');
      await t.tap(_naDireita(CardNota).first);
      await _anda(t);
      await _foto(t, '$nome-4-nota');
      expect(_naDireita(TelaNota), findsOneWidget);
      expect(find.byType(BarraEmPe), findsOneWidget);
      final antes = t.getCenter(find.byType(BarraEmPe)).dx;
      await t.tap(find.bySemanticsLabel('Passar as ferramentas pra direita'));
      await _anda(t);
      expect(t.getCenter(find.byType(BarraEmPe)).dx, greaterThan(antes));
      await t.tap(find.bySemanticsLabel('Abrir em tela inteira'));
      await _anda(t);
      expect(t.getSize(find.byType(TelaNota)), tamanho);
      await t.tap(find.bySemanticsLabel('Formatar'));
      await _anda(t);
      expect(find.bySemanticsLabel('Fechar formatos'), findsOneWidget);
      await _foto(t, '$nome-5-cheia');
      // Voltar desfaz uma coisa por vez.
      await t.binding.handlePopRoute();
      await _anda(t);
      expect(find.byType(TelaNota), findsOneWidget);
      expect(t.getSize(find.byType(TelaNota)), isNot(tamanho));
      await t.binding.handlePopRoute();
      await _anda(t);
      expect(find.bySemanticsLabel('Fechar formatos'), findsNothing);
      await t.binding.handlePopRoute();
      await _anda(t);
      expect(find.byType(TelaNota), findsNothing);

      // Calendário e Perfil.
      await t.tap(find.bySemanticsLabel('Calendário'));
      await _anda(t);
      expect(find.byType(MesNaColuna), findsOneWidget);
      await _foto(t, '$nome-6-calendario');
      await t.tap(find.bySemanticsLabel('Perfil'));
      await _anda(t);
      expect(find.byType(PainelDoPerfil), findsOneWidget);
      expect(find.byType(TopoPerfil), findsOneWidget);
      await _foto(t, '$nome-7-perfil');
      await t.tap(find.text('Categorias'));
      await _anda(t);
      await _foto(t, '$nome-8-ajuste');
      expect(painelDireito.currentState!.canPop(), isTrue);
      await t.binding.handlePopRoute();
      await _anda(t);
      await t.tap(find.bySemanticsLabel('Voltar'));
      await _anda(t);

      // Criar vem por cima, no meio; a busca vai na direita.
      await t.tap(find.bySemanticsLabel('Criar lembrete'));
      await _anda(t);
      await _foto(t, '$nome-9-criar');
      await t.binding.handlePopRoute();
      await _anda(t);
      await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.keyF);
      await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await _anda(t);
      expect(_naDireita(TelaBusca), findsOneWidget);
      await _foto(t, '$nome-10-busca');
      await _fecha(t);
    });
  }

  // Os mesmos quadros do Figma: 488:13267, 491:14838 e 490:14705.
  for (final (nome, s) in [
    ('deitado', _tabletDeitado),
    ('empe', _tabletEmPe),
    ('pc', _pc),
    ('pequeno', const Size(640, 960)),
  ]) {
    testWidgets('primeiro uso: $nome', (t) async {
      await _monta(t, s, novo: true);
      await _foto(t, '$nome-u0');
      await t.tap(find.text('Começar'));
      await _anda(t);
      await _foto(t, '$nome-u1');
      await t.tap(find.text('Usar sem conta'));
      await _anda(t);
      await _foto(t, '$nome-u2');
      await t.tap(find.text('Pular'));
      await _anda(t);
      expect(find.text('O que abre primeiro?'), findsOneWidget);
      await _foto(t, '$nome-u3');
      await t.tap(find.text('Continuar'));
      await _anda(t);
      await _foto(t, '$nome-u4');
      await t.tap(find.text('Agora não'));
      await _anda(t);
      await _foto(t, '$nome-u5');
      await t.tap(find.text('Agora não'));
      await _anda(t);
      await _foto(t, '$nome-u6');
      await _fecha(t);
    });
  }

  testWidgets('no computador, criar abre por um botão', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    await _monta(t, _pc);
    await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.keyN);
    await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _anda(t);
    expect(find.byType(Alca), findsNothing);
    await _foto(t, 'mouse-1');
    await t.tap(find.bySemanticsLabel('Ver tudo'));
    await _anda(t);
    expect(find.text('Novo lembrete'), findsOneWidget);
    await _foto(t, 'mouse-2');
    await t.tap(find.bySemanticsLabel('Mostrar menos'));
    await _anda(t);
    expect(find.bySemanticsLabel('Ver tudo'), findsOneWidget);
    await _fecha(t);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('tablet pequeno usa o celular, com a barra na lateral', (
    t,
  ) async {
    await _monta(t, const Size(640, 960));
    expect(find.byType(TelaInicio), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Criar lembrete'));
    await _anda(t);
    await _foto(t, 'pequeno-1-criar');
    await t.binding.handlePopRoute();
    await _anda(t);
    await t.tap(find.bySemanticsLabel('Notas').last);
    await _anda(t);
    await t.tap(find.byType(CardNota).first);
    await _anda(t);
    expect(find.byType(BarraEmPe), findsOneWidget);
    expect(find.bySemanticsLabel('Abrir em tela inteira'), findsNothing);
    await _foto(t, 'pequeno-2-nota');
    await _fecha(t);
  });

  testWidgets('girar e diminuir a janela não quebra nem perde a nota', (
    t,
  ) async {
    await _monta(t, _tabletDeitado);
    await t.tap(find.bySemanticsLabel('Notas').last);
    await _anda(t);
    await t.tap(_naDireita(CardNota).first);
    await _anda(t);
    t.view.physicalSize = _tabletEmPe;
    await _anda(t);
    expect(t.takeException(), isNull);
    expect(find.byType(TelaNota), findsOneWidget);
    t.view.physicalSize = const Size(400, 834);
    await _anda(t);
    expect(t.takeException(), isNull);
    expect(find.byType(TelaInicio), findsOneWidget);
    t.view.physicalSize = _tabletDeitado;
    await _anda(t);
    expect(t.takeException(), isNull);
    expect(find.byType(CasaLarga), findsOneWidget);
    await _fecha(t);
  });
}
