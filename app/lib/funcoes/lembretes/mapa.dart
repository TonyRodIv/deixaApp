import 'package:flutter/widgets.dart';

import '../../base/cantos/cantos.dart';
import '../../base/tema/tema.dart';

/// Mapa desenhado do design. É ilustração: a rota de verdade abre no app de
/// mapas.
class MapaDesenhado extends StatelessWidget {
  const MapaDesenhado({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      height: 136,
      clipBehavior: Clip.antiAlias,
      decoration: ShapeDecoration(
        color: context.cores.surfaceContainer,
        shape: Cantos.todos(Raios.xl),
      ),
      child: CustomPaint(
        size: Size.infinite,
        painter: _Ruas(
          context.cores.surfaceContainerHigh,
          context.cores.surfaceCard.computeLuminance() > .5
              ? Color.lerp(Paleta.green200, Paleta.neutral300, .3)!
              : Paleta.green900,
        ),
      ),
    ),
  );
}

class _Ruas extends CustomPainter {
  _Ruas(this.quadra, this.parque);
  final Color quadra;
  final Color parque;

  @override
  void paint(Canvas canvas, Size s) {
    final e = s.width / 392;
    Path forma(List<double> p) {
      final c = Path()..moveTo(p[0] * e, p[1]);
      for (var i = 2; i < p.length; i += 2) {
        c.lineTo(p[i] * e, p[i + 1]);
      }
      return c..close();
    }

    final q = Paint()..color = quadra;
    canvas
      ..drawPath(
        forma([0, 0, 118, 0, 70, 136, 0, 136]),
        Paint()..color = parque,
      )
      ..drawPath(forma([160, 0, 256, 0, 242, 40, 146, 40]), q)
      ..drawPath(forma([268, 0, 392, 0, 392, 40, 254, 40]), q)
      ..drawPath(forma([140, 60, 235, 60, 208, 136, 113, 136]), q)
      ..drawPath(forma([247, 60, 316, 60, 289, 136, 220, 136]), q)
      ..drawPath(forma([340, 60, 392, 60, 392, 136, 313, 136]), q);
    final centro = Offset(232 * e, 66);
    canvas
      ..drawCircle(
        centro,
        26,
        Paint()..color = Paleta.orange400.withValues(alpha: .35),
      )
      ..drawCircle(centro, 14, Paint()..color = Paleta.orange400)
      ..drawCircle(centro, 5, Paint()..color = Paleta.neutral950);
  }

  @override
  bool shouldRepaint(_Ruas o) => o.quadra != quadra || o.parque != parque;
}
