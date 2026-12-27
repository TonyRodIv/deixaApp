import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../movimento.dart';

/// O fade de toda ponta de tela. Começa e termina devagar, sem degrau, e
/// chega ao máximo em [subida]: 98% com blur e 100% sem ele.
class Esfumado extends LinearGradient {
  Esfumado({
    required Color cor,
    required double subida,
    bool emCima = false,
    double forca = 1,
    bool comBlur = true,
  }) : super(
         begin: emCima ? Alignment.bottomCenter : Alignment.topCenter,
         end: emCima ? Alignment.topCenter : Alignment.bottomCenter,
         colors: [
           for (var i = 0; i <= _partes; i++)
             cor.withValues(
               alpha: curva(i / _partes) * (comBlur ? .98 : 1) * forca,
             ),
           cor.withValues(alpha: (comBlur ? .98 : 1) * forca),
         ],
         stops: [for (var i = 0; i <= _partes; i++) i / _partes * subida, 1],
       );

  static const _partes = 8;

  /// A do shader é igual: fade e blur crescem juntos.
  static double curva(double t) => t * t * (3 - 2 * t);
}

/// O fim da tela desfoca e clareia (ou escurece) aos poucos, atrás da barra.
/// É um blur só, forte embaixo e zero em cima, feito num shader.
///
/// Na economia de bateria e onde o shader não roda, fica só o esfumado, e aí
/// ele fecha um pouco antes.
class Desfoque extends StatefulWidget {
  const Desfoque({super.key, required this.cor});
  final Color cor;

  static ui.FragmentProgram? _programa;
  static bool get tem => _programa != null;

  /// Nulo onde o shader não roda.
  static ui.FragmentShader? shader() => _programa?.fragmentShader();

  /// Antes do primeiro quadro, pra barra não trocar de fundo com o app aberto.
  static Future<void> prepara() async {
    if (!ui.ImageFilter.isShaderFilterSupported) return;
    try {
      _programa = await ui.FragmentProgram.fromAsset('shaders/desfoque.frag');
    } catch (_) {
      // Fica o esfumado.
    }
  }

  @override
  State<Desfoque> createState() => _DesfoqueState();
}

class _DesfoqueState extends State<Desfoque> {
  static const _forca = 20.0;
  late final _shader = Desfoque.shader();

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  Widget _esfumado({required double subida, bool comBlur = true}) =>
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: Esfumado(cor: widget.cor, subida: subida, comBlur: comBlur),
        ),
        child: const SizedBox.expand(),
      );

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: Movimento.poucaBateria,
    builder: (context, pouca, _) {
      final s = _shader;
      if (pouca || s == null) return _esfumado(subida: .6, comBlur: false);
      final dpr = MediaQuery.devicePixelRatioOf(context);
      return LayoutBuilder(
        builder: (_, l) {
          // 0 e 1 são o tamanho da tela, que o Flutter preenche.
          s
            ..setFloat(2, _forca * dpr)
            ..setFloat(3, l.maxHeight * dpr)
            ..setFloat(4, -1)
            ..setFloat(5, 0);
          return ClipRect(
            child: BackdropFilter(
              filter: ui.ImageFilter.shader(s),
              child: _esfumado(subida: .85),
            ),
          );
        },
      );
    },
  );
}
