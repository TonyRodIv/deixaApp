import 'package:flutter/material.dart'
    show TextField, InputDecoration, InputBorder;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../cantos/cantos.dart';
import '../frase/leitor.dart';
import '../tema/tema.dart';
import 'menu_texto.dart';
import 'rolagem_suave.dart';
import 'toque.dart';

/// Campo liso, sem nada do visual do Material.
class Entrada extends StatelessWidget {
  const Entrada({
    super.key,
    required this.controle,
    required this.estilo,
    this.foco,
    this.dica,
    this.linhas = 1,
    this.aoMudar,
    this.aoEnviar,
    this.acao,
    this.abreTeclado = false,
    this.maiusculas = TextCapitalization.sentences,
    this.corDaDica,
    this.autofill,
    this.formatos,
    this.corrige = true,
    this.tipo,
    this.menu,
    this.folga = 20,
    this.centro = false,
  });

  final bool centro;
  final TextEditingController controle;
  final TextStyle estilo;
  final FocusNode? foco;
  final String? dica;
  final int? linhas;
  final ValueChanged<String>? aoMudar;
  final ValueChanged<String>? aoEnviar;
  final TextInputAction? acao;
  final bool abreTeclado;
  final TextCapitalization maiusculas;
  final Color? corDaDica;
  final Iterable<String>? autofill;
  final List<TextInputFormatter>? formatos;
  final bool corrige;
  final TextInputType? tipo;

  /// Menu que flutua no texto marcado. Sem ele, copiar e colar.
  final EditableTextContextMenuBuilder? menu;

  /// Espaço que sobra embaixo do cursor quando a tela rola até ele.
  final double folga;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controle,
    focusNode: foco,
    style: estilo,
    textAlign: centro ? TextAlign.center : TextAlign.start,
    maxLines: linhas,
    minLines: 1,
    autofocus: abreTeclado,
    onChanged: aoMudar,
    onSubmitted: aoEnviar,
    onTapOutside: (_) {},
    textInputAction: acao,
    textCapitalization: maiusculas,
    autofillHints: autofill,
    inputFormatters: formatos,
    autocorrect: corrige,
    keyboardType: tipo,
    contextMenuBuilder: menu ?? MenuDeTexto.comum,
    cursorColor: Paleta.orange500,
    scrollPadding: EdgeInsets.fromLTRB(
      20,
      20,
      20,
      folga + RolagemSuave.coberto(context),
    ),
    cursorWidth: 2,
    cursorRadius: const Radius.circular(1),
    keyboardAppearance: context.cores.surfaceCard.computeLuminance() > .5
        ? Brightness.light
        : Brightness.dark,
    decoration: InputDecoration(
      isCollapsed: true,
      border: InputBorder.none,
      hintText: dica,
      hintStyle: estilo.copyWith(
        color: corDaDica ?? context.cores.textSecondary,
      ),
      hintMaxLines: linhas == 1 ? 1 : 2,
      // Dica escondida não segura a altura do campo.
      maintainHintSize: false,
    ),
  );
}

/// Pinta dia de azul e hora de laranja dentro da frase.
class ControleFrase extends TextEditingController {
  ControleFrase({super.text});

  List<Marca> marcas = const [];

  Color corDe(TipoMarca t) =>
      t == TipoMarca.hora ? Paleta.orange900 : Paleta.blue900;
  Color fundoDe(TipoMarca t) =>
      t == TipoMarca.hora ? Paleta.orange200 : Paleta.blue200;

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final filhos = <TextSpan>[];
    var p = 0;
    // A pílula passa 4 da palavra. O espaço vizinho cresce o mesmo tanto, senão
    // ela encosta na palavra do lado, ou na outra pílula.
    void solto(String t, {required bool antes, required bool depois}) {
      if (t.trim().isEmpty && t.isNotEmpty && antes && depois) {
        filhos.add(_espaco(t, 9));
        return;
      }
      final a = antes && t.startsWith(' ') ? 1 : 0;
      final b = depois && t.length > a && t.endsWith(' ') ? 1 : 0;
      if (a > 0) filhos.add(_espaco(' ', 5));
      filhos.add(TextSpan(text: t.substring(a, t.length - b)));
      if (b > 0) filhos.add(_espaco(' ', 5));
    }

