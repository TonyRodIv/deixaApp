import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Molas e tempos da tabela "Como o app se move", no Figma.
abstract final class Molas {
  static const painel = SpringDescription(mass: 1, stiffness: 260, damping: 32);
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

/// As quatro curvas do app. O resto é mola.
abstract final class Curvas {
  /// Quem chega ou muda de tamanho: sai macio e freia devagar.
  static const entra = Cubic(.2, 0, 0, 1);

  /// Quem vai embora.
  static const sai = Curves.easeInCubic;

  /// Coisa grande que atravessa a tela.
  static const anda = Curves.easeInOutCubicEmphasized;

  /// Só pro que comemora: passa um pouco e volta.
  static const salta = Curves.easeOutBack;
}

/// Dois casos diferentes. Na economia de bateria tudo continua vindo de onde
/// vinha, só que mais curto e sem enfeite. No "reduzir movimento" do celular,
/// nada anda: tudo vira fade curto.
abstract final class Movimento {
  /// Muda na hora em que a pessoa liga ou desliga no celular.
  static final poucaBateria = ValueNotifier(false);
  static bool get economia => poucaBateria.value;
  static set economia(bool v) => poucaBateria.value = v;

  /// A pessoa pediu pro celular não mexer nada.
  static bool parado(BuildContext c) => MediaQuery.disableAnimationsOf(c);

  /// Vale pro que é só enfeite: ícone vivo, chegada do dia, repetição.
  static bool reduzido(BuildContext c) => economia || parado(c);

  static Duration tempo(BuildContext c, Duration d) => parado(c)
      ? Duration.zero
      : economia
      ? d * .7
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
