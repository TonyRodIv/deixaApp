import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/frase/datas.dart';
import '../../base/movimento.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/toque.dart';
import '../../base/tema/tema.dart';
import '../inicio/estado.dart';
import 'pontinhos.dart';

/// Segunda a domingo. Puxar pro lado troca de semana.
class Semana extends ConsumerStatefulWidget {
  const Semana({super.key});

  @override
  ConsumerState<Semana> createState() => _SemanaState();
}

class _SemanaState extends ConsumerState<Semana> {
  static const _meio = 5000;
  static final _base = DateTime(2024); // uma segunda-feira
  late final PageController _paginas = PageController(
    initialPage: _pagina(ref.read(casaProvider).dia),
  );

  static int _pagina(DateTime d) => _meio + (entreDias(_base, d) / 7).floor();

  /// Quem mudou o dia não foi o dedo: a página anda sem mexer no dia.
  bool _levando = false;

  Future<void> _leva(int p) async {
    if (Movimento.parado(context)) return _paginas.jumpToPage(p);
    _levando = true;
    final longe = p - _paginas.page!.round();
    // De longe, chega pela página do lado: ninguém vê passar 20 semanas.
    if (longe.abs() > 1) _paginas.jumpToPage(p - longe.sign);
    await _paginas.animateToPage(p, duration: Tempos.tela, curve: Curvas.entra);
    _levando = false;
  }

  @override
  void dispose() {
    _paginas.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final escolhido = ref.watch(casaProvider.select((e) => e.dia));
    ref.listen(casaProvider.select((e) => e.dia), (_, d) {
      if (_paginas.hasClients && _paginas.page?.round() != _pagina(d)) {
        _leva(_pagina(d));
      }
    });
    return SizedBox(
      height: 65,
      child: PageView.builder(
        controller: _paginas,
        onPageChanged: (p) {
          if (_levando) return;
          final atual = ref.read(casaProvider).dia;
          if (_pagina(atual) != p) {
            ref
                .read(casaProvider.notifier)
                .dia(maisDias(atual, 7 * (p - _pagina(atual))));
          }
        },
        itemBuilder: (context, p) {
          final seg = maisDias(_base, (p - _meio) * 7);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26),
            child: Row(
              children: [
                for (var i = 0; i < 7; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Expanded(child: _Dia(maisDias(seg, i), escolhido)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Dia extends ConsumerWidget {
  const _Dia(this.dia, this.escolhido);
  final DateTime dia;
  final DateTime escolhido;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.cores;
    final ativo = dia == escolhido;
    final hoje = dia == soDia(DateTime.now());
    return Toque(
      aoTocar: () => ref.read(casaProvider.notifier).dia(dia),
      rotulo: '${diasInteiros[diaDaSemana(dia)]}, ${diaEMes(dia)}',
      escolhido: ativo,
      child: FormaViva(
        altura: 65,
        padding: const EdgeInsets.only(top: 10),
        cor: c.accentPrimary.withValues(alpha: ativo ? 1 : 0),
        cantos: const Quatro.todos(Raios.lg),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.topCenter,
          child: Column(
            children: [
              Text(
                '${dia.day}',
                style: Textos.campoPrincipal.copyWith(
                  height: 1.15,
                  color: ativo
                      ? c.accentOnPrimary
                      : hoje
                      ? c.textPrimary
                      : c.textSecondary,
                ),
              ),
              Text(
                diasCurtos[diaDaSemana(dia)],
                style: Textos.apoioMinimo.copyWith(
                  fontSize: 13,
                  height: 1.4,
                  color: ativo
                      ? c.accentOnPrimary
                      : hoje
                      ? c.textPrimary
                      : c.textSecondary,
                  fontWeight: FontWeight.w600,
                  fontVariations: const [FontVariation('wght', 600)],
                ),
              ),
              const SizedBox(height: 3),
              Pontinhos(dia, cores: c, cor: ativo ? c.accentOnPrimary : null),
            ],
          ),
        ),
      ),
    );
  }
}
