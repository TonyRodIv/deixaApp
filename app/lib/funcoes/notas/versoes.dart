import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/cantos/cantos.dart';
import '../../base/frase/datas.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/icones/icone_vivo.dart';
import '../../base/movimento.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/toque.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/bloco.dart';
import '../../dados/repositorio.dart';
import '../../dados/sincroniza.dart';

/// Mostra as duas versões da nota [id] e guarda a escolhida. Devolve se o que
/// está neste celular mudou.
Future<bool> abreVersoes(BuildContext context, String id) async =>
    await abre<bool>(context, Chegada.painelAlto, (_) => _Versoes(id)) ?? false;

/// Na Sincronização: some quando não há nada pra escolher.
class ConviteVersoes extends ConsumerWidget {
  const ConviteVersoes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Aparece(
    se: ref.watch(conflitosProvider).isNotEmpty,
    child: const Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: CartaoVersoes(),
    ),
  );
}

class CartaoVersoes extends ConsumerWidget {
  const CartaoVersoes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = ref.watch(conflitosProvider);
    final n = l.values.firstOrNull?.minha;
    return Bloquinho(
      icone: const IconeVivo(Duotone.nota, tamanho: 36),
      titulo: l.length > 1
          ? '${l.length} notas têm duas versões'
          : '${n == null || n.titulo.isEmpty ? 'Uma nota' : n.titulo} '
                'tem duas versões',
      apoio: 'Escolha qual fica',
      aoTocar: n == null ? null : () => abreVersoes(context, n.id),
    );
  }
}

/// O texto da nota, linha por linha, pra comparar.
List<String> linhasDaNota(Nota n) => [
  if (n.titulo.isNotEmpty) n.titulo,
  for (final b in n.lidos)
    if (b.temTexto) ...[
      if (b.texto.trim().isNotEmpty)
        b.tipo == TipoBloco.check
            ? '${b.feito ? 'Feito' : 'A fazer'}: ${b.texto.trim()}'
            : b.texto.trim(),
    ] else if (b.fotos.isNotEmpty)
      b.fotos.length == 1 ? '1 foto' : '${b.fotos.length} fotos',
];

/// O que só existe em [a].
List<String> soEm(Nota a, Nota b) {
  final resto = [...linhasDaNota(b)];
  return [
    for (final l in linhasDaNota(a))
      if (!resto.remove(l)) l,
  ];
}

class _Versoes extends ConsumerStatefulWidget {
  const _Versoes(this.id);
  final String id;

  @override
  ConsumerState<_Versoes> createState() => _VersoesState();
}

class _VersoesState extends ConsumerState<_Versoes> {
  /// Guardado: ao escolher, o conflito some antes de o painel fechar.
  late final Conflito? _c = ref.read(conflitosProvider)[widget.id];
  late bool _minha = _c != null && !_c.outra.mudouEm.isAfter(_c.minha.mudouEm);
  bool _ocupado = false;

  Future<void> _fica() async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    final nav = Navigator.of(context);
    await resolveConflito(ref.read(repoProvider), widget.id, minha: _minha);
    Vibra.sucesso();
    if (mounted) nav.pop(!_minha);
  }

  @override
  Widget build(BuildContext context) {
    final x = _c;
    if (x == null) return const PainelAlto(titulo: 'Duas versões', filhos: []);
    final agora = DateTime.now();
    final maisNova = !x.outra.mudouEm.isAfter(x.minha.mudouEm);
    Widget versao(bool minha) => _Versao(
      nome: minha ? 'Deste celular' : 'Do outro aparelho',
      quando: quandoMexeu((minha ? x.minha : x.outra).mudouEm, agora),
      nova: minha == maisNova,
      nota: minha ? x.minha : x.outra,
      so: minha ? soEm(x.minha, x.outra) : soEm(x.outra, x.minha),
      escolhida: _minha == minha,
      aoTocar: () {
        Vibra.selecao();
        setState(() => _minha = minha);
      },
    );
    return PainelAlto(
      titulo: 'Qual versão fica?',
      rodape: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BotaoLargo(
            _minha
                ? 'Ficar com a deste celular'
                : 'Ficar com a do outro aparelho',
            aoTocar: _ocupado ? null : _fica,
          ),
          const SizedBox(height: 8),
          BotaoLargo(
            'Decidir depois',
            tom: TomBotao.secundario,
            aoTocar: () => Navigator.pop(context, false),
          ),
        ],
      ),
      filhos: [
        Text(
          'Esta nota mudou em dois aparelhos antes de sincronizar. A outra '
          'versão é apagada quando você escolher.',
          style: Textos.apoioTexto.copyWith(
            color: context.cores.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),
        versao(maisNova),
        const SizedBox(height: 10),
        versao(!maisNova),
      ],
    );
  }
}

class _Versao extends StatelessWidget {
  const _Versao({
    required this.nome,
    required this.quando,
    required this.nova,
    required this.nota,
    required this.so,
    required this.escolhida,
    required this.aoTocar,
  });
  final String nome, quando;
  final bool nova, escolhida;
  final Nota nota;
  final List<String> so;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final apoio = Textos.apoioTexto.copyWith(color: c.textSecondary);
    return Semantics(
      selected: escolhida,
      child: Toque(
        aoTocar: aoTocar,
        child: AnimatedContainer(
          duration: Movimento.tempo(context, Tempos.reconhecer),
          padding: const EdgeInsets.all(16),
          decoration: ShapeDecoration(
            color: c.surfaceContainer,
            shape: Cantos.todos(
              Raios.lg,
              borda: BorderSide(
                width: 2,
                color: escolhida ? c.textPrimary : c.surfaceContainer,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      nome,
                      style: Textos.itemTitulo.copyWith(color: c.textPrimary),
                    ),
                  ),
                  if (escolhida)
                    Icon(LucideIcons.check, size: 20, color: c.textPrimary),
                ],
              ),
              Text(nova ? '$quando, a mais nova' : quando, style: apoio),
              const SizedBox(height: 12),
              if (so.isEmpty)
                Text('Não tem nada que a outra não tenha', style: apoio)
              else ...[
                Text('Só nesta versão', style: apoio),
                const SizedBox(height: 4),
                for (final l in so.take(5))
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      l,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Textos.corpoNota.copyWith(color: c.textPrimary),
                    ),
                  ),
                if (so.length > 5)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      so.length == 6
                          ? 'E mais 1 linha'
                          : 'E mais ${so.length - 5} linhas',
                      style: apoio,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
