import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../base/cantos/cantos.dart';
import '../../base/movimento.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/campo.dart';
import '../../base/pecas/escolhas.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/imagem.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/toque.dart';
import '../../base/tema/tema.dart';
import '../../dados/bloco.dart';
import 'controle.dart';
import 'tema_nota.dart';

/// Um bloco aberto pra editar.
class LinhaNota {
  LinhaNota(this.bloco)
    : controle = bloco.temTexto ? ControleBloco(bloco) : null,
      legenda = bloco.tipo == TipoBloco.fotos
          ? TextEditingController(text: bloco.legenda)
          : null;

  final Bloco bloco;
  final ControleBloco? controle;
  final TextEditingController? legenda;
  final foco = FocusNode();
  final chave = UniqueKey();

  void grava() {
    controle?.grava();
    if (legenda != null) bloco.legenda = legenda!.text;
  }

  void dispose() {
    controle?.dispose();
    legenda?.dispose();
    foco.dispose();
  }
}

/// Texto, título, lista, checklist, citação e código.
class BlocoDeTexto extends StatelessWidget {
  const BlocoDeTexto(
    this.linha, {
    super.key,
    required this.aoMudar,
    required this.aoMarcar,
    required this.menu,
    this.dica,
    this.naPauta = false,
    this.aoTirar,
  });
  final LinhaNota linha;
  final VoidCallback aoMudar;
  final VoidCallback aoMarcar;
  final EditableTextContextMenuBuilder menu;
  final String? dica;

  /// Folha com desenho: a linha do corpo tem a altura do papel, sem vão.
  final bool naPauta;

  /// O X no fim do item, só com o cursor nele.
  final VoidCallback? aoTirar;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final b = linha.bloco;
    final estilo = switch (b.tipo) {
      TipoBloco.titulo => Textos.tituloPainel.copyWith(color: c.textPrimary),
      TipoBloco.subtitulo => Textos.itemTitulo.copyWith(color: c.textSecondary),
      TipoBloco.codigo => Textos.codigoBloco.copyWith(color: c.textPrimary),
      _ => Textos.corpoNota.copyWith(
        color: b.feito ? c.textSecondary : c.textPrimary,
        decoration: b.feito ? TextDecoration.lineThrough : null,
        decorationColor: c.textSecondary,
        height: naPauta ? passoDoPapel / Textos.corpoNota.fontSize! : null,
      ),
    };
    final campo = Entrada(
      controle: linha.controle!,
      foco: linha.foco,
      estilo: estilo,
      linhas: null,
      tipo: TextInputType.multiline,
      acao: TextInputAction.newline,
      maiusculas: b.tipo == TipoBloco.codigo
          ? TextCapitalization.none
          : TextCapitalization.sentences,
      corrige: b.tipo != TipoBloco.codigo,
      aoMudar: (_) => aoMudar(),
      menu: menu,
      folga: 120,
    );
    // A letra invisível esconde a dica do campo, então ela fica por trás.
    final comDica = Stack(
      children: [
        if (dica != null)
          ExcludeSemantics(
            child: Text(dica!, style: estilo.copyWith(color: c.textSecondary)),
          ),
        campo,
      ],
    );
    final junta =
        naPauta &&
        switch (b.tipo) {
          TipoBloco.titulo ||
          TipoBloco.subtitulo ||
          TipoBloco.codigo ||
          TipoBloco.check => false,
          _ => true,
        };
    final item = Padding(
      padding: EdgeInsets.only(
        top: switch (b.tipo) {
          _ when junta => 0,
          TipoBloco.subtitulo => 14,
          TipoBloco.titulo => 16,
          TipoBloco.codigo || TipoBloco.citacao => 8,
          TipoBloco.check => 6,
          _ => 2,
        },
        bottom: switch (b.tipo) {
          _ when junta => 0,
          TipoBloco.codigo || TipoBloco.citacao => 8,
          TipoBloco.check => 6,
          _ => 2,
        },
      ),
      child: switch (b.tipo) {
        TipoBloco.lista => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 5,
              height: 5,
              margin: EdgeInsets.fromLTRB(10, naPauta ? 11.5 : 11, 10, 0),
              decoration: ShapeDecoration(
                color: c.textPrimary,
                shape: const CircleBorder(),
              ),
            ),
            Expanded(child: comDica),
          ],
        ),
        TipoBloco.check => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CaixaCheck(
              solta: true,
              feito: b.feito,
              tamanho: 26,
              rotulo: b.feito ? 'Desmarcar' : 'Marcar como feito',
              aoTocar: aoMarcar,
            ),
            const SizedBox(width: 14),
            Expanded(child: comDica),
            // O lugar do X, pra o texto não quebrar quando ele aparece.
            const SizedBox(width: 36),
          ],
        ),
        TipoBloco.citacao => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 4,
                decoration: const ShapeDecoration(
                  color: Paleta.orange400,
                  shape: StadiumBorder(),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: junta ? 0 : 8),
                  child: comDica,
                ),
              ),
            ],
          ),
        ),
        TipoBloco.codigo => Container(
          padding: const EdgeInsets.fromLTRB(18, 14, 8, 14),
          decoration: ShapeDecoration(
            color: c.surfaceContainer,
            shape: Cantos.todos(Raios.lg),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: comDica),
              Toque(
                rotulo: 'Copiar código',
                aoTocar: () {
                  Clipboard.setData(ClipboardData(text: linha.controle!.limpo));
                  Aviso.mostra(context, 'Copiado');
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(LucideIcons.copy, size: 20, color: c.textPrimary),
                ),
              ),
            ],
          ),
        ),
        _ => comDica,
      },
    );
    if (b.tipo != TipoBloco.check) return item;
    return Stack(
      children: [
        item,
        if (aoTirar != null && linha.foco.hasFocus)
          Positioned(
            top: 0,
            right: 0,
            child: Toque(
              aoTocar: aoTirar,
              rotulo: 'Apagar item',
              child: SizedBox(
                width: 44,
                height: 40,
                child: Icon(LucideIcons.x, size: 18, color: c.textSecondary),
              ),
            ),
          ),
      ],
    );
  }
}

