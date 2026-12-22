import 'package:flutter/widgets.dart';

import '../tema/tema.dart';
import 'duotone.g.dart';
import 'icone_vivo.dart' show PintorParado;

export 'duotone.g.dart';

/// Ícone de duas camadas, na cor e na opacidade do tema.
///
/// Em botão e campo use os Lucide, do `flutter_lucide`. Pílula sobre noir usa
/// duotone, na cor do texto dela.
class IconeDuotone extends StatelessWidget {
  const IconeDuotone(
    this.icone, {
    super.key,
    this.tamanho = 24,
    this.rotulo,
    this.cor,
  });

  final Duotone icone;
  final double tamanho;

  /// Uma cor só nas duas camadas. Sem ela, vale a cor do ícone no tema.
  final Color? cor;

  /// Lido em voz alta. Sem rótulo, o ícone é só enfeite.
  final String? rotulo;

  @override
  Widget build(BuildContext context) {
    // Pintado direto: ler o SVG em segundo plano fazia o ícone chegar atrasado.
    final d = CustomPaint(
      size: Size.square(tamanho),
      painter: PintorParado(icone, context.cores, cor),
    );
    return rotulo == null
        ? ExcludeSemantics(child: d)
        : Semantics(label: rotulo, image: true, child: d);
  }

  static String pinta(Duotone icone, Cores c, [Color? cor]) {
    String hex(Color x) =>
        '#${(x.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    return icone.svg
        .replaceAll('{cor}', hex(cor ?? icone.cor(c)))
        .replaceAll('{cor2}', hex(cor ?? (icone.cor2 ?? icone.cor)(c)))
        .replaceAll('{base}', '${c.opacidadeBase}')
        .replaceAll('{apoio}', '${c.opacidadeApoio}');
  }
}
