import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import '../cantos/cantos.dart';
import '../movimento.dart';
import '../tema/tema.dart';

/// Abre um menu que cresce a partir do botão em [de] e volta pra ele. Sem
/// espaço embaixo, abre pra cima. Tocar fora ou voltar fecha.
Future<T?> abreMenu<T>(
  BuildContext context, {
  required Rect de,
  required String nome,
  required WidgetBuilder conteudo,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return Navigator.of(context).push(_RotaMenu<T>(de, nome, conteudo));
}

class _RotaMenu<T> extends PopupRoute<T> {
  _RotaMenu(this.de, this.nome, this.conteudo);
  final Rect de;
  final String nome;
  final WidgetBuilder conteudo;
  bool _parado = false;

  @override
  Color? get barrierColor => null;
  @override
  bool get barrierDismissible => true;
  @override
  String get barrierLabel => 'Fechar';
  @override
  Duration get transitionDuration => Tempos.concluir;

  @override
  void install() {
    if (navigator?.context case final c?) _parado = Movimento.parado(c);
    super.install();
  }

  @override
  Simulation? createSimulation({required bool forward}) => _parado
      ? null
      : SpringSimulation(
          Molas.forma,
          controller?.value ?? (forward ? 0 : 1),
          forward ? 1 : 0,
          0,
          snapToEnd: true,
        );

  @override
  Widget buildPage(BuildContext c, Animation<double> a, Animation<double> b) {
    final tela = MediaQuery.sizeOf(c), borda = MediaQuery.viewPaddingOf(c);
    final alto = de.bottom + 8;
    // Pra cima só no fim da tela, e pra direita quando cabe.
    final sobe = tela.height - alto - borda.bottom < 220 && de.top > 220;
    final praDireita = de.left + MenuSuspenso.largura <= tela.width - 8;
    final canto = Alignment(praDireita ? -1 : 1, sobe ? 1 : -1);
    return Stack(
      children: [
        Positioned(
          top: sobe ? null : alto,
          bottom: sobe ? tela.height - de.top + 8 : null,
          left: praDireita ? de.left.clamp(8, tela.width) : null,
          right: praDireita
              ? null
              : (tela.width - de.right).clamp(8, tela.width),
          width: MenuSuspenso.largura,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: sobe
                  ? de.top - borda.top - 16
                  : tela.height - alto - borda.bottom - 16,
            ),
            child: Semantics(
              scopesRoute: true,
              namesRoute: true,
              explicitChildNodes: true,
              label: nome,
              child: _anda(a, canto, MenuSuspenso(child: conteudo(c))),
            ),
          ),
        ),
      ],
    );
  }

  Widget _anda(Animation<double> a, Alignment canto, Widget menu) =>
      FadeTransition(
        opacity: _parado
            ? a
            : a.drive(CurveTween(curve: const Interval(0, .4))),
        child: _parado
            ? menu
            : ScaleTransition(
                alignment: canto,
                // Começa do tamanho do botão.
                scale: a.drive(
                  Tween(begin: de.width / MenuSuspenso.largura, end: 1),
                ),
                child: menu,
              ),
      );
}

/// A caixa do menu. Também serve de prévia, fora da rota.
class MenuSuspenso extends StatelessWidget {
  const MenuSuspenso({super.key, required this.child});
  final Widget child;
  static const double largura = 264;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Container(
      width: largura,
      decoration: ShapeDecoration(
        color: c.surfaceCard,
        shape: Cantos.todos(Raios.xl, borda: BorderSide(color: c.borderSubtle)),
        shadows: [
          if (!Movimento.economia)
            BoxShadow(
              color: Paleta.neutral950.withValues(alpha: .12),
              blurRadius: 32,
              offset: const Offset(0, 12),
            ),
        ],
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: Cantos.todos(Raios.xl)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(8),
          child: child,
        ),
      ),
    );
  }
}
