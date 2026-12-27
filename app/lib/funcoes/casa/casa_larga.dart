import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart' show Theme;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/cantos/cantos.dart';
import '../../base/icones/icone_vivo.dart';
import '../../base/janela.dart';
import '../../base/movimento.dart';
import '../../base/pecas/noir.dart';
import '../../base/pecas/tela_noir.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../agenda/semana.dart';
import '../busca/tela_busca.dart';
import '../calendario/tela_calendario.dart';
import '../inicio/barra.dart';
import '../inicio/cabecalho.dart';
import '../inicio/cabecalho_notas.dart';
import '../inicio/estado.dart';
import '../perfil/tela_perfil.dart';
import 'paineis.dart';

/// Onde cada parte fica. Uma conta só, pra deitado e em pé.
typedef _Lugares = ({
  double contextoX,
  double contextoL,
  Rect lista,
  Rect conteudo,
});

/// Tablet e PC. O preto é o contexto (saudação, semana, mês, perfil) e o painel
/// é o conteúdo. Deitado, abriu um item, a lista passa pra esquerda e ele fica
/// no lugar dela. Em pé é uma coluna só: o item cobre tudo, menos a barra.
class CasaLarga extends ConsumerStatefulWidget {
  const CasaLarga({super.key, required this.chegada});
  final Animation<double> chegada;

  @override
  ConsumerState<CasaLarga> createState() => CasaLargaState();
}

class CasaLargaState extends ConsumerState<CasaLarga> {
  late final _olheiro = _Olheiro(_mudou);

  /// Altura de cada cabeçalho que já apareceu. Voltando pra ele, os painéis já
  /// sabem pra onde ir.
  final _altos = <Object, double>{};

  void _mudou(List<String> l) {
    if (!mounted) return;
    ref.read(abertosProvider.notifier).muda(l);
    if (!l.any((n) => n.startsWith('nota:'))) {
      ref.read(notaCheiaProvider.notifier).usa(false);
    }
  }

  /// Verdadeiro se tinha algo pra fechar.
  bool volta() {
    if (ref.read(notaCheiaProvider)) {
      ref.read(notaCheiaProvider.notifier).usa(false);
      return true;
    }
    final lado = painelDireito.currentState;
    if (lado == null || !lado.canPop()) return false;
    unawaited(lado.maybePop());
    return true;
  }

