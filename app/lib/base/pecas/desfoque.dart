import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../movimento.dart';

/// O fim da tela desfoca e clareia (ou escurece) aos poucos, atrás da barra.
/// É um blur só, forte embaixo e zero em cima, feito num shader.
///
/// Com blur, o fundo para em 90%: dá pra sentir a lista passando. Na economia
/// de bateria e onde o shader não roda, fica só o esfumado, e aí ele fecha.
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

  Widget _esfumado(List<double> alfas, List<double> onde) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [for (final a in alfas) widget.cor.withValues(alpha: a)],
        stops: onde,
      ),
    ),
    child: const SizedBox.expand(),
  );

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: Movimento.poucaBateria,
    builder: (context, pouca, _) {
      final s = _shader;
      if (pouca || s == null) return _esfumado(const [0, 1], const [0, .45]);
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
              child: _esfumado(const [0, .5, .8, .9], const [0, .35, .7, 1]),
            ),
          );
        },
      );
    },
  );
}
