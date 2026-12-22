import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../movimento.dart';
import '../tema/tema.dart';

/// Fundo de tudo que fica sobre foto: preto a 40% com desfoque. Na economia
/// de bateria fica só o preto, um pouco mais forte. Enquanto a tela anda
/// também não há desfoque, que é o que mais pesa num quadro.
class Vidro extends StatelessWidget {
  const Vidro({
    super.key,
    required this.forma,
    required this.child,
    this.se = true,
  });
  final ShapeBorder forma;
  final Widget child;
  final bool se;

  static Color cor([bool forte = false]) =>
      Paleta.neutral950.withValues(alpha: forte ? .6 : .4);

  @override
  Widget build(BuildContext context) {
    if (!se) return child;
    final rota = ModalRoute.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([
        Movimento.poucaBateria,
        rota?.animation,
        rota?.secondaryAnimation,
      ]),
      builder: (_, _) => _vidro(
        Movimento.economia,
        (rota?.animation?.isAnimating ?? false) ||
            (rota?.secondaryAnimation?.isAnimating ?? false),
      ),
    );
  }

  Widget _vidro(bool simples, bool andando) {
    final fundo = DecoratedBox(
      decoration: ShapeDecoration(color: cor(simples), shape: forma),
      child: child,
    );
    if (simples) return fundo;
    // Continua na árvore: tirar e pôr recriaria os botões de dentro.
    return ClipPath(
      clipper: ShapeBorderClipper(shape: forma),
      child: BackdropFilter(
        enabled: !andando,
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: fundo,
      ),
    );
  }
}
