import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import 'cantos/cantos.dart';
import 'janela.dart';
import 'movimento.dart';
import 'tema/tema.dart';

/// De onde a tela vem. Se veio de baixo, volta pra baixo.
enum Chegada {
  painelAlto,
  painelBaixo,
  lado,
  fade,
  cresce,

  /// A própria tela desenha a chegada, a partir da folha de onde veio.
  folha,

  /// Dentro do painel da direita, em tela grande.
  aoLado,
}

/// Rota do app. A tela de trás encolhe quando sobe um painel alto.
class RotaDeixa<T> extends PageRoute<T> {
  RotaDeixa(
    this.chegada,
    this.construtor, {
    this.origem,
    this.raioDaOrigem = 24,
    this.subiu,
    String? nome,
  }) : super(settings: RouteSettings(name: nome));

  final Chegada chegada;
  final WidgetBuilder construtor;

  /// Onde estava o card que vira a tela.
  final Rect? origem;
  final double raioDaOrigem;

  /// Painel baixo que cresce até virar alto, de 0 a 1. A tela de trás encolhe
  /// na mesma medida.
  final ValueNotifier<double>? subiu;

  /// Cor da tela que cresce, quando ela não é a do tema.
  Color? folha;
  RotaDeixa<dynamic>? _seguinte;
  Chegada? get _proxima => _seguinte?.chegada;
  bool _reduzido = false;

  /// Passa um pouco do ponto e volta. Em tela grande a chegada é outra.
  bool _balanca = false;
  final _retrato = GlobalKey();

  /// Com pouca bateria o painel sobe reto e rápido, a tela de trás não encolhe,
  /// e as outras telas só aparecem num fade.
  bool get _simples => Movimento.economia;
  bool get _soFade =>
      _simples &&
      (chegada == Chegada.lado ||
          chegada == Chegada.cresce ||
          chegada == Chegada.folha ||
          chegada == Chegada.aoLado);

  static RotaDeixa<dynamic>? de(BuildContext c) {
    final r = ModalRoute.of(c);
    return r is RotaDeixa ? r : null;
  }

  /// Quanto a tela de trás desce: a faixa que aparece acima do painel.
  static double topoDoPainel(BuildContext c) =>
      MediaQuery.viewPaddingOf(c).top + 16;

  @override
  bool get opaque =>
      chegada != Chegada.painelAlto && chegada != Chegada.painelBaixo;
  @override
  bool get maintainState => true;
  @override
  Color? get barrierColor => null;
  @override
  String? get barrierLabel => null;
  @override
  Duration get transitionDuration => _reduzido || _soFade
      ? Tempos.concluir
      : chegada == Chegada.folha
      ? Tempos.chegada
      : chegada == Chegada.aoLado
      ? Tempos.troca
      : Tempos.tela;
  @override
  Duration get reverseTransitionDuration =>
      _reduzido || _soFade || chegada == Chegada.aoLado
      ? Tempos.concluir
      : Tempos.passo;

  @override
  Simulation? createSimulation({required bool forward}) {
    if (_reduzido ||
        _soFade ||
        chegada == Chegada.fade ||
        chegada == Chegada.folha ||
        chegada == Chegada.aoLado) {
      return null;
    }
    return SpringSimulation(
      _simples
          ? Molas.rapida
          : _balanca
          ? Molas.painel
          : Molas.lado,
      controller?.value ?? (forward ? 0 : 1),
      forward ? 1 : 0,
      0,
      snapToEnd: true,
    );
  }

  @override
  void install() {
    final c = navigator?.context;
    if (c != null) {
      _reduzido = Movimento.parado(c);
      _balanca =
          !_reduzido &&
          !_simples &&
          !ehTablet(c) &&
          (chegada == Chegada.painelAlto ||
              chegada == Chegada.painelBaixo ||
              chegada == Chegada.cresce);
    }
    super.install();
  }

  /// O limite normal é 1, e a mola bateria nele em vez de passar.
  @override
  AnimationController createAnimationController() => _balanca
      ? AnimationController(
          vsync: navigator!,
          upperBound: 1.1,
          debugLabel: debugLabel,
        )
      : super.createAnimationController();

  @override
  void didChangeNext(Route<dynamic>? next) {
    if (next is RotaDeixa) _seguinte = next;
    super.didChangeNext(next);
  }

  /// Aberta por inteiro, sem estar chegando nem saindo.
  bool get aberta => controller!.value >= 1;

  /// O dedo segura o painel: a posição dele é a posição da rota.
  void arrasta(double fracao) {
    controller!.value = (controller!.value - fracao).clamp(0, 1);
  }

  /// O dedo desceu e devolveu: o painel está no lugar, mas ainda conta como
  /// chegando.
  void assenta() {
    if (aberta && !controller!.isCompleted) solta(0);
  }

