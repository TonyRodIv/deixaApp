import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/widgets.dart';

/// Cantos com a curva contínua do iOS, 60% de suavização como no Figma.
abstract final class Cantos {
  static const suavizacao = 0.6;

  /// Topo do painel, a única exceção ao limite de 32.
  static const double raioPainel = 42;

  static SmoothRadius _r(double raio) =>
      SmoothRadius(cornerRadius: raio, cornerSmoothing: suavizacao);

  static SmoothRectangleBorder todos(
    double raio, {
    BorderSide borda = BorderSide.none,
  }) => SmoothRectangleBorder(
    borderRadius: SmoothBorderRadius.all(_r(raio)),
    side: borda,
  );

  /// Pontas de um grupo conectado: por fora 18, por dentro 8.
  static SmoothRectangleBorder lados({
    required double esquerda,
    required double direita,
  }) => SmoothRectangleBorder(
    borderRadius: SmoothBorderRadius.only(
      topLeft: _r(esquerda),
      bottomLeft: _r(esquerda),
      topRight: _r(direita),
      bottomRight: _r(direita),
    ),
  );

  /// Linhas de um grupo conectado vertical.
  static SmoothRectangleBorder pilha({
    required double cima,
    required double baixo,
  }) => SmoothRectangleBorder(
    borderRadius: SmoothBorderRadius.only(
      topLeft: _r(cima),
      topRight: _r(cima),
      bottomLeft: _r(baixo),
      bottomRight: _r(baixo),
    ),
  );

  static SmoothRectangleBorder cada(
    double cimaEsquerda,
    double cimaDireita,
    double baixoEsquerda,
    double baixoDireita,
  ) => SmoothRectangleBorder(
    borderRadius: SmoothBorderRadius.only(
      topLeft: _r(cimaEsquerda),
      topRight: _r(cimaDireita),
      bottomLeft: _r(baixoEsquerda),
      bottomRight: _r(baixoDireita),
    ),
  );

  static final painel = SmoothRectangleBorder(
    borderRadius: SmoothBorderRadius.only(
      topLeft: _r(raioPainel),
      topRight: _r(raioPainel),
    ),
  );
}
