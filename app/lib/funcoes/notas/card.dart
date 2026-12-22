import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/cantos/cantos.dart';
import '../../base/frase/datas.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/movimento.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/campo.dart';
import '../../base/pecas/imagem.dart';
import '../../base/pecas/noir.dart';
import '../../base/pecas/toque.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/bloco.dart';
import '../../dados/repositorio.dart';
import '../agenda/linha.dart';
import '../inicio/estado.dart';
import 'menu_nota.dart';
import 'tela_nota.dart';
import 'tema_nota.dart';

/// A foto que representa a nota: a capa ou a primeira do texto. Quem escolheu
/// um ícone quer ver o ícone, então volta vazio.
String fotoDaNota(Nota n) => n.capa.isNotEmpty
    ? n.capa
    : n.desenho != null
    ? ''
    : Bloco.todasFotos(n.lidos).firstOrNull ?? '';

/// Card de nota: com capa, com foto ou com o ícone dela.
class CardNota extends ConsumerWidget {
  const CardNota(this.nota, {super.key, this.altura = 168, this.noir = false});
  final Nota nota;
  final double altura;
  final bool noir;

  Future<void> _segura(BuildContext context, WidgetRef ref) async {
    // No tablet, o menu abre dentro do painel da direita.
    final caixa = context.findRenderObject()! as RenderBox;
    final de =
        caixa.localToGlobal(
          Offset.zero,
          ancestor: Navigator.of(context).context.findRenderObject(),
        ) &
        caixa.size;
    // Aberta do lado, no tablet, ela já tem os próprios botões.
    if (ref.read(abertosProvider).contains('nota:${nota.id}')) return;
    final repo = ref.read(repoProvider);
    Vibra.leve();
    final fixa = await menuDoCard(context, de: de, fixada: nota.fixada);
    if (fixa == null) return;
    if (fixa) {
      Vibra.selecao();
      return repo.fixa(nota, !nota.fixada);
    }
    final ligados = await repo.lembretesDaNota(nota.id);
    Vibra.aviso();
    if (context.mounted) {
      Aviso.mostra(
        context,
        'Nota excluída',
        botao: 'Desfazer',
        aoTocar: () => repo.restauraNota(nota, ligados),
      );
    }
    await repo.excluiNota(nota.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = nota.folha;
    final aberto = ref.watch(
      abertosProvider.select((l) => !noir && l.contains('nota:${nota.id}')),
    );
    final c = tema.cores(noir ? Cores.noturno : context.cores);
    final blocos = nota.lidos;
    final fotos = Bloco.todasFotos(blocos);
    final temCapa = nota.capa.isNotEmpty;
    // Quem escolheu um ícone quer ver o ícone, mesmo com foto no texto.
    final temFoto = !temCapa && fotos.isNotEmpty && nota.desenho == null;
    final resumo = Bloco.resumo(blocos);
    final agora = ref.watch(agoraProvider).value ?? DateTime.now();
    final titulo = nota.titulo.isEmpty ? 'Sem título' : nota.titulo;

    return Toque(
      aoTocar: () => abreNota(context, nota.id, origem: lugarNaTela(context)),
      aoSegurar: () => _segura(context, ref),
      rotulo: 'Nota $titulo',
      child: Container(
        height: altura,
        clipBehavior: Clip.antiAlias,
        decoration: ShapeDecoration(
          color: tema.cor != CorDaNota.nenhuma
              ? c.surfaceCard
              : noir
              ? Paleta.neutral800
              : c.fundoCard,
          shape: Cantos.todos(Raios.xl).copyWith(
            side: aberto
                ? BorderSide(color: c.accentPrimary, width: 2)
                : BorderSide.none,
          ),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (temCapa)
                  Foto(nota.capa, altura: altura * .4, raio: 0)
                else if (temFoto)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                    child: Stack(
                      children: [
                        Foto(fotos.first, altura: altura * .43, raio: Raios.lg),
                        if (fotos.length > 1)
                          Positioned(
                            right: 6,
                            bottom: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: ShapeDecoration(
                                color: Paleta.neutral950.withValues(alpha: .6),
                                shape: const StadiumBorder(),
                              ),
                              child: Text(
                                '+${fotos.length - 1}',
                                style: Textos.apoioMinimo.copyWith(
                                  color: Paleta.neutral0,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                    child: noir
                        ? SobreNoir(
                            child: IconeDuotone(
                              iconeDaNota(ref, nota),
                              cor: tema.corDoIcone(c),
                            ),
                          )
                        : IconeDuotone(
                            iconeDaNota(ref, nota),
                            cor: tema.corDoIcone(c),
                          ),
                  ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!temCapa && !temFoto) const Spacer(),
                        Text(
                          titulo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Textos.itemTitulo.copyWith(
                            color: c.textPrimary,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        if (resumo.isNotEmpty)
                          Flexible(
                            flex: 3,
                            child: Text(
                              resumo,
                              // No cabeçalho o card é baixo: a segunda linha sairia cortada.
                              maxLines: temFoto || noir ? 1 : 2,
                              overflow: TextOverflow.ellipsis,
                              style: Textos.apoioTexto.copyWith(
                                color: c.textSecondary,
                                height: 1.25,
                              ),
                            ),
                          ),
                        const Spacer(),
                        Text(
                          quandoMexeu(nota.mudouEm, agora),
                          maxLines: 1,
                          style: Textos.apoioMinimo.copyWith(
                            color: c.textSecondary,
                            fontSize: 13,
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (nota.fixada)
              Positioned(
                right: 10,
                top: 10,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: ShapeDecoration(
                    color: temCapa || temFoto
                        ? Paleta.neutral950.withValues(alpha: .4)
                        : c.surfaceContainerHigh,
                    shape: const CircleBorder(),
                  ),
                  child: Icon(
                    LucideIcons.pin,
                    size: 12,
                    color: temCapa || temFoto ? Paleta.neutral0 : c.textPrimary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Grade de duas colunas, com vão de 12.
class GradeNotas extends StatelessWidget {
  const GradeNotas(this.notas, {super.key});
  final List<Nota> notas;

  @override
  Widget build(BuildContext context) => SliverGrid.builder(
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 240,
      mainAxisExtent: 168,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
    ),
    itemCount: notas.length,
    itemBuilder: (_, i) =>
        NaOnda(i, key: ValueKey(notas[i].id), child: CardNota(notas[i])),
  );
}
