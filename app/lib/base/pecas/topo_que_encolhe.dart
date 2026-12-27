import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../tema/tema.dart';
import 'painel.dart';

/// Quanto a lista já rolou. Quem está no topo lê isso, diminui, e devolve em
/// [tirou] a altura que deixou de ocupar.
class _Rolado {
  double rolado = 0, tirou = 0;
}

class _LevaRolado extends InheritedWidget {
  const _LevaRolado(this.r, this.rolado, {required super.child});
  final _Rolado r;
  final double rolado;
  @override
  bool updateShouldNotify(_LevaRolado velho) => velho.rolado != rolado;
}

/// Topo preso que diminui enquanto a lista rola. Pra lista, ele continua do
/// tamanho cheio: assim o fim da rolagem não muda no meio do caminho.
class TopoQueEncolhe extends StatefulWidget {
  const TopoQueEncolhe({super.key, required this.child});
  final Widget child;

  @override
  State<TopoQueEncolhe> createState() => _TopoQueEncolheState();
}

class _TopoQueEncolheState extends State<TopoQueEncolhe> {
  final _r = _Rolado();

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (_, l) => _Preso(
      _r,
      child: _LevaRolado(
        _r,
        l.scrollOffset.clamp(0, TituloQueEncolhe.curso),
        child: widget.child,
      ),
    ),
  );
}

class _Preso extends SingleChildRenderObjectWidget {
  const _Preso(this.r, {super.child});
  final _Rolado r;
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPreso(r);
}

class _RenderPreso extends RenderSliverSingleBoxAdapter {
  _RenderPreso(this.r);
  final _Rolado r;

  @override
  double childMainAxisPosition(RenderBox child) => 0;

  @override
  void performLayout() {
    final c = constraints;
    child!.layout(c.asBoxConstraints(), parentUsesSize: true);
    final alto = child!.size.height;
    final cheio = alto + r.tirou;
    final pinta = alto.clamp(0.0, c.remainingPaintExtent);
    geometry = SliverGeometry(
      scrollExtent: cheio,
      paintOrigin: c.overlap,
      paintExtent: pinta,
      layoutExtent: (cheio - c.scrollOffset).clamp(0.0, pinta),
      maxPaintExtent: cheio,
      maxScrollObstructionExtent: alto,
      cacheExtent: calculateCacheOffset(c, from: 0, to: cheio),
      hasVisualOverflow: true,
    );
  }
}

/// Título grande que, ao rolar, fica do tamanho do título dos painéis, em uma
/// linha só.
class TituloQueEncolhe extends StatelessWidget {
  const TituloQueEncolhe(this.titulo, {super.key, this.resto = 0});
  final String titulo;

  /// Altura que não pode sumir: a do botão ao lado, menos a linha de cima.
  final double resto;

  /// A distância de rolagem que leva de um tamanho ao outro.
  static const curso = 64.0;

  @override
  Widget build(BuildContext context) {
    final leva = context.dependOnInheritedWidgetOfExactType<_LevaRolado>();
    final t = Curves.easeInOut.transform((leva?.rolado ?? 0) / curso);
    final grande = Textos.destaquePilula.copyWith(
      color: context.cores.textPrimary,
    );
    final pequeno = CabecalhoPainel.estilo(context);
    final escala = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, l) {
        (double, int) mede(TextStyle s, int linhas) {
          final p = TextPainter(
            text: TextSpan(text: titulo, style: s),
            maxLines: linhas,
            ellipsis: '…',
            textScaler: escala,
            textDirection: TextDirection.ltr,
          )..layout(maxWidth: l.maxWidth);
          final r = (p.height, p.computeLineMetrics().length);
          p.dispose();
          return r;
        }

        final (hg, linhas) = mede(grande, 3);
        final (hp, _) = mede(pequeno, 1);
        final alto = hg + (hp - hg) * t;
        leva?.r.tirou =
            (hg < resto ? resto : hg) - (alto < resto ? resto : alto);
        Widget texto(TextStyle s, int n) => Text(
          titulo,
          maxLines: n,
          overflow: TextOverflow.ellipsis,
          style: s,
        );
        // Em uma linha, a letra só diminui. Com mais, as linhas teriam que se
        // reorganizar no caminho: um tamanho some enquanto o outro aparece.
        if (linhas == 1) {
          return SizedBox(
            height: alto,
            child: texto(TextStyle.lerp(grande, pequeno, t)!, 1),
          );
        }
        if (t == 0) return texto(grande, 3);
        if (t == 1) return texto(pequeno, 1);
        return SizedBox(
          height: alto,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: hg,
                child: ExcludeSemantics(
                  child: Opacity(
                    opacity: (1 - t * 1.8).clamp(0, 1),
                    child: Transform.scale(
                      scale: 1 - t * .3,
                      alignment: Alignment.topLeft,
                      child: texto(grande, 3),
                    ),
                  ),
                ),
              ),
              Opacity(
                opacity: (t * 1.8 - .8).clamp(0, 1),
                child: texto(pequeno, 1),
              ),
            ],
          ),
        );
      },
    );
  }
}
