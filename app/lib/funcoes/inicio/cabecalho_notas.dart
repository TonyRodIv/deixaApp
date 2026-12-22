import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/icones/icone_duotone.dart';
import '../../base/frase/datas.dart';
import '../agenda/linha.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/imagem.dart';
import '../../base/pecas/noir.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';
import '../notas/card.dart';
import '../notas/modelos.dart';
import '../notas/tela_nota.dart';
import 'cabecalho.dart';

/// Duas fixadas. Sem nenhuma, mostra onde a pessoa parou.
class CabecalhoNotas extends ConsumerWidget {
  const CabecalhoNotas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notas = ref.watch(notasProvider).value ?? const <Nota>[];
    final fixas = notas.where((n) => n.fixada).take(2).toList();
    final alto = CabecalhoFrase.altura(context, false);
    if (fixas.isNotEmpty) {
      return Row(
        children: [
          Expanded(child: CardNota(fixas.first, altura: alto, noir: true)),
          const SizedBox(width: 12),
          Expanded(
            child: fixas.length > 1
                ? CardNota(fixas[1], altura: alto, noir: true)
                : const SizedBox(),
          ),
        ],
      );
    }
    if (notas.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const LinhaFrase([TextoFrase('Escreva a primeira')]),
          const SizedBox(height: 6),
          LinhaFrase([
            PilulaNoir(
              'Nova nota',
              icone: Duotone.nota,
              fundo: Paleta.orange200,
              frente: Paleta.orange900,
              aoTocar: () => abreModelos(context),
            ),
          ]),
        ],
      );
    }
    final n = notas.first;
    final agora = ref.watch(agoraProvider).value ?? DateTime.now();
    final d = entreDias(n.mudouEm, agora);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinhaFrase([
          const TextoFrase('Parou em'),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240),
            child: PilulaNoir(
              n.titulo.isEmpty ? 'Sem título' : n.titulo,
              // A cara da nota: a capa em miniatura ou o ícone dela.
              icone: iconeDaNota(ref, n),
              foto: fotoDaNota(n).isEmpty
                  ? null
                  : Foto(
                      fotoDaNota(n),
                      largura: 60,
                      altura: 60,
                      forma: const CircleBorder(),
                    ),
              aoTocar: () => abreNota(context, n.id),
            ),
          ),
        ]),
        const SizedBox(height: 6),
        LinhaFrase([
          const TextoFrase('Mexeu nela'),
          PilulaNoir(
            d == 0
                ? 'Hoje'
                : d == 1
                ? 'Ontem'
                : diaEMesCurto(n.mudouEm),
            icone: Duotone.hora,
          ),
        ]),
        const SizedBox(height: 6),
        SizedBox(
          height: 48 * escalaDaFrase(context),
          child: FittedBox(
            child: Pilula(
              icone: LucideIcons.pen_line,
              texto: 'Continuar nota',
              altura: 48,
              fonte: 16,
              tom: TomBotao.claroNoNoir,
              aoTocar: () => abreNota(context, n.id),
            ),
          ),
        ),
      ],
    );
  }
}
