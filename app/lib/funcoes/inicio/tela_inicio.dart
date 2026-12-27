import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart'
    show DraggableScrollableSheet, DraggableScrollableController;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/icones/icone_vivo.dart';
import '../../base/cantos/cantos.dart';
import '../../base/frase/datas.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/movimento.dart';
import '../../base/pecas/campo.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/noir.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/passagem.dart';
import '../../base/pecas/rolagem_suave.dart';
import '../../base/pecas/tela_noir.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';
import '../agenda/convite.dart';
import '../agenda/linha.dart';
import '../agenda/semana.dart';
import '../busca/tela_busca.dart';
import '../notas/card.dart';
import 'barra.dart';
import 'cabecalho.dart';
import 'cabecalho_notas.dart';
import 'estado.dart';

/// O topo noir e o painel. Puxar o painel leva até a tela cheia: é o mesmo
/// painel, nada é recriado.
class TelaInicio extends ConsumerStatefulWidget {
  const TelaInicio({super.key, this.chegada = kAlwaysCompleteAnimation});

  /// O app abrindo: a frase vem linha por linha e a folha sobe até o lugar.
  final Animation<double> chegada;

  @override
  ConsumerState<TelaInicio> createState() => TelaInicioState();
}

class TelaInicioState extends ConsumerState<TelaInicio>
    with TickerProviderStateMixin {
  final _painel = DraggableScrollableController();

  late final _andou = SegueFolha(_painel);

  /// O espaço do botão da frase abre e fecha, e a folha acompanha.
  AnimationController? _botao;

  /// Pra que lado andou: 1 é pra frente e -1 é pra trás. Vale pro dia e pra
  /// troca entre agenda e notas, na ordem do alternador.
  int _sentido = 1;
  double _min = .5, _max = .92;
  double? _alvoDoBotao;

  final _folha = GlobalKey<FolhaDeMolaState>();

  /// 0 é o Início, 1 é a tela cheia.
  double get _t => !_painel.isAttached
      ? 0
      : ((_painel.size - _min) / (_max - _min)).clamp(0, 1);

  bool get cheia => _t > .5;

  /// Subiu com o filtro. Descendo de novo, a lista volta inteira.
  bool _subiu = false;

  void _soltaFiltro() {
    if (_t > .5) _subiu = true;
    if (_t > .02 || !_subiu) return;
    _subiu = false;
    final casa = ref.read(casaProvider.notifier);
    if (ref.read(casaProvider).foco != Foco.nenhum) casa.filtra(Foco.nenhum);
  }

  @override
  void initState() {
    super.initState();
    _painel.addListener(_soltaFiltro);
  }

  @override
  void dispose() {
    _andou.dispose();
    _painel.dispose();
    _botao?.dispose();
    super.dispose();
  }

  void _leva(double alvo) => _folha.currentState?.leva(alvo);

  void recolhe() => _leva(_min);

  @override
  Widget build(BuildContext context) {
    final e = ref.watch(casaProvider);
    final caso = ref.watch(casoProvider);
    final agora = ref.watch(agoraProvider).value ?? DateTime.now();
    final borda = MediaQuery.viewPaddingOf(context);
    final tamanho = MediaQuery.sizeOf(context);
    final c = context.cores;
    final topo = borda.top;
    final h = tamanho.height;

    final comBotao = caso.temBotao && !e.notas ? 1.0 : 0.0;
    final botao = _botao ??= AnimationController(
      vsync: this,
      duration: Tempos.troca,
      value: comBotao,
    )..addListener(() => setState(() {}));
    if (_alvoDoBotao != comBotao) {
      _alvoDoBotao = comBotao;
      if (Movimento.reduzido(context)) {
        // Fora do build, porque avisa a tela.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) botao.value = _alvoDoBotao!;
        });
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) botao.animateTo(_alvoDoBotao!, curve: Curvas.entra);
        });
      }
    }
    final altoDaFrase =
        CabecalhoFrase.altura(context, false) + 74 * botao.value;
    final antes = _min;
    _min = (1 - (topo + 20 + 50 + 36 + altoDaFrase + 30) / h).clamp(.3, .8);
    _max = 1 - (topo + 4) / h;
    if ((antes - _min).abs() > .001) {
      final cheia = _painel.isAttached && _painel.size > (antes + _max) / 2;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_painel.isAttached || cheia) return;
        if ((_painel.size - _min).abs() > .001) _painel.jumpTo(_min);
      });
    }
    // Passou da meia-noite: quem estava no hoje vai pro novo hoje.
    ref.listen(agoraProvider, (a, b) {
      final antes = a?.value, novo = b.value;
      if (antes == null || novo == null) return;
      final dia = ref.read(casaProvider).dia;
      if (dia == soDia(antes) && dia != soDia(novo)) {
        ref.read(casaProvider.notifier).dia(novo);
      }
    });
    ref.listen(casaProvider, (a, b) {
      if (a != null && a.notas != b.notas) {
        setState(() => _sentido = b.notas ? 1 : -1);
      }
      if (a?.expandir != b.expandir) _leva(_max);
      if (a != null && a.dia != b.dia) {
        setState(() => _sentido = b.dia.isBefore(a.dia) ? -1 : 1);
      }
    });

    // Fora do arraste: subir a folha não remonta o cabeçalho a cada quadro.
    final cabecalho = RepaintBoundary(
      child: AoAbrir(
        chegada: widget.chegada,
        child: Onda(
          anima: widget.chegada,
          de: const Offset(0, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const NaOnda(0, child: CabecalhoData()),
              const SizedBox(height: 36),
              TrocaNoLugar(
                alinha: Alignment.topLeft,
                child: e.notas
                    ? const NaOnda(2, key: ValueKey(1), child: CabecalhoNotas())
                    : const CabecalhoFrase(key: ValueKey(0)),
              ),
            ],
          ),
        ),
      ),
    );

    return AnimatedBuilder(
      animation: _andou,
      builder: (context, painel) {
        final t = _t;
        final claro = c.surfaceCard.computeLuminance() > .5;
        return AnnotatedRegion(
          value: t > .85 && claro
              ? SystemUiOverlayStyle.dark
              : SystemUiOverlayStyle.light,
          child: Stack(
            children: [
              if (t < 1)
                Positioned(
                  top: topo + 20 - 40 * t,
                  left: 24,
                  right: 24,
                  child: PassaTopo(
                    child: Opacity(
                      opacity: (1 - t * 1.6).clamp(0, 1),
                      // Subindo a folha, o cabeçalho só anda e some: o texto
                      // não é desenhado de novo a cada quadro.
                      child: cabecalho,
                    ),
                  ),
                ),
              Positioned.fill(
                child: IgnorePointer(
                  child: PassaTopo(
                    child: ColoredBox(
                      color: c.surfaceCard.withValues(
                        alpha: ((t - .6) / .4).clamp(0, 1),
                      ),
                    ),
                  ),
                ),
              ),
              AnimatedBuilder(
                animation: widget.chegada,
                builder: (_, folha) => FractionalTranslation(
                  translation: Offset(
                    0,
                    _min *
                        (1 -
                            Curvas.entra.transform(
                              (widget.chegada.value / .7).clamp(0, 1),
                            )),
                  ),
                  child: folha,
                ),
                child: painel,
              ),
            ],
          ),
        );
      },
      child: FolhaDeMola(
        key: _folha,
        painel: _painel,
        min: _min,
        max: _max,
        child: DraggableScrollableSheet(
          controller: _painel,
          initialChildSize: _min,
          minChildSize: _min,
          maxChildSize: _max,
          snap: true,
          snapAnimationDuration: Tempos.troca,
          builder: (context, rolagem) => PassaFolha(
            cor: c.surfaceCard,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: ShapeDecoration(
                color: c.surfaceCard,
                shape: Cantos.painel,
              ),
              child: PassaConteudo(
                child: CustomScrollView(
                  controller: rolagem,
                  physics: const ClampingScrollPhysics(),
                  slivers: [
                    PinnedHeaderSliver(
                      child: SomeAtras(
                        cor: c.surfaceCard,
                        sobra: FaixaSuave.subida,
                        child: AnimatedBuilder(
                          animation: _andou,
                          builder: (_, _) => _cabeca(e, _t, agora),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        26,
                        8,
                        26,
                        borda.bottom + 116,
                      ),
                      sliver: TrocaLista(
                        grupo: e.notas,
                        sentido: e.notas ? 1 : -1,
                        sliver: e.notas
                            ? const ListaNotas()
                            : ListaAgenda(_andou, () => _t, _sentido),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Roda a cada quadro do arraste: quem lê os dados é o build da tela.
  Widget _cabeca(EstadoCasa e, double t, DateTime agora) {
    final c = context.cores;
    final hoje = e.dia == soDia(agora);
    final grande = e.notas
        ? 'Notas'
        : e.foco == Foco.atrasados
        ? 'Atrasados'
        : '${diaCurto(e.dia)}, ${diaEMesCurto(e.dia)}';
    return Column(
      children: [
        const SizedBox(height: 14),
        Alca(largura: lerpDouble(60, 48, t)!),
        Padding(
          padding: const EdgeInsets.fromLTRB(26, 14, 26, 0),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: t < .5
                      ? () => _leva(_max)
                      : e.notas || hoje
                      ? null
                      : () => ref.read(casaProvider.notifier).dia(agora),
                  child: SizedBox(
                    height: 46,
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        Opacity(
                          opacity: (1 - t * 2).clamp(0, 1),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: TextoQueTroca(
                              e.notas
                                  ? 'Notas recentes'
                                  : agendaDe(e.dia, agora),
                              sentido: _sentido,
                              estilo: Textos.tituloPainel.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        if (t > .4)
                          Opacity(
                            opacity: ((t - .4) * 2).clamp(0, 1),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: TextoQueTroca(
                                grande,
                                sentido: _sentido,
                                estilo: Textos.tituloTela.copyWith(
                                  color: c.textPrimary,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Alternador(),
            ],
          ),
        ),
        ClipRect(
          child: Align(
            alignment: Alignment.bottomCenter,
            heightFactor: t,
            child: Opacity(
              opacity: t,
              child: Padding(
                padding: const EdgeInsets.only(top: 14),
                child: _Faixa(notas: e.notas),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(26, lerpDouble(10, 16, t)!, 26, 0),
          child: Builder(
            builder: (botao) => BotaoBusca(
              aoTocar: () => abreBusca(
                context,
                caixa: lugarNaTela(botao),
                folha: MediaQuery.sizeOf(context).height * (1 - _painel.size),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A semana e os filtros moram no mesmo lugar. Um desliza pro lado e o outro
/// chega, e a altura muda aos poucos pra busca descer ou subir junto.
class _Faixa extends StatefulWidget {
  const _Faixa({required this.notas});
  final bool notas;

  @override
  State<_Faixa> createState() => _FaixaState();
}

class _FaixaState extends State<_Faixa> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(
    vsync: this,
    duration: Tempos.tela,
    value: widget.notas ? 1 : 0,
  );
  late final _semana = CurvedAnimation(
    parent: _a,
    curve: const Interval(0, .7, curve: Curvas.anda),
  );
  late final _filtros = CurvedAnimation(
    parent: _a,
    curve: const Interval(.3, 1),
  );

  @override
  void didUpdateWidget(_Faixa velha) {
    super.didUpdateWidget(velha);
    if (velha.notas == widget.notas) return;
    final alvo = widget.notas ? 1.0 : 0.0;
    if (Movimento.reduzido(context)) {
      _a.value = alvo;
    } else {
      _a.animateTo(alvo);
    }
  }

  @override
  void dispose() {
    _semana.dispose();
    _filtros.dispose();
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _a,
    builder: (_, _) {
      final s = _semana.value;
      return SizedBox(
        height: lerpDouble(65, 48, Curvas.anda.transform(_a.value)),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            if (_a.value < 1)
              Positioned(
                key: const ValueKey('semana'),
                top: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  ignoring: widget.notas,
                  child: Opacity(
                    opacity: (1 - s).clamp(0, 1),
                    child: Transform.translate(
                      offset: Offset(-48 * s, 0),
                      child: const Semana(),
                    ),
                  ),
                ),
              ),
            if (_a.value > 0)
              Positioned(
                key: const ValueKey('filtros'),
                top: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  ignoring: !widget.notas,
                  child: Onda(
                    anima: _filtros,
                    de: const Offset(48, 0),
                    child: const Filtros(),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class ListaAgenda extends ConsumerWidget {
  const ListaAgenda(
    this.painel,
    this.t,
    this.sentido, {
    super.key,
    this.folga = 0,
  });
  final double folga;
  final Listenable painel;
  final double Function() t;
  final int sentido;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (dia, foco) = ref.watch(casaProvider.select((e) => (e.dia, e.foco)));
    final todos = ref.watch(agendaProvider(dia));
    final itens = foco == Foco.nenhum
        ? todos
        : itensDoFoco(
            foco,
            agora: ref.watch(agoraProvider).value ?? DateTime.now(),
            hoje: todos,
            atrasados: ref.watch(atrasadosProvider),
          );
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Aparece(
            se: foco != Foco.nenhum,
            child: _FiltrosDaAgenda(folga),
          ),
        ),
        TrocaLista(
          grupo: (dia, foco, itens.isEmpty),
          sentido: foco == Foco.nenhum ? sentido : 0,
          sliver: _lista(dia, foco, itens),
        ),
      ],
    );
  }

  Widget _lista(DateTime dia, Foco foco, List<ItemAgenda> itens) {
    if (itens.isEmpty && foco != Foco.nenhum) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 48),
          child: NaOnda(
            0,
            child: EstadoVazio(
              icone: Duotone.feito,
              titulo: switch (foco) {
                Foco.atrasados => 'Nenhum atrasado',
                Foco.jaJa => 'Nada na próxima hora',
                _ => 'Nada mais pra hoje',
              },
              texto: 'Toque em Tudo pra ver o dia inteiro.',
            ),
          ),
        ),
      );
    }
    if (itens.isEmpty) {
      final hoje = dia == soDia(DateTime.now());
      return SliverToBoxAdapter(
        child: AnimatedBuilder(
          animation: painel,
          builder: (_, filho) => Padding(
            padding: EdgeInsets.only(top: 24 + 90 * t()),
            child: filho,
          ),
          child: NaOnda(
            0,
            child: EstadoVazio(
              icone: Duotone.agenda,
              titulo: 'Dia livre',
              texto: hoje
                  ? 'Nada marcado pra hoje. Toque no + pra criar um lembrete.'
                  : dia.isBefore(soDia(DateTime.now()))
                  ? 'Nada marcado.'
                  : 'Nada marcado. Toque no + pra criar um lembrete.',
            ),
          ),
        ),
      );
    }
    return SliverMainAxisGroup(
      slivers: [
        if (foco == Foco.nenhum)
          const SliverToBoxAdapter(child: ConviteCalendario()),
        AnimatedBuilder(
          animation: painel,
          builder: (_, _) => ListaViva(
            itens: itens,
            chave: (i) => i.chave,
            construtor: (_, i, ultimo) => LinhaAgenda(
              i,
              altura: lerpDouble(53, 68, t())!,
              // Atrasado de outro dia mostra a data embaixo do nome.
              dia: foco == Foco.atrasados ? dia : null,
              ultima: ultimo,
              folga: folga,
            ),
          ),
        ),
      ],
    );
  }
}

/// Tudo, Pra hoje e Atrasados. Só aparece depois de tocar na contagem do
/// cabeçalho. Quem está vazio some, menos o que está escolhido.
class _FiltrosDaAgenda extends ConsumerWidget {
  const _FiltrosDaAgenda(this.folga);
  final double folga;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (dia, foco) = ref.watch(casaProvider.select((e) => (e.dia, e.foco)));
    final agora = ref.watch(agoraProvider).value ?? DateTime.now();
    final hoje = ref.watch(agendaProvider(dia));
    final atrasados = ref.watch(atrasadosProvider);
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 2),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: folga),
        child: Row(
          spacing: 8,
          children: [
            for (final f in Foco.values)
              if (f == foco ||
                  f == Foco.nenhum ||
                  f != Foco.jaJa &&
                      itensDoFoco(
                        f,
                        agora: agora,
                        hoje: hoje,
                        atrasados: atrasados,
                      ).isNotEmpty)
                Etiqueta(
                  f.nome,
                  ativo: f == foco,
                  aoTocar: () => ref.read(casaProvider.notifier).filtra(f),
                ),
          ],
        ),
      ),
    );
  }
}

class ListaNotas extends ConsumerWidget {
  const ListaNotas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtro = ref.watch(filtroProvider);
    final todas = ref.watch(notasProvider).value ?? const <Nota>[];
    final notas = [
      for (final n in todas)
        if (filtro == 'todas' ||
            (filtro == 'fixadas' ? n.fixada : n.categoria == filtro))
          n,
    ];
    // Fixadas primeiro, só na lista completa.
    final ordem = filtro == 'todas'
        ? [...notas.where((n) => n.fixada), ...notas.where((n) => !n.fixada)]
        : notas;
    final chegando = ref.watch(chegandoProvider);
    return TrocaLista(
      grupo: (filtro, ordem.isEmpty, chegando),
      sliver: chegando
          ? const SliverToBoxAdapter()
          : ordem.isEmpty
          ? SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 40),
                child: NaOnda(
                  0,
                  child: EstadoVazio(
                    icone: Duotone.nota,
                    titulo: todas.isEmpty
                        ? 'Nenhuma nota ainda'
                        : filtro == 'fixadas'
                        ? 'Nenhuma nota fixada'
                        : 'Nenhuma nota nessa categoria',
                    texto: todas.isEmpty
                        ? 'Toque no + e comece em branco ou com um modelo.'
                        : filtro == 'fixadas'
                        ? 'Abra uma nota e toque no pino pra fixar.'
                        : 'Toque no + pra criar a primeira.',
                  ),
                ),
              ),
            )
          : SliverPadding(
              padding: const EdgeInsets.only(top: 6),
              sliver: GradeNotas(ordem),
            ),
    );
  }
}

/// Todas, Fixadas e as categorias. 34 de altura, 48 de toque.
class Filtros extends ConsumerWidget {
  const Filtros({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtro = ref.watch(filtroProvider);
    final notas = ref.watch(notasProvider).value ?? const <Nota>[];
    final usadas = {for (final n in notas) n.categoria};
    final opcoes = [
      ('todas', 'Todas'),
      ('fixadas', 'Fixadas'),
      for (final x
          in ref.watch(categoriasProvider).value ?? const <Categoria>[])
        if (usadas.contains(x.id) || filtro == x.id) (x.id, x.nome),
    ];
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 26),
        itemCount: opcoes.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final (id, nome) = opcoes[i];
          final ativo = filtro == id;
          return NaOnda(
            i,
            child: Etiqueta(
              nome,
              ativo: ativo,
              aoTocar: () => ref.read(filtroProvider.notifier).usa(id),
            ),
          );
        },
      ),
    );
  }
}
