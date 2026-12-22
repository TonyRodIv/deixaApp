import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/frase/datas.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/escolhas.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';
import '../lembretes/confirmar.dart';
import 'tela_perfil.dart' show simNao;

Future<void> abreResumo(BuildContext context) =>
    abre(context, Chegada.painelAlto, (_) => const _Resumo());

/// Sem avisos ligados o resumo não chega, então pede junto.
Future<void> ligaResumo(BuildContext context, WidgetRef ref, bool v) async {
  final a = ref.read(ajustesProvider).value;
  if (v && !(a?.avisos ?? false) && !await ligaAvisos(ref)) {
    if (context.mounted) {
      Aviso.mostra(
        context,
        'Os avisos estão bloqueados. Libere nos ajustes do celular.',
      );
    }
    return;
  }
  await ref.read(repoProvider).ajusta({'resumo': simNao(v)});
}

class _Resumo extends ConsumerWidget {
  const _Resumo();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.cores;
    final a = ref.watch(ajustesProvider).value ?? const Escolhas({});
    final repo = ref.read(repoProvider);
    final hoje = soDia(DateTime.now());
    final manha = hoje.add(Duration(minutes: a.resumoHora));
    final itens = ref
        .watch(agendaProvider(hoje))
        .where((i) => !i.feito && !i.diaInteiro)
        .toList();
    final proximo = itens.where((i) => i.quando.isAfter(manha)).firstOrNull;
    final texto = itens.isEmpty
        ? 'Hoje seu dia está livre.'
        : 'Hoje ${itens.length == 1 ? 'tem 1 lembrete, ${crase(itens.first.quando.hour)} ${horaDe(itens.first.quando)}' : 'são ${itens.length} lembretes'}.'
              '${proximo == null || itens.length == 1 ? '' : ' O próximo é ${crase(proximo.quando.hour)} ${horaDe(proximo.quando)}.'}';

    Widget chave(
      BuildContext _,
      dynamic f,
      IconData icone,
      String nome,
      String chave,
      bool v,
    ) => LinhaAjuste(
      forma: f,
      icone: icone,
      titulo: nome,
      aoTocar: () => repo.ajusta({chave: simNao(!v)}),
      fim: Interruptor(
        ligado: v,
        rotulo: nome,
        aoMudar: (v) => repo.ajusta({chave: simNao(v)}),
      ),
    );

    return PainelAlto(
      titulo: 'Resumo do dia',
      filhos: [
        Secao(
          'Como chega',
          child: Bloquinho(
            icone: null,
            sobre: 'Deixa · ${horaTexto(a.resumoHora)}',
            titulo: a.nome.isEmpty
                ? saudacao(manha)
                : '${saudacao(manha)}, ${a.nome}',
            apoio: texto,
            fundo: c.accentPrimary,
            frente: c.accentOnPrimary,
            cinza: c.accentOnPrimary.withValues(alpha: .75),
          ),
        ),
        const SizedBox(height: 16),
        GrupoLinhas([
          (f) => LinhaAjuste(
            forma: f,
            icone: LucideIcons.bell,
            titulo: 'Receber o resumo',
            aoTocar: () => ligaResumo(context, ref, !a.resumo),
            fim: Interruptor(
              ligado: a.resumo,
              rotulo: 'Receber o resumo',
              aoMudar: (v) => ligaResumo(context, ref, v),
            ),
          ),
        ]),
        Aparece(
          se: a.resumo,
          vao: 16,
          child: Column(
            children: [
              Secao(
                'Hora',
                child: EscolheHora(
                  hora: a.resumoHora,
                  atalhos: false,
                  fundo: c.surfaceContainer,
                  aoMudar: (h) => repo.ajusta({'resumoHora': '$h'}),
                ),
              ),
              const SizedBox(height: 16),
              Secao(
                'Dias',
                child: GrupoConectado<int>(
                  partes: [
                    for (final (i, l) in 'DSTQQSS'.split('').indexed)
                      Parte(i, texto: l, rotulo: diasInteiros[i]),
                  ],
                  ativo: (d) => a.resumoDias.contains(d),
                  aoEscolher: (d) {
                    final s = {...a.resumoDias};
                    if (!s.remove(d)) s.add(d);
                    repo.ajusta({'resumoDias': (s.toList()..sort()).join(',')});
                  },
                ),
              ),
              const SizedBox(height: 16),
              Secao(
                'O que entra',
                child: GrupoLinhas([
                  (f) => chave(
                    context,
                    f,
                    LucideIcons.calendar,
                    'Lembretes do dia',
                    'resumoLembretes',
                    a.resumoLembretes,
                  ),
                  (f) => chave(
                    context,
                    f,
                    LucideIcons.circle_exclamation_point,
                    'Lembretes atrasados',
                    'resumoAtrasados',
                    a.resumoAtrasados,
                  ),
                  (f) => chave(
                    context,
                    f,
                    LucideIcons.pin,
                    'Notas fixadas',
                    'resumoNotas',
                    a.resumoNotas,
                  ),
                ]),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
