import 'package:deixa_app/base/icones/icone_vivo.dart';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:deixa_app/funcoes/agenda/pontinhos.dart';
import 'package:deixa_app/funcoes/perfil/novidades.dart';
import 'package:deixa_app/funcoes/primeiro_uso/tela_primeiro_uso.dart';
import 'package:deixa_app/base/movimento.dart';
import 'package:deixa_app/base/pecas/campo.dart';
import 'package:deixa_app/base/pecas/cortar.dart';
import 'package:deixa_app/base/pecas/menu_suspenso.dart';
import 'package:deixa_app/base/pecas/painel.dart';
import 'package:deixa_app/funcoes/calendario/tela_calendario.dart';
import 'package:deixa_app/funcoes/notas/card.dart';
import 'package:deixa_app/funcoes/notas/blocos.dart';
import 'package:deixa_app/funcoes/notas/tema_nota.dart';
import 'package:deixa_app/funcoes/perfil/calendario.dart';
import 'package:deixa_app/funcoes/inicio/barra.dart';
import 'package:deixa_app/funcoes/inicio/tela_inicio.dart';
import 'package:deixa_app/app.dart';
import 'package:deixa_app/base/frase/datas.dart';
import 'package:deixa_app/dados/banco.dart' show Banco;
import 'package:deixa_app/dados/bloco.dart';
import 'package:deixa_app/dados/markdown.dart';
import 'package:deixa_app/dados/exemplo.dart';
import 'package:deixa_app/dados/repositorio.dart';
import 'package:deixa_app/dados/retrato.dart';
import 'package:deixa_app/funcoes/busca/tela_busca.dart';
import 'package:deixa_app/funcoes/casa/casa.dart';
import 'package:deixa_app/funcoes/lembretes/criar_rapido.dart';
import 'package:deixa_app/base/rota.dart';
import 'package:deixa_app/funcoes/lembretes/campos.dart';
import 'package:deixa_app/funcoes/lembretes/detalhado.dart';
import 'package:deixa_app/funcoes/lembretes/rascunho.dart';
import 'package:deixa_app/funcoes/notas/modelos.dart';
import 'package:deixa_app/funcoes/notas/tela_nota.dart';
import 'package:deixa_app/funcoes/perfil/categorias.dart';
import 'package:deixa_app/funcoes/perfil/conta.dart';
import 'package:deixa_app/funcoes/perfil/editar_perfil.dart';
import 'package:deixa_app/funcoes/perfil/resumo.dart';
import 'package:deixa_app/funcoes/perfil/sobre.dart';
import 'package:deixa_app/funcoes/perfil/tela_perfil.dart';
import 'package:deixa_app/funcoes/perfil/transferir.dart';
import 'package:drift/native.dart';
import 'package:deixa_app/base/icones/icone_duotone.dart';
import 'package:deixa_app/base/pecas/aviso.dart';
import 'package:deixa_app/funcoes/inicio/estado.dart';
import 'package:deixa_app/base/tema/tema.dart';
import 'package:deixa_app/base/versao.g.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../tool/gera_base.dart';

/// Falha contando qual widget deu erro.
void semErro(WidgetTester t) {
  final e = t.takeException();
  if (e != null) fail(e is FlutterError ? e.toStringDeep() : '$e');
}

