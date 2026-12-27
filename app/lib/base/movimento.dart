import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Molas e tempos da tabela "Como o app se move", no Figma.
abstract final class Molas {
  /// Tela que vem do lado: freia sem passar do ponto, pra não abrir um vão.
  static const lado = SpringDescription(mass: 1, stiffness: 260, damping: 32);

  /// Painel e card que cresce: passam menos de 1% e voltam.
  static const painel = SpringDescription(mass: 1, stiffness: 300, damping: 29);

  /// Na economia de bateria: reta, sem passar do ponto, em um quarto de segundo.
  static const rapida = SpringDescription(mass: 1, stiffness: 900, damping: 60);
  static const expandir = SpringDescription(
    mass: 1,
    stiffness: 300,
    damping: 34,
  );

  /// Mudança de forma, da mola padrão do Material 3 Expressive.
  static final forma = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 380,
    ratio: .8,
  );
  static const primeiroPasso = SpringDescription(
    mass: 1,
    stiffness: 220,
    damping: 30,
  );
}

/// Do menor pro maior. Nenhuma tela inventa um tempo próprio.
abstract final class Tempos {
  static const apertar = Duration(milliseconds: 100);
  static const reconhecer = Duration(milliseconds: 150);
  static const concluir = Duration(milliseconds: 200);

  /// Pedaço que abre, fecha ou troca de tamanho.
  static const troca = Duration(milliseconds: 300);

  /// Texto que vira outro e passo que anda pro lado.
  static const passo = Duration(milliseconds: 360);

  /// Tela, painel, dia e frase do cabeçalho.
  static const tela = Duration(milliseconds: 440);

  /// A busca virando tela e a chegada do dia.
  static const chegada = Duration(milliseconds: 560);
  static const desfazer = Duration(seconds: 4);
}

/// Mola com hora pra acabar, pra servir em qualquer animação do Flutter. Sai
/// parada, passa um pouquinho do ponto e volta. Quem usa o valor numa
/// `Opacity` precisa limitar em 1.
class CurvaDeMola extends Curve {
  const CurvaDeMola(this.amortece);

  /// De 0 a 1. Em .8 passa 1,5% do ponto. Em .9, quase nada.
  final double amortece;

  /// Em t = 1 ainda falta .2%, que some no último pedaço.
  static const _fim = 6.2;

  @override
  double transformInternal(double t) {
    final w = _fim / amortece * sqrt(1 - amortece * amortece);
    double falta(double t) =>
        exp(-_fim * t) * (cos(w * t) + _fim / w * sin(w * t));
    return 1 - falta(t) + falta(1) * t;
  }
}

/// As curvas do app. Quase tudo é mola, mesmo que mal dê pra ver.
abstract final class Curvas {
  /// Quem chega ou muda de tamanho.
  static const entra = CurvaDeMola(.8);

  /// O mesmo, na volta: o pedaço que fecha também freia como mola.
  static const fecha = FlippedCurve(entra);

  /// Quem some no lugar, só com fade.
  static const sai = Curves.easeInCubic;

  /// Coisa grande que atravessa a tela.
  static const anda = CurvaDeMola(.86);

  /// Só pro que comemora: passa um pouco e volta.
  static const salta = Curves.easeOutBack;
}

/// Dois casos diferentes. Na economia de bateria, painel ainda sobe e segue o
/// dedo, telas entram num fade, e o resto leva metade do tempo ou troca na hora. No "reduzir movimento" do celular,
/// nada anda: tudo vira fade curto.
abstract final class Movimento {
  /// Muda na hora em que a pessoa liga ou desliga no celular.
  static final poucaBateria = ValueNotifier(false);
  static bool get economia => poucaBateria.value;
  static set economia(bool v) => poucaBateria.value = v;

  /// A pessoa pediu pro celular não mexer nada.
  static bool parado(BuildContext c) => MediaQuery.disableAnimationsOf(c);

  /// Vale pro que é só enfeite: ícone vivo, chegada do dia, repetição, lista e
  /// cabeçalho que trocam.
  static bool reduzido(BuildContext c) => economia || parado(c);

  /// No quadro em que o tema troca, nada anima sozinho: a tela inteira muda
  /// junta, no fade de `TrocaDeTema`.
  static bool trocandoTema = false;

  static Duration tempo(BuildContext c, Duration d) => parado(c) || trocandoTema
      ? Duration.zero
      : economia
      ? d * .5
      : d;
}

/// Vibra pouco e fraco, só quando algo muda de verdade: concluir, excluir,
/// ligar, fixar ou arrastar. Abrir tela e tocar em botão não vibram. Na
/// economia, só ao concluir e ao excluir.
abstract final class Vibra {
  static DateTime _ultima = DateTime(0);

  /// Duas coladas viram uma só.
  static bool get _pode {
    final a = DateTime.now();
    if (Movimento.economia || a.difference(_ultima).inMilliseconds < 80) {
      return false;
    }
    _ultima = a;
    return true;
  }

  static void leve() {
    if (_pode) HapticFeedback.selectionClick();
  }

  static void selecao() {
    if (_pode) HapticFeedback.selectionClick();
  }

  static void sucesso() => HapticFeedback.lightImpact();
  static void aviso() => HapticFeedback.mediumImpact();
}

/// Quem está saindo, sem chave repetida. Ir e voltar mais rápido que a
/// animação põe a mesma tela duas vezes na pilha, e o Flutter não aceita.
List<Widget> semRepetir(List<Widget> antes, Widget? atual) {
  final vistas = <Key?>{atual?.key};
  return [
    for (final a in antes.reversed)
      if (a.key == null || vistas.add(a.key)) a,
  ].reversed.toList();
}

/// Pilha padrão do AnimatedSwitcher, já com [semRepetir].
Widget empilha(Widget? atual, List<Widget> antes) => Stack(
  alignment: Alignment.center,
  children: [...semRepetir(antes, atual), ?atual],
);
