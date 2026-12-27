import 'dart:async';

import 'package:flutter/widgets.dart';

import '../movimento.dart';
import 'desfoque.dart';

/// Uma linha só. O que não cabe rola devagar, sempre pro mesmo lado, e dá a
/// volta sem parar. Dentro de [RolamJuntos], no compasso dos outros. A cada volta espera um pouco no começo, pra dar tempo de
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
  static const _ponta = 16.0;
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
    _anda = AnimationController(vsync: this)
      ..addListener(_poe)
      ..addStatusListener((s) {
        if (s.isCompleted) _grupo == null ? _comeca() : _grupo!._chegou(this);
      });
  }

  _Grupo? _grupo;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _grupo = context.dependOnInheritedWidgetOfExactType<_NoGrupo>()?.grupo;
  }

  void _comeca() {
    if (mounted && _rola) _anda.forward(from: 0);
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
        );
      _grupo == null ? _comeca() : _grupo!._entra(this);
    } else {
      _grupo?._sai(this);
    }
    return true;
  }

  @override
  void didUpdateWidget(TextoQueRola velho) {
    super.didUpdateWidget(velho);
    if (velho.texto == widget.texto && velho.estilo == widget.estilo) return;
    // Outro texto: mede de novo, com uma cópia só.
    _anda.stop();
    _grupo?._sai(this);
    if (_rolagem.hasClients) _rolagem.jumpTo(0);
    _rola = false;
    _largura = 0;
  }

  @override
  void dispose() {
    _grupo?._sai(this);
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
        // Quem rola não redesenha a máscara: sem isto, o fade da esquerda ficava
        // aceso com o texto já parado.
        child: ListenableBuilder(
          listenable: _rolagem,
          child: linha,
          builder: (_, linha) => ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (r) {
              final x = _rolagem.hasClients ? _rolagem.offset : 0.0;
              // Parado no começo, a primeira letra aparece inteira.
              final esquerda = _rola
                  ? 1 - (x / _ponta).clamp(0.0, 1.0) * (x < _volta - .5 ? 1 : 0)
                  : 1.0;
              final b = (_ponta / r.width).clamp(0.0, .5);
              Color cor(double o) => Color.fromRGBO(0, 0, 0, o);
              const n = 6;
              return LinearGradient(
                colors: [
                  for (var i = 0; i <= n; i++)
                    cor(esquerda + (1 - esquerda) * Esfumado.curva(i / n)),
                  for (var i = n; i >= 0; i--)
                    cor(_rola ? Esfumado.curva(i / n) : 1),
                ],
                stops: [
                  for (var i = 0; i <= n; i++) b * i / n,
                  for (var i = n; i >= 0; i--) 1 - b * i / n,
                ],
              ).createShader(r);
            },
            // Sempre aqui: pôr e tirar recriaria a rolagem no meio do quadro.
            child: ClipRect(clipper: _SemLasca(_rolagem, _rola), child: linha),
          ),
        ),
      ),
    );
  }
}

/// A máscara não cobre a última fração de pixel da borda, e sobrava ali uma
/// lasca da letra. O texto termina 1 antes.
class _SemLasca extends CustomClipper<Rect> {
  _SemLasca(this.rolagem, this.rola) : super(reclip: rolagem);
  final ScrollController rolagem;
  final bool rola;

  @override
  Rect getClip(Size s) {
    if (!rola) return Offset.zero & s;
    final andou = rolagem.hasClients && rolagem.offset > .5;
    return Rect.fromLTRB(andou ? 1 : 0, 0, s.width - 1, s.height);
  }

  @override
  bool shouldReclip(_SemLasca velho) =>
      velho.rola != rola || velho.rolagem != rolagem;
}

/// Os textos daqui rolam no mesmo compasso: começam juntos, e quem termina
/// antes espera os outros.
class RolamJuntos extends StatefulWidget {
  const RolamJuntos({super.key, required this.child});
  final Widget child;

  @override
  State<RolamJuntos> createState() => _RolamJuntosState();
}

class _RolamJuntosState extends State<RolamJuntos> {
  final _grupo = _Grupo();

  @override
  Widget build(BuildContext context) => _NoGrupo(_grupo, child: widget.child);
}

class _NoGrupo extends InheritedWidget {
  const _NoGrupo(this.grupo, {required super.child});
  final _Grupo grupo;

  @override
  bool updateShouldNotify(_NoGrupo velho) => velho.grupo != grupo;
}

class _Grupo {
  final _todos = <_TextoQueRolaState>{}, _prontos = <_TextoQueRolaState>{};

  void _entra(_TextoQueRolaState t) {
    _todos.add(t);
    _vai();
  }

  void _chegou(_TextoQueRolaState t) {
    _prontos.add(t);
    if (_prontos.length == _todos.length) _vai();
  }

  void _sai(_TextoQueRolaState t) {
    _prontos.remove(t);
    if (!_todos.remove(t) || _todos.isEmpty) return;
    // Pode estar saindo da tela: o recomeço espera o quadro acabar.
    if (_prontos.length == _todos.length) scheduleMicrotask(_vai);
  }

  void _vai() {
    _prontos.clear();
    for (final t in _todos) {
      t._comeca();
    }
  }
}
