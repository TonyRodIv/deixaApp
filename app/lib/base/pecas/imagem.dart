import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../dados/repositorio.dart';
import '../cantos/cantos.dart';
import '../icones/icone_duotone.dart';
import '../tema/tema.dart';

/// Altura da capa no topo da nota.
double altoDaCapa(BuildContext c) => min(356, MediaQuery.sizeOf(c).width * .81);

/// Foto guardada no app. Lê só o tamanho que vai aparecer.
class Foto extends StatelessWidget {
  const Foto(
    this.nome, {
    super.key,
    this.raio = Raios.xl,
    this.largura,
    this.altura,
    this.forma,
    this.ajuste = BoxFit.cover,
  });

  final String nome;
  final double raio;
  final double? largura;
  final double? altura;
  final ShapeBorder? forma;
  final BoxFit ajuste;

  /// Já do tamanho certo, pra poder carregar antes de aparecer.
  static ImageProvider imagem(BuildContext c, String nome, double largura) =>
      ResizeImage(
        FileImage(Fotos.arquivo(nome)),
        width: (largura.clamp(1, 1200) * MediaQuery.devicePixelRatioOf(c))
            .round(),
        policy: ResizeImagePolicy.fit,
      );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      return ClipPath(
        clipper: ShapeBorderClipper(shape: forma ?? Cantos.todos(raio)),
        child: Image(
          image: imagem(context, nome, largura ?? c.maxWidth),
          width: largura ?? c.maxWidth,
          height: altura,
          fit: ajuste,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => Container(
            width: largura,
            height: altura ?? 120,
            color: context.cores.surfaceContainerHigh,
          ),
        ),
      );
    },
  );
}

/// Foto da pessoa. Sem foto, o ícone de pessoa.
class Avatar extends StatelessWidget {
  const Avatar(this.foto, {super.key, this.tamanho = 48});
  final String foto;
  final double tamanho;

  /// Já do tamanho certo, pra poder carregar antes de aparecer.
  static ImageProvider imagem(BuildContext c, String foto, [double t = 48]) =>
      ResizeImage(
        FileImage(Fotos.arquivo(foto)),
        width: (t * MediaQuery.devicePixelRatioOf(c)).round(),
      );

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final vazio = Container(
      width: tamanho,
      height: tamanho,
      color: c.surfaceContainerHigh,
      alignment: Alignment.center,
      child: FractionallySizedBox(
        widthFactor: .6,
        child: FittedBox(
          child: IconeDuotone(Duotone.pessoal, cor: c.textPrimary),
        ),
      ),
    );
    return ClipOval(
      child: foto.isEmpty
          ? vazio
          : Image(
              image: imagem(context, foto, tamanho),
              width: tamanho,
              height: tamanho,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => vazio,
            ),
    );
  }
}
