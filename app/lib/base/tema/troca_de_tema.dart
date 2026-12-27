import 'dart:ui' as ui;

import 'package:flutter/material.dart' show Theme;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../movimento.dart';

/// De claro pra noturno, a tela inteira muda ao mesmo tempo: a nova já entra
/// pronta e a antiga, que vira uma imagem, some por cima dela. Antes, cada peça
/// trocava de cor no próprio tempo.
class TrocaDeTema extends StatefulWidget {
  const TrocaDeTema({super.key, required this.child});
  final Widget child;

  @override
  State<TrocaDeTema> createState() => _TrocaDeTemaState();
}

class _TrocaDeTemaState extends State<TrocaDeTema>
    with SingleTickerProviderStateMixin {
  final _tela = GlobalKey();
  late final AnimationController _some;
  Brightness? _brilho;
  ui.Image? _antes;

  @override
  void initState() {
    super.initState();
    _some = AnimationController(vsync: this, duration: Tempos.troca)
      ..addStatusListener((s) {
        if (s.isCompleted) _larga();
      });
  }

  void _larga() {
    if (_antes == null) return;
    final i = _antes;
    setState(() => _antes = null);
    // O quadro que ainda usa a imagem termina primeiro.
    SchedulerBinding.instance.addPostFrameCallback((_) => i!.dispose());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final novo = Theme.of(context).brightness;
    final velho = _brilho;
    _brilho = novo;
    if (velho == null || velho == novo) return;
    Movimento.trocandoTema = true;
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => Movimento.trocandoTema = false,
    );
    if (MediaQuery.disableAnimationsOf(context)) return;
    final foto = _fotografa();
    if (foto == null) return;
    _antes?.dispose();
    _antes = foto;
    _some.forward(from: 0);
  }

  /// O último quadro desenhado, ainda no tema de antes.
  ui.Image? _fotografa() {
    final r = _tela.currentContext?.findRenderObject();
    if (r is! RenderRepaintBoundary || !r.hasSize) return null;
    try {
      return r.toImageSync(pixelRatio: MediaQuery.devicePixelRatioOf(context));
    } catch (_) {
      // Ainda não desenhou nada: troca direto.
      return null;
    }
  }

  @override
  void dispose() {
    _some.dispose();
    _antes?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      RepaintBoundary(key: _tela, child: widget.child),
      if (_antes case final i?)
        IgnorePointer(
          child: FadeTransition(
            opacity: _some.drive(
              Tween<double>(
                begin: 1,
                end: 0,
              ).chain(CurveTween(curve: Curves.easeInOut)),
            ),
            child: RawImage(image: i, fit: BoxFit.fill),
          ),
        ),
    ],
  );
}
