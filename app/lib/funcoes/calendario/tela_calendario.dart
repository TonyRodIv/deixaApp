import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/frase/datas.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/movimento.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/noir.dart';
import '../../base/pecas/tela_noir.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/toque.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';
import '../agenda/linha.dart';
import '../agenda/pontinhos.dart';
import '../inicio/estado.dart';

/// O mês em cima, com pontos na cor da categoria, e o dia embaixo. Subindo a
/// folha, o mês recolhe até sobrar a semana do dia escolhido, e as setas
/// passam a andar de 7 em 7 dias.
class TelaCalendario extends ConsumerStatefulWidget {
  const TelaCalendario({super.key});

  @override
  ConsumerState<TelaCalendario> createState() => _TelaCalendarioState();
}

class _TelaCalendarioState extends ConsumerState<TelaCalendario> {
  late DateTime _mes = DateTime(
    ref.read(casaProvider).dia.year,
    ref.read(casaProvider).dia.month,
  );
  int _sentido = 1, _sentidoDoDia = 1;

  /// 0 com o mês inteiro, 1 só com a semana.
  final _andar = ValueNotifier(0.0);
  bool get _semana => _andar.value > .5;

  @override
  void dispose() {
    _andar.dispose();
    super.dispose();
  }

  void _anda(int n) {
    if (_semana) {
      final dia = ref.read(casaProvider).dia;
      final noMes = dia.year == _mes.year && dia.month == _mes.month;
      ref.read(casaProvider.notifier).dia(maisDias(noMes ? dia : _mes, 7 * n));
    } else {
      _mostra(DateTime(_mes.year, _mes.month + n), n);
    }
  }

  void _mostra(DateTime mes, int sentido) => setState(() {
    _sentido = sentido;
    _mes = mes;
  });

  @override
  Widget build(BuildContext context) {
    final dia = ref.watch(casaProvider.select((e) => e.dia));
    ref.listen(casaProvider.select((e) => e.dia), (antes, d) {
      setState(
        () => _sentidoDoDia = antes != null && d.isBefore(antes) ? -1 : 1,
      );
      final mes = DateTime(d.year, d.month);
      if (_semana && mes != _mes) _mostra(mes, mes.isAfter(_mes) ? 1 : -1);
    });
    final alta = MediaQuery.sizeOf(context).height > 900 ? 48.0 : 43.0;
    final base = MediaQuery.viewPaddingOf(context).bottom;
    return TelaNoirQueSobe(
      andar: _andar,
      resto: alta + 18,
      fixo: _CabecaMes(_mes, sentido: _sentido, andar: _andar, aoAndar: _anda),
      topo: Column(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragEnd: (d) {
              final v = d.primaryVelocity ?? 0;
              if (v.abs() > 200) _anda(v < 0 ? 1 : -1);
            },
            child: AndaPraLado(
              passo: _mes,
              sentido: _sentido,
              distancia: .15,
              child: _GradeMes(_mes, escolhido: dia, andar: _andar, alta: alta),
            ),
          ),
          const SizedBox(height: 18),
        ],
      ),
      titulo: Padding(
        padding: const EdgeInsets.fromLTRB(26, 2, 26, 8),
        child: TituloDoDia(dia, sentido: _sentidoDoDia),
      ),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(26, 0, 26, base + 110),
          sliver: ListaDoDia(dia, sentido: _sentidoDoDia),
        ),
      ],
    );
  }
}

