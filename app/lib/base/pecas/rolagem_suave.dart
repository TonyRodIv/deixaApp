import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../movimento.dart';
import '../rota.dart';
import '../tema/tema.dart';
import 'desfoque.dart';
import 'topo_que_encolhe.dart';

/// Lista de painel, com as pontas que somem aos poucos em vez de cortar.
///
/// Com cabeçalho, use [ListaComTopo]: ele fica dentro da lista e faz parte do
/// fade. Nas duas pontas a cor chega a 98%.
///
/// Por trás vai o mesmo desfoque progressivo da barra do Início. Na economia de
/// bateria fica só o fade.
class RolagemSuave extends StatefulWidget {
  const RolagemSuave({
    super.key,
    required this.lista,
    this.rodape,
    this.temTopo = false,
    this.assentado = 1,
  });

  /// O topo já vem preso na lista, com o fade dele.
  final bool temTopo;

  /// Recebe quanto o rodapé cobre, pra lista deixar esse espaço no fim.
  final Widget Function(BuildContext context, double coberto) lista;

  /// Fica por cima da lista, preso embaixo.
  final Widget? rodape;

  /// De 0 a 1: quanto a lista já chegou no lugar. O desfoque cresce no fim.
  final double assentado;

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
      Esfumado.curva((m.extentBefore / _cima).clamp(0.0, 1.0)),
      Esfumado.curva((m.extentAfter / _baixo).clamp(0.0, 1.0)),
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

  Widget _ponta({required bool emCima}) => ValueListenableBuilder(
    valueListenable: _pontas,
    builder: (context, p, _) => FaixaSuave(
      emCima: emCima,
      forca: emCima ? p.$1 : p.$2,
      assentado: widget.assentado,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final rodape = widget.rodape;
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
                        child: _ponta(emCima: true),
                      ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      height: rodape == null
                          ? _baixo
                          : coberto + FaixaSuave.sobra,
                      child: _ponta(emCima: false),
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
  const SomeAtras({
    super.key,
    this.cor,
    this.sobra = FaixaSuave.sobra,
    required this.child,
  });
  final Color? cor;

  /// Quanto desce além do cabeçalho. Onde ele acaba rente, sem respiro embaixo,
  /// a faixa inteira fica pra fora e já fecha na borda dele.
  final double sobra;
  final Widget child;

  /// Quanto rolar até aparecer por inteiro.
  static const _curso = 32.0;

  @override
  Widget build(BuildContext context) {
    final r = Scrollable.maybeOf(context)?.position;
    final fundo = cor ?? context.cores.surfaceCard;
    final tampa = max(0.0, FaixaSuave.subida - sobra);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (r != null)
          Positioned.fill(
            bottom: -sobra,
            child: AnimatedBuilder(
              animation: r,
              builder: (_, _) => FaixaSuave(
                emCima: true,
                cor: fundo,
                forca: r.hasPixels
                    ? Esfumado.curva((r.pixels / _curso).clamp(0.0, 1.0))
                    : 0,
              ),
            ),
          ),
        // Nada da lista aparece atrás da alça ou do alto do cabeçalho.
        Positioned.fill(
          bottom: tampa,
          child: IgnorePointer(child: ColoredBox(color: fundo)),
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
    this.topoEncolhe = false,
  });
  final Widget topo;

  /// O título diminui ao rolar. Ver [TituloQueEncolhe].
  final bool topoEncolhe;

  /// Recebe quanto o rodapé cobre.
  final List<Widget> Function(double coberto) slivers;
  final Widget? rodape;
  final ScrollController? controle;

  /// Com pouco conteúdo, o painel fica do tamanho dele.
  final bool encolhe;

  @override
  Widget build(BuildContext context) => RolagemSuave(
    temTopo: true,
    rodape: rodape,
    lista: (_, coberto) => CustomScrollView(
      controller: controle,
      shrinkWrap: encolhe,
      physics: const ClampingScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        if (topoEncolhe)
          TopoQueEncolhe(child: SomeAtras(child: topo))
        else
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

/// Uma ponta: o fade e, atrás dele, o desfoque. Os dois seguem a mesma curva na
/// mesma [subida], do mesmo tamanho em toda tela: começam e terminam devagar,
/// sem degrau. A cor para em 98%.
class FaixaSuave extends StatelessWidget {
  const FaixaSuave({
    super.key,
    required this.emCima,
    required this.forca,
    this.assentado = 1,
    this.cor,
  });
  final bool emCima;

  /// Do nada até a força toda, e quanto disso fica fora do cabeçalho ou rodapé.
  static const subida = 72.0, sobra = 40.0;

  /// Sem blur pra esconder o que passa, a cor chega ao cheio um pouco antes.
  static const _adianta = 1.25;

  /// Sem ela, a do painel. A nota tem a própria.
  final Color? cor;

  /// De 0 a 1.
  final double forca;

  final double assentado;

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
          final fade = DecoratedBox(
            decoration: BoxDecoration(
              gradient: Esfumado(
                cor: cor,
                forca: forca,
                emCima: emCima,
                // Sem o blur, a cor chega antes, na mesma curva suave.
                subida: semBlur ? sobe / _adianta : sobe,
                comBlur: !semBlur,
              ),
            ),
            child: const SizedBox.expand(),
          );
          return _Desfocado(
            emCima: emCima,
            forca: forca,
            assentado: assentado,
            child: fade,
          );
        },
      ),
    );
  }
}

/// O desfoque da faixa, ligado ao caminho do painel e à economia de bateria.
class _Desfocado extends StatefulWidget {
  const _Desfocado({
    required this.emCima,
    required this.forca,
    required this.assentado,
    required this.child,
  });
  final bool emCima;
  final double forca, assentado;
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
        // Nos últimos 10% do caminho o blur cresce com o painel. Antes disso a
        // tela anda depressa, e ele só pesaria.
        double fim(double v) => ((v - .9) / .1).clamp(0.0, 1.0);
        final quanto = Movimento.economia
            ? 0.0
            : fim(widget.assentado) *
                  fim(rota?.animation?.value ?? 1) *
                  fim(1 - (rota?.secondaryAnimation?.value ?? 0));
        return _Blur(
          shader: s,
          raio: quanto * widget.forca * 20,
          emCima: widget.emCima,
          dpr: MediaQuery.devicePixelRatioOf(context),
          child: filho,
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

  bool get _liga => raio > .15;

  @override
  bool get alwaysNeedsCompositing => _liga;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_liga) return super.paint(context, offset);
    context.pushClipRect(true, offset, Offset.zero & size, (c, o) {
      c.pushLayer(_CamadaDoBlur(this), super.paint, o);
    });
  }

