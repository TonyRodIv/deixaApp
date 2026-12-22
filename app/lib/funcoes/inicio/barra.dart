import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/pecas/botoes.dart';
import '../../base/movimento.dart';
import '../../base/pecas/campo.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/imagem.dart';
import '../../base/pecas/toque.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';
import '../lembretes/criar_rapido.dart';
import '../notas/modelos.dart';
import 'estado.dart';

/// Três lugares: ir e voltar, criar e perfil.
///
/// O da esquerda é o Calendário no Início e a casinha fora dele. A foto é
/// sempre o Perfil, mesmo com ele aberto.
class BarraInferior extends ConsumerWidget {
  const BarraInferior({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.cores;
    final e = ref.watch(casaProvider);
    final casa = ref.read(casaProvider.notifier);
    final base = MediaQuery.viewPaddingOf(context).bottom;
    final nota = e.notas && e.aba == Aba.inicio;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 28, 24, base + 12),
      // O fim da lista some atrás da barra, como no Figma.
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.surfaceCard.withValues(alpha: 0), c.surfaceCard],
          stops: const [0, .55],
        ),
      ),
      child: BarraDesenho(
        emCasa: e.aba == Aba.inicio,
        noPerfil: e.aba == Aba.perfil,
        rotuloCriar: nota ? 'Criar nota' : 'Criar lembrete',
        aoIr: () => casa.vai(e.aba == Aba.inicio ? Aba.calendario : Aba.inicio),
        aoCriar: () => nota
            ? abreModelos(context)
            : abreCriarRapido(context, dia: e.aba == Aba.perfil ? null : e.dia),
        aoPerfil: () => casa.vai(Aba.perfil),
      ),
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
  });
  final bool emCasa, noPerfil;
  final String rotuloCriar;
  final VoidCallback? aoIr, aoCriar, aoPerfil;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.cores;
    Widget botao(VoidCallback? acao, String rotulo, Widget w, {bool? aqui}) =>
        acao == null
        ? ExcludeSemantics(child: w)
        : Toque(aoTocar: acao, rotulo: rotulo, escolhido: aqui, child: w);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        botao(
          aoIr,
          emCasa ? 'Calendário' : 'Voltar pro Início',
          FormaViva(
            largura: 48,
            altura: 48,
            cor: c.fundoSuave,
            cantos: Quatro.todos(emCasa ? 24 : Raios.lg),
            child: AnimatedSwitcher(
              layoutBuilder: empilha,
              duration: Movimento.tempo(context, Tempos.concluir),
              child: Icon(
                emCasa ? LucideIcons.calendar_days : LucideIcons.house,
                key: ValueKey(emCasa),
                size: 20,
                color: emCasa ? c.textSecondary : c.textPrimary,
              ),
            ),
          ),
        ),
        botao(
          aoCriar,
          rotuloCriar,
          FormaViva(
            largura: 88,
            altura: 52,
            cor: c.accentPrimary,
            cantos: const Quatro.todos(26),
            child: Icon(LucideIcons.plus, size: 24, color: c.accentOnPrimary),
          ),
        ),
        botao(
          aoPerfil,
          'Perfil',
          SizedBox.square(
            dimension: 48,
            child: Avatar(ref.watch(ajustesProvider).value?.foto ?? ''),
          ),
          aqui: noPerfil,
        ),
      ],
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
