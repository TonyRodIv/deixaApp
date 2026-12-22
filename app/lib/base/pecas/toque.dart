import 'dart:async';

import 'package:flutter/widgets.dart';

import '../movimento.dart';

/// Conta pra quem está dentro se o dedo está em cima.
class Apertado extends InheritedWidget {
  const Apertado({super.key, required this.sim, required super.child});
  final bool sim;

  static bool de(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<Apertado>()?.sim ?? false;

  @override
  bool updateShouldNotify(Apertado velho) => velho.sim != sim;
}

/// Encolhe pra 97% no toque e volta ao soltar. Tem nome pro leitor de tela.
class Toque extends StatefulWidget {
  const Toque({
    super.key,
    required this.aoTocar,
    required this.child,
    this.rotulo,
    this.escolhido,
    this.aoSegurar,
    this.encolhe = true,
  });

  final VoidCallback? aoTocar;
  final VoidCallback? aoSegurar;
  final Widget child;
  final String? rotulo;
  final bool? escolhido;
  final bool encolhe;

  @override
  State<Toque> createState() => _ToqueState();
}

class _ToqueState extends State<Toque> {
  bool _apertado = false;
  Timer? _solta;
  final _tempo = Stopwatch();

  void _aperta() {
    if (widget.aoTocar == null) return;
    _solta?.cancel();
    _tempo
      ..reset()
      ..start();
    if (!_apertado) setState(() => _apertado = true);
  }

  /// Toque rápido também precisa aparecer, então segura a forma um instante.
  void _larga() {
    if (!_apertado) return;
    final falta = Tempos.apertar - _tempo.elapsed;
    _solta?.cancel();
    _solta = Timer(falta.isNegative ? Duration.zero : falta, () {
      if (mounted) setState(() => _apertado = false);
    });
  }

  @override
  void dispose() {
    _solta?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final toca = widget.aoTocar;
    return Semantics(
      button: true,
      label: widget.rotulo,
      selected: widget.escolhido,
      enabled: toca != null,
      excludeSemantics: widget.rotulo != null,
      onTap: widget.rotulo == null ? null : toca,
      onLongPress: widget.rotulo == null ? null : widget.aoSegurar,
      child: MouseRegion(
        cursor: toca == null ? MouseCursor.defer : SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: toca,
          onLongPress: widget.aoSegurar,
          onTapDown: (_) => _aperta(),
          onTapUp: (_) => _larga(),
          onTapCancel: _larga,
          child: Apertado(
            sim: _apertado,
            child: AnimatedScale(
              scale: _apertado && widget.encolhe && !Movimento.parado(context)
                  ? .97
                  : 1,
              duration: Tempos.concluir,
              curve: Curvas.entra,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
