import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';
import '../agenda/convite.dart';
import 'tela_perfil.dart' show simNao;

Future<void> abreCalendario(BuildContext context) =>
    abre(context, Chegada.painelBaixo, (_) => const _Calendario());

/// O que aparece na agenda além dos lembretes.
class _Calendario extends ConsumerWidget {
  const _Calendario();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(ajustesProvider).value ?? const Escolhas({});
    final repo = ref.read(repoProvider);
    Future<void> celular(bool v) async => v
        ? await conectaCalendario(context, ref)
        : await repo.ajusta({'calendario': 'nao'});
    Future<void> feriados(bool v) => repo.ajusta({'feriados': simNao(v)});

    return PainelBaixo(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Calendário',
            style: Textos.tituloPainel.copyWith(
              color: context.cores.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          GrupoLinhas([
            (f) => LinhaAjuste(
              forma: f,
              icone: LucideIcons.smartphone,
              titulo: 'Calendário do celular',
              apoio: 'O Deixa só lê, nunca muda nada',
              aoTocar: () => celular(!a.calendario),
              fim: Interruptor(
                ligado: a.calendario,
                rotulo: 'Calendário do celular',
                aoMudar: celular,
              ),
            ),
            (f) => LinhaAjuste(
              forma: f,
              icone: LucideIcons.party_popper,
              titulo: 'Feriados do Brasil',
              apoio: 'E datas como Dia das Mães e São João',
              aoTocar: () => feriados(!a.feriados),
              fim: Interruptor(
                ligado: a.feriados,
                rotulo: 'Feriados do Brasil',
                aoMudar: feriados,
              ),
            ),
          ]),
        ],
      ),
    );
  }
}
