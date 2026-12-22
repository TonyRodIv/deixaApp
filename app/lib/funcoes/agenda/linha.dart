import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/frase/datas.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/icones/icone_vivo.dart';
import '../../base/movimento.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/escolhas.dart';
import '../../base/pecas/imagem.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';
import '../lembretes/confirmar.dart';
import '../lembretes/lembrete_aberto.dart';

Duotone iconeDaNota(WidgetRef ref, Nota n) =>
    n.desenho ?? iconeDaCategoria(ref, n.categoria);

/// Fora do build, passe [le] pra só ler, sem ficar ouvindo.
Duotone iconeDaCategoria(WidgetRef ref, String id, {bool le = false}) {
  if (id.isEmpty) return Duotone.nota;
  final c = (le ? ref.read(categoriasProvider) : ref.watch(categoriasProvider))
      .value
      ?.where((c) => c.id == id)
      .firstOrNull;
  return Duotone.values.asNameMap()[c?.icone ?? id] ?? Duotone.lembrete;
}

/// Conclui e deixa 4 segundos pra voltar atrás.
Future<void> alternaFeito(
  BuildContext context,
  WidgetRef ref,
  ItemAgenda i,
) async {
  final repo = ref.read(repoProvider);
  final l = i.lembrete!;
  if (i.feito) {
    Aviso.some();
    await repo.desfaz(l, i.quando);
    return;
  }
  Vibra.sucesso();
  await repo.conclui(l, i.quando);
  if (context.mounted) {
    Aviso.mostra(
      context,
      'Lembrete concluído',
      botao: 'Desfazer',
      aoTocar: () => repo.desfaz(l, i.quando),
    );
  }
}

/// Item da agenda: hora, categoria, título e caixa de concluir.
class LinhaAgenda extends ConsumerWidget {
  const LinhaAgenda(
    this.item, {
    super.key,
    this.altura = 53,
    this.ultima = false,
    this.dia,
  });

  /// Na busca, quem não é deste dia mostra a data embaixo do título.
  final DateTime? dia;
  final ItemAgenda item;
  final double altura;
  final bool ultima;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.cores;
    final i = item;
    return Column(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => abreItem(context, i),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: altura - 1),
            child: Row(
              children: [
                SizedBox(
                  width: 45,
                  child: Text(
                    i.diaInteiro ? 'Dia' : horaDe(i.quando),
                    style: Textos.apoioTexto.copyWith(
                      fontSize: 13,
                      color: c.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontVariations: const [FontVariation('wght', 600)],
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Concluído, o ícone fica em preto e branco.
                SemCor(
                  se: i.feito,
                  child: recemCriados.contains(i.lembrete?.id)
                      ? IconeVivo(
                          i.lembrete!.desenho,
                          espera: const Duration(milliseconds: 500),
                        )
                      : IconeDuotone(i.desenho),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Riscado(
                        texto: i.titulo,
                        feito: i.feito,
                        estilo: Textos.itemTitulo.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      if (dia != null && entreDias(dia!, i.quando) != 0)
                        Text(
                          maiuscula(diaFalado(i.quando, dia!)),
                          style: Textos.apoioTexto.copyWith(
                            color: c.textSecondary,
                            height: 1.3,
                          ),
                        ),
                    ],
                  ),
                ),
                if (i.fotos.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    // Concluído, a foto apaga junto com o texto.
                    child: AnimatedOpacity(
                      duration: Movimento.tempo(context, Tempos.concluir),
                      opacity: i.feito ? .4 : 1,
                      child: Foto(
                        i.fotos.first,
                        largura: 44,
                        altura: 44,
                        raio: Raios.md,
                      ),
                    ),
                  ),
                if (i.lembrete != null)
                  CaixaCheck(
                    feito: i.feito,
                    rotulo: 'Concluir ${i.titulo}',
                    aoTocar: () => alternaFeito(context, ref, i),
                  )
                else if (!i.feriado)
                  Padding(
                    padding: const EdgeInsets.only(left: 12, right: 2),
                    child: Icon(
                      LucideIcons.smartphone,
                      size: 18,
                      color: c.textSecondary,
                      semanticLabel: 'Do calendário do celular',
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (ultima) const SizedBox(height: 1) else const Tracejado(),
      ],
    );
  }
}

/// O risco anda da esquerda pra direita em 0,2 s.
class _Riscado extends StatelessWidget {
  const _Riscado({
    required this.texto,
    required this.feito,
    required this.estilo,
  });
  final String texto;
  final bool feito;
  final TextStyle estilo;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: feito ? 1 : 0),
    duration: Movimento.tempo(context, Tempos.concluir),
    builder: (context, t, _) {
      final cinza = context.cores.textSecondary;
      final n = (texto.length * t).round();
      return Text.rich(
        TextSpan(
          style: estilo.copyWith(color: Color.lerp(estilo.color, cinza, t)),
          children: [
            TextSpan(
              text: texto.substring(0, n),
              style: TextStyle(
                decoration: n > 0 ? TextDecoration.lineThrough : null,
                decorationColor: cinza,
              ),
            ),
            TextSpan(text: texto.substring(n)),
          ],
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      );
    },
  );
}
