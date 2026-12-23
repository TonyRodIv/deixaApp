import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../base/icones/preenchidos.dart';
import '../../base/movimento.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/toque.dart';
import '../../base/tema/tema.dart';

/// A barra de baixo da nota. Os formatos crescem pro lado a partir do botão
/// de negrito, que vira o X, e empurram o resto. Fechando, voltam pra ele.
class BarraQueAbre extends StatefulWidget {
  const BarraQueAbre({
    super.key,
    required this.fechada,
    required this.formatos,
    required this.negrito,
    required this.aoFechar,
  });

  final Widget fechada;

  /// Nulo com a barra fechada.
  final Widget? formatos;

  /// O botão que abre está ligado.
  final bool negrito;
  final VoidCallback aoFechar;

  @override
  State<BarraQueAbre> createState() => _BarraQueAbreState();
}

class _BarraQueAbreState extends State<BarraQueAbre>
    with SingleTickerProviderStateMixin {
  bool get _aberta => widget.formatos != null;
  late final _a = AnimationController(vsync: this, value: _aberta ? 1 : 0);
  late final _curva = CurvedAnimation(
    parent: _a,
    curve: Curvas.entra,
    reverseCurve: Curvas.entra.flipped,
  );

  /// Continua na tela enquanto a barra recolhe.
  late Widget? _formatos = widget.formatos;

  @override
  void didUpdateWidget(BarraQueAbre antes) {
    super.didUpdateWidget(antes);
    if (_aberta) _formatos = widget.formatos;
    if (_aberta == (antes.formatos != null)) return;
    _a.duration = Movimento.tempo(context, Tempos.passo);
    _aberta ? _a.forward() : _a.reverse();
  }

  @override
  void dispose() {
    _curva.dispose();
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, l) => SizedBox(
      width: l.maxWidth,
      height: 56,
      child: AnimatedBuilder(
        animation: _curva,
        builder: (context, _) {
          final t = _curva.value;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              if (t < 1)
                Positioned.fill(
                  child: IgnorePointer(
                    ignoring: _aberta,
                    child: ExcludeSemantics(
                      excluding: _aberta,
                      child: Opacity(
                        opacity: (1 - t / .6).clamp(0, 1),
                        child: Transform.translate(
                          offset: Offset((l.maxWidth - _botao) * t, 0),
                          child: ClipRect(
                            // O negrito fica: é dele que os outros saem.
                            clipper: _SoDepois(t > 0 ? _botao + 1 : -40),
                            child: widget.fechada,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (t > 0) ...[
                Positioned(
                  left: _botao + 4,
                  right: 0,
                  top: 4,
                  height: 48,
                  child: IgnorePointer(
                    ignoring: !_aberta,
                    child: ClipRect(
                      clipper: _SoAte(t),
                      child: Transform.translate(
                        offset: Offset(-48 * (1 - t), 0),
                        child: _formatos,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: Center(child: _fechar(context, t)),
                ),
              ],
            ],
          );
        },
      ),
    ),
  );

  static const _botao = 46.0;

  Widget _fechar(BuildContext context, double t) {
    final c = context.cores;
    final de = widget.negrito ? c.accentPrimary : c.surfaceContainerHigh;
    final corDe = widget.negrito ? c.accentOnPrimary : c.textPrimary;
    const redondo = Quatro.todos(24);
    final x = Transform.rotate(
      angle: (t - 1) * pi / 2,
      child: Icon(LucideIcons.x, size: 20, color: c.accentOnPrimary),
    );
    return Toque(
      aoTocar: widget.aoFechar,
      rotulo: 'Fechar formatos',
      child: t == 1
          ? FormaViva(
              altura: 48,
              largura: _botao,
              alinha: Alignment.center,
              cor: c.accentPrimary,
              cantos: redondo,
              child: x,
            )
          : Container(
              height: 46 + 2 * t,
              width: _botao,
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                color: Color.lerp(de, c.accentPrimary, t),
                shape: Quatro.entre(
                  Quatro.grupo(0, 3, ativo: widget.negrito),
                  redondo,
                  t,
                ).forma(),
              ),
              child: t < .5
                  ? Opacity(
                      opacity: (1 - 2 * t).clamp(0, 1),
                      child: IconeNegrito(cor: corDe),
                    )
                  : Opacity(opacity: (2 * t - 1).clamp(0, 1), child: x),
            ),
    );
  }
}

class _SoDepois extends CustomClipper<Rect> {
  const _SoDepois(this.x);
  final double x;
  @override
  Rect getClip(Size s) => Rect.fromLTRB(x, -40, s.width + 40, s.height + 40);
  @override
  bool shouldReclip(_SoDepois antes) => antes.x != x;
}

class _SoAte extends CustomClipper<Rect> {
  const _SoAte(this.t);
  final double t;
  @override
  Rect getClip(Size s) => Rect.fromLTRB(0, 0, s.width * t, s.height);
  @override
  bool shouldReclip(_SoAte antes) => antes.t != t;
}

/// Os formatos, na mesma ordem na barra deitada e na em pé.
final partesDeFormato = [
  Parte(
    'b',
    rotulo: 'Negrito',
    desenho: (x) => IconeNegrito(cor: x),
  ),
  const Parte('i', rotulo: 'Itálico', icone: LucideIcons.italic),
  const Parte('u', rotulo: 'Sublinhado', icone: LucideIcons.underline),
  const Parte('s', rotulo: 'Riscado', icone: LucideIcons.strikethrough),
  const Parte('h1', rotulo: 'Título', icone: LucideIcons.heading_1),
  const Parte('lista', rotulo: 'Lista', icone: LucideIcons.list),
  const Parte('check', rotulo: 'Checklist', icone: LucideIcons.list_checks),
  const Parte('citacao', rotulo: 'Citação', icone: LucideIcons.quote),
];

/// As mesmas ferramentas, em pé, pra tela grande. O negrito abre os formatos
/// no lugar dela, e o último botão passa a barra pro outro lado.
class BarraEmPe extends StatelessWidget {
  const BarraEmPe({
    super.key,
    required this.fundo,
    required this.formatos,
    required this.negrito,
    required this.aoFormatar,
    required this.aoFechar,
    required this.aoInserir,
    required this.aoFoto,
    required this.naDireita,
    required this.aoTrocarDeLado,
  });
  final Color fundo;

  /// Nulo com os formatos fechados.
  final ({
    List<Parte<String>> partes,
    bool Function(String) ativo,
    ValueChanged<String> usa,
  })?
  formatos;
  final bool negrito, naDireita;
  final VoidCallback aoFormatar, aoFechar, aoInserir, aoFoto, aoTrocarDeLado;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    Widget botao(
      int i,
      int n,
      String rotulo,
      VoidCallback acao, {
      IconData? icone,
      Widget Function(Color)? desenho,
      bool ativo = false,
    }) {
      final cor = ativo ? c.accentOnPrimary : c.textPrimary;
      return Padding(
        padding: EdgeInsets.only(top: i == 0 ? 0 : Espacos.grupo),
        child: Toque(
          aoTocar: acao,
          rotulo: rotulo,
          escolhido: ativo,
          child: FormaViva(
            largura: 46,
            altura: 46,
            alinha: Alignment.center,
            cor: ativo ? c.accentPrimary : fundo,
            cantos: ativo ? const Quatro.todos(Raios.lg) : Quatro.pilha(i, n),
            child: desenho?.call(cor) ?? Icon(icone, size: 20, color: cor),
          ),
        ),
      );
    }

    final f = formatos;
    final botoes = f == null
        ? Column(
            key: const ValueKey(0),
            mainAxisSize: MainAxisSize.min,
            children: [
              botao(
                0,
                3,
                'Formatar',
                aoFormatar,
                desenho: (x) => IconeNegrito(cor: x),
                ativo: negrito,
              ),
              botao(
                1,
                3,
                'Inserir bloco',
                aoInserir,
                icone: LucideIcons.list_plus,
              ),
              botao(2, 3, 'Adicionar foto', aoFoto, icone: LucideIcons.image),
            ],
          )
        : Column(
            key: const ValueKey(1),
            mainAxisSize: MainAxisSize.min,
            children: [
              Toque(
                aoTocar: aoFechar,
                rotulo: 'Fechar formatos',
                child: FormaViva(
                  largura: 46,
                  altura: 46,
                  alinha: Alignment.center,
                  cor: c.accentPrimary,
                  cantos: const Quatro.todos(23),
                  child: Icon(
                    LucideIcons.x,
                    size: 20,
                    color: c.accentOnPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              for (final (i, p) in f.partes.indexed)
                botao(
                  i,
                  f.partes.length,
                  p.rotulo!,
                  () => f.usa(p.valor),
                  icone: p.icone,
                  desenho: p.desenho,
                  ativo: f.ativo(p.valor),
                ),
            ],
          );
    return Center(
      child: SingleChildScrollView(
        child: AnimatedSize(
          duration: Movimento.tempo(context, Tempos.troca),
          curve: Curvas.entra,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: Movimento.tempo(context, Tempos.troca),
                layoutBuilder: (atual, antes) => Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    for (final a in semRepetir(antes, atual))
                      Positioned(top: 0, left: 0, right: 0, child: a),
                    ?atual,
                  ],
                ),
                child: botoes,
              ),
              if (f == null) ...[
                const SizedBox(height: 10),
                Toque(
                  aoTocar: aoTrocarDeLado,
                  rotulo: naDireita
                      ? 'Passar as ferramentas pra esquerda'
                      : 'Passar as ferramentas pra direita',
                  child: SizedBox.square(
                    dimension: 46,
                    child: Icon(
                      naDireita
                          ? LucideIcons.panel_left
                          : LucideIcons.panel_right,
                      size: 20,
                      color: c.textSecondary,
                    ),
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
