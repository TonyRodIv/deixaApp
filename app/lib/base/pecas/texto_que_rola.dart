import 'package:flutter/widgets.dart';

import '../movimento.dart';

/// Uma linha só. O que não cabe rola devagar, sempre pro mesmo lado, e dá a
/// volta sem parar. A cada volta espera um pouco no começo, pra dar tempo de
/// ler. Sem movimento ou na economia, corta com reticências.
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
  static const _passo = 26.0;

  /// Segundos parado no começo de cada volta.
  static const _pausa = 2.6;

  /// Entre o fim do texto e o começo da cópia que vem atrás.
  static const _vao = 36.0;

  late final AnimationController _anda;
  final _rolagem = ScrollController();
  double _largura = 0;
  bool _rola = false;

  double get _volta => _largura + _vao;

  @override
  void initState() {
    super.initState();
    _anda = AnimationController(vsync: this)..addListener(_poe);
  }

  void _poe() {
    if (!_rolagem.hasClients) return;
    final t = _anda.value * (_pausa + _volta / _passo);
    _rolagem.jumpTo(((t - _pausa) * _passo).clamp(0, _volta));
  }

  bool _mediu(ScrollMetricsNotification n) {
    final m = n.metrics;
    final tudo = m.maxScrollExtent + m.viewportDimension;
    final largura = _rola ? (tudo - _vao) / 2 : tudo;
    final rola = _rola
        ? largura > m.viewportDimension + .5
        : m.maxScrollExtent > .5;
    if (rola == _rola && (largura - _largura).abs() < .5) return true;
    _anda.stop();
    if (_rolagem.hasClients) _rolagem.jumpTo(0);
    setState(() {
      _rola = rola;
      _largura = largura;
    });
    if (rola) {
      _anda
        ..duration = Duration(
          milliseconds: (1000 * (_pausa + _volta / _passo)).round(),
        )
        ..repeat();
    }
    return true;
  }

  @override
  void didUpdateWidget(TextoQueRola velho) {
    super.didUpdateWidget(velho);
    if (velho.texto == widget.texto && velho.estilo == widget.estilo) return;
    // Outro texto: mede de novo, com uma cópia só.
    _anda.stop();
    if (_rolagem.hasClients) _rolagem.jumpTo(0);
    _rola = false;
    _largura = 0;
  }

  @override
  void dispose() {
    _anda.dispose();
    _rolagem.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texto = Text(
      widget.texto,
      maxLines: 1,
      softWrap: false,
      style: widget.estilo,
    );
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
        child: Row(
          children: [
            texto,
            if (_rola) ...[const SizedBox(width: _vao), texto],
          ],
        ),
      ),
    );
    // A ponta esmaece: o corte seco parecia defeito. Só quem rola precisa.
    return Semantics(
      label: widget.texto,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (r) {
            final x = _rolagem.hasClients ? _rolagem.offset : 0.0;
            // Parado no começo, a primeira letra aparece inteira.
            final esquerda = _rola
                ? 1 - (x / 12).clamp(0.0, 1.0) * (x < _volta - .5 ? 1 : 0)
                : 1.0;
            final b = (12 / r.width).clamp(0.0, .5);
            Color cor(double o) => Color.fromRGBO(0, 0, 0, o);
            return LinearGradient(
              colors: [cor(esquerda), cor(1), cor(1), cor(_rola ? 0 : 1)],
              stops: [0, b, 1 - b, 1],
            ).createShader(r);
          },
          child: linha,
        ),
      ),
    );
  }
}
