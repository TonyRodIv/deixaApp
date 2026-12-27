import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../movimento.dart';
import '../rota.dart';
import '../tema/tema.dart';
import 'desfoque.dart';

/// Lista de painel, com as pontas que somem aos poucos em vez de cortar.
///
/// Com cabeçalho, use [ListaComTopo]: ele fica dentro da lista e faz parte do
/// fade. Sem ele, o de cima fecha em 100%. Embaixo, com [rodape] ou [ateABorda], ele vai até a beira do painel e
/// para em 95%: a lista ainda se sente passando. Sem nenhum dos dois, ele
/// encosta na folha e também fecha.
///
/// Por trás vai o mesmo desfoque progressivo da barra do Início. Na economia de
/// bateria, e com o painel em movimento, fica só o fade.
class RolagemSuave extends StatefulWidget {
  const RolagemSuave({
    super.key,
    required this.lista,
    this.rodape,
    this.ateABorda = false,
    this.temTopo = false,
    this.parada = true,
  });

  /// O topo já vem preso na lista, com o fade dele.
  final bool temTopo;

  /// Recebe quanto o rodapé cobre, pra lista deixar esse espaço no fim.
  final Widget Function(BuildContext context, double coberto) lista;

  /// Fica por cima da lista, preso embaixo.
  final Widget? rodape;
  final bool ateABorda;

  /// Falso enquanto quem usa mexe a lista de lugar.
  final bool parada;

  /// Quanto o rodapé cobre do fim da lista. O campo em foco para acima dele.
  static double coberto(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<_Coberto>()?.altura ?? 0;

  @override
  State<RolagemSuave> createState() => _RolagemSuaveState();
}

class _RolagemSuaveState extends State<RolagemSuave> {
  static const _cima = FaixaSuave.subida, _baixo = FaixaSuave.subida;

  /// 0 com a lista encostada na ponta, 1 quando já rolou uma faixa inteira.
  final _pontas = ValueNotifier((0.0, 0.0));

  @override
  void dispose() {
    _pontas.dispose();
    super.dispose();
  }

  void _mede(ScrollMetrics m) {
    final novo = (
      (m.extentBefore / _cima).clamp(0.0, 1.0),
      (m.extentAfter / _baixo).clamp(0.0, 1.0),
    );
    if (novo == _pontas.value) return;
    _pontas.value = novo;
  }

  bool _rolou(ScrollNotification n) {
    if (n.depth == 0 && n.metrics.axis == Axis.vertical) _mede(n.metrics);
    return false;
  }

  bool _mudou(ScrollMetricsNotification n) {
    if (n.depth == 0 && n.metrics.axis == Axis.vertical) {
      // Chega no meio do quadro: espera ele acabar pra redesenhar.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _mede(n.metrics);
      });
    }
    return false;
  }

  Widget _ponta({required bool emCima, required double fim}) =>
      ValueListenableBuilder(
        valueListenable: _pontas,
        builder: (context, p, _) => FaixaSuave(
          emCima: emCima,
          forca: emCima ? p.$1 : p.$2,
          fim: fim,
          parada: widget.parada,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final rodape = widget.rodape;
    final sobre = rodape != null || widget.ateABorda;
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: _mudou,
      child: NotificationListener<ScrollNotification>(
        onNotification: _rolou,
        child: _Empilha(
          lista: LayoutBuilder(
            builder: (context, l) {
              final coberto = l is _ComRodape ? l.rodape : 0.0;
              return _Coberto(
                coberto,
                child: Stack(
                  children: [
                    Builder(builder: (c) => widget.lista(c, coberto)),
                    if (!widget.temTopo)
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: _cima,
                        child: _ponta(emCima: true, fim: 1),
                      ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      height: rodape == null
                          ? _baixo
                          : coberto + FaixaSuave.sobra,
                      child: _ponta(emCima: false, fim: sobre ? .95 : 1),
                    ),
                  ],
                ),
              );
            },
          ),
          rodape: rodape,
        ),
      ),
    );
  }
}

/// Cabeçalho preso no alto de uma lista. Ele inteiro é o fade, da alça até um
/// pouco abaixo do título: o que rola passa por trás e some aos poucos, igual à
/// barra de baixo do Início. No começo da lista, o esfumado não existe.
class SomeAtras extends StatelessWidget {
  const SomeAtras({super.key, this.cor, required this.child});
  final Color? cor;
  final Widget child;

  /// Quanto desce além do cabeçalho, e quanto rolar até aparecer por inteiro.
  static const _sobra = FaixaSuave.sobra, _curso = 14.0;

  @override
  Widget build(BuildContext context) {
    final r = Scrollable.maybeOf(context)?.position;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (r != null)
          Positioned.fill(
            bottom: -_sobra,
            child: AnimatedBuilder(
              animation: r,
              builder: (_, _) => FaixaSuave(
                emCima: true,
                cor: cor,
                forca: r.hasPixels ? (r.pixels / _curso).clamp(0.0, 1.0) : 0,
              ),
            ),
          ),
        // O que passa por trás do cabeçalho não recebe toque.
        MetaData(behavior: HitTestBehavior.opaque, child: child),
      ],
    );
  }
}

