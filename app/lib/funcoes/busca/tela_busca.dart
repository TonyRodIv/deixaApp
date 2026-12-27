import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/frase/datas.dart';
import '../../base/frase/leitor.dart' show semAcento;
import '../../base/icones/icone_do_texto.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/cantos/cantos.dart';
import '../../base/janela.dart';
import '../../base/movimento.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/campo.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/toque.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/rota.dart';
import '../../base/pecas/rolagem_suave.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';
import '../agenda/linha.dart';
import '../lembretes/criar_rapido.dart';
import '../notas/card.dart';
import '../notas/tela_nota.dart';

/// A folha do Início sobe e vira a busca, e a [caixa] anda até o lugar dela.
Future<void> abreBusca(BuildContext context, {Rect? caixa, double? folha}) =>
    abre(
      context,
      // Em tela grande a busca ocupa só o painel da direita.
      telaGrande(context)
          ? Chegada.lado
          : caixa == null
          ? Chegada.fade
          : Chegada.folha,
      (_) => TelaBusca(caixa: caixa, folha: folha ?? 0),
      nome: 'busca',
    );

/// Uma palavra da busca bate com o texto ou com o assunto dele: "médico"
/// também acha "Consulta com a doutora".
bool bateCom(String busca, String texto) {
  final t = semAcento(texto.toLowerCase());
  final assunto = iconePeloTexto(texto);
  return semAcento(
    busca.toLowerCase(),
  ).split(RegExp(r'\s+')).where((p) => p.isNotEmpty).every((p) {
    if (t.contains(p)) return true;
    return p.length > 3 &&
        assunto != iconePeloTexto('') &&
        iconePeloTexto(p) == assunto;
  });
}

class TelaBusca extends ConsumerStatefulWidget {
  const TelaBusca({super.key, this.caixa, this.folha = 0});

  /// Onde estava o botão de busca, e a altura da folha dele.
  final Rect? caixa;
  final double folha;

  @override
  ConsumerState<TelaBusca> createState() => _TelaBuscaState();
}

class _TelaBuscaState extends ConsumerState<TelaBusca> {
  final _texto = TextEditingController();

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final m = MediaQuery.of(context);
    final q = _texto.text.trim();
    final agora = ref.watch(agoraProvider).value ?? DateTime.now();
    final feitos = ref.watch(mapaFeitosProvider);

