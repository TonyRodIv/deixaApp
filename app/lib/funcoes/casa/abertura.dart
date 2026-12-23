import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../base/tema/tema.dart';

/// O nome com o ícone, no mesmo tamanho e lugar da abertura do Android. Assim
/// ninguém vê a troca de um pro outro.
class Abertura extends StatelessWidget {
  const Abertura({super.key});
  static const logo = 'assets/marca/logo_no_escuro.svg';
  static PictureInfo? _desenho;

  /// Lê o logo antes do primeiro quadro. Sem isso, a abertura do Android some
  /// e a tela fica preta até ele carregar.
  static Future<void> prepara() async {
    try {
      _desenho = await vg.loadPicture(const SvgAssetLoader(logo), null);
    } catch (_) {
      // Fica o caminho normal, um instante depois.
    }
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.cores.surfaceNoir,
    child: Center(
      child: switch (_desenho) {
        null => SvgPicture.asset(logo, width: 156, semanticsLabel: 'Deixa'),
        final d => Semantics(
          label: 'Deixa',
          child: CustomPaint(
            size: Size(156, 156 * d.size.height / d.size.width),
            painter: _Logo(d),
          ),
        ),
      },
    ),
  );
}

class _Logo extends CustomPainter {
  const _Logo(this.desenho);
  final PictureInfo desenho;

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..scale(size.width / desenho.size.width)
    ..drawPicture(desenho.picture);

  @override
  bool shouldRepaint(_Logo antes) => antes.desenho != desenho;
}