  /// Esc volta, Ctrl+N cria e Ctrl+F busca. Vale em qualquer foco.
  bool _tecla(KeyEvent e) {
    if (e is! KeyDownEvent || !mounted) return false;
    final daFrente = ModalRoute.of(context)?.isCurrent ?? true;
    if (e.logicalKey == LogicalKeyboardKey.escape) {
      if (daFrente) return volta();
      unawaited(Navigator.of(context, rootNavigator: true).maybePop());
      return true;
    }
    final teclado = HardwareKeyboard.instance;
    if (!daFrente || !(teclado.isControlPressed || teclado.isMetaPressed)) {
      return false;
    }
    if (e.logicalKey == LogicalKeyboardKey.keyN) {
      acoesDaBarra(context, ref).criar();
    } else if (e.logicalKey == LogicalKeyboardKey.keyF) {
      abreBusca(context);
    } else {
      return false;
    }
    return true;
  }

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_tecla);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_tecla);
    _olheiro.vivo = false;
    super.dispose();
  }

  _Lugares _lugares({
    required Size s,
    required EdgeInsets borda,
    required bool deitado,
    required double alto,
    required bool coberto,
  }) {
    final topo = _topo(borda, deitado);
    // A navegação fica em pé, na beira esquerda.
    const x = 96.0;
    final fim = s.height - 12 - borda.bottom;
    if (deitado) {
      final l = (s.width * .345).clamp(340.0, 440.0);
      return (
        contextoX: x + 16,
        contextoL: l - 32,
        lista: Rect.fromLTRB(x, min(topo + alto + 16, fim - 200), x + l, fim),
        conteudo: Rect.fromLTRB(x + l + 12, topo, s.width - 12, fim),
      );
    }
    final cima = topo + alto + 16;
    final todo = Rect.fromLTRB(x, cima, s.width - 12, fim);
    return (
      contextoX: x + 16,
      contextoL: todo.width - 32,
      lista: todo,
      conteudo: coberto ? Rect.fromLTRB(x, topo, todo.right, fim) : todo,
    );
  }

  static double _topo(EdgeInsets b, bool deitado) =>
      deitado ? max(b.top + 12, 24) : b.top + 16;

  @override
  Widget build(BuildContext context) {
    ref.listen(casaProvider.select((e) => e.aba), (antes, _) {
      // Saiu do Perfil: o ajuste aberto sai junto, a nota ou o lembrete fica.
      if (antes != Aba.perfil) return;
      painelDireito.currentState?.popUntil(
        (r) => r.isFirst || AbertosAoLado.eItem(r.settings.name ?? ''),
      );
    });
    final s = MediaQuery.sizeOf(context);
    final borda = MediaQuery.viewPaddingOf(context);
    final deitado = formatoDoTamanho(s) == Formato.deitado;
    // Numa coluna só, ir pra outro lugar fecha o que estava aberto.
    ref.listen(casaProvider.select((e) => (e.aba, e.notas, e.expandir)), (
      _,
      _,
    ) {
      if (!deitado) painelDireito.currentState?.popUntil((r) => r.isFirst);
    });
    final (aba, notas) = ref.watch(
      casaProvider.select((e) => (e.aba, e.notas)),
    );
    final abertos = ref.watch(abertosProvider);
    final cheia = ref.watch(notaCheiaProvider);
    final perfil = aba == Aba.perfil;
    final temItem = abertos.any(AbertosAoLado.eItem);
    final comLista = deitado && (perfil || temItem);
    final coberto = !deitado && abertos.isNotEmpty;
    // A frase dá lugar pra lista. No calendário, o mês é o que importa.
    final caso = (
      aba,
      aba == Aba.inicio && notas,
      deitado && aba == Aba.inicio && temItem,
    );
    final alto = _altos[caso] ?? _altos.values.lastOrNull ?? 220;
    final l = _lugares(
      s: s,
      borda: borda,
      deitado: deitado,
      alto: alto,
      coberto: coberto,
    );
    final topo = _topo(borda, deitado);

    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Stack(
        children: [
          const Positioned.fill(child: FundoNoir()),
          Positioned(
            left: l.contextoX,
            top: topo,
            width: l.contextoL,
            bottom: deitado ? 0 : null,
            child: NoPainel(
              Size(l.contextoL + 32, s.height),
              child: _Apaga(
                se: coberto,
                child: TrocaNoLugar(
                  alinha: Alignment.topLeft,
                  child: _Contexto(
                    key: ValueKey(caso),
                    aba: aba,
                    notas: notas,
                    curto: caso.$3,
                    recheio: deitado && !comLista,
                    baixo: s.height < 760,
                    chegada: widget.chegada,
                    aoMedir: (h) {
                      if (mounted && _altos[caso] != h) {
                        setState(() => _altos[caso] = h);
                      }
                    },
                  ),
                ),
              ),
            ),
          ),
          _barra(topo, borda),
          _Some(
            se: comLista,
            child: _Quadro(
              lugar: l.lista,
              child: TrocaNoLugar(
                child: switch (aba) {
                  Aba.perfil => const PainelDoPerfil(key: ValueKey(2)),
                  Aba.calendario => const PainelDoDia(key: ValueKey(1)),
                  Aba.inicio => const PainelDoInicio(
                    key: ValueKey(0),
                    compacto: true,
                  ),
                },
              ),
            ),
          ),
          _Quadro(
            lugar: cheia ? Offset.zero & s : l.conteudo,
            raio: cheia ? 0 : 32,
            borda: cheia ? borda : EdgeInsets.zero,
            child: _navegacao(),
          ),
        ],
      ),
    );
  }

  Widget _barra(double topo, EdgeInsets borda) => Positioned(
    left: 0,
    width: 96,
    top: topo,
    bottom: 24 + borda.bottom,
    child: Center(
      child: Theme(data: temaNoturno, child: const BarraLigada(vertical: true)),
    ),
  );

  // As rotas escondem do leitor de tela o que está atrás delas. O contorno
  // segura isso no painel: a barra e a esquerda continuam lidas.
  Widget _navegacao() => Semantics(
    container: true,
    explicitChildNodes: true,
    child: HeroControllerScope.none(
      child: Navigator(
        key: painelDireito,
        observers: [_olheiro],
        onGenerateRoute: (_) =>
            RotaDeixa<void>(Chegada.fade, (_) => const _BaseDaDireita()),
      ),
    ),
  );
}

