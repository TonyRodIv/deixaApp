import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart' show Theme;
import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import '../cantos/cantos.dart';
import '../icones/icone_vivo.dart';
import '../icones/icone_duotone.dart';
import '../movimento.dart';
import '../tema/tema.dart';
import 'toque.dart';

/// "Lembrete concluído · Desfazer". Fica 4 segundos na tela, sobe com mola e
/// desce ao sair. Deslizar pros lados ou pra baixo dispensa.
abstract final class Aviso {
  static (OverlayEntry, GlobalKey<_BarraState>)? _atual;
  static Timer? _fim;

  static void mostra(
    BuildContext context,
    String texto, {
    String? botao,
    VoidCallback? aoTocar,

    /// Entra com o gesto dele: o lembrete que acabou de nascer.
    Duotone? icone,
    double base = 108,
  }) {
    some();
    final fora = Navigator.of(context, rootNavigator: true).overlay!;
    final cores = context.cores;
    final chave = GlobalKey<_BarraState>();
    late final OverlayEntry entrada;
    entrada = OverlayEntry(
      builder: (c) => Positioned(
        left: _lado(c),
        right: _lado(c),
        bottom:
            MediaQuery.viewPaddingOf(c).bottom +
            (MediaQuery.viewInsetsOf(c).bottom > 0
                ? MediaQuery.viewInsetsOf(c).bottom - 16
                : base - 24),
        child: _Barra(
          key: chave,
          texto: texto,
          botao: botao,
          aoTocar: aoTocar,
          cores: cores,
          icone: icone,
          aoSumir: entrada.remove,
        ),
      ),
    );
    _atual = (entrada, chave);
    fora.insert(entrada);
    _conta();
  }

  /// Em tela grande, a barra fica no meio, na largura de um celular.
  static double _lado(BuildContext c) =>
      max(24, (MediaQuery.sizeOf(c).width - 480) / 2);

  static void _conta() {
    _fim?.cancel();
    _fim = Timer(Tempos.desfazer, some);
  }

  static void some() {
    _fim?.cancel();
    final atual = _atual;
    _atual = null;
    if (atual == null) return;
    final (entrada, chave) = atual;
    if (chave.currentState case final barra?) {
      barra._sai();
    } else {
      entrada.remove();
    }
  }
}

class _Barra extends StatefulWidget {
  const _Barra({
    super.key,
    required this.texto,
    required this.botao,
    required this.aoTocar,
    required this.cores,
    required this.icone,
    required this.aoSumir,
  });
  final Duotone? icone;
  final String texto;
  final String? botao;
  final VoidCallback? aoTocar;
  final Cores cores;
  final VoidCallback aoSumir;

  @override
  State<_Barra> createState() => _BarraState();
}

class _BarraState extends State<_Barra> with TickerProviderStateMixin {
  late final _chega = AnimationController(
    vsync: this,
    reverseDuration: Tempos.concluir,
  );
  late final _volta = AnimationController.unbounded(vsync: this);

  /// Onde o dedo largou e pra onde a barra vai.
  Offset _de = Offset.zero, _pra = Offset.zero;
  bool? _deitado;
  bool _saindo = false;

  Offset get _onde => Offset.lerp(_de, _pra, _volta.value)!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_chega.value > 0 || _chega.isAnimating || _saindo) return;
    if (Movimento.parado(context)) {
      _chega.value = 1;
    } else {
      _chega.animateWith(
        SpringSimulation(Molas.forma, 0, 1, 0, snapToEnd: true),
      );
    }
  }

  @override
  void dispose() {
    _chega.dispose();
    _volta.dispose();
    super.dispose();
  }

  Future<void> _sai() async {
    if (_saindo) return;
    setState(() => _saindo = true);
    if (!Movimento.parado(context))
      await _chega.reverse().orCancel.catchError((_) {});
    if (mounted) widget.aoSumir();
  }

  void _anda(DragUpdateDetails d) {
    if (_saindo) return;
    _deitado ??= d.delta.dx.abs() >= d.delta.dy.abs();
    final n = _onde + d.delta;
    _de = _deitado!
        ? Offset(n.dx, 0)
        // Pra cima só cede um pouco.
        : Offset(0, n.dy < 0 ? _onde.dy + d.delta.dy * .15 : n.dy);
    _volta.value = 0;
    setState(() {});
  }

  void _larga(DragEndDetails d) {
    if (_saindo) return;
    final v = d.velocity.pixelsPerSecond;
    final largura = context.size!.width;
    final deitado = _deitado ?? true;
    _deitado = null;
    _de = _onde;
    final some = deitado
        ? _de.dx.abs() > largura * .3 ||
              (v.dx.abs() > 600 && v.dx.sign == _de.dx.sign)
        : _de.dy > 28 || (v.dy > 400 && _de.dy > 0);
    _pra = !some
        ? Offset.zero
        : deitado
        ? Offset(_de.dx.sign * (largura + 48), 0)
        : Offset(0, _de.dy + 80);
    _volta.value = 0;
    if (Movimento.parado(context)) {
      _volta.value = 1;
    } else {
      _volta.animateWith(
        SpringSimulation(Molas.expandir, 0, 1, 0, snapToEnd: true),
      );
    }
    if (some) {
      Aviso.some();
    } else {
      Aviso._conta();
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([_chega, _volta]),
    builder: (_, filho) {
      final t = _chega.value;
      return Opacity(
        opacity: (t * (_saindo ? 1 : 1.6)).clamp(0.0, 1.0),
        child: Transform.translate(
          offset: _onde + Offset(0, 36 * (1 - t)),
          child: Transform.scale(scale: .92 + .08 * t, child: filho),
        ),
      );
    },
    child: IgnorePointer(
      ignoring: _saindo,
      child: GestureDetector(
        onPanStart: (_) => Aviso._fim?.cancel(),
        onPanUpdate: _anda,
        onPanEnd: _larga,
        onPanCancel: Aviso._conta,
        child: _corpo(),
      ),
    ),
  );

  Widget _corpo() {
    final _Barra(:texto, :botao, :aoTocar, :cores, :icone) = widget;
    return Semantics(
      liveRegion: true,
      onDismiss: Aviso.some,
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
        decoration: ShapeDecoration(
          color: cores.accentPrimary,
          shape: Cantos.todos(Raios.xxl),
        ),
        child: Row(
          children: [
            if (icone != null)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                // A barra é preta no claro e branca no noturno.
                child: Theme(
                  data: cores.accentPrimary.computeLuminance() < .5
                      ? temaNoturno
                      : temaClaro,
                  child: IconeVivo(
                    icone,
                    tamanho: 28,
                    espera: const Duration(milliseconds: 250),
                  ),
                ),
              ),
            Expanded(
              child: Text(
                texto,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Textos.itemTitulo.copyWith(
                  color: cores.accentOnPrimary,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
            if (botao != null)
              Toque(
                aoTocar: () {
                  Aviso.some();
                  aoTocar?.call();
                },
                rotulo: botao,
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    color: cores.accentOnPrimary.withValues(alpha: .18),
                    shape: Cantos.todos(20),
                  ),
                  child: Text(
                    botao,
                    style: Textos.botaoRotulo.copyWith(
                      color: cores.accentOnPrimary,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
