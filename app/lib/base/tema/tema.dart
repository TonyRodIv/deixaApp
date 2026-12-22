import 'package:flutter/material.dart';

import 'tokens.g.dart';

export 'tokens.g.dart';

extension CoresDoTema on BuildContext {
  Cores get cores => Theme.of(this).extension<Cores>()!;
}

/// Escala de espaços do design.
abstract final class Espacos {
  static const double x4 = 4;
  static const double x8 = 8;
  static const double x12 = 12;
  static const double x16 = 16;
  static const double x24 = 24;

  /// Margem lateral da tela.
  static const double margem = x24;

  /// Vão entre itens de um grupo conectado.
  static const double grupo = 2;
}

final temaClaro = _tema(Cores.claro, Brightness.light);
final temaNoturno = _tema(Cores.noturno, Brightness.dark);

/// O MaterialApp só carrega os tokens. Os efeitos padrão ficam desligados.
ThemeData _tema(Cores c, Brightness brilho) => ThemeData(
  brightness: brilho,
  extensions: [c],
  fontFamily: Textos.corpoNota.fontFamily,
  scaffoldBackgroundColor: c.bgCanvas,
  canvasColor: c.bgCanvas,
  splashFactory: NoSplash.splashFactory,
  splashColor: Colors.transparent,
  highlightColor: Colors.transparent,
  hoverColor: Colors.transparent,
  colorScheme: ColorScheme(
    brightness: brilho,
    primary: c.accentPrimary,
    onPrimary: c.accentOnPrimary,
    secondary: c.accentPrimary,
    onSecondary: c.accentOnPrimary,
    error: c.feedbackDangerContainer,
    onError: c.feedbackOnDanger,
    surface: c.surfaceCard,
    onSurface: c.textPrimary,
  ),
);