class BlocoDivisor extends StatelessWidget {
  const BlocoDivisor({super.key, required this.aoTirar});
  final VoidCallback aoTirar;

  @override
  Widget build(BuildContext context) => Toque(
    aoTocar: () {},
    aoSegurar: aoTirar,
    encolhe: false,
    rotulo: 'Divisor. Segure pra remover.',
    child: const Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Tracejado(),
    ),
  );
}

/// Uma foto, ou uma grande e três pequenas embaixo.
class BlocoDeFotos extends StatelessWidget {
  const BlocoDeFotos(
    this.linha, {
    super.key,
    required this.escolhido,
    required this.aoEscolher,
    required this.aoVer,
    required this.aoCortar,
    required this.aoVirarCapa,
    required this.aoTirar,
    required this.aoRemover,
    required this.aoMudar,
  });

  /// Segurar numa foto oferece remover só ela.
  final ValueChanged<int> aoRemover;
  final LinhaNota linha;
  final bool escolhido;
  final VoidCallback aoEscolher;
  final ValueChanged<int> aoVer;
  final VoidCallback aoCortar;
  final VoidCallback aoVirarCapa;
  final VoidCallback aoTirar;
  final VoidCallback aoMudar;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final b = linha.bloco;
    final f = b.fotos;
    final borda = b.tamanho == 'borda';
    final varias = f.length > 1;
    final fotos = LayoutBuilder(
      builder: (_, k) {
        final l = b.tamanho == 'pequena' ? k.maxWidth * .6 : k.maxWidth;
        if (!varias)
          return Foto(f.first, largura: l, raio: borda ? 0 : Raios.xl);
        final baixo = f.skip(1).take(3).toList();
        final p = (l - 4 * (baixo.length - 1)) / baixo.length;
        final r = borda ? 0.0 : Raios.xl;
        return SizedBox(
          width: l,
          child: Column(
            children: [
              Toque(
                aoTocar: escolhido ? () => aoVer(0) : aoEscolher,
                aoSegurar: () => aoRemover(0),
                encolhe: false,
                rotulo: 'Foto 1 de ${f.length}',
                child: Foto(
                  f.first,
                  largura: l,
                  altura: l * .56,
                  forma: Cantos.cada(r, r, 0, 0),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  for (final (i, x) in baixo.indexed) ...[
                    if (i > 0) const SizedBox(width: 4),
                    Toque(
                      aoTocar: escolhido ? () => aoVer(i + 1) : aoEscolher,
                      aoSegurar: () => aoRemover(i + 1),
                      encolhe: false,
                      rotulo: 'Foto ${i + 2} de ${f.length}',
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Foto(
                            x,
                            largura: p,
                            altura: l * .325,
                            forma: Cantos.cada(
                              0,
                              0,
                              i == 0 ? r : 0,
                              i == baixo.length - 1 ? r : 0,
                            ),
                          ),
                          if (i == 2 && f.length > 4) ...[
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: ShapeDecoration(
                                  color: Paleta.neutral950.withValues(
                                    alpha: .5,
                                  ),
                                  shape: Cantos.cada(0, 0, 0, r),
                                ),
                              ),
                            ),
                            Text(
                              '+${f.length - 4}',
                              style: Textos.tituloPainel.copyWith(
                                color: Paleta.neutral0,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Stack(
              alignment: b.tamanho == 'pequena'
                  ? Alignment.topLeft
                  : Alignment.topCenter,
              children: [
                AnimatedContainer(
                  duration: Movimento.tempo(context, Tempos.concluir),
                  padding: EdgeInsets.all(escolhido ? 5 : 0),
                  foregroundDecoration: ShapeDecoration(
                    shape: Cantos.todos(
                      Raios.xxl,
                      borda: escolhido
                          ? BorderSide(color: c.accentPrimary, width: 3)
                          : BorderSide.none,
                    ),
                  ),
                  child: varias
                      ? fotos
                      : Toque(
                          aoTocar: escolhido ? () => aoVer(0) : aoEscolher,
                          aoSegurar: () => aoRemover(0),
                          encolhe: false,
                          rotulo: escolhido ? 'Ver foto' : 'Editar foto',
                          child: fotos,
                        ),
                ),
                Positioned(
                  top: 16,
                  left: 14,
                  right: 14,
                  child: Align(
                    alignment: b.tamanho == 'pequena'
                        ? Alignment.centerLeft
                        : Alignment.center,
                    heightFactor: 1,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: AnimatedSwitcher(
                        layoutBuilder: empilha,
                        duration: Movimento.tempo(context, Tempos.concluir),
                        child: !escolhido
                            ? const SizedBox()
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 2,
                                children: [
                                  if (!varias)
                                    _Acao(
                                      LucideIcons.crop,
                                      'Ajustar',
                                      aoCortar,
                                      Raios.lg,
                                      Raios.sm,
                                    ),
                                  _Acao(
                                    LucideIcons.panel_top,
                                    'Virar capa',
                                    aoVirarCapa,
                                    varias ? Raios.lg : Raios.sm,
                                    Raios.sm,
                                  ),
                                  _Acao(
                                    LucideIcons.trash,
                                    null,
                                    aoTirar,
                                    Raios.sm,
                                    Raios.lg,
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(borda ? 24 : 0, 8, borda ? 24 : 0, 0),
            child: escolhido || linha.legenda!.text.isNotEmpty
                ? Entrada(
                    controle: linha.legenda!,
                    foco: linha.foco,
                    estilo: Textos.apoioTexto.copyWith(color: c.textSecondary),
                    dica: 'Escreva uma legenda…',
                    linhas: 3,
                    acao: TextInputAction.done,
                    aoMudar: (_) => aoMudar(),
                  )
                : varias
                ? Text(
                    '${f.length} fotos · toque pra ver todas',
                    style: Textos.apoioTexto.copyWith(color: c.textSecondary),
                  )
                : const SizedBox(),
          ),
        ],
      ),
    );
  }
}

class _Acao extends StatelessWidget {
  const _Acao(this.icone, this.nome, this.aoTocar, this.esq, this.dir);
  final IconData icone;
  final String? nome;
  final VoidCallback aoTocar;
  final double esq;
  final double dir;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Toque(
      aoTocar: aoTocar,
      rotulo: nome ?? 'Remover da nota',
      child: FormaViva(
        altura: 46,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        cor: c.accentPrimary,
        cantos: Quatro.lados(esq, dir),
        child: Row(
          children: [
            Icon(icone, size: 18, color: c.accentOnPrimary),
            if (nome != null) ...[
              const SizedBox(width: 8),
              Text(
                nome!,
                style: Textos.botaoRotulo.copyWith(color: c.accentOnPrimary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
