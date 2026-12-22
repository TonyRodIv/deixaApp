import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../cantos/cantos.dart';
import '../frase/datas.dart';
import '../movimento.dart';
import '../tema/tema.dart';
import 'botoes.dart';
import 'forma_viva.dart';
import 'toque.dart';

/// Mês com os dias que já passaram apagados. Hoje tem contorno.
class EscolheDia extends StatefulWidget {
  const EscolheDia({super.key, required this.dia, required this.aoEscolher});
  final DateTime? dia;
  final ValueChanged<DateTime> aoEscolher;

  @override
  State<EscolheDia> createState() => _EscolheDiaState();
}

class _EscolheDiaState extends State<EscolheDia> {
  late DateTime _mes = _primeiro(widget.dia ?? DateTime.now());

  static DateTime _primeiro(DateTime d) => DateTime(d.year, d.month);

  @override
  void didUpdateWidget(EscolheDia velho) {
    super.didUpdateWidget(velho);
    if (widget.dia != velho.dia && widget.dia != null) {
      _mes = _primeiro(widget.dia!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final hoje = soDia(DateTime.now());
    final vazios = diaDaSemana(_mes);
    final dias = DateTime(_mes.year, _mes.month + 1, 0).day;
    final podeVoltar = _mes.isAfter(_primeiro(hoje));
    return Column(
      children: [
        Row(
          children: [
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${meses[_mes.month - 1]} de ${_mes.year}',
                style: Textos.itemTitulo.copyWith(color: c.textPrimary),
              ),
            ),
            BotaoIcone(
              LucideIcons.chevron_left,
              rotulo: 'Mês anterior',
              altura: 44,
              fundo: c.surfaceContainerHigh,
              forma: const Quatro.lados(Raios.lg, Raios.sm),
              aoTocar: podeVoltar
                  ? () => setState(
                      () => _mes = DateTime(_mes.year, _mes.month - 1),
                    )
                  : null,
            ),
            const SizedBox(width: Espacos.grupo),
            BotaoIcone(
              LucideIcons.chevron_right,
              rotulo: 'Próximo mês',
              altura: 44,
              fundo: c.surfaceContainerHigh,
              forma: const Quatro.lados(Raios.sm, Raios.lg),
              aoTocar: () =>
                  setState(() => _mes = DateTime(_mes.year, _mes.month + 1)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final d in diasCurtos)
              Expanded(
                child: Text(
                  d,
                  textAlign: TextAlign.center,
                  style: Textos.apoioMinimo.copyWith(color: c.textSecondary),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var i = 0; i < (vazios + dias + 6) ~/ 7; i++)
          Row(
            children: [
              for (var k = 0; k < 7; k++)
                Expanded(
                  child: Builder(
                    builder: (_) {
                      final n = i * 7 + k - vazios + 1;
                      if (n < 1 || n > dias) return const SizedBox(height: 44);
                      return _dia(c, DateTime(_mes.year, _mes.month, n), hoje);
                    },
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _dia(Cores c, DateTime d, DateTime hoje) {
    final escolhido = widget.dia != null && soDia(widget.dia!) == d;
    final passou = d.isBefore(hoje);
    return Toque(
      aoTocar: passou ? null : () => widget.aoEscolher(d),
      escolhido: escolhido,
      rotulo: diaEMes(d),
      child: FormaViva(
        altura: 44,
        fora: const EdgeInsets.symmetric(horizontal: 1),
        alinha: Alignment.center,
        cor: c.accentPrimary.withValues(alpha: escolhido ? 1 : 0),
        cantos: const Quatro.todos(Raios.lg),
        borda: d == hoje && !escolhido
            ? BorderSide(color: c.textSecondary, width: 1.5)
            : BorderSide.none,
        child: Text(
          '${d.day}',
          style: Textos.itemTitulo.copyWith(
            color: escolhido
                ? c.accentOnPrimary
                : passou
                ? c.textSecondary.withValues(alpha: .55)
                : c.textPrimary,
          ),
        ),
      ),
    );
  }
}

const _tabular = [FontFeature.tabularFigures()];

/// Menos, hora e mais. Segurar continua andando.
class EscolheHora extends StatelessWidget {
  const EscolheHora({
    super.key,
    required this.hora,
    required this.aoMudar,
    this.atalhos = true,
    this.fundo,
  });

  final int hora;
  final ValueChanged<int> aoMudar;
  final bool atalhos;
  final Color? fundo;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Column(
      children: [
        Row(
          children: [
            _Passo(
              icone: LucideIcons.minus,
              rotulo: '5 minutos antes',
              aoAndar: () => aoMudar((((hora - 1) ~/ 5) * 5 + 1440) % 1440),
              zero: hora == 0 ? () => aoMudar(1435) : null,
            ),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  horaTexto(hora),
                  textAlign: TextAlign.center,
                  style: Textos.tituloNota.copyWith(
                    color: c.textPrimary,
                    fontFeatures: _tabular,
                  ),
                ),
              ),
            ),
            _Passo(
              icone: LucideIcons.plus,
              rotulo: '5 minutos depois',
              aoAndar: () => aoMudar(((hora ~/ 5) * 5 + 5) % 1440),
            ),
          ],
        ),
        if (atalhos) ...[
          const SizedBox(height: 12),
          GrupoConectado<int>(
            altura: 46,
            fonte: 14,
            fundo: c.surfaceContainerHigh,
            partes: const [
              Parte(540, texto: '09:00'),
              Parte(840, texto: '14:00'),
              Parte(1080, texto: '18:00'),
              Parte(1200, texto: '20:00'),
            ],
            ativo: (v) => v == hora,
            aoEscolher: aoMudar,
          ),
        ],
      ],
    );
  }
}

class _Passo extends StatefulWidget {
  const _Passo({
    required this.icone,
    required this.rotulo,
    required this.aoAndar,
    this.zero,
  });
  final IconData icone;
  final String rotulo;
  final VoidCallback aoAndar;
  final VoidCallback? zero;

  @override
  State<_Passo> createState() => _PassoState();
}

class _PassoState extends State<_Passo> {
  Timer? _anda;

  void _um() {
    (widget.zero ?? widget.aoAndar)();
  }

  void _para() {
    _anda?.cancel();
    _anda = null;
  }

  @override
  void dispose() {
    _para();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onLongPressStart: (_) =>
        _anda = Timer.periodic(const Duration(milliseconds: 90), (_) => _um()),
    onLongPressEnd: (_) => _para(),
    onLongPressCancel: _para,
    child: BotaoIcone(
      widget.icone,
      rotulo: widget.rotulo,
      largura: 48,
      altura: 48,
      fundo: context.cores.surfaceContainerHigh,
      aoTocar: _um,
    ),
  );
}

/// Caixa de concluir. O check aparece em 0,2 s.
class CaixaCheck extends StatelessWidget {
  const CaixaCheck({
    super.key,
    required this.feito,
    required this.aoTocar,
    this.tamanho = 22,
    this.rotulo = 'Concluir',
    this.solta = false,
  });

  final bool feito;
  final VoidCallback? aoTocar;
  final double tamanho;
  final String rotulo;

  /// Na nota ela fica à esquerda e na altura da primeira linha.
  final bool solta;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Semantics(
      checked: feito,
      label: rotulo,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: aoTocar,
        child: SizedBox(
          width: solta ? tamanho : 44,
          height: solta ? tamanho : 48,
          child: Align(
            alignment: Alignment.centerRight,
            child: AnimatedContainer(
              duration: Movimento.tempo(context, Tempos.concluir),
              width: tamanho,
              height: tamanho,
              decoration: ShapeDecoration(
                color: c.accentPrimary.withValues(alpha: feito ? 1 : 0),
                shape: Cantos.todos(
                  Raios.sm,
                  borda: BorderSide(
                    width: 1.25,
                    color: feito ? c.accentPrimary : Paleta.neutral500,
                  ),
                ),
              ),
              child: AnimatedScale(
                scale: feito ? 1 : 0,
                duration: Movimento.tempo(context, Tempos.concluir),
                curve: Curvas.salta,
                child: Icon(
                  LucideIcons.check,
                  size: tamanho * .66,
                  color: c.accentOnPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
