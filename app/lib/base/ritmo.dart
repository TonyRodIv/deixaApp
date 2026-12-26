import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Um quadro que demora não come o começo da animação.
///
/// O Flutter conta o tempo pelo relógio. Montar um conteúdo novo com o celular
/// frio leva vários quadros, e a animação aparecia já no meio. Aqui esse
/// atraso conta como um quadro só, e ela continua de onde estava.
class Ritmo extends WidgetsFlutterBinding {
  static WidgetsBinding prepara() {
    try {
      return WidgetsBinding.instance;
    } catch (_) {
      return Ritmo();
    }
  }

  final _passo = PassoCerto();

  @override
  void handleBeginFrame(Duration? rawTimeStamp) => super.handleBeginFrame(
    rawTimeStamp == null ? null : _passo.corrige(rawTimeStamp),
  );
}

/// A conta do [Ritmo], separada pra dar pra testar.
class PassoCerto {
  static const _atraso = Duration(milliseconds: 34);
  static const _quadro = Duration(milliseconds: 17);

  /// Aparelho sempre lento segue o relógio, senão tudo ficaria arrastado.
  static const _seguidos = 3;

  Duration? _antes;
  Duration _fora = Duration.zero;
  int _lentos = 0;

  Duration corrige(Duration agora) {
    final passo = agora - (_antes ?? agora);
    _antes = agora;
    if (passo <= _atraso) {
      _lentos = 0;
    } else if (++_lentos <= _seguidos) {
      _fora += passo - _quadro;
    }
    return agora - _fora;
  }
}

/// Espera a tela parar de se mexer, sem passar de um segundo.
Future<void> quandoParar() async {
  for (var i = 0; i < 10; i++) {
    if (SchedulerBinding.instance.transientCallbackCount == 0) return;
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
}
