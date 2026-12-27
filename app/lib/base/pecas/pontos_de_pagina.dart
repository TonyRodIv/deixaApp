import 'dart:math';

import 'package:flutter/widgets.dart';

import '../tema/tema.dart';

/// Quantas páginas são e em qual a pessoa está. O ponto da atual é comprido e
/// acompanha o dedo: [pagina] pode ser quebrada, como 0,4.
class PontosDePagina extends StatelessWidget {
  const PontosDePagina({super.key, required this.total, required this.pagina});
  final int total;
  final double pagina;

  static const altura = 6.0;
  static const _comprido = 18.0;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Semantics(
      label: 'Aviso ${pagina.round() + 1} de $total',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 6,
        children: [
          for (var i = 0; i < total; i++)
            _ponto(c, max(0.0, 1 - (pagina - i).abs())),
        ],
      ),
    );
  }

  Widget _ponto(Cores c, double t) => Container(
    width: altura + (_comprido - altura) * t,
    height: altura,
    decoration: BoxDecoration(
      color: Color.lerp(
        c.textSecondary.withValues(alpha: .5),
        c.textPrimary,
        t,
      ),
      borderRadius: BorderRadius.circular(altura / 2),
    ),
  );
}
