import 'package:flutter/widgets.dart';

import '../movimento.dart';

/// Uma linha só. O que não cabe rola devagar pro lado e volta, três vezes, e
/// aí descansa no começo. Sem movimento ou na economia, corta com reticências.
class TextoQueRola extends StatefulWidget {
  const TextoQueRola(this.texto, {super.key, required this.estilo});
  final String texto;
  final TextStyle estilo;

  @override
  State<TextoQueRola> createState() => _TextoQueRolaState();
}

class _TextoQueRolaState extends State<TextoQueRola>
    with SingleTickerProviderStateMixin {
  /// Por segundo. Dá pra ler sem correr atrás.
  static const _passo = 22.0;
  static const _pausa = 1.6;
  static const _vezes = 3;

  late final AnimationController _anda;
  final _rolagem = ScrollController();
  double _sobra = 0;

  @override
  void initState() {
    super.initState();
    _anda = AnimationController(vsync: this)..addListener(_poe);
  }

  void _poe() {
    if (!_rolagem.hasClients) return;
    final ida = _sobra / _passo, total = 2 * (_pausa + ida);
    final t = _anda.value * total;
    _rolagem.jumpTo(switch (t) {
      < _pausa => 0,
      _ when t < _pausa + ida => (t - _pausa) * _passo,
      _ when t < 2 * _pausa + ida => _sobra,
      _ => ((total - t) * _passo).clamp(0, _sobra),
    });
  }

  bool _mediu(ScrollMetricsNotification n) {
    final sobra = n.metrics.maxScrollExtent;
    if (sobra == _sobra) return true;
    setState(() => _sobra = sobra);
    _anda.stop();
    if (_rolagem.hasClients) _rolagem.jumpTo(0);
    if (sobra > 0) {
      _anda
        ..duration = Duration(
          milliseconds: (2000 * (_pausa + sobra / _passo)).round(),
        )
        ..repeat(count: _vezes);
    }
    return true;
  }

  @override
  void dispose() {
    _anda.dispose();
    _rolagem.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (Movimento.reduzido(context)) {
      return Text(
        widget.texto,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: widget.estilo,
      );
    }
    final linha = NotificationListener<ScrollMetricsNotification>(
      onNotification: _mediu,
      child: SingleChildScrollView(
        controller: _rolagem,
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: Text(
          widget.texto,
          maxLines: 1,
          softWrap: false,
          style: widget.estilo,
        ),
      ),
    );
    // A ponta esmaece: o corte seco parecia defeito.
    return Semantics(
      label: widget.texto,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (r) {
            final x = _rolagem.hasClients ? _rolagem.offset : 0.0;
            double borda(double falta) => 1 - (falta / 12).clamp(0.0, 1.0);
            final b = (12 / r.width).clamp(0.0, .5);
            Color cor(double o) => Color.fromRGBO(0, 0, 0, o);
            return LinearGradient(
              colors: [cor(borda(x)), cor(1), cor(1), cor(borda(_sobra - x))],
              stops: [0, b, 1 - b, 1],
            ).createShader(r);
          },
          child: linha,
        ),
      ),
    );
  }
}