/// O cabeçalho atrás do item aberto, em pé: não aparece, não toca e não é lido.
class _Apaga extends StatelessWidget {
  const _Apaga({required this.se, required this.child});
  final bool se;
  final Widget child;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    excluding: se,
    child: IgnorePointer(
      ignoring: se,
      child: AnimatedOpacity(
        opacity: se ? 0 : 1,
        duration: Movimento.tempo(context, Tempos.concluir),
        child: child,
      ),
    ),
  );
}

/// O que o painel mostra sem nada aberto. No Perfil, deitado continua o que já
/// estava; em pé, são os ajustes.
class _BaseDaDireita extends ConsumerWidget {
  const _BaseDaDireita();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mes = ref.watch(
      casaProvider.select(
        (e) =>
            (e.aba == Aba.perfil ? e.antesDoPerfil : e.aba) == Aba.calendario,
      ),
    );
    final ajustes =
        ref.watch(casaProvider.select((e) => e.aba == Aba.perfil)) &&
        formatoDe(context) != Formato.deitado;
    return ColoredBox(
      color: context.cores.surfaceCard,
      child: TrocaNoLugar(
        child: ajustes
            ? const PainelDoPerfil(key: ValueKey(2))
            : mes
            ? const PainelDoDia(key: ValueKey(1))
            : const PainelDoInicio(key: ValueKey(0)),
      ),
    );
  }
}

/// A parte escura: cabeçalho e, sobrando espaço, o [Recheio].
class _Contexto extends StatelessWidget {
  const _Contexto({
    super.key,
    required this.aba,
    required this.notas,
    required this.curto,
    required this.recheio,
    required this.baixo,
    required this.chegada,
    required this.aoMedir,
  });
  final Aba aba;
  final bool notas, curto, recheio, baixo;
  final Animation<double> chegada;
  final ValueChanged<double> aoMedir;

  @override
  Widget build(BuildContext context) {
    final cabeca = Mede(
      aoMedir: (s) => aoMedir(s.height),
      child: switch (aba) {
        Aba.perfil => const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: TopoPerfil(),
        ),
        // A grade já vem com a margem de 26 da folha do celular.
        Aba.calendario => _SemMargem(child: MesNaColuna(alta: baixo ? 38 : 46)),
        Aba.inicio => AoAbrir(
          chegada: chegada,
          child: Onda(
            anima: chegada,
            de: const Offset(0, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const NaOnda(0, child: CabecalhoData()),
                // Com uma nota aberta, as fixadas já estão na lista do lado.
                if (!notas || !curto) const SizedBox(height: 18),
                if (notas) ...[
                  if (!curto) const NaOnda(2, child: CabecalhoNotas()),
                ] else ...[
                  if (!curto) ...[
                    const CabecalhoFrase(),
                    const SizedBox(height: 18),
                  ],
                  const NaOnda(
                    6,
                    child: SobreNoir(child: _SemMargem(child: Semana())),
                  ),
                ],
              ],
            ),
          ),
        ),
      },
    );
    if (!recheio) {
      return SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: cabeca,
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          cabeca,
          Recheio(aba: aba, notas: notas),
        ],
      ),
    );
  }
}

/// Desconta a margem que a peça já traz do celular.
class _SemMargem extends StatelessWidget {
  const _SemMargem({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, l) => OverflowBox(
      fit: OverflowBoxFit.deferToChild,
      minWidth: l.maxWidth + 52,
      maxWidth: l.maxWidth + 52,
      child: child,
    ),
  );
}

/// Painel que anda e muda de tamanho. O conteúdo é medido uma vez só, já no
/// tamanho final: no caminho, o que mexe é só o recorte.
class _Quadro extends StatefulWidget {
  const _Quadro({
    required this.lugar,
    this.raio = 32,
    this.borda = EdgeInsets.zero,
    required this.child,
  });
  final Rect lugar;
  final double raio;
  final EdgeInsets borda;
  final Widget child;

  @override
  State<_Quadro> createState() => _QuadroState();
}