    for (final m in marcas) {
      if (m.inicio < p || m.fim > text.length) continue;
      solto(text.substring(p, m.inicio), antes: p > 0, depois: true);
      filhos.add(
        TextSpan(
          text: text.substring(m.inicio, m.fim),
          style: TextStyle(color: corDe(m.tipo)),
        ),
      );
      p = m.fim;
    }
    solto(text.substring(p), antes: p > 0, depois: false);
    return TextSpan(style: style, children: filhos);
  }

  static TextSpan _espaco(String t, double mais) => TextSpan(
    text: t,
    style: TextStyle(letterSpacing: mais / t.length),
  );
}

/// Campo que marca o trecho reconhecido com uma pílula atrás do texto.
class CampoFrase extends StatelessWidget {
  const CampoFrase({
    super.key,
    required this.controle,
    required this.estilo,
    this.foco,
    this.dica,
    this.aoMudar,
    this.aoEnviar,
    this.abreTeclado = false,
    this.acao = TextInputAction.done,
  });

  final ControleFrase controle;
  final TextStyle estilo;
  final FocusNode? foco;
  final String? dica;
  final ValueChanged<String>? aoMudar;
  final ValueChanged<String>? aoEnviar;
  final bool abreTeclado;
  final TextInputAction acao;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controle,
    builder: (context, _) => CustomPaint(
      painter: _Marcas(
        controle.buildTextSpan(
          context: context,
          style: estilo,
          withComposing: false,
        ),
        [
          for (final m in controle.marcas)
            if (m.fim <= controle.text.length) (m, controle.fundoDe(m.tipo)),
        ],
        MediaQuery.textScalerOf(context),
      ),
      child: Entrada(
        controle: controle,
        estilo: estilo,
        foco: foco,
        dica: dica,
        linhas: 4,
        aoMudar: aoMudar,
        aoEnviar: aoEnviar,
        abreTeclado: abreTeclado,
        acao: acao,
        tipo: TextInputType.text,
      ),
    ),
  );
}

class _Marcas extends CustomPainter {
  _Marcas(this.texto, this.marcas, this.escala);
  final TextSpan texto;
  final List<(Marca, Color)> marcas;
  final TextScaler escala;

  @override
  void paint(Canvas canvas, Size s) {
    if (marcas.isEmpty) return;
    final tp = TextPainter(
      text: texto,
      textDirection: TextDirection.ltr,
      textScaler: escala,
    )..layout(maxWidth: s.width - 3);
    for (final (m, cor) in marcas) {
      final caixas = tp.getBoxesForSelection(
        TextSelection(baseOffset: m.inicio, extentOffset: m.fim),
      );
      for (final b in caixas) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            b
                .toRect()
                .inflate(1)
                .expandToInclude(
                  Rect.fromLTRB(
                    b.left - 4,
                    b.top - 1,
                    b.right + 4,
                    b.bottom + 1,
                  ),
                ),
            const Radius.circular(9),
          ),
          Paint()..color = cor,
        );
      }
    }
    tp.dispose();
  }

  @override
  bool shouldRepaint(_Marcas o) => true;
}

/// Parece o campo de busca, mas só abre a tela de busca.
class BotaoBusca extends StatelessWidget {
  const BotaoBusca({super.key, required this.aoTocar});
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Toque(
    aoTocar: aoTocar,
    encolhe: false,
    rotulo: 'Buscar notas e lembretes',
    child: CaixaBusca(
      child: Text(
        'Buscar notas e lembretes',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Textos.botaoRotulo.copyWith(
          color: context.cores.textSecondary,
          fontWeight: FontWeight.w500,
          fontVariations: const [FontVariation('wght', 500)],
        ),
      ),
    ),
  );
}

class CaixaBusca extends StatelessWidget {
  const CaixaBusca({super.key, required this.child, this.fim});
  final Widget child;
  final Widget? fim;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 48),
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: ShapeDecoration(
      color: context.cores.fundoSuave,
      shape: Cantos.todos(Raios.lg),
    ),
    child: Row(
      children: [
        Icon(LucideIcons.search, size: 20, color: context.cores.textSecondary),
        const SizedBox(width: 9),
        Expanded(child: child),
        ?fim,
      ],
    ),
  );
}

extension FundoSuave on Cores {
  /// Busca, filtros e barra: um degrau mais claro que o container.
  Color get fundoSuave => surfaceCard.computeLuminance() > .5
      ? Paleta.neutral100
      : surfaceContainer;

  /// Fundo do card de nota.
  Color get fundoCard =>
      surfaceCard.computeLuminance() > .5 ? Paleta.neutral50 : surfaceContainer;
}
