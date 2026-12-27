import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/janela.dart';
import '../../base/movimento.dart';
import '../../base/pecas/noir.dart';
import '../../base/pecas/passagem.dart';
import '../calendario/tela_calendario.dart';
import '../inicio/barra.dart';
import '../inicio/estado.dart';
import '../inicio/tela_inicio.dart';
import '../perfil/tela_perfil.dart';
import 'casa_larga.dart';

/// Início, Calendário e Perfil, com a mesma barra embaixo. O Início continua
/// vivo por baixo: voltar pra ele é na hora.
class TelaCasa extends ConsumerStatefulWidget {
  const TelaCasa({super.key});

  @override
  ConsumerState<TelaCasa> createState() => _TelaCasaState();
}

class _TelaCasaState extends ConsumerState<TelaCasa>
    with TickerProviderStateMixin {
  final _inicio = GlobalKey<TelaInicioState>();
  final _larga = GlobalKey<CasaLargaState>();
  final _folhas = {for (final a in Aba.values) a: GlobalKey()};
  late final _anima =
      AnimationController(vsync: this, duration: Tempos.tela, value: 1)
        ..addStatusListener((s) {
          if (s.isCompleted && _antes != null) setState(() => _antes = null);
        });

  /// O app abrindo. Toca uma vez, quando a casa aparece.
  late final _abre = AnimationController(vsync: this, duration: _abertura);
  static const _abertura = Duration(milliseconds: 900);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_abre.value > 0 || _abre.isAnimating) return;
    final t = Movimento.tempo(context, _abertura);
    if (t == Duration.zero) {
      _abre.value = 1;
    } else {
      _abre
        ..duration = t
        ..forward();
    }
  }

  late Aba _agora = ref.read(casaProvider).aba;
  Aba? _antes;

  /// Nula enquanto a tela nova ainda não sabe onde a folha dela fica.
  double? _distancia = 0;

  @override
  void dispose() {
    _anima.dispose();
    _abre.dispose();
    super.dispose();
  }

  double? _alturaDa(Aba a) {
    final r = _folhas[a]!.currentContext?.findRenderObject();
    return r is RenderBox && r.hasSize ? r.localToGlobal(Offset.zero).dy : null;
  }

  void _troca(Aba nova) {
    if (nova == _agora) return;
    final de = _alturaDa(_agora);
    _anima.stop();
    setState(() {
      _antes = _agora;
      _agora = nova;
      _distancia = null;
    });
    void mede(int vezes) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _agora != nova) return;
        final ate = _alturaDa(nova);
        if (ate == null && vezes > 0) {
          WidgetsBinding.instance.scheduleFrame();
          return mede(vezes - 1);
        }
        setState(() => _distancia = de == null || ate == null ? 0 : de - ate);
        if (Movimento.reduzido(context)) {
          _anima.value = 1;
        } else {
          _anima.forward(from: 0);
        }
      });
    }

    mede(4);
  }

  Papel _papel(Aba a) {
    if (_antes == null) return a == _agora ? Papel.fica : Papel.fora;
    // Um quadro ou dois parado, até medir.
    if (_distancia == null) return a == _antes ? Papel.fica : Papel.fora;
    return a == _agora
        ? Papel.entra
        : a == _antes
        ? Papel.sai
        : Papel.fora;
  }

  Widget _tela(Aba a) => Positioned.fill(
    key: ValueKey(a),
    child: ExcludeSemantics(
      excluding: a != _agora,
      child: IgnorePointer(
        ignoring: a != _agora,
        child: Passagem(
          papel: _papel(a),
          anima: _anima,
          distancia: _distancia ?? 0,
          folha: _folhas[a]!,
          child: switch (a) {
            Aba.inicio => TelaInicio(key: _inicio, chegada: _abre),
            Aba.calendario => const TelaCalendario(),
            Aba.perfil => const TelaPerfil(),
          },
        ),
      ),
    ),
  );

  void _volta() {
    if (_larga.currentState?.volta() ?? false) return;
    if (ref.read(casaProvider).aba != Aba.inicio) {
      ref.read(casaProvider.notifier).vai(Aba.inicio);
    } else if (_inicio.currentState?.cheia ?? false) {
      _inicio.currentState!.recolhe();
    } else {
      SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(casaProvider.select((e) => e.aba), (_, a) => _troca(a));
    final guardada = _agora == Aba.perfil
        ? ref.watch(casaProvider.select((e) => e.antesDoPerfil))
        : null;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) _volta();
      },
      child: telaGrande(context)
          ? CasaLarga(key: _larga, chegada: _abre)
          : Stack(
              children: [
                const Positioned.fill(child: FundoNoir()),
                _tela(Aba.inicio),
                // Quem veio do Calendário volta pra ele do jeito que deixou.
                for (final a in {?guardada, ?_antes, _agora})
                  if (a != Aba.inicio) _tela(a),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: SlideTransition(
                    position: _abre.drive(
                      Tween(begin: const Offset(0, 1), end: Offset.zero).chain(
                        CurveTween(
                          curve: const Interval(.3, .9, curve: Curvas.entra),
                        ),
                      ),
                    ),
                    child: const BarraInferior(),
                  ),
                ),
              ],
            ),
    );
  }
}
