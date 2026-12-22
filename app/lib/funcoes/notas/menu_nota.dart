import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../base/cantos/cantos.dart';
import '../../base/icones/preenchidos.dart';
import '../../base/movimento.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/menu_suspenso.dart';
import '../../base/pecas/toque.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/tema/tema.dart';
import 'tema_nota.dart';

enum AcaoDaNota { categoria, visual, excluir }

/// Devolve o que abre outro painel. A cor e o fundo mudam na hora, por
/// [aoMudar], com o menu aberto.
Future<AcaoDaNota?> menuDaNota(
  BuildContext context, {
  required Rect de,
  required TemaDaNota tema,
  required ValueChanged<TemaDaNota> aoMudar,
}) => abreMenu(
  context,
  de: de,
  nome: 'Opções da nota',
  conteudo: (context) => MenuDaNota(
    tema: tema,
    aoMudar: aoMudar,
    aoEscolher: (a) => Navigator.pop(context, a),
  ),
);

/// Segurar o card abre isto, sem entrar na nota. Verdadeiro fixa ou desafixa,
/// falso exclui.
Future<bool?> menuDoCard(
  BuildContext context, {
  required Rect de,
  required bool fixada,
}) => abreMenu(
  context,
  de: de,
  nome: 'Opções da nota',
  conteudo: (context) => GrupoLinhas([
    (f) => LinhaAjuste(
      forma: f,
      icone: fixada ? LucideIcons.pin_off : LucideIcons.pin,
      titulo: fixada ? 'Desafixar nota' : 'Fixar nota',
      seta: false,
      aoTocar: () => Navigator.pop(context, true),
    ),
    (f) => _LinhaExcluir(f, () => Navigator.pop(context, false)),
  ]),
);

class _LinhaExcluir extends StatelessWidget {
  const _LinhaExcluir(this.forma, this.aoTocar);
  final Quatro forma;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => LinhaAjuste(
    forma: forma,
    icone: LucideIcons.trash,
    desenho: IconePreenchido(
      Preenchido.excluir,
      cor: context.cores.feedbackOnDanger,
      furo: context.cores.surfaceContainer,
      tamanho: 22,
    ),
    titulo: 'Excluir nota',
    cor: context.cores.feedbackOnDanger,
    seta: false,
    aoTocar: aoTocar,
  );
}

class MenuDaNota extends StatefulWidget {
  const MenuDaNota({
    super.key,
    required this.tema,
    required this.aoMudar,
    required this.aoEscolher,
  });
  final TemaDaNota tema;
  final ValueChanged<TemaDaNota> aoMudar;
  final ValueChanged<AcaoDaNota> aoEscolher;

  @override
  State<MenuDaNota> createState() => _MenuDaNotaState();
}

class _MenuDaNotaState extends State<MenuDaNota> {
  bool _noTema = false;
  late TemaDaNota _tema = widget.tema;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: Movimento.tempo(context, Tempos.troca),
    curve: Curvas.entra,
    alignment: Alignment.topCenter,
    child: AndaPraLado(
      passo: _noTema,
      sentido: _noTema ? 1 : -1,
      seguraAltura: false,
      child: _noTema ? _escolheTema() : _opcoes(),
    ),
  );

  Widget _opcoes() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GrupoConectado<AcaoDaNota?>(
        altura: 68,
        empilhado: true,
        partes: const [
          Parte(null, texto: 'Tema', icone: LucideIcons.palette, largura: 64),
          Parte(
            AcaoDaNota.visual,
            texto: 'Ícone ou capa',
            icone: LucideIcons.panel_top,
          ),
          Parte(
            AcaoDaNota.categoria,
            texto: 'Categoria',
            icone: LucideIcons.tag,
            largura: 76,
          ),
        ],
        ativo: (_) => false,
        aoEscolher: (a) =>
            a == null ? setState(() => _noTema = true) : widget.aoEscolher(a),
      ),
      const SizedBox(height: 8),
      _LinhaExcluir(
        const Quatro.todos(Raios.lg),
        () => widget.aoEscolher(AcaoDaNota.excluir),
      ),
    ],
  );

  Widget _escolheTema() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        children: [
          BotaoIcone(
            LucideIcons.arrow_left,
            rotulo: 'Voltar pras opções',
            largura: 48,
            altura: 48,
            aoTocar: () => setState(() => _noTema = false),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Tema',
              style: Textos.itemTitulo.copyWith(
                color: context.cores.textPrimary,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      EscolheTema(
        tema: _tema,
        aoMudar: (t) {
          setState(() => _tema = t);
          widget.aoMudar(t);
        },
      ),
    ],
  );
}

/// As 8 cores e os 4 fundos.
class EscolheTema extends StatelessWidget {
  const EscolheTema({
    super.key,
    required this.tema,
    required this.aoMudar,
    this.fundo,
  });

  /// Dos botões de baixo, quando a caixa já é cinza.
  final Color? fundo;
  final TemaDaNota tema;
  final ValueChanged<TemaDaNota> aoMudar;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < 8; i += 4)
        Row(
          children: [
            for (final x in CorDaNota.values.skip(i).take(4))
              Expanded(child: _bola(context, x)),
          ],
        ),
      const SizedBox(height: 8),
      GrupoConectado<FundoDaNota>(
        fundo: fundo,
        partes: [
          for (final f in FundoDaNota.values)
            Parte(
              f,
              rotulo: f.rotulo,
              desenho: (cor) => AmostraDoFundo(f, cor),
            ),
        ],
        ativo: (f) => f == tema.fundo,
        aoEscolher: (f) => aoMudar(tema.com(fundo: f)),
      ),
    ],
  );

  Widget _bola(BuildContext context, CorDaNota x) {
    final c = context.cores;
    final sim = x == tema.cor;
    return Toque(
      aoTocar: () => aoMudar(tema.com(cor: x)),
      rotulo: x.rotulo,
      escolhido: sim,
      child: SizedBox(
        height: 48,
        child: Center(
          child: FormaViva(
            largura: 40,
            altura: 40,
            cor: x.bolinha(c),
            cantos: Quatro.todos(sim ? Raios.md : 20),
            borda: BorderSide(
              color: sim ? c.textPrimary : c.borderSubtle,
              width: sim ? 2 : 1,
            ),
            child: sim
                ? Icon(LucideIcons.check, size: 18, color: c.textPrimary)
                : null,
          ),
        ),
      ),
    );
  }
}

/// Um pedacinho do papel, pro botão.
class AmostraDoFundo extends StatelessWidget {
  const AmostraDoFundo(this.fundo, this.cor, {super.key});
  final FundoDaNota fundo;
  final Color cor;

  @override
  Widget build(BuildContext context) => Container(
    width: 26,
    height: 26,
    clipBehavior: Clip.antiAlias,
    decoration: ShapeDecoration(
      shape: Cantos.todos(
        Raios.sm,
        borda: BorderSide(color: cor.withValues(alpha: .5)),
      ),
    ),
    child: CustomPaint(
      painter: PintaPapel(
        fundo,
        cor.withValues(alpha: .7),
        passo: 7,
        ponto: 2,
        inicio: const Offset(5, 5),
      ),
    ),
  );
}