    final lembretes =
        <ItemAgenda>[
          if (q.isNotEmpty) ...[
            for (final l
                in ref.watch(lembretesProvider).value ?? const <Lembrete>[])
              if (bateCom(q, '${l.titulo} ${l.local}'))
                if (proximaVez(l, feitos, agora) case final p?)
                  ItemAgenda(lembrete: l, quando: p)
                else
                  ItemAgenda(
                    lembrete: l,
                    quando: leDia(l.dia).add(Duration(minutes: l.hora)),
                    feito: true,
                  ),
            for (final e in ref.watch(eventosProvider).value ?? const [])
              if (!e.fim.isBefore(soDia(agora)) &&
                  // Feriado tem todo ano: na busca, só o próximo.
                  (!e.feriado || entreDias(agora, e.inicio) < 365) &&
                  bateCom(q, '${e.titulo} ${e.local}'))
                ItemAgenda(evento: e, quando: e.inicio),
          ],
        ]..sort(
          (a, b) => a.feito == b.feito
              ? a.quando.compareTo(b.quando)
              : a.feito
              ? 1
              : -1,
        );
    final notas = [
      if (q.isNotEmpty)
        for (final n in ref.watch(notasProvider).value ?? const <Nota>[])
          if (bateCom(
            q,
            '${n.titulo} ${n.lidos.map((b) => b.texto).join(' ')}',
          ))
            n,
    ];
    final vazio = q.isNotEmpty && lembretes.isEmpty && notas.isEmpty;
    Widget rotulo(int n, String um, String varios) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(
        '$n ${n == 1 ? um : varios}',
        style: Textos.apoioTexto.copyWith(color: c.textSecondary),
      ),
    );

    final anima = ModalRoute.of(context)?.animation;
    return AnnotatedRegion(
      value: c.surfaceCard.computeLuminance() > .5
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: AnimatedBuilder(
        animation: anima ?? kAlwaysCompleteAnimation,
        child: TrocaNoLugar(
          child: vazio
              ? SingleChildScrollView(
                  key: const ValueKey('vazio'),
                  padding: EdgeInsets.only(
                    top: m.viewPadding.top + 138,
                    bottom: m.viewInsets.bottom + 24,
                  ),
                  child: EstadoVazio(
                    icone: Duotone.nota,
                    titulo: 'Nada encontrado pra “$q”',
                    texto: 'Tente outra palavra ou crie algo com esse texto.',
                    fim: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        Pilula(
                          icone: LucideIcons.calendar,
                          texto: 'Criar lembrete',
                          aoTocar: () => abreCriarRapido(context, frase: q),
                        ),
                        Pilula(
                          icone: LucideIcons.file,
                          texto: 'Criar nota',
                          aoTocar: () =>
                              criaNota(context, titulo: maiuscula(q)),
                        ),
                      ],
                    ),
                  ),
                )
              : ListaComTopo(
                  key: const ValueKey('lista'),
                  // O campo fica por cima, preso na tela.
                  topo: SizedBox(height: m.viewPadding.top + 66),
                  slivers: (_) => [
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 26),
                      sliver: SliverMainAxisGroup(
                        slivers: [
                          if (lembretes.isNotEmpty) ...[
                            SliverToBoxAdapter(
                              child: rotulo(
                                lembretes.length,
                                'lembrete',
                                'lembretes',
                              ),
                            ),
                            SliverList.builder(
                              itemCount: lembretes.length,
                              itemBuilder: (_, i) => LinhaAgenda(
                                lembretes[i],
                                altura: 68,
                                dia: agora,
                                ultima:
                                    i == lembretes.length - 1 && notas.isEmpty,
                              ),
                            ),
                          ],
                          if (notas.isNotEmpty) ...[
                            SliverToBoxAdapter(
                              child: rotulo(notas.length, 'nota', 'notas'),
                            ),
                            GradeNotas(notas),
                          ],
                          SliverToBoxAdapter(
                            child: SizedBox(
                              height:
                                  24 +
                                  m.viewPadding.bottom +
                                  m.viewInsets.bottom,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
        builder: (context, lista) {
          final caixa = widget.caixa;
          final v = caixa == null || Movimento.parado(context)
              ? 1.0
              : (anima?.value ?? 1).clamp(0.0, 1.0);
          final t = Curvas.anda.transform(v);
          final fim = m.viewPadding.top + 16;
          return Stack(
            children: [
              Positioned(
                top: widget.folha * (1 - t),
                left: 0,
                right: 0,
                bottom: 0,
                child: Opacity(
                  opacity: (v * 6).clamp(0.0, 1.0),
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: c.surfaceCard,
                      shape: v == 1
                          ? const RoundedRectangleBorder()
                          : Cantos.painel,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Opacity(
                  opacity: ((t - .6) / .4).clamp(0.0, 1.0),
                  child: lista,
                ),
              ),
              Positioned(
                top: (caixa?.top ?? fim) + (fim - (caixa?.top ?? fim)) * t,
                left: 0,
                right: 0,
                child: Padding(
                  padding: EdgeInsets.only(left: 26, right: 26 - 14 * t),
                  child: Row(
                    children: [
                      Expanded(
                        child: CaixaBusca(
                          fim: q.isEmpty
                              ? null
                              : Toque(
                                  rotulo: 'Limpar',
                                  aoTocar: () => setState(_texto.clear),
                                  child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Icon(
                                      LucideIcons.x,
                                      size: 18,
                                      color: c.textSecondary,
                                    ),
                                  ),
                                ),
                          child: Entrada(
                            controle: _texto,
                            abreTeclado: true,
                            dica: 'Buscar notas e lembretes',
                            estilo: Textos.botaoRotulo.copyWith(
                              color: c.textPrimary,
                            ),
                            acao: TextInputAction.search,
                            aoMudar: (_) => setState(() {}),
                            aoEnviar: (_) =>
                                FocusManager.instance.primaryFocus?.unfocus(),
                          ),
                        ),
                      ),
                      ClipRect(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          widthFactor: t,
                          child: Opacity(
                            opacity: t.clamp(0, 1),
                            child: Toque(
                              aoTocar: () => Navigator.maybePop(context),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Text(
                                  'Cancelar',
                                  style: Textos.itemTitulo.copyWith(
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
