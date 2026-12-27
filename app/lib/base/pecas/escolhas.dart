import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../cantos/cantos.dart';
import '../frase/datas.dart';
import '../movimento.dart';
import '../tema/tema.dart';
import 'botoes.dart';
import 'campo.dart';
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
      aoTocar: passou
          ? null
          : () {
              if (!escolhido) Vibra.selecao();
              widget.aoEscolher(d);
            },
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

/// Menos, hora e mais, de 5 em 5. Segurar continua andando. Tocar na hora ou
/// nos minutos deixa digitar.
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
            Expanded(child: _HoraDigitada(hora, aoMudar)),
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

/// Dois campos de dois números. Completou a hora, vai pros minutos.
class _HoraDigitada extends StatefulWidget {
  const _HoraDigitada(this.hora, this.aoMudar);
  final int hora;
  final ValueChanged<int> aoMudar;

  @override
  State<_HoraDigitada> createState() => _HoraDigitadaState();
}

class _HoraDigitadaState extends State<_HoraDigitada> {
  late final _textos = [
    for (final n in _partes) TextEditingController(text: _dois(n)),
  ];
  late final _focos = [
    for (var i = 0; i < 2; i++) FocusNode()..addListener(() => _focou(i)),
  ];

  /// A última hora que saiu daqui. Se a de fora for outra, foi a seta ou o
  /// atalho, e os campos acompanham.
  late int _minha = widget.hora;

  /// Pela última que saiu: o foco muda antes de a tela redesenhar.
  List<int> get _partes => [_minha ~/ 60, _minha % 60];
  static String _dois(int n) => '$n'.padLeft(2, '0');

  @override
  void didUpdateWidget(_HoraDigitada o) {
    super.didUpdateWidget(o);
    if (widget.hora == _minha) return;
    _minha = widget.hora;
    for (var i = 0; i < 2; i++) {
      _escreve(i);
    }
  }

  @override
  void dispose() {
    for (final t in _textos) {
      t.dispose();
    }
    for (final f in _focos) {
      f.dispose();
    }
    super.dispose();
  }

  void _escreve(int i) {
    final t = _dois(_partes[i]);
    _textos[i].value = TextEditingValue(
      text: t,
      // Com o campo aberto, o próximo número digitado troca tudo.
      selection: _focos[i].hasFocus
          ? TextSelection(baseOffset: 0, extentOffset: t.length)
          : TextSelection.collapsed(offset: t.length),
    );
  }

  void _focou(int i) {
    if (!mounted) return;
    _escreve(i);
    setState(() {});
    if (!_focos[i].hasFocus) return;
    // O toque põe o cursor depois do foco: marca tudo em seguida.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _focos[i].hasFocus) _escreve(i);
    });
  }

  void _digitou(int i, String t) {
    final n = int.tryParse(t);
    if (n == null) return;
    final p = _partes;
    p[i] = n;
    _minha = p[0] * 60 + p[1];
    widget.aoMudar(_minha);
    // De 3 a 9 não tem segundo número na hora. Nos minutos, de 6 a 9.
    if (t.length < 2 && n < (i == 0 ? 3 : 6)) return;
    i == 0 ? _focos[1].requestFocus() : _focos[1].unfocus();
  }

  Widget _campo(int i) {
    final c = context.cores;
    final aberto = _focos[i].hasFocus;
    return Semantics(
      label: i == 0 ? 'Hora' : 'Minutos',
      child: AnimatedContainer(
        duration: Movimento.tempo(context, Tempos.concluir),
        width: 60,
        height: 48,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: c.surfaceContainerHigh,
          shape: Cantos.todos(
            Raios.lg,
            borda: BorderSide(
              width: 2,
              color: c.accentPrimary.withValues(alpha: aberto ? 1 : 0),
            ),
          ),
        ),
        child: Entrada(
          controle: _textos[i],
          foco: _focos[i],
          centro: true,
          tipo: TextInputType.number,
          acao: i == 0 ? TextInputAction.next : TextInputAction.done,
          corrige: false,
          formatos: [
            FilteringTextInputFormatter.digitsOnly,
            TextInputFormatter.withFunction(
              (antes, novo) =>
                  novo.text.length > 2 ||
                      (int.tryParse(novo.text) ?? 0) > (i == 0 ? 23 : 59)
                  ? antes
                  : novo,
            ),
          ],
          aoMudar: (t) => _digitou(i, t),
          estilo: Textos.tituloNota.copyWith(
            color: c.textPrimary,
            fontSize: 28,
            height: 1.2,
            fontFeatures: _tabular,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _campo(0),
        ExcludeSemantics(
          child: SizedBox(
            width: 18,
            child: Text(
              ':',
              textAlign: TextAlign.center,
              style: Textos.tituloNota.copyWith(
                color: context.cores.textPrimary,
                fontSize: 28,
                height: 1.2,
              ),
            ),
          ),
        ),
        _campo(1),
      ],
    ),
  );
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
    Vibra.selecao();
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
