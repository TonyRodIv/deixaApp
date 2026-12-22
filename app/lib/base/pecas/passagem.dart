import 'dart:math';

import 'package:flutter/widgets.dart';
import '../movimento.dart';

/// O papel de cada tela na troca entre Início, Calendário e Perfil.
enum Papel { fora, fica, entra, sai }

/// Troca entre telas de topo preto. O fundo é um só e fica parado, a folha
/// anda da altura de uma pra altura da outra, e o que está escrito troca com
/// fade.
class Passagem extends InheritedWidget {
  const Passagem({
    super.key,
    required this.papel,
    required this.anima,
    required this.distancia,
    required this.folha,
    required super.child,
  });
  final Papel papel;
  final Animation<double> anima;

  /// Quanto a folha de quem entra começa longe do lugar dela.
  final double distancia;

  /// Marca a folha, pra saber onde ela está.
  final GlobalKey folha;

  static Passagem? de(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<Passagem>();

  @override
  bool updateShouldNotify(Passagem velha) =>
      velha.papel != papel || velha.distancia != distancia;

  static double _entre(double v, double a, double b) =>
      ((v - a) / (b - a)).clamp(0.0, 1.0);

  double get _topo => switch (papel) {
    Papel.fora => 0,
    Papel.fica => 1,
    Papel.entra => _entre(anima.value, .3, .85),
    Papel.sai => 1 - _entre(anima.value, 0, .35),
  };

  double get _conteudo =>
      papel == Papel.entra ? _entre(anima.value, .15, .7) : 1;
}

/// O que fica no preto.
class PassaTopo extends StatelessWidget {
  const PassaTopo({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = Passagem.de(context);
    if (p == null) return child;
    return AnimatedBuilder(
      animation: p.anima,
      builder: (_, filho) => Opacity(opacity: p._topo, child: filho),
      child: child,
    );
  }
}

/// O que fica dentro da folha.
class PassaConteudo extends StatelessWidget {
  const PassaConteudo({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = Passagem.de(context);
    if (p == null) return child;
    return AnimatedBuilder(
      animation: p.anima,
      builder: (_, filho) => Opacity(opacity: p._conteudo, child: filho),
      child: child,
    );
  }
}

/// A folha. Quem sai some na hora, porque a de quem entra começa no lugar
/// exato dela.
class PassaFolha extends StatelessWidget {
  const PassaFolha({super.key, required this.cor, required this.child});
  final Color cor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = Passagem.de(context);
    if (p == null) return child;
    return AnimatedBuilder(
      animation: p.anima,
      builder: (_, filho) {
        final d = p.papel == Papel.entra
            ? p.distancia * (1 - Curvas.anda.transform(p.anima.value))
            : 0.0;
        final falta = max(0.0, -d);
        return Opacity(
          opacity: p.papel == Papel.fica || p.papel == Papel.entra ? 1 : 0,
          child: Transform.translate(
            offset: Offset(0, d),
            child: Stack(
              fit: StackFit.passthrough,
              clipBehavior: Clip.none,
              children: [
                // Folha acima do lugar dela: completa o vão de baixo.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: -falta,
                  height: falta + 1,
                  child: ColoredBox(color: cor),
                ),
                filho!,
              ],
            ),
          ),
        );
      },
      child: KeyedSubtree(key: p.folha, child: child),
    );
  }
}
