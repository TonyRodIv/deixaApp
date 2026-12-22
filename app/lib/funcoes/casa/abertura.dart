import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../base/tema/tema.dart';

/// O nome com o ícone, no mesmo tamanho e lugar da abertura do Android. Assim
/// ninguém vê a troca de um pro outro.
class Abertura extends StatelessWidget {
  const Abertura({super.key});
  static const logo = 'assets/marca/logo_no_escuro.svg';

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Paleta.neutral950,
    child: Center(
      child: SvgPicture.asset(logo, width: 156, semanticsLabel: 'Deixa'),
    ),
  );
}
