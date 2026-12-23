import 'dart:math';

import 'dart:async';

import 'package:flutter/gestures.dart' show VelocityTracker;
import 'package:flutter/material.dart'
    show DraggableScrollableController, DraggableScrollableSheet;
import 'package:flutter/physics.dart' show SpringSimulation;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart' show SchedulerPhase;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../cantos/cantos.dart';
import '../movimento.dart';
import '../tema/tema.dart';
import 'noir.dart';
import 'painel.dart';
import 'passagem.dart';

/// Folha branca (ou escura) com o topo de 42 e a alça.
class Folha extends StatelessWidget {
  const Folha({super.key, required this.child, this.alca = true, this.padding});
  final Widget child;
  final bool alca;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    clipBehavior: Clip.antiAlias,
    padding: padding,
    decoration: ShapeDecoration(
      color: context.cores.surfaceCard,
      shape: Cantos.painel,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (alca) ...[const SizedBox(height: 14), const Alca()],
        Flexible(child: child),
      ],
    ),
  );
}

/// Repassa o andar da folha. O controle também avisa no meio da montagem,
/// quando a altura muda: aí o aviso espera o quadro acabar.
class SegueFolha extends ChangeNotifier {
  SegueFolha(this.painel) {
    painel.addListener(_mexeu);
  }
  final DraggableScrollableController painel;
  bool _vivo = true;

  void _mexeu() {
    final b = WidgetsBinding.instance;
    if (b.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      b.addPostFrameCallback((_) {
        if (_vivo) notifyListeners();
      });
    } else {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _vivo = false;
    super.dispose();
  }
}

/// Leva a folha até o lugar numa mola, na força do dedo. O encaixe do Flutter
/// anda em velocidade constante e para de repente.
class FolhaDeMola extends StatefulWidget {
  const FolhaDeMola({
    super.key,
    required this.painel,
    required this.min,
    required this.max,
    required this.child,
  });
  final DraggableScrollableController painel;
  final double min, max;
  final Widget child;

  @override
  State<FolhaDeMola> createState() => FolhaDeMolaState();
}

class FolhaDeMolaState extends State<FolhaDeMola>
    with SingleTickerProviderStateMixin {
  late final AnimationController _mola;
  VelocityTracker? _dedo;
  bool _subindo = false;

  @override
  void initState() {
    super.initState();
    _mola = AnimationController.unbounded(vsync: this)..addListener(_anda);
  }

  void _anda() {
    if (!widget.painel.isAttached) return;
    widget.painel.jumpTo(_mola.value.clamp(widget.min, widget.max));
  }

  @override
  void didUpdateWidget(FolhaDeMola velha) {
    super.didUpdateWidget(velha);
    // O lugar mudou no meio do caminho: segue pro novo, na mesma força.
    if (_mola.isAnimating &&
        (velha.min != widget.min || velha.max != widget.max)) {
      _vai(_subindo ? widget.max : widget.min, _mola.velocity);
    }
  }

  @override
  void dispose() {
    _mola.dispose();
    super.dispose();
  }

  void leva(double alvo) {
    if (!widget.painel.isAttached) return;
    if (Movimento.parado(context)) {
      widget.painel.jumpTo(alvo);
    } else {
      _vai(alvo, 0);
    }
  }

  void _vai(double alvo, double forca) {
    _subindo = alvo > (widget.min + widget.max) / 2;
    _mola.animateWith(
      SpringSimulation(
        Molas.expandir,
        widget.painel.size,
        alvo,
        forca,
        snapToEnd: true,
      ),
    );
  }

  void _soltou(PointerEvent _) {
    final v = _dedo?.getVelocity().pixelsPerSecond.dy ?? 0;
    _dedo = null;
    // Depois do gesto, que também tenta encaixar a folha.
    scheduleMicrotask(() {
      if (!mounted || !widget.painel.isAttached) return;
      if (Movimento.parado(context)) return;
      final onde = widget.painel.size;
      if (onde <= widget.min + .001 || onde >= widget.max - .001) return;
      final sobe = v.abs() > 300 ? v < 0 : onde > (widget.min + widget.max) / 2;
      _vai(
        sobe ? widget.max : widget.min,
        -v / MediaQuery.sizeOf(context).height,
      );
    });
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (e) {
      _mola.stop();
      _dedo = VelocityTracker.withKind(e.kind);
    },
    onPointerMove: (e) => _dedo?.addPosition(e.timeStamp, e.position),
    onPointerUp: _soltou,
    onPointerCancel: _soltou,
    child: widget.child,
  );
}

/// Topo preto e folha que sobe até a tela cheia, com o fundo virando a cor
/// dela. A alça e o [titulo] ficam sempre à vista: só o resto rola. Puxar
/// pra baixo no começo da lista recolhe a folha.
class TelaNoirQueSobe extends StatefulWidget {
  const TelaNoirQueSobe({
    super.key,
    required this.topo,
    this.fixo,
    this.resto = 0,
    this.andar,
    this.titulo,
    required this.slivers,
  });
  final Widget topo;