/// A lista padrão de painel: o topo preso, com fade, o conteúdo e o rodapé.
class ListaComTopo extends StatelessWidget {
  const ListaComTopo({
    super.key,
    required this.topo,
    required this.slivers,
    this.rodape,
    this.controle,
    this.encolhe = false,
  });
  final Widget topo;

  /// Recebe quanto o rodapé cobre.
  final List<Widget> Function(double coberto) slivers;
  final Widget? rodape;
  final ScrollController? controle;

  /// Com pouco conteúdo, o painel fica do tamanho dele.
  final bool encolhe;

  @override
  Widget build(BuildContext context) => RolagemSuave(
    ateABorda: true,
    temTopo: true,
    rodape: rodape,
    lista: (_, coberto) => CustomScrollView(
      controller: controle,
      shrinkWrap: encolhe,
      physics: const ClampingScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        PinnedHeaderSliver(child: SomeAtras(child: topo)),
        ...slivers(coberto),
      ],
    ),
  );
}

class _Coberto extends InheritedWidget {
  const _Coberto(this.altura, {required super.child});
  final double altura;
  @override
  bool updateShouldNotify(_Coberto velho) => velho.altura != altura;
}

/// Leva a altura do rodapé pra lista na mesma medição, sem quadro atrasado.
class _ComRodape extends BoxConstraints {
  _ComRodape(BoxConstraints c, this.rodape)
    : super(
        minWidth: c.minWidth,
        maxWidth: c.maxWidth,
        minHeight: c.minHeight,
        maxHeight: c.maxHeight,
      );
  final double rodape;

  @override
  bool operator ==(Object other) =>
      super == other && other is _ComRodape && other.rodape == rodape;
  @override
  int get hashCode => Object.hash(super.hashCode, rodape);
}

enum _Parte { lista, rodape }

/// A lista ocupa tudo e o rodapé fica por cima, embaixo. Com pouco conteúdo,
/// o tamanho é o da lista.
class _Empilha extends SlottedMultiChildRenderObjectWidget<_Parte, RenderBox> {
  const _Empilha({required this.lista, this.rodape});
  final Widget lista;
  final Widget? rodape;

  @override
  Iterable<_Parte> get slots => _Parte.values;
  @override
  Widget? childForSlot(_Parte s) => s == _Parte.lista ? lista : rodape;
  @override
  SlottedContainerRenderObjectMixin<_Parte, RenderBox> createRenderObject(
    BuildContext context,
  ) => _RenderEmpilha();
}

class _RenderEmpilha extends RenderBox
    with SlottedContainerRenderObjectMixin<_Parte, RenderBox> {
  RenderBox get _lista => childForSlot(_Parte.lista)!;
  RenderBox? get _rodape => childForSlot(_Parte.rodape);

  @override
  // Durante a montagem a lista ainda não chegou.
  Iterable<RenderBox> get children => [?childForSlot(_Parte.lista), ?_rodape];

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! BoxParentData) child.parentData = BoxParentData();
  }

  @override
  void performLayout() {
    final r = _rodape;
    r?.layout(
      BoxConstraints(
        minWidth: constraints.maxWidth,
        // Altura livre: com um limite, o botão largo cresceria até ele e
        // cobriria a lista.
        maxWidth: constraints.maxWidth,
      ),
      parentUsesSize: true,
    );
    final alto = r?.size.height ?? 0;
    _lista.layout(_ComRodape(constraints, alto), parentUsesSize: true);
    size = constraints.constrain(_lista.size);
    if (r != null) {
      (r.parentData! as BoxParentData).offset = Offset(0, size.height - alto);
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final f in children) {
      context.paintChild(f, offset + (f.parentData! as BoxParentData).offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult r, {required Offset position}) {
    for (final f in [?_rodape, _lista]) {
      final pega = r.addWithPaintOffset(
        offset: (f.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (r, p) => f.hitTest(r, position: p),
      );
      // Tocar no vão do rodapé não pega o que passa por baixo dele.
      final y = position.dy - (f.parentData! as BoxParentData).offset.dy;
      if (pega || f != _lista && y >= 0) return true;
    }
    return false;
  }
}

/// Uma ponta: o fade e, atrás dele, o desfoque. Os dois crescem juntos na mesma
/// [subida], do mesmo tamanho em toda tela. Se a faixa for maior, dali em diante
/// eles ficam iguais até a beira.
class FaixaSuave extends StatelessWidget {
  const FaixaSuave({
    super.key,
    required this.emCima,
    required this.forca,
    this.fim = 1,
    this.parada = true,
    this.cor,
  });
  final bool emCima;

  /// Do nada até a força toda, e quanto disso fica fora do cabeçalho ou rodapé.
  static const subida = 44.0, sobra = 28.0;

  /// Sem ela, a do painel. A nota tem a própria.
  final Color? cor;

  /// De 0 a 1.
  final double forca;

  /// Quanto o fade cobre na beira.
  final double fim;
  final bool parada;

  @override
  Widget build(BuildContext context) {
    if (forca <= 0) return const SizedBox.shrink();
    return ValueListenableBuilder(
      valueListenable: Movimento.poucaBateria,
      builder: _faixa,
    );
  }

  Widget _faixa(BuildContext context, bool pouca, Widget? _) {
    final cor = this.cor ?? context.cores.surfaceCard;
    // Sem o blur, a cor cobre sozinha o que passa por trás.
    final semBlur = pouca || !Desfoque.tem;
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, l) {
          final sobe = min(1.0, subida / l.maxHeight);
          // Faixa sem cabeçalho nem rodapé encosta na folha, então fecha.
          final cheio = semBlur ? 1.0 : (sobe == 1 ? fim : .95);
          final fade = DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: emCima ? Alignment.bottomCenter : Alignment.topCenter,
                end: emCima ? Alignment.topCenter : Alignment.bottomCenter,
                colors: [
                  for (final a in [0.0, semBlur ? .7 : .55, cheio, cheio])
                    cor.withValues(alpha: a * forca),
                ],
                stops: [0, sobe * .5, sobe, 1],
              ),
            ),
            child: const SizedBox.expand(),
          );
          return _Desfocado(
            emCima: emCima,
            forca: forca,
            parada: parada,
            child: fade,
          );
        },
      ),
    );
  }
}

