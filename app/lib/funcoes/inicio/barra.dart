import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/pecas/botoes.dart';
import '../../base/movimento.dart';
import '../../base/pecas/campo.dart';
import '../../base/pecas/desfoque.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/imagem.dart';
import '../../base/pecas/toque.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';
import '../lembretes/criar_rapido.dart';
import '../notas/modelos.dart';
import '../perfil/novidades.dart';
import 'estado.dart';

/// Três lugares: ir e voltar, criar e perfil.
///
/// O da esquerda é o Calendário no Início e a casinha fora dele. A foto abre o
/// Perfil e, com ele aberto, volta pra tela de antes.
class BarraInferior extends ConsumerWidget {
  const BarraInferior({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.cores;
    final base = MediaQuery.viewPaddingOf(context).bottom;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: () {},
      onVerticalDragUpdate: (_) {},
      child: Stack(
        children: [
          // O fim da lista desfoca antes de chegar nos botões. A barra inteira
          // segura o dedo: errar um botão não toca nem arrasta o painel de trás.
          Positioned.fill(
            child: RepaintBoundary(child: Desfoque(cor: c.surfaceCard)),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(24, 12, 24, base + 12),
            child: const BarraLigada(),
          ),
        ],
      ),
    );
  }
}

/// O que os botões fazem agora. O atalho do teclado usa o mesmo.
({bool nota, VoidCallback ir, VoidCallback criar}) acoesDaBarra(
  BuildContext context,
  WidgetRef ref,
) {
  final e = ref.read(casaProvider);
  final nota = e.notas && e.aba == Aba.inicio;
  return (
    nota: nota,
    ir: () => ref
        .read(casaProvider.notifier)
        .vai(e.aba == Aba.inicio ? Aba.calendario : Aba.inicio),
    criar: () => nota
        ? abreModelos(context)
        : abreCriarRapido(context, dia: e.aba == Aba.perfil ? null : e.dia),
  );
}

/// Os botões funcionando, sem o fundo.
class BarraLigada extends ConsumerWidget {
  const BarraLigada({super.key, this.vertical = false});
  final bool vertical;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = ref.watch(casaProvider);
    final a = acoesDaBarra(context, ref);
    return BarraDesenho(
      vertical: vertical,
      emCasa: e.aba == Aba.inicio,
      noPerfil: e.aba == Aba.perfil,
      rotuloCriar: a.nota ? 'Criar nota' : 'Criar lembrete',
      aoIr: a.ir,
      aoCriar: a.criar,
      aoPerfil: ref.read(casaProvider.notifier).perfil,
    );
  }
}

/// Só os três botões. Sem ações, serve de prévia nas Novidades.
class BarraDesenho extends ConsumerWidget {
  const BarraDesenho({
    super.key,
    required this.emCasa,
    this.noPerfil = false,
    this.rotuloCriar = 'Criar lembrete',
    this.aoIr,
    this.aoCriar,
    this.aoPerfil,
    this.vertical = false,
  });

  /// Em pé na lateral, em tela larga. O + vai pra cima e a foto fica embaixo.
  final bool vertical;
  final bool emCasa, noPerfil;
  final String rotuloCriar;
  final VoidCallback? aoIr, aoCriar, aoPerfil;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.cores;
    Widget botao(VoidCallback? acao, String rotulo, Widget w) => acao == null
        ? ExcludeSemantics(child: w)
        : Toque(aoTocar: acao, rotulo: rotulo, child: w);
    final ir = botao(
      aoIr,
      emCasa ? 'Calendário' : 'Voltar pro Início',
      FormaViva(
        largura: 48,
        altura: 48,
        cor: c.fundoSuave,
        // Mais escura no claro e mais clara no noturno, bem de leve.
        borda: BorderSide(color: c.textPrimary.withValues(alpha: .04)),
        cantos: Quatro.todos(emCasa ? 24 : Raios.lg),
        child: AnimatedSwitcher(
          layoutBuilder: empilha,
          duration: Movimento.tempo(context, Tempos.concluir),
          child: Icon(
            emCasa ? LucideIcons.calendar_days : LucideIcons.house,
            key: ValueKey(emCasa),
            size: 20,
            color: c.textSecondary,
          ),
        ),
      ),
    );
    final criar = botao(
      aoCriar,
      rotuloCriar,
      FormaViva(
        largura: vertical ? 52 : 88,
        altura: vertical ? 80 : 52,
        alinha: Alignment.center,
        cor: c.accentPrimary,
        cantos: const Quatro.todos(26),
        child: Icon(LucideIcons.plus, size: 24, color: c.accentOnPrimary),
      ),
    );
    final novidade = ref.watch(temNovidadeProvider);
    final foto = botao(
      aoPerfil,
      noPerfil
          ? 'Voltar'
          : novidade
          ? 'Perfil, com novidade'
          : 'Perfil',
      Stack(
        clipBehavior: Clip.none,
        children: [
          SizedBox.square(
            dimension: 48,
            child: Avatar(ref.watch(ajustesProvider).value?.foto ?? ''),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: AnimatedScale(
              scale: novidade && !noPerfil ? 1 : 0,
              duration: Movimento.tempo(context, Tempos.concluir),
              curve: Curvas.entra,
              // Preto no claro e branco no noturno, solto da foto por um anel.
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.textPrimary,
                  border: Border.all(
                    width: 2.5,
                    color: vertical ? c.surfaceNoir : c.surfaceCard,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return vertical
        ? Column(
            children: [
              criar,
              const SizedBox(height: 12),
              ir,
              const Spacer(),
              foto,
            ],
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [ir, criar, foto],
          );
  }
}

/// Agenda ou notas. O fundo preto desliza de um ícone pro outro.
class Alternador extends ConsumerWidget {
  const Alternador({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notas = ref.watch(casaProvider.select((e) => e.notas));
    return SizedBox(
      width: 102,
      child: GrupoConectado<bool>(
        altura: 46,
        partes: const [
          Parte(false, icone: LucideIcons.list_checks, rotulo: 'Agenda'),
          Parte(true, icone: LucideIcons.file_text, rotulo: 'Notas'),
        ],
        ativo: (v) => v == notas,
        aoEscolher: (v) {
          if (v != notas) ref.read(casaProvider.notifier).lado(notas: v);
        },
      ),
    );
  }
}