  /// Onde a faixa está agora.
  ui.ImageFilter _filtro() {
    final p0 = localToGlobal(Offset.zero);
    final p1 = localToGlobal(Offset(0, size.height));
    final escala = size.height > 0 ? (p1.dy - p0.dy) / size.height : 1.0;
    final faixa = min(size.height, FaixaSuave.subida) * escala;
    final topo = emCima ? p1.dy - faixa : p0.dy;
    // 0 e 1 são o tamanho da tela, que o Flutter preenche.
    shader
      ..setFloat(2, raio * dpr)
      ..setFloat(3, faixa * dpr)
      ..setFloat(4, topo * dpr)
      ..setFloat(5, emCima ? 1 : 0);
    return ui.ImageFilter.shader(shader);
  }
}

/// A lista guarda o desenho dela, e quem a move de lugar, como a troca de
/// página, não a redesenha. O blur ficaria na altura antiga e sumiria. Por isso
/// ele descobre onde está a cada quadro, sem redesenhar a lista.
class _CamadaDoBlur extends ContainerLayer {
  _CamadaDoBlur(this.dono);
  final _RenderBlur dono;

  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  void addToScene(ui.SceneBuilder builder) {
    if (!dono.attached) return addChildrenToScene(builder);
    engineLayer = builder.pushBackdropFilter(
      dono._filtro(),
      oldLayer: engineLayer as ui.BackdropFilterEngineLayer?,
    );
    addChildrenToScene(builder);
    builder.pop();
  }
}
