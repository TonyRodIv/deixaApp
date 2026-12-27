import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/frase/datas.dart';
import '../../base/pecas/campo.dart';
import '../../base/pecas/noir.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/pecas/rolagem_suave.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';
import '../agenda/linha.dart';
import '../busca/tela_busca.dart';
import '../calendario/tela_calendario.dart';
import '../inicio/barra.dart';
import '../inicio/estado.dart';
import '../inicio/tela_inicio.dart';
import '../notas/card.dart';
import '../perfil/tela_perfil.dart';

/// Linha longa demais cansa: em painel muito largo, a sobra vira margem.
double _margem(double largura) => max(26, (largura - 960) / 2);

/// A agenda do dia ou as notas. [compacto] é a versão da coluna da esquerda,
/// com um item aberto do lado.
class PainelDoInicio extends ConsumerStatefulWidget {
  const PainelDoInicio({super.key, this.compacto = false});
  final bool compacto;

  @override
  ConsumerState<PainelDoInicio> createState() => _PainelDoInicioState();
}

class _PainelDoInicioState extends ConsumerState<PainelDoInicio> {
  int _sentido = 1;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final (dia, notas, foco) = ref.watch(
      casaProvider.select((e) => (e.dia, e.notas, e.foco)),
    );
    final agora = ref.watch(agoraProvider).value ?? DateTime.now();
    ref.listen(casaProvider, (a, b) {
      if (a == null) return;
      if (a.notas != b.notas) setState(() => _sentido = b.notas ? 1 : -1);
      if (a.dia != b.dia) {
        setState(() => _sentido = b.dia.isBefore(a.dia) ? -1 : 1);
      }
    });
    return LayoutBuilder(
      builder: (context, l) {
        final m = _margem(l.maxWidth);
        return CustomScrollView(
          slivers: [
            PinnedHeaderSliver(
              child: SomeAtras(
                cor: c.surfaceCard,
                sobra: FaixaSuave.subida,
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(m, 22, m, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: TextoQueTroca(
                                foco == Foco.atrasados
                                    ? 'Atrasados'
                                    : !notas
                                    ? agendaDe(dia, agora)
                                    : widget.compacto
                                    ? 'Notas recentes'
                                    : 'Notas',
                                sentido: _sentido,
                                estilo:
                                    (widget.compacto
                                            ? Textos.tituloPainel
                                            : Textos.tituloTela)
                                        .copyWith(color: c.textPrimary),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Alternador(),
                        ],
                      ),
                    ),
                    if (notas && !widget.compacto)
                      Padding(
                        padding: EdgeInsets.only(
                          top: 12,
                          left: m - 26,
                          right: m - 26,
                        ),
                        child: const Filtros(),
                      ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(m, 14, m, 0),
                      child: Builder(
                        builder: (c) => BotaoBusca(aoTocar: () => abreBusca(c)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: notas
                  ? EdgeInsets.fromLTRB(m, 12, m, 28)
                  : EdgeInsets.fromLTRB(m - 12, 12, m - 12, 28),
              sliver: TrocaLista(
                grupo: notas,
                sentido: notas ? 1 : -1,
                sliver: notas
                    ? const ListaNotas()
                    : ListaAgenda(
                        kAlwaysCompleteAnimation,
                        () => widget.compacto ? 0 : 1,
                        _sentido,
                        folga: 12,
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// O dia escolhido no calendário.
class PainelDoDia extends ConsumerStatefulWidget {
  const PainelDoDia({super.key});

  @override
  ConsumerState<PainelDoDia> createState() => _PainelDoDiaState();
}

class _PainelDoDiaState extends ConsumerState<PainelDoDia> {
  int _sentido = 1;

  @override
  Widget build(BuildContext context) {
    final dia = ref.watch(casaProvider.select((e) => e.dia));
    ref.listen(casaProvider.select((e) => e.dia), (a, d) {
      setState(() => _sentido = a != null && d.isBefore(a) ? -1 : 1);
    });
    return LayoutBuilder(
      builder: (context, l) {
        final m = _margem(l.maxWidth);
        return CustomScrollView(
          slivers: [
            PinnedHeaderSliver(
              child: SomeAtras(
                cor: context.cores.surfaceCard,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(m, 24, m, 8),
                  child: TituloDoDia(dia, sentido: _sentido),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(m - 12, 0, m - 12, 28),
              sliver: ListaDoDia(dia, sentido: _sentido, folga: 12),
            ),
          ],
        );
      },
    );
  }
}

/// Os ajustes na coluna da esquerda. O que a pessoa toca abre na direita.
class PainelDoPerfil extends StatelessWidget {
  const PainelDoPerfil({super.key});

  @override
  Widget build(BuildContext context) => RolagemSuave(
    lista: (_, _) => const CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.only(top: 22),
          sliver: AjustesDoPerfil(16),
        ),
      ],
    ),
  );
}

/// O que ocupa o preto embaixo do cabeçalho enquanto nada está aberto. Só
/// aparece o que tem: sem nada pra mostrar, o espaço fica quieto.
class Recheio extends ConsumerWidget {
  const Recheio({super.key, required this.aba, required this.notas});
  final Aba aba;
  final bool notas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agora = ref.watch(agoraProvider).value ?? DateTime.now();
    final hoje = soDia(agora);
    final partes = <Widget>[
      if (aba == Aba.calendario)
        ..._proximos(ref, hoje)
      else if (notas)
        ..._doDia('Agenda de hoje', ref.watch(agendaProvider(hoje)))
      else ...[
        ..._fixadas(ref),
        ..._doDia('Amanhã', ref.watch(agendaProvider(maisDias(hoje, 1)))),
      ],
    ];
    return SobreNoir(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: partes,
      ),
    );
  }

  static Widget _titulo(String t) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 6),
    child: Text(
      t,
      style: Textos.apoioTexto.copyWith(color: Paleta.neutral500, fontSize: 15),
    ),
  );

  static List<Widget> _doDia(String titulo, List<ItemAgenda> itens) => [
    if (itens.isNotEmpty) _titulo(titulo),
    for (final (i, x) in itens.take(6).indexed)
      LinhaAgenda(x, key: ValueKey(x.chave), ultima: i == itens.length - 1),
  ];

  static List<Widget> _fixadas(WidgetRef ref) {
    final l = (ref.watch(notasProvider).value ?? const <Nota>[])
        .where((n) => n.fixada)
        .take(2)
        .toList();
    if (l.isEmpty) return const [];
    return [
      _titulo('Notas fixadas'),
      const SizedBox(height: 4),
      Row(
        spacing: 12,
        children: [
          for (final n in l)
            Expanded(child: CardNota(n, altura: 150, noir: true)),
          if (l.length == 1) const Spacer(),
        ],
      ),
    ];
  }

  static List<Widget> _proximos(WidgetRef ref, DateTime hoje) {
    final l = <(DateTime, ItemAgenda)>[];
    final vistos = <String>{};
    for (var n = 1; n < 15 && l.length < 5; n++) {
      final d = maisDias(hoje, n);
      for (final i in ref.watch(agendaProvider(d))) {
        // O que repete todo dia aparece só na próxima vez.
        final novo = i.lembrete == null || vistos.add(i.lembrete!.id);
        if (!i.feito && novo && l.length < 5) l.add((d, i));
      }
    }
    return [
      if (l.isNotEmpty) _titulo('Próximos dias'),
      for (final (n, (d, i)) in l.indexed)
        LinhaAgenda(
          i,
          key: ValueKey(i.chave),
          quando: '${diasCurtos[diaDaSemana(d)].toLowerCase()} ${d.day}',
          ultima: n == l.length - 1,
        ),
    ];
  }
}
