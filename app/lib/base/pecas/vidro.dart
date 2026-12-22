import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../movimento.dart';
import '../tema/tema.dart';

/// Fundo de tudo que fica sobre foto: preto a 40% com desfoque. Na economia
/// de bateria fica só o preto, um pouco mais forte.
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
    return ValueListenableBuilder(
      valueListenable: Movimento.poucaBateria,
      builder: (_, simples, _) => _vidro(simples),
    );
  }

  Widget _vidro(bool simples) {
    final fundo = DecoratedBox(
      decoration: ShapeDecoration(color: cor(simples), shape: forma),
      child: child,
    );
    if (simples) return fundo;
    return ClipPath(
      clipper: ShapeBorderClipper(shape: forma),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: fundo,
      ),
    );
  }
}