  /// Parte do topo que não some. Com ela a folha para logo abaixo, deixando
  /// [resto] do [topo] à mostra, e o fundo continua preto.
  final Widget? fixo;
  final double resto;

  /// Recebe quanto a folha subiu, de 0 a 1.
  final ValueNotifier<double>? andar;
  final Widget? titulo;
  final List<Widget> slivers;

  @override
  State<TelaNoirQueSobe> createState() => _TelaNoirQueSobeState();
}

class _TelaNoirQueSobeState extends State<TelaNoirQueSobe> {
  final _painel = DraggableScrollableController();
  late final _andou = SegueFolha(_painel)
    ..addListener(() => widget.andar?.value = _t);
  double? _altoDoTopo, _altoDoFixo;
  double _min = .5, _max = .92;

  /// 0 com o topo inteiro à mostra, 1 com a folha no alto.
  double get _t => !_painel.isAttached
      ? 0
      : ((_painel.size - _min) / (_max - _min)).clamp(0.0, 1.0);

  @override
  void dispose() {
    _andou.dispose();
    _painel.dispose();
    super.dispose();
  }

  void _mediu(double alto, {bool fixo = false}) {
    if (!mounted || alto == (fixo ? _altoDoFixo : _altoDoTopo)) return;
    final recolhida = _t < .5;
    setState(() => fixo ? _altoDoFixo = alto : _altoDoTopo = alto);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_painel.isAttached) return;
      final alvo = recolhida ? _min : _max;
      if ((_painel.size - alvo).abs() > .001) _painel.jumpTo(alvo);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cor = context.cores.surfaceCard;
    final claro = cor.computeLuminance() > .5;
    final borda = MediaQuery.viewPaddingOf(context);
    final tamanho = MediaQuery.sizeOf(context);
    final barra = borda.top;
    final h = tamanho.height;
    final fica = widget.fixo != null;
    final fixo = fica ? _altoDoFixo : 0.0;
    final topo = _altoDoTopo == null || fixo == null
        ? null
        : fixo + _altoDoTopo!;
    _max = fica
        ? 1 - (barra + 16 + (fixo ?? 0) + widget.resto) / h
        : 1 - (barra + 4) / h;
    if (topo != null) {
      _min = (1 - (barra + 16 + topo) / h).clamp(.25, _max - .05);
    }
    return AnimatedBuilder(
      animation: _andou,
      builder: (context, folha) {
        final t = _t;
        return AnnotatedRegion(
          value: t > .85 && claro && !fica
              ? SystemUiOverlayStyle.dark
              : SystemUiOverlayStyle.light,
          child: Stack(
            children: [
              if (Passagem.de(context) == null)
                const Positioned.fill(child: FundoNoir()),
              Positioned(
                top: barra + 16 - (fica ? 0 : 40 * t),
                left: 0,
                right: 0,
                child: PassaTopo(
                  child: Opacity(
                    opacity: fica ? 1 : (1 - t * 1.6).clamp(0.0, 1.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (fica)
                          Mede(
                            aoMedir: (s) => _mediu(s.height, fixo: true),
                            child: widget.fixo,
                          ),
                        Mede(
                          aoMedir: (s) => _mediu(s.height),
                          child: AnimatedSize(
                            duration: Movimento.tempo(context, Tempos.troca),
                            curve: Curvas.entra,
                            alignment: Alignment.topCenter,
                            child: widget.topo,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (!fica)
                Positioned.fill(
                  child: IgnorePointer(
                    child: PassaTopo(
                      child: ColoredBox(
                        color: cor.withValues(
                          alpha: ((t - .6) / .4).clamp(0.0, 1.0),
                        ),
                      ),
                    ),
                  ),
                ),
              ?folha,
            ],
          ),
        );
      },
      child: topo == null
          ? null
          : FolhaDeMola(
              painel: _painel,
              min: _min,
              max: _max,
              child: DraggableScrollableSheet(
                controller: _painel,
                initialChildSize: _min,
                minChildSize: _min,
                maxChildSize: _max,
                snap: true,
                snapAnimationDuration: Tempos.troca,
                builder: (context, rolagem) => PassaFolha(
                  cor: cor,
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: ShapeDecoration(
                      color: cor,
                      shape: Cantos.painel,
                    ),
                    child: PassaConteudo(
                      child: CustomScrollView(
                        controller: rolagem,
                        physics: const ClampingScrollPhysics(),
                        slivers: [
                          PinnedHeaderSliver(
                            child: SomeAtras(
                              altura: widget.titulo == null ? 0 : 8,
                              cor: cor,
                              child: Column(
                                children: [
                                  const SizedBox(height: 14),
                                  const Alca(),
                                  const SizedBox(height: 12),
                                  ?widget.titulo,
                                ],
                              ),
                            ),
                          ),
                          ...widget.slivers,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

/// Avisa a altura do topo: a folha começa onde ele acaba.
class Mede extends SingleChildRenderObjectWidget {
  const Mede({super.key, required this.aoMedir, super.child});
  final ValueChanged<Size> aoMedir;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMede(aoMedir);

  @override
  void updateRenderObject(BuildContext context, _RenderMede r) =>
      r.aoMedir = aoMedir;
}

class _RenderMede extends RenderProxyBox {
  _RenderMede(this.aoMedir);
  ValueChanged<Size> aoMedir;
  Size? _antes;

  @override
  void performLayout() {
    super.performLayout();
    if (size == _antes) return;
    _antes = size;
    WidgetsBinding.instance.addPostFrameCallback((_) => aoMedir(size));
  }
}

/// Fundo do cabeçalho preso no alto de uma lista. O que rola por trás dele
/// some aos poucos, um pouco antes de chegar, e nada aparece acima. Parado no
/// começo da lista, o esfumado não existe.
class SomeAtras extends StatelessWidget {
  const SomeAtras({
    super.key,
    required this.cor,
    required this.altura,
    required this.child,
  });

  /// A caixa de busca, no fim do cabeçalho.
  static const busca = 48.0;
  final Color cor;

  /// O pedaço do fim do cabeçalho que já deixa ver a lista. Zero é fundo cheio.
  final double altura;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _Some(cor, altura, Scrollable.maybeOf(context)?.position),
    child: child,
  );
}

class _Some extends CustomPainter {
  _Some(this.cor, this.altura, this.rolagem) : super(repaint: rolagem);
  final Color cor;
  final double altura;
  final ScrollPosition? rolagem;

  /// Quanto desce além do cabeçalho, e quanto rolar até aparecer por inteiro.
  static const _sobra = 40.0, _curso = 32.0;

  @override
  void paint(Canvas canvas, Size size) {
    final cheio = max(0.0, size.height - altura);
    canvas.drawRect(
      Rect.fromLTRB(0, 0, size.width, cheio),
      Paint()..color = cor,
    );
    if (altura <= 0) return;
    final r = rolagem;
    final quanto = r == null || !r.hasPixels
        ? 0.0
        : (r.pixels / _curso).clamp(0.0, 1.0);
    if (quanto == 0) return;
    final fim = Rect.fromLTRB(0, cheio, size.width, size.height + _sobra);
    final borda = altura / fim.height;
    canvas.drawRect(
      fim,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            cor,
            cor.withValues(alpha: .9 * quanto),
            cor.withValues(alpha: .45 * quanto),
            cor.withValues(alpha: 0),
          ],
          stops: [0, borda, borda + (1 - borda) * .45, 1],
        ).createShader(fim),
    );
  }

  @override
  bool shouldRepaint(_Some o) =>
      o.cor != cor || o.altura != altura || o.rolagem != rolagem;
}