class _QuadroState extends State<_Quadro> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, value: 1);
  late final _v = CurvedAnimation(parent: _a, curve: Curvas.entra);
  late Rect _de = widget.lugar;
  late double _raioDe = widget.raio;
  Size? _janela;

  Rect get _agora => Rect.lerp(_de, widget.lugar, _v.value)!;

  @override
  void didUpdateWidget(_Quadro velho) {
    super.didUpdateWidget(velho);
    if (velho.lugar == widget.lugar && velho.raio == widget.raio) return;
    final janela = MediaQuery.sizeOf(context);
    final mesma = _janela == null || _janela == janela;
    _janela = janela;
    // Girou ou redimensionou: acompanha a janela, sem animar atrás dela.
    if (!mesma || Movimento.reduzido(context)) {
      _de = widget.lugar;
      _raioDe = widget.raio;
      _a.value = 1;
      return;
    }
    _de = Rect.lerp(_de, velho.lugar, _v.value)!;
    _raioDe = _raioDe + (velho.raio - _raioDe) * _v.value;
    _a
      ..duration = Movimento.tempo(context, Tempos.passo)
      ..forward(from: 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _janela ??= MediaQuery.sizeOf(context);
  }

  @override
  void dispose() {
    _v.dispose();
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final alvo = widget.lugar;
    // Preso na beira que não anda, pra não escorregar.
    final alinha = (_de.right - alvo.right).abs() < 1
        ? Alignment.topRight
        : Alignment.topLeft;
    return AnimatedBuilder(
      animation: _v,
      builder: (context, filho) {
        final r = _agora;
        return Positioned.fromRect(
          rect: r,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: ShapeDecoration(
              color: context.cores.surfaceCard,
              shape: Cantos.todos(_raioDe + (widget.raio - _raioDe) * _v.value),
            ),
            child: OverflowBox(
              alignment: alinha,
              minWidth: alvo.width,
              maxWidth: alvo.width,
              minHeight: alvo.height,
              maxHeight: alvo.height,
              child: filho,
            ),
          ),
        );
      },
      child: RepaintBoundary(
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            size: alvo.size,
            padding: widget.borda,
            viewPadding: widget.borda,
            // O teclado conta a partir do fim do painel, não da janela.
            viewInsets: EdgeInsets.only(
              bottom: max(
                0,
                MediaQuery.viewInsetsOf(context).bottom -
                    (MediaQuery.sizeOf(context).height - alvo.bottom),
              ),
            ),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// A lista chega da direita, que é de onde ela saiu, e volta pra lá. Escondida,
/// não existe: não ouve dado nem desenha.
class _Some extends StatefulWidget {
  const _Some({required this.se, required this.child});
  final bool se;
  final Widget child;

  @override
  State<_Some> createState() => _SomeState();
}

class _SomeState extends State<_Some> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, value: widget.se ? 1 : 0)
    ..addStatusListener((s) {
      if (s.isDismissed && mounted) setState(() {});
    });
  late final _v = CurvedAnimation(
    parent: _a,
    curve: Curvas.entra,
    reverseCurve: Curvas.entra.flipped,
  );

  /// Quem está saindo continua com a cara que tinha.
  late Widget _filho = widget.child;

  @override
  void didUpdateWidget(_Some velho) {
    super.didUpdateWidget(velho);
    if (widget.se) _filho = widget.child;
    if (velho.se == widget.se) return;
    _a.duration = Movimento.tempo(
      context,
      widget.se ? Tempos.passo : Tempos.concluir,
    );
    widget.se ? _a.forward() : _a.reverse();
  }

  @override
  void dispose() {
    _v.dispose();
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _a.isDismissed
      ? const SizedBox.shrink()
      : Positioned.fill(
          child: IgnorePointer(
            ignoring: !widget.se,
            child: FadeTransition(
              opacity: _v,
              child: AnimatedBuilder(
                animation: _v,
                builder: (_, filho) => Transform.translate(
                  offset: Offset(56 * (1 - _v.value), 0),
                  child: filho,
                ),
                child: Stack(children: [_filho]),
              ),
            ),
          ),
        );
}

/// Acompanha o que abre e fecha no painel da direita.
class _Olheiro extends NavigatorObserver {
  _Olheiro(this.aoMudar);
  final ValueChanged<List<String>> aoMudar;
  final _rotas = <Route<dynamic>>[];
  bool vivo = true, _avisando = false;

  void _avisa() {
    if (_avisando) return;
    _avisando = true;
    // A primeira rota nasce no meio da montagem.
    scheduleMicrotask(() {
      _avisando = false;
      if (vivo) {
        aoMudar([for (final r in _rotas.skip(1)) r.settings.name ?? 'painel']);
      }
    });
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _rotas.add(route);
    _avisa();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      didRemove(route, previousRoute);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _rotas.remove(route);
    _avisa();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final i = _rotas.indexWhere((r) => r == oldRoute);
    if (i >= 0 && newRoute != null) _rotas[i] = newRoute;
    _avisa();
  }
}
