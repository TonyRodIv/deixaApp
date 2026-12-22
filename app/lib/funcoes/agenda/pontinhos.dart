import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';

/// Um ponto por lembrete que falta no dia, até 3, na cor do ícone dele. Vale
/// na semana e no mês.
class Pontinhos extends ConsumerWidget {
  const Pontinhos(this.dia, {super.key, required this.cores, this.cor});
  final DateTime dia;

  /// Meio translúcidos, pra não disputar com o número do dia.
  static const forca = .6;

  /// As cores do fundo onde os pontos estão.
  final Cores cores;

  /// No dia escolhido, todos ficam da cor do número.
  final Color? cor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final faltam = ref
        .watch(agendaProvider(dia))
        .where((i) => !i.feito)
        .take(3);
    return SizedBox(
      height: 5,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final i in faltam)
            Container(
              width: 5,
              height: 5,
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              decoration: ShapeDecoration(
                color: (cor ?? i.desenho.cor(cores)).withValues(alpha: forca),
                shape: const CircleBorder(),
              ),
            ),
        ],
      ),
    );
  }
}
