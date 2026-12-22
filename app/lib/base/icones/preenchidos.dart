import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Os três ícones preenchidos do app, exportados do Figma.
enum Preenchido {
  concluir(
    '<path d="M7.58333 2.70833H18.4167C19.7096 2.70833 20.9496 3.22195 21.8638 4.13619C22.7781 5.05043 23.2917 6.2904 23.2917 7.58333V18.4167C23.2917 19.7096 22.7781 20.9496 21.8638 21.8638C20.9496 22.7781 19.7096 23.2917 18.4167 23.2917H7.58333C6.2904 23.2917 5.05043 22.7781 4.13619 21.8638C3.22195 20.9496 2.70833 19.7096 2.70833 18.4167V7.58333C2.70833 6.2904 3.22195 5.05043 4.13619 4.13619C5.05043 3.22195 6.2904 2.70833 7.58333 2.70833Z" fill="{cor}"/>'
    '<path d="M8.44979 13.3252L11.5915 16.4669L17.6581 9.96688" stroke-width="2.81667" stroke-linecap="round" stroke-linejoin="round" stroke="{furo}"/>',
  ),
  editar(
    '<path d="M16.5748 3.68315C17.1225 3.14067 17.8622 2.83634 18.6331 2.83634C19.404 2.83634 20.1437 3.14067 20.6914 3.68315L22.3164 5.30815C22.8589 5.85587 23.1632 6.59559 23.1632 7.36648C23.1632 8.13738 22.8589 8.8771 22.3164 9.42482L10.5081 21.2332C10.1551 21.6037 9.70437 21.8666 9.2081 21.9915L4.76643 23.0748C4.51193 23.139 4.24513 23.1361 3.9921 23.0663C3.73907 22.9966 3.50848 22.8623 3.32288 22.6767C3.13729 22.4911 3.00303 22.2605 2.93325 22.0075C2.86346 21.7545 2.86054 21.4876 2.92476 21.2332L4.0081 16.7915C4.13298 16.2952 4.39591 15.8445 4.76643 15.4915L16.5748 3.68315Z" fill="{cor}"/>'
    '<path d="M13.7585 6.5L19.5002 12.2417" stroke-width="1.84167" stroke-linecap="round" stroke-linejoin="round" stroke="{furo}"/>',
  ),
  excluir(
    '<path d="M9.64156 3.575C9.7911 3.17387 10.0561 2.82603 10.4032 2.57538C10.7502 2.32473 11.1638 2.18251 11.5916 2.16667H14.4082C14.836 2.18251 15.2496 2.32473 15.5966 2.57538C15.9437 2.82603 16.2087 3.17387 16.3582 3.575L16.7916 4.76667H21.1249C21.5128 4.76667 21.8848 4.92075 22.159 5.19502C22.4333 5.4693 22.5874 5.84129 22.5874 6.22917C22.5874 6.61705 22.4333 6.98904 22.159 7.26331C21.8848 7.53758 21.5128 7.69167 21.1249 7.69167H4.87489C4.48702 7.69167 4.11502 7.53758 3.84075 7.26331C3.56648 6.98904 3.41239 6.61705 3.41239 6.22917C3.41239 5.84129 3.56648 5.4693 3.84075 5.19502C4.11502 4.92075 4.48702 4.76667 4.87489 4.76667H9.20823L9.64156 3.575Z" fill="{cor}"/>'
    '<path d="M5.63354 9.31677H20.3669L19.5002 20.1501C19.4186 21.0984 18.9834 21.9813 18.281 22.6235C17.5786 23.2657 16.6603 23.6203 15.7085 23.6168H10.2919C9.34012 23.6203 8.42186 23.2657 7.71943 22.6235C7.017 21.9813 6.58179 21.0984 6.50021 20.1501L5.63354 9.31677Z" fill="{cor}"/>'
    '<path d="M10.8333 13.2169V19.2835M15.1667 13.2169V19.2835" stroke-width="1.95" stroke-linecap="round" stroke-linejoin="round" stroke="{furo}"/>',
  );

  const Preenchido(this.miolo);
  final String miolo;
}

class IconePreenchido extends StatelessWidget {
  const IconePreenchido(
    this.icone, {
    super.key,
    required this.cor,
    required this.furo,
    this.tamanho = 26,
  });
  final Preenchido icone;
  final Color cor;

  /// A cor do botão, que aparece no recorte do ícone.
  final Color furo;
  final double tamanho;

  static String _hex(Color c) =>
      '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  @override
  Widget build(BuildContext context) => SvgPicture.string(
    '<svg viewBox="0 0 26 26" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '${icone.miolo.replaceAll('{cor}', _hex(cor)).replaceAll('{furo}', _hex(furo))}'
    '</svg>',
    width: tamanho,
    height: tamanho,
    excludeFromSemantics: true,
  );
}

/// Negrito do Lucide, que o pacote não traz.
class IconeNegrito extends StatelessWidget {
  const IconeNegrito({super.key, required this.cor, this.tamanho = 20});
  final Color cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) => SvgPicture.string(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M6 12h9a4 4 0 0 1 0 8H7a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1h7a4 4 0 0 1 0 8" '
    'stroke="${IconePreenchido._hex(cor)}" stroke-width="2.2" '
    'stroke-linecap="round" stroke-linejoin="round"/></svg>',
    width: tamanho,
    height: tamanho,
    excludeFromSemantics: true,
  );
}
