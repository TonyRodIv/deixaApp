import 'dart:async';

import 'package:flutter/material.dart' show Theme;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/icones/icone_duotone.dart';
import '../../base/icones/icone_vivo.dart';
import '../../base/frase/datas.dart';
import '../../base/movimento.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/noir.dart';
import '../../base/tema/tema.dart';
import '../../dados/chamada.dart';
import '../../dados/repositorio.dart';
import '../../nativo/nativo.dart';

/// Lembrete tocando, na versão Simples.
class TelaTocando extends ConsumerWidget {
  const TelaTocando(this.id, this.quando, {super.key});
  final String id;
  final DateTime quando;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = ref
        .watch(lembretesProvider)
        .value
        ?.where((l) => l.id == id)
        .firstOrNull;
    Future<void> fecha() async {
      await Nativo.paraDeTocar(id);
      if (context.mounted) await Navigator.maybePop(context);
    }

    // Voltar sem responder só para o som: o aviso continua na lista.
    return PopScope(
      onPopInvokedWithResult: (_, _) => Nativo.cala(id),
      child: AnnotatedRegion(
        value: SystemUiOverlayStyle.light,
        child: DesenhoTocando(
          vivo: true,
          titulo: l?.titulo ?? '',
          hora: horaDe(quando),
          local: l?.local ?? '',
          iconeLocal: iconeDoLocal(l == null ? null : appDoLembrete(l)),
          aoAbrirRota: l == null || appDoLembrete(l) != null
              ? null
              : () => Nativo.abreRota(l.local, l.lat, l.lon),
          aoConcluir: l == null
              ? fecha
              : () async {
                  Vibra.sucesso();
                  await ref.read(repoProvider).conclui(l, quando);
                  await fecha();
                },
          aoAdiar: l == null
              ? fecha
              : () async {
                  await ref
                      .read(repoProvider)
                      .remarca(
                        l,
                        quando,
                        DateTime.now().add(const Duration(minutes: 10)),
                      );
                  await fecha();
                },
        ),
      ),
    );
  }
}

/// Só o desenho. Também é a prévia das Novidades.
class DesenhoTocando extends StatelessWidget {
  const DesenhoTocando({
    super.key,
    required this.titulo,
    required this.hora,
    this.local = '',
    this.iconeLocal = Duotone.local,
    this.aoAbrirRota,
    required this.aoConcluir,
    required this.aoAdiar,
    this.vivo = false,
  });

  /// O sino, os anéis e o relógio se mexem até a pessoa responder. Na prévia,
  /// fica parado.
  final bool vivo;
  final String titulo, hora, local;
  final Duotone iconeLocal;
  final VoidCallback? aoAbrirRota;
  final VoidCallback aoConcluir, aoAdiar;

  @override
  Widget build(BuildContext context) {
    final borda = MediaQuery.viewPaddingOf(context);
    final e = escalaDaFrase(context);
    return FundoNoir(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, borda.top + 24, 24, borda.bottom + 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _Aneis(
                  vivo: vivo,
                  child: Container(
                    width: 60,
                    height: 60,
                    alignment: Alignment.center,
                    decoration: const ShapeDecoration(
                      color: Paleta.orange900,
                      shape: CircleBorder(),
                    ),
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: const ShapeDecoration(
                        color: Paleta.orange200,
                        shape: CircleBorder(),
                      ),
                      alignment: Alignment.center,
                      // O fundo é claro nos dois temas.
                      child: Theme(
                        data: temaClaro,
                        child: _Repete(
                          vivo: vivo,
                          builder: (vez) => IconeVivo(
                            Duotone.lembrete,
                            entra: false,
                            vez: vez,
                            tamanho: 32,
                            cor: Paleta.orange900,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  'Tocando agora',
                  style: Textos.itemTitulo.copyWith(
                    color: Paleta.neutral0,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              titulo,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: Textos.displayDia.copyWith(
                color: Paleta.neutral0,
                fontSize: 64 * e,
                height: 1.05,
                letterSpacing: -1.3,
              ),
            ),
            const SizedBox(height: 28),
            FittedBox(
              child: _Repete(
                vivo: vivo,
                // Meio compasso depois do sino, pra não andar tudo junto.
                espera: const Duration(milliseconds: 700),
                builder: (vez) => PilulaNoir(
                  hora,
                  icone: Duotone.hora,
                  vez: vez,
                  fundo: Paleta.orange200,
                  frente: Paleta.orange900,
                  fator: 2.3,
                ),
              ),
            ),
            if (local.isNotEmpty) ...[
              const SizedBox(height: 20),
              SobreNoir(
                child: Pilula(
                  duotone: iconeLocal,
                  texto: curto(local, 24),
                  tom: TomBotao.escuroNoNoir,
                  altura: 48,
                  aoTocar: aoAbrirRota,
                ),
              ),
            ],
            const Spacer(flex: 2),
            BotaoLargo(
              'Concluir',
              tom: TomBotao.claroNoNoir,
              aoTocar: aoConcluir,
            ),
            const SizedBox(height: 8),
            BotaoLargo(
              'Adiar 10 min',
              tom: TomBotao.escuroNoNoir,
              aoTocar: aoAdiar,
            ),
          ],
        ),
      ),
    );
  }
}

/// De quanto em quanto tempo o sino e o relógio se mexem de novo.
const _compasso = Duration(milliseconds: 2200);

/// Chama de novo a cada [_compasso], com um número que muda.
class _Repete extends StatefulWidget {
  const _Repete({
    required this.vivo,
    required this.builder,
    this.espera = Duration.zero,
  });
  final bool vivo;
  final Duration espera;
  final Widget Function(int? vez) builder;

  @override
  State<_Repete> createState() => _RepeteState();
}

class _RepeteState extends State<_Repete> {
  Timer? _t;
  int? _vez;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _t?.cancel();
    if (!widget.vivo || Movimento.reduzido(context)) return;
    _t = Timer(widget.espera, () {
      _anda();
      _t = Timer.periodic(_compasso, (_) => _anda());
    });
  }

  void _anda() => setState(() => _vez = (_vez ?? 0) + 1);

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_vez);
}

/// Dois anéis que saem de trás do sino e somem. Só escala e opacidade.
class _Aneis extends StatefulWidget {
  const _Aneis({required this.vivo, required this.child});
  final bool vivo;
  final Widget child;

  @override
  State<_Aneis> createState() => _AneisState();
}

class _AneisState extends State<_Aneis> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, duration: _compasso);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.vivo || Movimento.reduzido(context)) {
      _a.stop();
    } else if (!_a.isAnimating) {
      _a.repeat();
    }
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: widget.vivo ? _PintaAneis(_a) : null,
    child: widget.child,
  );
}

class _PintaAneis extends CustomPainter {
  _PintaAneis(this.a) : super(repaint: a);
  final Animation<double> a;

  @override
  void paint(Canvas canvas, Size size) {
    if (!a.isAnimating) return;
    for (final atraso in const [0.0, .28]) {
      final t = (a.value - atraso) / .72;
      if (t <= 0 || t >= 1) continue;
      final anda = Curves.easeOutCubic.transform(t);
      canvas.drawCircle(
        size.center(Offset.zero),
        size.width / 2 * (1 + .55 * anda),
        Paint()..color = Paleta.orange200.withValues(alpha: .32 * (1 - t)),
      );
    }
  }

  @override
  bool shouldRepaint(_PintaAneis o) => o.a != a;
}
