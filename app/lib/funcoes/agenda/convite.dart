import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/icones/icone_duotone.dart';
import '../../base/icones/icone_vivo.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';
import '../../nativo/nativo.dart';

/// Pede a permissão só na hora de usar. Sem ela, explica e segue.
Future<bool> conectaCalendario(BuildContext context, WidgetRef ref) async {
  final ok = await Nativo.pede('calendario');
  if (ok) {
    await ref.read(repoProvider).ajusta({
      'calendario': 'sim',
      'conviteVisto': 'sim',
    });
    ref.invalidate(eventosProvider);
  } else if (context.mounted) {
    Aviso.mostra(
      context,
      'Sem permissão, não dá pra ler o calendário. Libere nos ajustes do celular.',
    );
  }
  return ok;
}

class ConviteCalendario extends ConsumerWidget {
  const ConviteCalendario({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(ajustesProvider).value;
    final c = context.cores;
    return Aparece(
      se: a != null && !a.calendario && !a.conviteVisto && Nativo.existe,
      child: Padding(
        padding: const EdgeInsets.only(top: 2, bottom: 8),
        child: Bloquinho(
          icone: const IconeVivo(Duotone.agenda, tamanho: 36),
          titulo: 'Conectar o calendário?',
          apoio: 'Compromissos junto com os lembretes',
          fim: Row(
            children: [
              BotaoIcone(
                LucideIcons.x,
                rotulo: 'Agora não',
                fundo: c.surfaceContainer,
                largura: 40,
                tamanho: 18,
                cor: c.textSecondary,
                aoTocar: () =>
                    ref.read(repoProvider).ajusta({'conviteVisto': 'sim'}),
              ),
              Pilula(
                texto: 'Conectar',
                tom: TomBotao.primario,
                aoTocar: () => conectaCalendario(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