void main() {
  setUpAll(() async {
    for (final f in {
      'Google Sans Flex': 'GoogleSansFlex',
      'Google Sans Code': 'GoogleSansCode',
    }.entries) {
      await (FontLoader(
        f.key,
      )..addFont(rootBundle.load('assets/fontes/${f.value}.ttf'))).load();
    }
  });

  test('os arquivos gerados estão em dia com docs/', () {
    geraBase().forEach((caminho, esperado) {
      final atual = File(caminho).readAsStringSync().replaceAll('\r\n', '\n');
      expect(atual, esperado, reason: 'Rode: dart run tool/gera_base.dart');
    });
  });

  test('o ícone muda de cor e opacidade com o tema', () {
    final claro = IconeDuotone.pinta(Duotone.agenda, Cores.claro);
    final noturno = IconeDuotone.pinta(Duotone.agenda, Cores.noturno);
    expect(claro, allOf(contains('#007aff'), contains('opacity="0.3"')));
    expect(noturno, allOf(contains('#3395ff'), contains('opacity="0.36"')));
    for (final i in Duotone.values) {
      expect(IconeDuotone.pinta(i, Cores.claro), isNot(contains('{')));
    }
  });

  test('Markdown vai e volta sem perder nada', () {
    const md =
        '# Compras\n\n## Feira\n\n- [x] Tomate\n- [ ] **Alho** e *cebola*\n\n'
        '- solto\n\n> citação\n> em duas linhas\n\n```\nfinal x = 1;\n```\n\n---\n\n'
        'Um [link](https://deixa.app) e ~~risco~~\n';
    final (titulo, blocos) = Markdown.le(md);
    expect(titulo, 'Compras');
    expect(Markdown.escreve(titulo, blocos), md);
  });

  test('exemplo enche só o banco da memória', () async {
    final b = Banco(NativeDatabase.memory());
    addTearDown(b.close);
    await enche(b, DateTime(2026, 12, 22, 12), ajustes: {'nome': 'Tony'});
    final notas = await b.select(b.notas).get();
    expect(notas, hasLength(20));
    for (final n in notas) {
      expect(n.tema, n.folha.escreve(), reason: n.titulo);
      expect(n.icone.isEmpty || n.desenho != null, isTrue, reason: n.titulo);
    }
    final dia = montaDia(
      DateTime(2026, 12, 22),
      await b.select(b.lembretes).get(),
      const {},
      const [],
    );
    expect(dia.length, greaterThan(3));
    // Mexer no exemplo não apaga arquivo nem dado de verdade.
    await Repositorio(b, exemplo: true).apagaTudo();
    expect(await b.select(b.notas).get(), hasLength(20));
  });

  test('retrato leva 60 dias e mostra o adiado uma vez só', () async {
    final b = Banco(NativeDatabase.memory());
    final repo = Repositorio(b);
    addTearDown(b.close);
    final l = Lembrete(
      id: 'a',
      titulo: 'Tomar remédio',
      dia: '2026-12-01',
      hora: 540,
      avisar: 0,
      repetir: 'dia',
      local: '',
      avisaLocal: 'chegar',
      anotacao: '',
      modoAviso: '',
      icone: '',
      fotos: '',
      mudouEm: DateTime(2026, 12),
    );
    await repo.salvaLembrete(l);
    final q = DateTime(2026, 12, 19, 9);
    final novo = DateTime(2026, 12, 19, 9, 10);
    await repo.aplicaPendentes([
      {
        'id': 'a',
        'quando': q.millisecondsSinceEpoch,
        'acao': 'adiar',
        'novo': novo.millisecondsSinceEpoch,
      },
      {'id': 'a', 'quando': novo.millisecondsSinceEpoch, 'acao': 'concluir'},
    ]);
    final lembretes = await b.select(b.lembretes).get();
    final feitos = {
      for (final f in await b.select(b.feitos).get())
        chaveFeito(f.lembreteId, f.quando): f.pulado,
    };
    final dia = montaDia(DateTime(2026, 12, 19), lembretes, feitos, const []);
    expect(dia, hasLength(1));
    expect(dia.single.quando, novo);
    expect(dia.single.feito, isTrue);

    final r = montaRetrato(
      agora: DateTime(2026, 12, 19, 12),
      escolhas: const Escolhas({}),
      dia: (d) => montaDia(d, lembretes, feitos, const []),
      atrasados: const [],
      notas: const [],
      iconeDaCategoria: (_) => 'nota',
      caminho: (f) => f,
    );
    // Do dia 1, pros pontos do mês, até 60 dias depois de hoje.
    expect(r['itens'], hasLength(18 + 60));
  });

  group('telas', () {
    for (final (nome, tamanho, escala, tema) in [
      ('comum', const Size(384, 832), 1.0, 'claro'),
      ('pequeno com letra grande', const Size(320, 640), 1.5, 'escuro'),
    ]) {
      Future<void> monta(WidgetTester t, {required bool comecou}) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = tamanho;
        if (escala == 1) {
          // As bordas de um S24+.
          const borda = FakeViewPadding(top: 32, bottom: 24);
          t.view
            ..viewPadding = borda
            ..padding = borda;
        }
        t.platformDispatcher.textScaleFactorTestValue = escala;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearAllTestValues);
        final b = Banco(NativeDatabase.memory());
        final repo = Repositorio(b);
        await t.runAsync(() async {
          await repo.ajusta({
            'tema': tema,
            if (comecou) ...{
              'comecou': 'sim',
              'nome': 'Gabriel',
              'novidades': novidades.first.$1,
            },
          });
          if (!comecou) return;
          final hoje = DateTime.now();
          await repo.salvaLembrete(
            Lembrete(
              id: 'a',
              titulo: 'Ligar pra Ana sobre a planilha revisada do projeto',
              dia: chaveDia(hoje),
              hora: 1439,
              avisar: 10,
              repetir: '',
              local: 'Escritório',
              avisaLocal: 'chegar',
              anotacao: '',
              modoAviso: '',
              icone: '',
              fotos: '',
              mudouEm: hoje,
            ),
          );
          await repo.salvaNota(
            Nota(
              id: 'n',
              titulo: 'Briefing do site',
              corpo: Bloco.escreve([
                Bloco(TipoBloco.titulo, texto: 'Páginas'),
                Bloco(TipoBloco.check, texto: 'Início', feito: true),
                Bloco(TipoBloco.citacao, texto: 'Sem pressa'),
                Bloco(TipoBloco.codigo, texto: 'final x = 1;'),
              ]),
              categoria: 'projetos',
              fixada: true,
              capa: '',
              icone: '',
              tema: '',
              criadaEm: hoje,
              mudouEm: hoje,
            ),
          );
        });
        await t.pumpWidget(
          ProviderScope(
            overrides: [bancoRealProvider.overrideWithValue(b)],
            child: const DeixaApp(),
          ),
        );
        for (var i = 0; i < 6; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await t.pump(const Duration(milliseconds: 400));
        }
        addTearDown(() => t.runAsync(b.close));
      }

      Future<void> anda(WidgetTester t) async {
        for (var i = 0; i < 4; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await t.pump(const Duration(milliseconds: 300));
        }
      }

      // Deixa os timers do relógio e dos avisos acabarem.
      Future<void> fecha(WidgetTester t) async {
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(minutes: 2));
      }

      testWidgets('primeiro uso inteiro: celular $nome', (t) async {
        await monta(t, comecou: false);
        await t.tap(find.text('Começar'));
        await anda(t);
        await t.tap(find.text('Usar sem conta'));
        await anda(t);
        await t.enterText(find.byType(EditableText), 'Gabriel');
        await anda(t);
        for (final b in ['Continuar', 'Continuar', 'Agora não', 'Agora não']) {
          await t.tap(find.text(b));
          await anda(t);
        }
        expect(find.text('Tudo pronto, Gabriel'), findsOneWidget);
        await t.tap(find.text('Explorar primeiro'));
        await anda(t);
        expect(find.byType(TelaCasa), findsOneWidget);
        await fecha(t);
      });

      testWidgets('a folha do Início para numa ponta: celular $nome', (
        t,
      ) async {
        await monta(t, comecou: true);
        final alca = find
            .descendant(
              of: find.byType(TelaInicio),
              matching: find.byType(Alca),
            )
            .first;
        double y() => t.getTopLeft(alca).dy;
        await anda(t);
        await anda(t);
        final embaixo = y();
        // Devagar e pouco, volta. Rápido e pouco, sobe.
        await t.timedDrag(
          alca,
          Offset(0, -embaixo * .15),
          const Duration(seconds: 1),
        );
        await anda(t);
        expect(y(), closeTo(embaixo, 1));
        await t.fling(alca, Offset(0, -embaixo * .2), 1500);
        await anda(t);
        final emCima = y();
        expect(emCima, lessThan(embaixo * .4));
        await t.fling(alca, Offset(0, embaixo * .2), 1500);
        await anda(t);
        expect(y(), closeTo(embaixo, 1));
        semErro(t);
        await fecha(t);
      });

      testWidgets('arrastar a barra não abre a agenda: celular $nome', (
        t,
      ) async {
        await monta(t, comecou: true);
        final alca = find
            .descendant(
              of: find.byType(TelaInicio),
              matching: find.byType(Alca),
            )
            .first;
        double y() => t.getTopLeft(alca).dy;
        await anda(t);
        await anda(t);
        final embaixo = y();
        final barra = find.byType(BarraInferior);
        await t.fling(barra, const Offset(0, -200), 1500);
        await anda(t);
        expect(y(), closeTo(embaixo, 1));
        // No painel, o mesmo gesto abre.
        await t.fling(alca, Offset(0, -embaixo * .2), 1500);
        await anda(t);
        expect(y(), lessThan(embaixo * .4));
        await t.fling(alca, Offset(0, embaixo * .2), 1500);
        await anda(t);
        // E os botões da barra continuam respondendo.
        await t.tap(find.bySemanticsLabel('Calendário').last);
        await anda(t);
        expect(find.byType(BarraInferior), findsOneWidget);
        expect(find.bySemanticsLabel('Voltar pro Início'), findsOneWidget);
        semErro(t);
        await fecha(t);
      });

      testWidgets('novidades levam até as coisas: celular $nome', (t) async {
        await monta(t, comecou: true);
        for (final (v, n) in [
          for (final (v, l) in novidades)
            for (final n in l)
              if (n.ir != null) (v, n),
        ]) {
          abreNovidades(t.element(find.byType(TelaCasa)));
          await anda(t);
          // O Perfil, atrás, também mostra o número da versão.
          await t.tap(find.text(v).last);
          await anda(t);
          final b = find.descendant(
            of: find
                .ancestor(
                  of: find.text(n.titulo),
                  matching: find.byType(Column),
                )
                .first,
            matching: find.text(n.atalho!),
          );
          await t.scrollUntilVisible(
            b,
            200,
            scrollable: find
                .descendant(
                  of: find.byType(PainelAlto),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          await anda(t);
          await t.tap(b);
          await anda(t);
          semErro(t);
          // O nome também está no Perfil: quem fecha é o painel.
          expect(
            find.text('Versão ${novidades.first.$1} · Atual'),
            findsNothing,
          );
          t
              .state<NavigatorState>(find.byType(Navigator).first)
              .popUntil((r) => r.isFirst);
          await anda(t);
        }
        await fecha(t);
      });

      testWidgets('criar cresce no mesmo painel: celular $nome', (t) async {
        await monta(t, comecou: true);
        // Abriu: os ícones do cabeçalho fazem o gesto uma vez.
        await anda(t);
        expect(
          t.widgetList<IconeVivo>(find.byType(IconeVivo)).map((i) => i.vez),
          contains(true),
        );
        final nav = t.state<NavigatorState>(find.byType(Navigator).first);
        abreCriarRapido(
          t.element(find.byType(TelaCasa)),
          frase: 'Ligar pra Ana amanhã 9h',
        );
        await anda(t);
        semErro(t);
        final campo = t.element(find.byType(CampoFrase));
        final alca = find.descendant(
          of: find.byType(CriarRapido),
          matching: find.byType(Alca),
        );
        final baixo = t.getCenter(alca);
        // Com o dedo na tela, o painel já anda junto.
        final dedo = await t.startGesture(baixo);
        for (var i = 0; i < 6; i++) {
          await dedo.moveBy(const Offset(0, -15));
          await t.pump(const Duration(milliseconds: 16));
        }
        semErro(t);
        expect(t.getCenter(alca).dy, lessThan(baixo.dy - 30));
        await dedo.up();
        for (var i = 0; i < 8; i++) {
          await t.pump(const Duration(milliseconds: 50));
          semErro(t);
        }
        await anda(t);
        expect(find.text('Revisar lembrete'), findsOneWidget);
        expect(find.byType(CamposLembrete), findsOneWidget);
        expect(t.element(find.byType(CampoFrase)), same(campo));
        expect(t.testTextInput.isVisible, isFalse);
        // Revisar e voltar cai no mesmo painel.
        await t.tap(find.text('Revisar lembrete'));
        await anda(t);
        await t.tap(find.text('Voltar e ajustar'));
        await anda(t);
        expect(find.text('Novo lembrete'), findsOneWidget);
        // Puxar pra baixo recolhe primeiro e só depois fecha.
        await t.drag(alca, Offset(0, tamanho.height * .5));
        await anda(t);
        semErro(t);
        expect(find.byType(CriarRapido), findsOneWidget);
        expect(find.byType(CamposLembrete), findsNothing);
        // Recolheu, o teclado volta sozinho.
        expect(t.testTextInput.isVisible, isTrue);
        await t.drag(alca, Offset(0, tamanho.height * .4));
        await anda(t);
        expect(nav.canPop(), isFalse);
        semErro(t);
        await fecha(t);
      });

      testWidgets('um ponto por lembrete, até 3: celular $nome', (t) async {
        await monta(t, comecou: true);
        final repo = ProviderScope.containerOf(
          t.element(find.byType(TelaCasa)),
        ).read(repoProvider);
        // Um dia sem feriado, com quatro lembretes do mesmo ícone.
        final dia = DateTime(2027, 3, 10);
        Future<int> pontos() async {
          await t.pumpWidget(
            UncontrolledProviderScope(
              container: ProviderScope.containerOf(
                t.element(find.byType(TelaCasa)),
              ),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Pontinhos(dia, cores: Cores.claro),
              ),
            ),
          );
          await anda(t);
          return find
              .descendant(
                of: find.byType(Pontinhos),
                matching: find.byType(Container),
              )
              .evaluate()
              .length;
        }

        for (var i = 0; i < 4; i++) {
          await t.runAsync(
            () => repo.salvaLembrete(
              Lembrete(
                id: 'p$i',
                titulo: 'Conta $i',
                dia: chaveDia(dia),
                hora: 600 + i,
                avisar: 10,
                repetir: '',
                local: '',
                avisaLocal: 'chegar',
                anotacao: '',
                modoAviso: '',
                icone: '',
                fotos: '',
                mudouEm: DateTime(2027),
              ),
            ),
          );
          await anda(t);
        }
        expect(await pontos(), 3);
        await fecha(t);
      });

      testWidgets('painel por cima não cresce ao rolar: celular $nome', (
        t,
      ) async {
        await monta(t, comecou: true);
        abreNovidades(t.element(find.byType(TelaCasa)));
        await anda(t);
        await t.tap(find.text(novidades.last.$1));
        await anda(t);
        final alca = find.descendant(
          of: find.byType(PainelAlto),
          matching: find.byType(Alca),
        );
        final y = t.getTopLeft(alca).dy;
        final meio = Offset(tamanho.width / 2, tamanho.height * .6);
        await t.dragFrom(meio, const Offset(0, -300));
        await anda(t);
        expect(t.getTopLeft(alca).dy, y);
        // Volta pro começo da lista e só então puxar fecha.
        await t.tap(find.text(novidades.first.$1));
        await anda(t);
        await t.dragFrom(meio, const Offset(0, 200));
        await anda(t);
        expect(find.byType(PainelAlto), findsOneWidget);
        await t.dragFrom(
          Offset(meio.dx, tamanho.height * .3),
          Offset(0, tamanho.height * .65),
        );
        await anda(t);
        expect(find.byType(PainelAlto), findsNothing);
        semErro(t);
        await fecha(t);
      });

      testWidgets('o Perfil avisa que atualizou: celular $nome', (t) async {
        await monta(t, comecou: true);
        final repo = ProviderScope.containerOf(
          t.element(find.byType(TelaCasa)),
        ).read(repoProvider);
        await t.tap(find.bySemanticsLabel('Perfil').last);
        await anda(t);
        expect(find.text('O Deixa foi atualizado'), findsNothing);
        final cartao = find.text('O Deixa foi atualizado');
        final x = find.bySemanticsLabel('Dispensar novidades');
        await repo.ajusta({'novidades': '1.0.0'});
        await anda(t);
        expect(cartao, findsOneWidget);
        expect(x, findsNothing);
        final texto = t.getRect(cartao);
        // Fora da frente, o tempo não conta.
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        await t.pump(const Duration(seconds: 30));
        expect(x, findsNothing);
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await t.pump(const Duration(seconds: 15));
        expect(x, findsNothing);
        for (var i = 0; i < 6; i++) {
          await t.pump(const Duration(seconds: 1));
        }
        await anda(t);
        expect(x, findsOneWidget);
        expect(t.getRect(cartao), texto);
        await t.tap(x);
        await anda(t);
        expect(cartao, findsNothing);
        // Tocar no cartão abre, e aí ele some também.
        await repo.ajusta({'novidades': '1.0.0'});
        await anda(t);
        await t.tap(cartao);
        await anda(t);
        semErro(t);
        expect(find.text('Novidades'), findsOneWidget);
        expect(find.text('Versão ${novidades.first.$1} · Atual'), findsOne);
        t
            .state<NavigatorState>(find.byType(Navigator).first)
            .popUntil((r) => r.isFirst);
        await anda(t);
        expect(cartao, findsNothing);
        await fecha(t);
      });

      testWidgets('segurar o card da nota: celular $nome', (t) async {
        await monta(t, comecou: true);
        final caixa = ProviderScope.containerOf(
          t.element(find.byType(TelaCasa)),
        );
        final repo = caixa.read(repoProvider);
        caixa.read(casaProvider.notifier).notas();
        await anda(t);
        Future<Nota?> nota() => t.runAsync<Nota?>(() => repo.nota('n'));
        final card = find.byType(CardNota).hitTestable().last;
        // A nota do teste já começa fixada.
        for (final fixa in [false, true]) {
          final texto = fixa ? 'Fixar nota' : 'Desafixar nota';
          await t.longPress(card);
          await anda(t);
          expect(find.byType(TelaNota), findsNothing);
          final menu = t.getRect(find.byType(MenuSuspenso));
          expect((Offset.zero & tamanho).contains(menu.topLeft), isTrue);
          expect((Offset.zero & tamanho).contains(menu.bottomRight), isTrue);
          semErro(t);
          await t.tap(find.text(texto));
          await anda(t);
          expect((await nota())!.fixada, fixa);
        }
        await t.longPress(card);
        await anda(t);
        await t.tap(find.text('Excluir nota'));
        await anda(t);
        expect(await nota(), isNull);
        await t.tap(find.text('Desfazer'));
        await anda(t);
        expect(await nota(), isNotNull);
        semErro(t);
        await fecha(t);
      });

      testWidgets('tema pelo menu da nota: celular $nome', (t) async {
        await monta(t, comecou: true);
        final casa = t.element(find.byType(TelaCasa));
        final repo = ProviderScope.containerOf(casa).read(repoProvider);
        abreNota(casa, 'n');
        await anda(t);
        final mais = find.bySemanticsLabel('Mais opções');
        await t.tap(mais);
        for (var i = 0; i < 8; i++) {
          await t.pump(const Duration(milliseconds: 40));
          semErro(t);
        }
        await anda(t);
        expect(t.getSize(find.byType(MenuSuspenso)).width, 264);
        await t.tap(find.text('Tema'));
        for (var i = 0; i < 8; i++) {
          await t.pump(const Duration(milliseconds: 40));
          semErro(t);
        }
        await anda(t);
        for (final f in FundoDaNota.values.reversed) {
          await t.tap(find.bySemanticsLabel(f.rotulo));
          await anda(t);
          semErro(t);
        }
        for (final cor in CorDaNota.values) {
          await t.tap(find.bySemanticsLabel(cor.rotulo));
          await anda(t);
          semErro(t);
        }
        await t.tap(find.bySemanticsLabel('Cor azul'));
        await anda(t);
        await t.tap(find.bySemanticsLabel('Fundo de linhas'));
        await anda(t);
        final folha = t.element(find.byType(BlocoDeTexto).first).cores;
        expect(
          folha.surfaceCard,
          const TemaDaNota(
            cor: CorDaNota.azul,
          ).cores(tema == 'claro' ? Cores.claro : Cores.noturno).surfaceCard,
        );
        await t.runAsync(() async {
          expect((await repo.nota('n'))!.tema, 'azul/linhas');
        });
        await t.tap(find.bySemanticsLabel('Voltar pras opções'));
        await anda(t);
        expect(find.text('Excluir nota'), findsOneWidget);
        await t.binding.handlePopRoute();
        await anda(t);
        expect(find.byType(MenuSuspenso), findsNothing);
        expect(find.byType(TelaNota), findsOneWidget);
        // Tocar fora também fecha.
        await t.tap(mais);
        await anda(t);
        await t.tapAt(Offset(20, tamanho.height * .8));
        await anda(t);
        expect(find.byType(MenuSuspenso), findsNothing);
        semErro(t);
        Navigator.of(casa).pop();
        await anda(t);
        await fecha(t);
      });

      testWidgets('segurar na capa: celular $nome', (t) async {
        await monta(t, comecou: true);
        final casa = t.element(find.byType(TelaCasa));
        final repo = ProviderScope.containerOf(casa).read(repoProvider);
        Future<String> capa() async =>
            (await t.runAsync(() => repo.nota('n')))!.capa;
        await t.runAsync(() async {
          final n = await repo.nota('n');
          await repo.salvaNota(n!.copyWith(capa: 'nao_existe.jpg'));
        });
        await anda(t);
        abreNota(casa, 'n');
        await anda(t);
        await t.longPressAt(Offset(tamanho.width / 2, 100));
        await anda(t);
        semErro(t);
        expect(
          t.getCenter(find.text('Trocar')).dy,
          t.getCenter(find.text('Ajustar')).dy,
        );
        await t.tap(find.text('Remover capa'));
        await anda(t);
        expect(await capa(), '');
        await t.tap(find.text('Desfazer'));
        await anda(t);
        expect(await capa(), 'nao_existe.jpg');
        // Desfazer continua valendo depois de sair da nota.
        await t.longPressAt(Offset(tamanho.width / 2, 100));
        await anda(t);
        await t.tap(find.text('Remover capa'));
        await t.pump(const Duration(milliseconds: 700));
        Navigator.of(casa).pop();
        await anda(t);
        expect(await capa(), '');
        await t.tap(find.text('Desfazer'));
        await anda(t);
        expect(await capa(), 'nao_existe.jpg');
        semErro(t);
        await fecha(t);
      });

      testWidgets('lista de compras pronta: celular $nome', (t) async {
        await monta(t, comecou: true);
        final casa = t.element(find.byType(TelaCasa));
        final repo = ProviderScope.containerOf(casa).read(repoProvider);
        abreModelos(casa);
        await anda(t);
        await t.tap(find.bySemanticsLabel(RegExp('^Lista de compras')));
        await anda(t);
        semErro(t);
        final itens = find.byWidgetPredicate(
          (w) => w is BlocoDeTexto && w.linha.bloco.tipo == TipoBloco.check,
        );
        String primeiro() =>
            t.widget<BlocoDeTexto>(itens.first).linha.controle!.limpo;
        expect(primeiro(), 'Banana');
        expect(find.bySemanticsLabel('Apagar item'), findsNothing);
        await t.tapAt(t.getCenter(itens.first));
        await anda(t);
        final x = t.getCenter(find.bySemanticsLabel('Apagar item'));
        // Com o dedo no mesmo lugar, vai um por um.
        await t.tapAt(x);
        await anda(t);
        expect(primeiro(), 'Tomate');
        await t.tapAt(x);
        await anda(t);
        expect(primeiro(), 'Alface');
        semErro(t);
        Navigator.of(casa).pop();
        await anda(t);
        await t.runAsync(() async {
          final n = (await repo.b.select(repo.b.notas).get()).singleWhere(
            (n) => n.id != 'n',
          );
          expect(n.icone, 'compras');
          expect(n.blocos.where((b) => b.tipo == TipoBloco.check).length, 9);
        });
        await fecha(t);
      });

      testWidgets('a foto do Perfil volta: celular $nome', (t) async {
        await monta(t, comecou: true);
        final ref = ProviderScope.containerOf(t.element(find.byType(TelaCasa)));
        await t.tap(find.bySemanticsLabel('Calendário').last);
        await anda(t);
        final antes = t.state(find.byType(TelaCalendario));
        await t.tap(find.bySemanticsLabel('Perfil').last);
        await anda(t);
        await t.tap(find.bySemanticsLabel('Voltar'));
        await anda(t);
        expect(ref.read(casaProvider).aba, Aba.calendario);
        expect(t.state(find.byType(TelaCalendario)), same(antes));
        await t.tap(find.bySemanticsLabel('Voltar pro Início'));
        await anda(t);
        await t.tap(find.bySemanticsLabel('Perfil').last);
        await anda(t);
        await t.tap(find.bySemanticsLabel('Voltar'));
        await anda(t);
        expect(ref.read(casaProvider).aba, Aba.inicio);
        semErro(t);
        await fecha(t);
      });

      testWidgets('dados de exemplo escondidos: celular $nome', (t) async {
        await monta(t, comecou: true);
        ProviderContainer caixa() =>
            ProviderScope.containerOf(t.element(find.byType(TelaCasa)));
        final b = caixa().read(bancoRealProvider);
        abreSobre(t.element(find.byType(TelaCasa)));
        await anda(t);
        for (var i = 0; i < 4; i++) {
          expect(find.text('Dados de exemplo'), findsNothing);
          await t.tap(find.text('Versão $versao'));
          await t.pump(const Duration(milliseconds: 100));
        }
        await anda(t);
        await t.ensureVisible(find.text('Dados de exemplo'));
        await anda(t);
        await t.tap(find.text('Dados de exemplo'));
        await anda(t);
        await anda(t);
        expect(caixa().read(exemploProvider), isNotNull);
        // Fechar e abrir o app não tira o exemplo.
        await fecha(t);
        await t.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [bancoRealProvider.overrideWithValue(b)],
            child: const DeixaApp(),
          ),
        );
        await anda(t);
        await anda(t);
        expect(caixa().read(exemploProvider), isNotNull);
        expect(
          (await t.runAsync(() => b.select(b.notas).get()))!,
          hasLength(1),
        );
        // Só o botão do Perfil tira. A nota com duas versões acende o aviso.
        await t.tap(find.bySemanticsLabel('Perfil, com novidade').last);
        await anda(t);
        for (var i = 0; i < 3; i++) {
          await t.drag(find.byType(TelaPerfil), const Offset(0, -500));
          await anda(t);
        }
        await t.tap(find.text('Sair do exemplo'));
        await anda(t);
        await anda(t);
        expect(caixa().read(exemploProvider), isNull);
        expect(caixa().read(ajustesProvider).value!.exemplo, isFalse);
        semErro(t);
        await fecha(t);
      });

      testWidgets('sair volta pro começo: celular $nome', (t) async {
        await monta(t, comecou: true);
        final ref = ProviderScope.containerOf(t.element(find.byType(TelaCasa)));
        final b = ref.read(bancoProvider);
        await t.tap(find.bySemanticsLabel('Perfil').last);
        await anda(t);
        Future<void> pede(String botao) async {
          for (var i = 0; i < 3; i++) {
            await t.drag(find.byType(TelaPerfil), const Offset(0, -500));
            await anda(t);
          }
          await t.ensureVisible(find.text('Sair'));
          await anda(t);
          await t.tap(find.text('Sair'));
          await anda(t);
          expect(find.text('Sair do Deixa?'), findsOneWidget);
          expect(
            find.textContaining('vão ser apagados deste celular'),
            findsOneWidget,
          );
          semErro(t);
          await t.tap(find.text(botao).last);
          await anda(t);
        }

        Future<int> notas() async =>
            (await t.runAsync(() => b.select(b.notas).get()))!.length;
        final antes = await notas();
        expect(antes, greaterThan(0));
        await pede('Continuar aqui');
        expect(await notas(), antes);
        await pede('Sair');
        for (var i = 0; i < 4; i++) {
          await t.runAsync(() => Future<void>.delayed(Duration.zero));
          await anda(t);
        }
        expect(await notas(), 0);
        expect(find.byType(TelaPrimeiroUso), findsOneWidget);
        expect(
          (await t.runAsync(() => b.select(b.categorias).get()))!,
          hasLength(7),
        );
        semErro(t);
        await fecha(t);
      });

      testWidgets('cortar em cada formato: celular $nome', (t) async {
        await monta(t, comecou: true);
        final casa = t.element(find.byType(TelaCasa));
        final pasta = Directory.systemTemp.createTempSync('deixa');
        addTearDown(() => pasta.deleteSync(recursive: true));
        final alvo = '${pasta.path}/foto.png';
        await t.runAsync(() async {
          final g = ui.PictureRecorder();
          Canvas(g).drawPaint(Paint()..color = Paleta.blue500);
          final i = await g.endRecording().toImage(300, 200);
          final b = await i.toByteData(format: ui.ImageByteFormat.png);
          await File(alvo).writeAsBytes(b!.buffer.asUint8List());
        });
        for (final corte in Corte.values) {
          String? nova;
          ajustaFoto(casa, alvo, corte).then((n) => nova = n);
          await anda(t);
          await t.tap(find.bySemanticsLabel('Girar'));
          await anda(t);
          if (corte == Corte.livre) {
            for (final f in ['Em pé', 'Quadrada']) {
              await t.tap(find.text(f));
              await anda(t);
            }
          }
          semErro(t);
          await t.tap(find.text('Usar assim'));
          for (var i = 0; i < 10 && nova == null; i++) {
            await anda(t);
          }
          final a = Fotos.arquivo(nova!);
          addTearDown(() => a.existsSync() ? a.deleteSync() : null);
          await t.runAsync(() async {
            final d = await ui.ImageDescriptor.encoded(
              await ui.ImmutableBuffer.fromUint8List(a.readAsBytesSync()),
            );
            if (corte != Corte.capa) expect(d.width, d.height);
            // Girada, a largura é a altura de antes.
            expect(d.width, closeTo(200, 1));
          });
          await anda(t);
        }
        expect(File(alvo).existsSync(), isTrue);
        await fecha(t);
      });

      testWidgets('na economia o painel sobe de baixo: celular $nome', (
        t,
      ) async {
        await monta(t, comecou: true);
        Movimento.economia = true;
        addTearDown(() => Movimento.economia = false);
        abreNovidades(t.element(find.byType(TelaCasa)));
        await t.pump();
        await t.pump(const Duration(milliseconds: 80));
        final alca = find.descendant(
          of: find.byType(PainelAlto),
          matching: find.byType(Alca),
        );
        final meio = t.getTopLeft(alca).dy;
        await anda(t);
        expect(meio, greaterThan(t.getTopLeft(alca).dy + 40));
        expect(
          find
              .byType(FadeTransition)
              .evaluate()
              .where((e) => (e.widget as FadeTransition).opacity.value < 1),
          isEmpty,
        );
        await fecha(t);
      });

      testWidgets('abas, nota e busca: celular $nome', (t) async {
        await monta(t, comecou: true);
        expect(find.byType(TelaCasa), findsOneWidget);
        for (final aba in [
          'Calendário',
          'Voltar pro Início',
          'Perfil',
          'Voltar pro Início',
        ]) {
          await t.tap(find.bySemanticsLabel(aba).last);
          await anda(t);
        }
        final ref = ProviderScope.containerOf(t.element(find.byType(TelaCasa)));
        await t.tap(find.bySemanticsLabel('Perfil').last);
        await anda(t);
        await t.drag(find.text('Aparência'), const Offset(0, -300));
        await anda(t);
        // A alça fica à vista mesmo com o Perfil rolado até o fim.
        await t.dragFrom(
          Offset(tamanho.width / 2, tamanho.height * .6),
          const Offset(0, -900),
        );
        await anda(t);
        final alca = find.descendant(
          of: find.byType(TelaPerfil),
          matching: find.byType(Alca),
        );
        expect(t.getTopLeft(alca).dy, inInclusiveRange(0, 60));
        await t.dragFrom(
          Offset(tamanho.width / 2, tamanho.height * .4),
          const Offset(0, 700),
        );
        await anda(t);
        expect(find.byType(TelaPerfil), findsOneWidget);
        for (final modo in ['Escuro', 'Claro', 'Sistema']) {
          await t.tap(find.text(modo).last);
          await anda(t);
          semErro(t);
        }
        await t.tap(find.bySemanticsLabel('Voltar pro Início'));
        await anda(t);
        await t.tap(find.bySemanticsLabel('Calendário').last);
        await anda(t);
        await t.dragFrom(
          Offset(tamanho.width / 2, tamanho.height * .7),
          const Offset(0, -500),
        );
        await anda(t);
        semErro(t);
        // Recolhido, sobra a semana e as setas andam de 7 em 7.
        final antes = ref.read(casaProvider).dia;
        await t.tap(find.bySemanticsLabel('Próxima semana'));
        await anda(t);
        expect(ref.read(casaProvider).dia, maisDias(antes, 7));
        expect(find.bySemanticsLabel('Próximo mês'), findsNothing);
        await t.tap(find.bySemanticsLabel('Semana anterior'));
        await anda(t);
        // Trocas coladas, sem esperar a transição.
        for (final aba in [
          'Perfil',
          'Voltar pro Início',
          'Calendário',
          'Perfil',
        ]) {
          await t.tap(find.bySemanticsLabel(aba).last);
          await t.pump(const Duration(milliseconds: 60));
          semErro(t);
        }
        await anda(t);
        await t.tap(find.bySemanticsLabel('Voltar pro Início'));
        await anda(t);
        await t.tap(find.bySemanticsLabel('Calendário').last);
        await anda(t);
        await t.tap(find.bySemanticsLabel('Voltar pro Início'));
        await anda(t);
        // Recolher a agenda guarda o dia escolhido, e o título fala qual é.
        final casa = ref.read(casaProvider.notifier);
        final hoje = soDia(DateTime.now()), depois = maisDias(hoje, 3);
        casa.agenda(depois);
        await anda(t);
        t.state<TelaInicioState>(find.byType(TelaInicio)).recolhe();
        await anda(t);
        expect(ref.read(casaProvider).dia, depois);
        expect(
          find.text('Agenda de ${diaFalado(depois, DateTime.now())}'),
          findsOneWidget,
        );
        casa.dia(hoje);
        await anda(t);
        expect(find.text('Agenda de hoje'), findsOneWidget);
        abreCalendario(t.element(find.byType(TelaCasa)));
        await anda(t);
        expect(ref.read(ajustesProvider).value!.feriados, isTrue);
        final natal = DateTime(hoje.year, 12, 25);
        bool temNatal() =>
            ref.read(agendaProvider(natal)).any((i) => i.titulo == 'Natal');
        expect(temNatal(), isTrue);
        await t.tap(find.text('Feriados do Brasil'));
        await anda(t);
        semErro(t);
        expect(temNatal(), isFalse);
        await t.tap(find.text('Feriados do Brasil'));
        await anda(t);
        expect(temNatal(), isTrue);
        Navigator.of(t.element(find.byType(TelaCasa))).pop();
        await anda(t);
        for (final lado in ['Notas', 'Agenda', 'Notas', 'Agenda']) {
          await t.tap(find.bySemanticsLabel(lado).last);
          await anda(t);
          semErro(t);
        }
        final nav = t.state<NavigatorState>(find.byType(Navigator).first);
        final c = nav.overlay!.context;
        for (final abre in <void Function()>[
          () => abreNota(c, 'n'),
          () => abreBusca(c),
          () => abreModelos(c),
          () => abreEditarPerfil(c),
          () => abreResumo(c),
          () => abreCategorias(c),
          () => abreConta(c),
          () => abreImportar(c),
          () => abreExportar(c),
          () => abreSobre(c),
          () => abreCriarRapido(c, frase: 'Ligar pra Ana amanhã 9h'),
        ]) {
          abre();
          await anda(t);
          nav.pop();
          await anda(t);
        }
        // Revisar encolhe o painel, e voltar traz ele de volta.
        nav.push(
          RotaDeixa<void>(
            Chegada.painelAlto,
            (_) => TelaDetalhado(
              Rascunho(frase: 'Ligar pra Ana amanhã 9h'),
              aberto: Campo.nota,
            ),
          ),
        );
        await anda(t);
        expect(
          find.bySemanticsLabel('Conectar Briefing do site'),
          findsOneWidget,
        );
        // Nome numa ponta, valor e seta na outra, com as setas alinhadas.
        final setas = [
          for (final e
              in find
                  .descendant(
                    of: find.byType(CamposLembrete),
                    matching: find.byIcon(LucideIcons.chevron_down),
                  )
                  .evaluate())
            t.getCenter(find.byWidget(e.widget)).dx.round(),
        ];
        expect(setas.length, greaterThan(3));
        expect(setas.toSet(), hasLength(1));
        expect(setas.first, greaterThan(tamanho.width - 60));
        await t.tap(find.text('Revisar lembrete'));
        for (var i = 0; i < 12; i++) {
          await t.pump(const Duration(milliseconds: 50));
          semErro(t);
        }
        expect(find.text('Tudo certo?'), findsOneWidget);
        await t.tap(find.text('Voltar e ajustar'));
        await anda(t);
        expect(find.text('Novo lembrete'), findsOneWidget);
        await t.tap(find.text('Revisar lembrete'));
        await anda(t);
        await t.tap(find.text('Confirmar lembrete'));
        await anda(t);
        expect(nav.canPop(), isFalse);
        Aviso.some();
        await anda(t);
        // Nota com capa: a folha sobe até o fim e a alça continua à vista.
        final repo = ref.read(repoProvider);
        await t.runAsync(
          () async => repo.salvaNota(
            Nota(
              id: 'capa',
              titulo: 'Com capa',
              corpo: Bloco.escreve([Bloco(TipoBloco.texto, texto: 'Oi')]),
              categoria: '',
              fixada: false,
              capa: 'nao_existe.jpg',
              icone: '',
              tema: '',
              criadaEm: DateTime.now(),
              mudouEm: DateTime.now(),
            ),
          ),
        );
        await anda(t);
        abreNota(c, 'capa');
        await anda(t);
        final naNota = find.descendant(
          of: find.byType(TelaNota),
          matching: find.byType(Alca),
        );
        final antesDeSubir = t.getTopLeft(naNota).dy;
        await t.dragFrom(
          Offset(tamanho.width / 2, tamanho.height * .6),
          const Offset(0, -400),
        );
        await anda(t);
        expect(t.getTopLeft(naNota).dy, lessThan(antesDeSubir));
        expect(
          t.getTopLeft(naNota).dy - t.view.viewPadding.top,
          inInclusiveRange(0, 20),
        );
        semErro(t);
        nav.pop();
        await anda(t);
        // Puxar pra baixo fecha, com o dedo no meio do painel.
        abreSobre(c);
        await anda(t);
        expect(nav.canPop(), isTrue);
        await t.timedDragFrom(
          Offset(tamanho.width / 2, tamanho.height * .55),
          Offset(0, tamanho.height * .42),
          const Duration(milliseconds: 300),
        );
        await anda(t);
        expect(nav.canPop(), isFalse);
        // Aviso some deslizando, e o trocado no mesmo quadro não fica preso.
        Aviso.mostra(c, 'Um');
        Aviso.mostra(c, 'Dois');
        await anda(t);
        expect(find.text('Um'), findsNothing);
        await t.fling(find.text('Dois'), const Offset(200, 0), 1200);
        await anda(t);
        expect(find.text('Dois'), findsNothing);
        Aviso.mostra(c, 'Três');
        await anda(t);
        expect(find.text('Três'), findsOneWidget);
        await t.pump(const Duration(seconds: 4));
        await anda(t);
        expect(find.text('Três'), findsNothing);
        await fecha(t);
      });
    }
  });
}
