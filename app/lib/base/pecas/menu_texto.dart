import 'package:flutter/widgets.dart';

import '../cantos/cantos.dart';
import '../tema/tema.dart';
import 'toque.dart';

class AcaoDeTexto {
  const AcaoDeTexto(this.nome, this.aoTocar, {this.icone, this.desenho});
  final String nome;
  final VoidCallback aoTocar;
  final IconData? icone;
  final Widget Function(Color cor)? desenho;
}

/// Menu que flutua sobre o texto marcado, em accent/primary.
class MenuDeTexto extends StatelessWidget {
  const MenuDeTexto(this.estado, this.acoes, {super.key});
  final EditableTextState estado;
  final List<AcaoDeTexto> acoes;

  /// Recortar, copiar, colar e selecionar, nas cores do app.
  static Widget comum(BuildContext context, EditableTextState e) {
    const nomes = {
      ContextMenuButtonType.cut: 'Recortar',
      ContextMenuButtonType.copy: 'Copiar',
      ContextMenuButtonType.paste: 'Colar',
      ContextMenuButtonType.selectAll: 'Tudo',
    };
    return MenuDeTexto(e, [
      for (final b in e.contextMenuButtonItems)
        if (nomes[b.type] != null && b.onPressed != null)
          AcaoDeTexto(nomes[b.type]!, b.onPressed!),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    if (acoes.isEmpty) return const SizedBox();
    final c = context.cores;
    final m = MediaQuery.of(context);
    final a = estado.contextMenuAnchors;
    final cima = a.primaryAnchor - const Offset(0, 10);
    final baixo = (a.secondaryAnchor ?? a.primaryAnchor) + const Offset(0, 22);
    return Padding(
      padding: EdgeInsets.fromLTRB(8, m.viewPadding.top + 8, 8, 8),
      child: CustomSingleChildLayout(
        delegate: TextSelectionToolbarLayoutDelegate(
          anchorAbove: cima - Offset(8, m.viewPadding.top + 8),
          anchorBelow: baixo - Offset(8, m.viewPadding.top + 8),
          fitsAbove: cima.dy > m.viewPadding.top + 60,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: ShapeDecoration(
            color: c.accentPrimary,
            shape: Cantos.todos(Raios.xl),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final x in acoes)
                Toque(
                  aoTocar: x.aoTocar,
                  rotulo: x.nome,
                  child: Container(
                    height: 44,
                    constraints: const BoxConstraints(minWidth: 44),
                    padding: EdgeInsets.symmetric(
                      horizontal: x.icone == null && x.desenho == null ? 10 : 2,
                    ),
                    alignment: Alignment.center,
                    child:
                        x.desenho?.call(c.accentOnPrimary) ??
                        (x.icone != null
                            ? Icon(x.icone, size: 20, color: c.accentOnPrimary)
                            : Text(
                                x.nome,
                                style: Textos.botaoRotulo.copyWith(
                                  color: c.accentOnPrimary,
                                  decoration: TextDecoration.none,
                                ),
                              )),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