/// Nome do mês, setas e os nomes dos dias.
class _CabecaMes extends StatelessWidget {
  const _CabecaMes(
    this.mes, {
    required this.sentido,
    required this.andar,
    required this.aoAndar,
  });
  final DateTime mes;
  final int sentido;
  final ValueNotifier<double> andar;
  final ValueChanged<int> aoAndar;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 26),
        child: Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    TextoQueTroca(
                      maiuscula(meses[mes.month - 1]),
                      sentido: sentido,
                      estilo: Textos.tituloTela.copyWith(
                        color: Paleta.neutral0,
                      ),
                    ),
                    const SizedBox(width: 10),
                    TextoQueTroca(
                      '${mes.year}',
                      sentido: sentido,
                      estilo: Textos.itemTitulo.copyWith(
                        color: Paleta.neutral500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            ValueListenableBuilder(
              valueListenable: andar,
              builder: (_, t, _) => Row(
                spacing: Espacos.grupo,
                children: [
                  for (final (i, icone, doMes, daSemana) in const [
                    (
                      -1,
                      LucideIcons.chevron_left,
                      'Mês anterior',
                      'Semana anterior',
                    ),
                    (
                      1,
                      LucideIcons.chevron_right,
                      'Próximo mês',
                      'Próxima semana',
                    ),
                  ])
                    BotaoIcone(
                      icone,
                      rotulo: t > .5 ? daSemana : doMes,
                      cor: Paleta.neutral0,
                      fundo: Paleta.neutral800,
                      forma: Quatro.grupo(i < 0 ? 0 : 1, 2),
                      aoTocar: () => aoAndar(i),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 26),
        child: Row(
          children: [
            for (final d in diasCurtos)
              Expanded(
                child: Text(
                  d,
                  textAlign: TextAlign.center,
                  style: Textos.apoioMinimo.copyWith(color: Paleta.neutral500),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 4),
    ],
  );
}

/// O mês aberto na coluna da esquerda, em tela grande. Quem mostra o dia é o
/// painel do lado, então aqui nada recolhe.
class MesNaColuna extends ConsumerStatefulWidget {
  const MesNaColuna({super.key, this.alta = 48});
  final double alta;

  @override
  ConsumerState<MesNaColuna> createState() => _MesNaColunaState();
}

class _MesNaColunaState extends ConsumerState<MesNaColuna> {
  late DateTime _mes = _doDia(ref.read(casaProvider).dia);
  final _andar = ValueNotifier(0.0);
  int _sentido = 1;

  static DateTime _doDia(DateTime d) => DateTime(d.year, d.month);

  @override
  void dispose() {
    _andar.dispose();
    super.dispose();
  }

  void _anda(int n) => _mostra(DateTime(_mes.year, _mes.month + n));

  void _mostra(DateTime mes) {
    if (mes == _mes) return;
    setState(() {
      _sentido = mes.isAfter(_mes) ? 1 : -1;
      _mes = mes;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dia = ref.watch(casaProvider.select((e) => e.dia));
    ref.listen(casaProvider.select((e) => e.dia), (_, d) => _mostra(_doDia(d)));
    return Column(
      children: [
        _CabecaMes(_mes, sentido: _sentido, andar: _andar, aoAndar: _anda),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragEnd: (d) {
            final v = d.primaryVelocity ?? 0;
            if (v.abs() > 200) _anda(v < 0 ? 1 : -1);
          },
          child: AndaPraLado(
            passo: _mes,
            sentido: _sentido,
            distancia: .15,
            child: _GradeMes(
              _mes,
              escolhido: dia,
              andar: _andar,
              alta: widget.alta,
            ),
          ),
        ),
      ],
    );
  }
}

/// O dia por extenso e quantos lembretes faltam.
class TituloDoDia extends ConsumerWidget {
  const TituloDoDia(this.dia, {super.key, required this.sentido});
  final DateTime dia;
  final int sentido;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.cores;
    final faltam = ref
        .watch(agendaProvider(dia))
        .where((i) => !i.feito && !i.feriado)
        .length;
    return Row(
      children: [
        Expanded(
          child: TextoQueTroca(
            '${maiuscula(diasInteiros[diaDaSemana(dia)])}, ${dia.day}',
            sentido: sentido,
            estilo: Textos.tituloPainel.copyWith(color: c.textPrimary),
          ),
        ),
        TextoQueTroca(
          faltam == 0
              ? ''
              : '$faltam ${faltam == 1 ? 'lembrete' : 'lembretes'}',
          sentido: sentido,
          alinha: Alignment.centerRight,
          estilo: Textos.apoioTexto.copyWith(
            color: c.textSecondary,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}

/// O que tem no dia, em sliver.
class ListaDoDia extends ConsumerWidget {
  const ListaDoDia(
    this.dia, {
    super.key,
    required this.sentido,
    this.folga = 0,
  });
  final double folga;
  final DateTime dia;
  final int sentido;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itens = ref.watch(agendaProvider(dia));
    return TrocaLista(
      grupo: (dia, itens.isEmpty),
      sentido: sentido,
      sliver: itens.isEmpty
          ? SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 16),
                child: NaOnda(
                  0,
                  child: EstadoVazio(
                    icone: Duotone.agenda,
                    titulo: 'Dia livre',
                    texto: dia.isBefore(soDia(DateTime.now()))
                        ? 'Nada marcado.'
                        : 'Nada marcado. Toque no + pra criar um lembrete.',
                  ),
                ),
              ),
            )
          : ListaViva(
              itens: itens,
              chave: (i) => i.chave,
              construtor: (_, i, ultimo) =>
                  LinhaAgenda(i, ultima: ultimo, folga: folga),
            ),
    );
  }
}

class _GradeMes extends StatelessWidget {
  const _GradeMes(
    this.mes, {
    required this.escolhido,
    required this.andar,
    required this.alta,
  });
  final DateTime mes;
  final DateTime escolhido;
  final ValueNotifier<double> andar;
  final double alta;

  @override
  Widget build(BuildContext context) {
    final vazios = diaDaSemana(mes);
    final dias = DateTime(mes.year, mes.month + 1, 0).day;
    final semanas = (vazios + dias + 6) ~/ 7;
    final hoje = soDia(DateTime.now());
    // A semana que fica quando o mês recolhe.
    final passo = entreDias(maisDias(mes, -vazios), escolhido);
    final linha = passo < 0 || passo >= semanas * 7 ? 0 : passo ~/ 7;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: TweenAnimationBuilder(
        tween: Tween<double>(end: linha.toDouble()),
        duration: Movimento.tempo(context, Tempos.troca),
        curve: Curvas.entra,
        builder: (_, linha, grade) => AnimatedBuilder(
          animation: andar,
          builder: (_, grade) => ClipRect(
            clipper: _Janela(alta * (1 + (semanas - 1) * (1 - andar.value))),
            child: Transform.translate(
              offset: Offset(0, -linha * alta * andar.value),
              child: grade,
            ),
          ),
          child: grade,
        ),
        child: Column(
          children: [
            for (var s = 0; s < semanas; s++)
              Row(
                children: [
                  for (var k = 0; k < 7; k++)
                    Expanded(child: _casa(s * 7 + k - vazios + 1, dias, hoje)),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _casa(int n, int dias, DateTime hoje) {
    final d = DateTime(mes.year, mes.month, n);
    final dia = _Dia(d, hoje: d == hoje, ativo: d == escolhido, alta: alta);
    if (n >= 1 && n <= dias) return dia;
    // Dia do mês vizinho: só aparece pra semana ter os 7.
    return AnimatedBuilder(
      animation: andar,
      builder: (_, filho) => IgnorePointer(
        ignoring: andar.value < .5,
        child: ExcludeSemantics(
          excluding: andar.value < .5,
          child: Opacity(opacity: andar.value * .6, child: filho),
        ),
      ),
      child: dia,
    );
  }
}

/// Só a parte de cima da grade aparece, com a altura que a folha deixa livre.
class _Janela extends CustomClipper<Rect> {
  const _Janela(this.altura);
  final double altura;

  @override
  Rect getClip(Size s) => Rect.fromLTWH(0, 0, s.width, altura);

  @override
  bool shouldReclip(_Janela velha) => velha.altura != altura;
}

class _Dia extends ConsumerWidget {
  const _Dia(
    this.d, {
    required this.hoje,
    required this.ativo,
    required this.alta,
  });
  final DateTime d;
  final bool hoje;
  final bool ativo;
  final double alta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itens = ref.watch(agendaProvider(d));
    final n = itens.where((i) => !i.feito && !i.feriado).length;
    return Toque(
      aoTocar: () => ref.read(casaProvider.notifier).dia(d),
      rotulo: [
        diaEMes(d),
        for (final i in itens)
          if (i.feriado) i.titulo,
        if (n > 0) n == 1 ? '1 lembrete' : '$n lembretes',
      ].join(', '),
      escolhido: ativo,
      child: FormaViva(
        altura: alta,
        cor: Cores.noturno.accentPrimary.withValues(alpha: ativo ? 1 : 0),
        cantos: const Quatro.todos(Raios.lg),
        borda: hoje && !ativo
            ? const BorderSide(color: Paleta.neutral600, width: 1.5)
            : BorderSide.none,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${d.day}',
              style: Textos.itemTitulo.copyWith(
                color: ativo ? Paleta.neutral900 : Paleta.neutral0,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 4),
            Pontinhos(
              d,
              cores: Cores.noturno,
              cor: ativo ? Paleta.neutral900 : null,
            ),
          ],
        ),
      ),
    );
  }
}