  /// Fecha se desceu até [passa], ou com um puxão mais rápido que [puxao] que
  /// tenha descido pelo menos [minimo].
  void solta(
    double velocidade, {
    double puxao = 1.2,
    double minimo = 0,
    double passa = .67,
  }) {
    final v = controller!.value;
    if (controller!.isCompleted && velocidade <= 0) return;
    if ((velocidade > puxao && v <= 1 - minimo) ||
        (v < passa && velocidade > -.6)) {
      navigator!.pop();
      if (!_reduzido && controller!.isAnimating) {
        controller!.animateBackWith(
          SpringSimulation(Molas.lado, v, 0, -velocidade, snapToEnd: true),
        );
      }
    } else {
      controller!.animateWith(
        SpringSimulation(
          _balanca ? Molas.painel : Molas.lado,
          v,
          1,
          -velocidade,
          snapToEnd: true,
        ),
      );
    }
  }

  @override
  Widget buildPage(BuildContext c, Animation<double> a, Animation<double> b) =>
      construtor(c);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> a,
    Animation<double> b,
    Widget child,
  ) {
    final tela = _atras(context, b, child);
    if (_reduzido ||
        chegada == Chegada.fade ||
        _soFade && chegada != Chegada.folha) {
      return FadeTransition(opacity: a, child: tela);
    }
    return switch (chegada) {
      Chegada.aoLado => _aoLado(a, tela),
      // Vira um quadro no meio da tela, que se anima sozinho.
      Chegada.painelAlto when telaGrande(context) => tela,
      Chegada.cresce when _simples => SlideTransition(
        position: a.drive(Tween(begin: const Offset(1, 0), end: Offset.zero)),
        child: tela,
      ),
      Chegada.lado => SlideTransition(
        position: a.drive(Tween(begin: const Offset(1, 0), end: Offset.zero)),
        child: tela,
      ),
      Chegada.painelAlto => SlideTransition(
        position: a.drive(Tween(begin: const Offset(0, 1), end: Offset.zero)),
        child: SobraEmbaixo(child: tela),
      ),
      Chegada.cresce => _cresce(context, a, tela),
      Chegada.painelBaixo || Chegada.fade || Chegada.folha => tela,
    };
  }

  /// Só fade e um deslize curto: o texto não é medido de novo no caminho.
  Widget _aoLado(Animation<double> a, Widget child) {
    final v = a.drive(CurveTween(curve: Curvas.entra));
    return FadeTransition(
      opacity: v,
      child: SlideTransition(
        position: v.drive(Tween(begin: const Offset(.04, 0), end: Offset.zero)),
        child: child,
      ),
    );
  }

  /// O card aumenta até ocupar a tela, e o conteúdo entra por cima dele.
  Widget _cresce(BuildContext context, Animation<double> a, Widget child) {
    final cheia = Offset.zero & MediaQuery.sizeOf(context);
    final de = origem ?? cheia;
    return AnimatedBuilder(
      animation: a,
      child: child,
      builder: (context, child) {
        if (a.isCompleted) return child!;
        final t = a.value.clamp(0.0, 1.0);
        final r = Rect.lerp(de, cheia, a.value)!;
        return Stack(
          children: [
            Positioned.fromRect(
              rect: r,
              child: Opacity(
                opacity: (t * 6).clamp(0, 1),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    raioDaOrigem * (1 - t) + 2,
                  ),
                  child: ColoredBox(
                    color: folha ?? context.cores.surfaceCard,
                    child: OverflowBox(
                      alignment: Alignment.topCenter,
                      minWidth: cheia.width,
                      maxWidth: cheia.width,
                      minHeight: cheia.height,
                      maxHeight: cheia.height,
                      child: Transform.scale(
                        scale: r.width / cheia.width,
                        alignment: Alignment.topCenter,
                        // A folha some por cima do conteúdo: dá o mesmo fade
                        // sem criar outra camada transparente.
                        child: DecoratedBox(
                          position: DecorationPosition.foreground,
                          decoration: BoxDecoration(
                            color: (folha ?? context.cores.surfaceCard)
                                .withValues(
                                  alpha: 1 - ((t - .15) / .5).clamp(0, 1),
                                ),
                          ),
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// A tela de trás a 90%, 12 acima do painel, sobre preto.
  Widget _atras(BuildContext context, Animation<double> b, Widget child) {
    final topo = topoDoPainel(context);
    return AnimatedBuilder(
      animation: b,
      child: _Retrato(key: _retrato, anima: b, child: child),
      builder: (context, child) {
        if (b.isDismissed || _proxima == null || telaGrande(context)) {
          return child!;
        }
        final t = b.value;
        switch (_proxima!) {
          case Chegada.painelAlto:
            return _encolhe(context, t, topo, child!);
          case Chegada.painelBaixo when _seguinte!.subiu != null:
            return ValueListenableBuilder(
              valueListenable: _seguinte!.subiu!,
              child: child,
              builder: (context, s, child) =>
                  _encolhe(context, s * t, topo, child!),
            );
          case Chegada.lado when _simples:
            return child!;
          case Chegada.lado:
            return FractionalTranslation(
              translation: Offset(-.25 * t, 0),
              child: child,
            );
          case Chegada.painelBaixo ||
              Chegada.fade ||
              Chegada.cresce ||
              Chegada.folha ||
              Chegada.aoLado:
            return child!;
        }
      },
    );
  }

  Widget _encolhe(BuildContext context, double t, double topo, Widget child) {
    if (_reduzido || _simples) {
      return DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          color: Paleta.neutral950.withValues(alpha: .6 * t),
        ),
        child: child,
      );
    }
    final jaPainel = chegada == Chegada.painelAlto;
    return ColoredBox(
      color: context.cores.bgAtras.withValues(alpha: jaPainel ? 0 : 1),
      child: Transform.translate(
        offset: Offset(0, (jaPainel ? 0 : topo - 12) * t),
        child: Transform.scale(
          scale: 1 - .1 * t,
          alignment: Alignment.topCenter,
          // Escurece junto: sem isso, a de trás parece a da frente.
          child: jaPainel
              ? ColorFiltered(
                  colorFilter: ColorFilter.mode(
                    Paleta.neutral950.withValues(alpha: .38 * t),
                    BlendMode.srcATop,
                  ),
                  child: child,
                )
              : ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(Cantos.raioPainel * t),
                  ),
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      color: Paleta.neutral950.withValues(alpha: .38 * t),
                    ),
                    child: child,
                  ),
                ),
        ),
      ),
    );
  }
}

/// Um pedaço da folha abaixo do fim da tela. Aparece quando a mola passa do
/// ponto: sem ele, dava pra ver a tela de trás por baixo do painel.
class SobraEmbaixo extends StatelessWidget {
  const SobraEmbaixo({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    clipBehavior: Clip.none,
    children: [
      child,
      Positioned(
        left: 0,
        right: 0,
        bottom: -48,
        height: 49,
        child: ColoredBox(color: context.cores.surfaceCard),
      ),
    ],
  );
}

/// A tela de trás vira uma imagem só enquanto a da frente anda. Ela não muda
/// nesse tempo, então não precisa ser desenhada de novo a cada quadro.
class _Retrato extends StatefulWidget {
  const _Retrato({super.key, required this.anima, required this.child});
  final Animation<double> anima;
  final Widget child;

  @override
  State<_Retrato> createState() => _RetratoState();
}

class _RetratoState extends State<_Retrato> {
  final _controle = SnapshotController();

  void _mudou([AnimationStatus? _]) =>
      _controle.allowSnapshotting = widget.anima.isAnimating;

  @override
  void initState() {
    super.initState();
    widget.anima.addStatusListener(_mudou);
    _mudou();
  }

  @override
  void didUpdateWidget(_Retrato antes) {
    super.didUpdateWidget(antes);
    if (antes.anima == widget.anima) return;
    antes.anima.removeStatusListener(_mudou);
    widget.anima.addStatusListener(_mudou);
    _mudou();
  }

  @override
  void dispose() {
    widget.anima.removeStatusListener(_mudou);
    _controle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SnapshotWidget(controller: _controle, child: widget.child);
}

/// Lugar do widget na tela, pra transição sair dele.
Rect? lugarNaTela(BuildContext c) {
  final b = c.findRenderObject();
  return b is RenderBox && b.hasSize
      ? b.localToGlobal(Offset.zero) & b.size
      : null;
}

Future<T?> abre<T>(
  BuildContext c,
  Chegada chegada,
  WidgetBuilder tela, {
  Rect? origem,

  /// O que a tela mostra, como `nota:id`. Marca o item na lista do lado e não
  /// deixa abrir o mesmo duas vezes.
  String? nome,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  final lado = painelDireito.currentState;
  if (lado != null && _cabeAoLado(chegada)) {
    final rota = RotaDeixa<T>(Chegada.aoLado, tela, nome: nome);
    if (Navigator.maybeOf(c) == lado) return lado.push(rota);
    // De cima de um quadro, continua por cima dele.
    if (ModalRoute.of(c)?.isFirst ?? true) {
      String? aberta;
      lado.popUntil((r) {
        aberta = r.settings.name;
        return true;
      });
      if (nome != null && aberta == nome) return Future.value();
      return lado.pushAndRemoveUntil(rota, (r) => r.isFirst);
    }
  }
  return Navigator.of(
    c,
    rootNavigator: true,
  ).push(RotaDeixa<T>(chegada, tela, origem: origem, nome: nome));
}

bool _cabeAoLado(Chegada c) =>
    c == Chegada.painelAlto || c == Chegada.lado || c == Chegada.cresce;
