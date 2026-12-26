import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/pecas/aviso.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/rota.dart';
import '../../dados/repositorio.dart';
import '../../nativo/nativo.dart';
import '../lembretes/confirmar.dart';
import 'tela_perfil.dart' show simNao;

/// Os que vêm no app. Quem faz é o `tool/gera_toques.py`.
const toques = [
  ('sino', 'Sino'),
  ('marimba', 'Marimba'),
  ('cristal', 'Cristal'),
  ('manha', 'Manhã'),
  ('pulso', 'Pulso'),
  ('celular', 'Alarme do celular'),
];

String nomeDoToque(Escolhas a) =>
    toques.where((t) => t.$1 == a.toque).firstOrNull?.$2 ??
    (a.nomeDoToque.isEmpty ? 'Som do celular' : a.nomeDoToque);

Future<void> abreToque(BuildContext context) =>
    abre(context, Chegada.painelAlto, (_) => const _Toque());

/// Precisa dos avisos e, no Android 14 pra cima, de mais uma permissão. Falso
/// quando a pessoa não deixou, e ela já fica sabendo o que falta.
Future<bool> liberaTelaCheia(BuildContext context, WidgetRef ref) async {
  final a = ref.read(ajustesProvider).value;
  if (!Nativo.existe) return true;
  final avisos = (a?.avisos ?? false) || await ligaAvisos(ref);
  if (avisos &&
      (await Nativo.tem('telaCheia') || await Nativo.pede('telaCheia'))) {
    return true;
  }
  if (context.mounted) {
    Aviso.mostra(
      context,
      avisos
          ? 'Falta permitir a tela cheia nos ajustes do celular.'
          : 'Os avisos estão bloqueados. Libere nos ajustes do celular.',
    );
  }
  return false;
}

Future<void> _liga(BuildContext context, WidgetRef ref, bool v) async {
  final repo = ref.read(repoProvider);
  if (v && !await liberaTelaCheia(context, ref)) return;
  await repo.ajusta({'telaCheia': simNao(v)});
}

class _Toque extends ConsumerStatefulWidget {
  const _Toque();

  @override
  ConsumerState<_Toque> createState() => _ToqueState();
}

class _ToqueState extends ConsumerState<_Toque> {
  late final _vida = AppLifecycleListener(
    onPause: () => Nativo.previaDoToque(null),
    onResume: _confere,
  );

  /// O Android pode tirar a permissão depois, e sem ela só aparece o aviso.
  bool _falta = false;

  Future<void> _confere() async {
    final tem = await Nativo.tem('telaCheia');
    if (mounted) setState(() => _falta = Nativo.existe && !tem);
  }

  @override
  void initState() {
    super.initState();
    _vida;
    _confere();
  }

  @override
  void dispose() {
    _vida.dispose();
    Nativo.previaDoToque(null);
    super.dispose();
  }

  void _usa(String som) {
    ref.read(repoProvider).ajusta({'toque': som});
    Nativo.previaDoToque(som);
  }

  Future<void> _doCelular(String atual) async {
    await Nativo.previaDoToque(null);
    final s = await Nativo.escolheSom(atual);
    if (s == null || !mounted) return;
    await ref.read(repoProvider).ajusta({
      'toque': s.som,
      'nomeDoToque': s.nome,
    });
  }

  @override
  Widget build(BuildContext context) {
    final a = ref.watch(ajustesProvider).value ?? const Escolhas({});
    final outro = toques.every((t) => t.$1 != a.toque);
    final repo = ref.read(repoProvider);
    return PainelAlto(
      titulo: 'Lembrete em tela cheia',
      filhos: [
        GrupoLinhas([
          (f) => LinhaAjuste(
            forma: f,
            icone: LucideIcons.bell_ring,
            titulo: 'Usar em lembretes novos',
            apoio: 'Você pode trocar em cada lembrete, no campo Como avisar',
            aoTocar: () => _liga(context, ref, !a.telaCheia),
            fim: Interruptor(
              ligado: a.telaCheia,
              rotulo: 'Usar tela cheia em lembretes novos',
              aoMudar: (v) => _liga(context, ref, v),
            ),
          ),
        ]),
        Aparece(
          se: _falta,
          vao: 16,
          child: GrupoLinhas([
            (f) => LinhaAjuste(
              forma: f,
              icone: LucideIcons.bell_ring,
              titulo: 'Falta uma permissão',
              apoio: 'Toque pra permitir a tela cheia nos ajustes do celular',
              aoTocar: () async {
                await Nativo.pede('telaCheia');
                await _confere();
              },
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Secao(
                'Toque',
                child: GrupoLinhas([
                  for (final (id, nome) in toques)
                    (f) => LinhaAjuste(
                      forma: f,
                      icone: id == 'celular'
                          ? LucideIcons.alarm_clock
                          : LucideIcons.volume_2,
                      titulo: nome,
                      fim: Bolinha(a.toque == id),
                      aoTocar: () => _usa(id),
                    ),
                  (f) => LinhaAjuste(
                    forma: f,
                    icone: LucideIcons.smartphone,
                    titulo: 'Escolher outro som',
                    apoio: outro ? nomeDoToque(a) : 'Os sons do seu celular',
                    fim: outro ? const Bolinha(true) : null,
                    aoTocar: () => _doCelular(a.toque),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              GrupoLinhas([
                (f) => LinhaAjuste(
                  forma: f,
                  icone: LucideIcons.vibrate,
                  titulo: 'Vibrar junto',
                  aoTocar: () => repo.ajusta({'vibra': simNao(!a.vibra)}),
                  fim: Interruptor(
                    ligado: a.vibra,
                    rotulo: 'Vibrar junto',
                    aoMudar: (v) => repo.ajusta({'vibra': simNao(v)}),
                  ),
                ),
              ]),
              const SizedBox(height: 16),
              const Bloquinho(
                icone: null,
                titulo: 'Usa o volume do alarme',
                apoio:
                    'Toca até você responder, por até 1 minuto, mesmo no '
                    'silencioso. Se você estiver usando outro app na hora, o '
                    'aviso aparece no alto da tela.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