/// O shader precisa saber onde a faixa está na tela. Com o painel andando isso
/// muda a cada quadro, então o desfoque só entra depois que ele para.
class _Desfocado extends StatefulWidget {
  const _Desfocado({
    required this.emCima,
    required this.forca,
    required this.parada,
    required this.child,
  });
  final bool emCima, parada;
  final double forca;
  final Widget child;

  @override
  State<_Desfocado> createState() => _DesfocadoState();
}

class _DesfocadoState extends State<_Desfocado> {
  final _shader = Desfoque.shader();

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = _shader;
    if (s == null) return widget.child;
    final rota = RotaDeixa.de(context);
    return AnimatedBuilder(
      animation: Listenable.merge([
        Movimento.poucaBateria,
        rota?.animation,
        rota?.secondaryAnimation,
      ]),
      child: widget.child,
      builder: (context, filho) {
        final liga =
            widget.parada &&
            !Movimento.economia &&
            (rota?.animation?.isCompleted ?? true) &&
            (rota?.secondaryAnimation?.isDismissed ?? true);
        return TweenAnimationBuilder<double>(
          tween: Tween(end: liga ? 1 : 0),
          // Pra sair é na hora: a faixa já está andando.
          duration: liga ? Tempos.concluir : Duration.zero,
          child: filho,
          builder: (context, v, filho) => _Blur(
            shader: s,
            raio: (liga ? v : 0) * widget.forca * 20,
            emCima: widget.emCima,
            dpr: MediaQuery.devicePixelRatioOf(context),
            child: filho,
          ),
        );
      },
    );
  }
}

class _Blur extends SingleChildRenderObjectWidget {
  const _Blur({
    required this.shader,
    required this.raio,
    required this.emCima,
    required this.dpr,
    super.child,
  });
  final ui.FragmentShader shader;
  final double raio, dpr;
  final bool emCima;

  @override
  _RenderBlur createRenderObject(BuildContext context) =>
      _RenderBlur(shader, raio, emCima, dpr);

  @override
  void updateRenderObject(BuildContext context, _RenderBlur r) {
    if (r.raio == raio && r.dpr == dpr) return;
    r
      ..raio = raio
      ..dpr = dpr
      ..markNeedsCompositingBitsUpdate()
      ..markNeedsPaint();
  }
}

class _RenderBlur extends RenderProxyBox {
  _RenderBlur(this.shader, this.raio, this.emCima, this.dpr);
  final ui.FragmentShader shader;
  final bool emCima;
  double raio, dpr;

  bool get _liga => raio > .5;

  @override
  bool get alwaysNeedsCompositing => _liga;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_liga) return super.paint(context, offset);
    // 0 e 1 são o tamanho da tela, que o Flutter preenche.
    final faixa = min(size.height, FaixaSuave.subida);
    final topo =
        localToGlobal(Offset.zero).dy + (emCima ? size.height - faixa : 0);
    shader
      ..setFloat(2, raio * dpr)
      ..setFloat(3, faixa * dpr)
      ..setFloat(4, max(0, topo) * dpr)
      ..setFloat(5, emCima ? 1 : 0);
    context.pushClipRect(true, offset, Offset.zero & size, (c, o) {
      c.pushLayer(
        BackdropFilterLayer(filter: ui.ImageFilter.shader(shader)),
        super.paint,
        o,
      );
    });
  }
}
