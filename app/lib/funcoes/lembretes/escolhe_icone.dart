import 'package:flutter/widgets.dart';

import '../../base/icones/categorias_icone.dart';
import '../../base/icones/icone_do_texto.dart';
import '../../base/icones/icone_vivo.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/icones/nomes.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/toque.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';

/// Botão com o ícone do lembrete, só com contorno: fica no cabeçalho, à
/// direita, e não briga com os campos. Se o texto muda de assunto, ele troca
/// sozinho e faz o gesto do novo.
class BotaoDoIcone extends StatelessWidget {
  const BotaoDoIcone({
    super.key,
    required this.icone,
    required this.titulo,
    required this.aoEscolher,
  });

  /// O que a pessoa escolheu. Vazio segue o texto.
  final String icone;
  final String titulo;
  final ValueChanged<String> aoEscolher;

  @override
  Widget build(BuildContext context) {
    final atual = Duotone.values.asNameMap()[icone] ?? iconePeloTexto(titulo);
    return Toque(
      rotulo: 'Ícone, ${nomeDoIcone(atual)}. Toque pra trocar.',
      aoTocar: () async {
        final novo = await _escolhe(context, icone, titulo);
        if (novo != null) aoEscolher(novo);
      },
      child: FormaViva(
        largura: 46,
        altura: 46,
        alinha: Alignment.center,
        cor: context.cores.surfaceCard,
        borda: BorderSide(color: context.cores.borderSubtle, width: 1.5),
        cantos: const Quatro.todos(Raios.lg),
        child: IconeVivo(atual, tamanho: 24, entra: false),
      ),
    );
  }
}

/// Nulo se desistiu, vazio pra voltar ao automático.
Future<String?> _escolhe(BuildContext context, String atual, String titulo) =>
    abre(context, Chegada.painelBaixo, (context) {
      final c = context.cores;
      final sugerido = iconePeloTexto(titulo);
      return PainelBaixo(
        rola: true,

        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ícone',
              style: Textos.tituloPainel.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: 14),
            LinhaDoPadrao(
              icone: sugerido,
              titulo: 'Automático',
              apoio: 'Segue o que você escreveu',
              ativo: atual.isEmpty,
              aoTocar: () => Navigator.pop(context, ''),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: GradeDeIcones(
                atual: atual,
                aoEscolher: (i) => Navigator.pop(context, i.name),
              ),
            ),
          ],
        ),
      );
    });

/// Todos os ícones, separados por assunto.
class GradeDeIcones extends StatelessWidget {
  const GradeDeIcones({
    super.key,
    required this.atual,
    required this.aoEscolher,
    this.solta = true,
  });
  final String atual;
  final ValueChanged<Duotone> aoEscolher;

  /// Falso dentro de uma tela que já rola.
  final bool solta;

  static const _grade = SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 62,
    mainAxisExtent: 54,
    mainAxisSpacing: 6,
    crossAxisSpacing: 6,
  );

  @override
  Widget build(BuildContext context) => CustomScrollView(
    shrinkWrap: true,
    physics: solta ? null : const NeverScrollableScrollPhysics(),
    slivers: [
      for (final g in CategoriaDeIcone.values) ...[
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(
              top: g == CategoriaDeIcone.values.first ? 4 : 20,
              bottom: 8,
            ),
            child: Semantics(
              header: true,
              child: Text(
                g.nome,
                style: Textos.apoioTexto.copyWith(
                  color: context.cores.textSecondary,
                ),
              ),
            ),
          ),
        ),
        SliverGrid.builder(
          gridDelegate: _grade,
          itemCount: g.icones.length,
          itemBuilder: (context, n) => _icone(context, g.icones[n]),
        ),
      ],
    ],
  );

  Widget _icone(BuildContext context, Duotone i) {
    final c = context.cores;
    final ativo = i.name == atual;
    return Toque(
      aoTocar: () => aoEscolher(i),
      rotulo: nomeDoIcone(i),
      escolhido: ativo,
      child: FormaViva(
        alinha: Alignment.center,
        cor: ativo ? c.surfaceContainerHigh : c.surfaceContainer,
        cantos: Quatro.todos(ativo ? Raios.lg : Raios.md),
        borda: ativo
            ? BorderSide(color: c.accentPrimary, width: 2)
            : BorderSide.none,
        child: IconeDuotone(i, tamanho: 26),
      ),
    );
  }
}

/// A escolha que volta pro ícone de sempre, acima da grade.
class LinhaDoPadrao extends StatelessWidget {
  const LinhaDoPadrao({
    super.key,
    required this.icone,
    required this.titulo,
    required this.apoio,
    required this.ativo,
    required this.aoTocar,
  });
  final Duotone icone;
  final String titulo;
  final String apoio;
  final bool ativo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Toque(
      aoTocar: aoTocar,
      rotulo: '$titulo, $apoio',
      escolhido: ativo,
      child: FormaViva(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        cor: c.surfaceContainer,
        cantos: const Quatro.todos(Raios.lg),
        child: Row(
          children: [
            IconeDuotone(icone, tamanho: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: Textos.itemTitulo.copyWith(color: c.textPrimary),
                  ),
                  Text(
                    apoio,
                    style: Textos.apoioTexto.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ),
            Bolinha(ativo),
          ],
        ),
      ),
    );
  }
}
