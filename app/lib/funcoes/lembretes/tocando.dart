import 'package:flutter/material.dart' show Theme;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/icones/icone_duotone.dart';
import '../../base/frase/datas.dart';
import '../../base/movimento.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/noir.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';
import '../../nativo/nativo.dart';

/// Lembrete tocando, na versão Simples.
class TelaTocando extends ConsumerWidget {
  const TelaTocando(this.id, this.quando, {super.key});
  final String id;
  final DateTime quando;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = ref
        .watch(lembretesProvider)
        .value
        ?.where((l) => l.id == id)
        .firstOrNull;
    final borda = MediaQuery.viewPaddingOf(context);
    final e = escalaDaFrase(context);
    Future<void> fecha() async {
      await Nativo.paraDeTocar(id);
      if (context.mounted) await Navigator.maybePop(context);
    }

    // Voltar sem responder só para o som: o aviso continua na lista.
    return PopScope(
      onPopInvokedWithResult: (_, _) => Nativo.cala(id),
      child: AnnotatedRegion(
        value: SystemUiOverlayStyle.light,
        child: FundoNoir(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              24,
              borda.top + 24,
              24,
              borda.bottom + 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      alignment: Alignment.center,
                      decoration: const ShapeDecoration(
                        color: Paleta.orange900,
                        shape: CircleBorder(),
                      ),
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: const ShapeDecoration(
                          color: Paleta.orange200,
                          shape: CircleBorder(),
                        ),
                        alignment: Alignment.center,
                        // O fundo é claro nos dois temas.
                        child: Theme(
                          data: temaClaro,
                          child: const IconeDuotone(
                            Duotone.lembrete,
                            tamanho: 32,
                            cor: Paleta.orange900,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      'Tocando agora',
                      style: Textos.itemTitulo.copyWith(
                        color: Paleta.neutral0,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  l?.titulo ?? '',
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: Textos.displayDia.copyWith(
                    color: Paleta.neutral0,
                    fontSize: 64 * e,
                    height: 1.05,
                    letterSpacing: -1.3,
                  ),
                ),
                const SizedBox(height: 28),
                FittedBox(
                  child: PilulaNoir(
                    horaDe(quando),
                    icone: Duotone.hora,
                    fundo: Paleta.orange200,
                    frente: Paleta.orange900,
                    fator: 2.3,
                  ),
                ),
                if (l != null && l.local.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  SobreNoir(
                    child: Pilula(
                      duotone: Duotone.local,
                      texto: l.local,
                      tom: TomBotao.escuroNoNoir,
                      altura: 48,
                      aoTocar: () => Nativo.abreRota(l.local, l.lat, l.lon),
                    ),
                  ),
                ],
                const Spacer(flex: 2),
                BotaoLargo(
                  'Concluir',
                  tom: TomBotao.claroNoNoir,
                  aoTocar: l == null
                      ? fecha
                      : () async {
                          Vibra.sucesso();
                          await ref.read(repoProvider).conclui(l, quando);
                          await fecha();
                        },
                ),
                const SizedBox(height: 8),
                BotaoLargo(
                  'Adiar 10 min',
                  tom: TomBotao.escuroNoNoir,
                  aoTocar: l == null
                      ? fecha
                      : () async {
                          await ref
                              .read(repoProvider)
                              .remarca(
                                l,
                                quando,
                                DateTime.now().add(const Duration(minutes: 10)),
                              );
                          await fecha();
                        },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
