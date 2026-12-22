import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../base/cantos/cantos.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/movimento.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/campo.dart';
import '../../base/pecas/toque.dart';
import '../../base/tema/tema.dart';
import 'tema_nota.dart';

/// Os tons que os ícones usam, com o fundo e o texto da mesma família,
/// no claro e no noturno.
final _familias = [
  (
    const [Paleta.red400, Paleta.red500],
    Paleta.red50,
    Paleta.red900,
    Paleta.red700,
    Paleta.red200,
  ),
  (
    const [
      Paleta.orange400,
      Paleta.orange500,
      Paleta.orange600,
      Paleta.orange700,
    ],
    Paleta.orange50,
    Paleta.orange900,
    Paleta.orange700,
    Paleta.orange200,
  ),
  (
    const [Paleta.yellow500, Paleta.yellow600, Paleta.yellow650],
    Paleta.yellow50,
    Paleta.yellow900,
    Paleta.yellow700,
    Paleta.yellow200,
  ),
  (
    const [Paleta.green500, Paleta.green600],
    Paleta.green50,
    Paleta.green900,
    Paleta.green700,
    Paleta.green200,
  ),
  (
    const [Paleta.mint500, Paleta.mint600],
    Paleta.mint50,
    Paleta.mint900,
    Paleta.mint700,
    Paleta.mint200,
  ),
  (
    const [Paleta.teal500, Paleta.teal600],
    Paleta.teal50,
    Paleta.teal900,
    Paleta.teal700,
    Paleta.teal200,
  ),
  (
    const [Paleta.cyan500, Paleta.cyan600],
    Paleta.cyan50,
    Paleta.cyan900,
    Paleta.cyan700,
    Paleta.cyan200,
  ),
  (
    const [Paleta.blue400, Paleta.blue500],
    Paleta.blue50,
    Paleta.blue900,
    Paleta.blue700,
    Paleta.blue200,
  ),
  (
    const [Paleta.indigo400, Paleta.indigo500],
    Paleta.indigo50,
    Paleta.indigo900,
    Paleta.indigo700,
    Paleta.indigo200,
  ),
  (
    const [Paleta.purple400, Paleta.purple500],
    Paleta.purple50,
    Paleta.purple900,
    Paleta.purple700,
    Paleta.purple200,
  ),
];

/// Fundo da categoria escolhida: 50 no claro, 900 a 60% no noturno.
Color fundoDaCategoria(Cores c, Duotone icone) {
  final cor = icone.cor(c);
  for (final (tons, claro, escuro, _, _) in _familias) {
    if (!tons.contains(cor)) continue;
    return c.textPrimary.computeLuminance() < .5
        ? claro
        : escuro.withValues(alpha: .6);
  }
  return c.fundoSuave;
}

/// Nome da categoria: 200 no noturno, bem clarinho. No claro é 700, porque um
/// tom claro some no fundo 50.
Color textoDaCategoria(Cores c, Duotone icone) {
  final cor = icone.cor(c);
  final claro = c.textPrimary.computeLuminance() < .5;
  for (final (tons, _, _, noClaro, noEscuro) in _familias) {
    if (!tons.contains(cor)) continue;
    return claro
        ? legivel(noClaro, [fundoDaCategoria(c, icone)], c.textPrimary)
        : noEscuro;
  }
  return c.textPrimary;
}

/// Na nota colorida, o texto é da família dela.
Color _textoNaNota(Cores c, Color icone) {
  final claro = c.textPrimary.computeLuminance() < .5;
  return legivel(claro ? icone : Color.lerp(icone, Paleta.neutral0, .55)!, [
    c.surfaceContainer,
  ], c.textPrimary);
}

/// A categoria, embaixo do título. Vazia, fica apagada e some sozinha depois
/// de [espera]: dali em diante, só pelos três pontinhos.
class EtiquetaCategoria extends StatefulWidget {
  const EtiquetaCategoria({
    super.key,
    required this.nome,
    required this.icone,
    required this.nova,
    this.corDoIcone,
    required this.cinza,
    required this.ocupado,
    required this.aoTocar,
  });

  static const espera = Duration(seconds: 20);

  /// Nulo sem categoria.
  final String? nome;
  final Duotone icone;

  /// Na nota colorida, o ícone e o fundo são da família da nota.
  final Color? corDoIcone;

  /// Do texto, enquanto não tem categoria.
  final Color cinza;

  /// Só a nota nova convida a escolher.
  final bool nova;

  /// Digitando ou com um painel aberto. A linha não pode andar nessa hora.
  final bool Function() ocupado;
  final VoidCallback aoTocar;

  @override
  State<EtiquetaCategoria> createState() => _EtiquetaCategoriaState();
}

class _EtiquetaCategoriaState extends State<EtiquetaCategoria>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    value: widget.nome != null || widget.nova ? 1 : 0,
  );
  Timer? _tempo;

  @override
  void initState() {
    super.initState();
    if (widget.nome == null && widget.nova) _conta(EtiquetaCategoria.espera);
  }

  void _conta(Duration d) {
    _tempo?.cancel();
    _tempo = Timer(d, () {
      if (!mounted || widget.nome != null) return;
      if (widget.ocupado()) return _conta(const Duration(seconds: 2));
      if (Movimento.parado(context)) {
        _c.value = 0;
      } else {
        unawaited(_c.reverse());
      }
    });
  }

  @override
  void didUpdateWidget(EtiquetaCategoria velho) {
    super.didUpdateWidget(velho);
    if (widget.nome != null && velho.nome == null) {
      _tempo?.cancel();
      unawaited(_c.forward());
    }
  }

  @override
  void dispose() {
    _tempo?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final nome = widget.nome;
    return AnimatedBuilder(
      animation: _c,
      // Primeiro apaga, depois o texto sobe pro lugar.
      builder: (context, filho) => _c.value == 0
          ? const SizedBox(width: double.infinity)
          : ClipRect(
              child: Align(
                alignment: Alignment.topLeft,
                heightFactor: Curves.easeInOutCubic.transform(
                  (_c.value / .6).clamp(0, 1),
                ),
                child: Opacity(
                  opacity: ((_c.value - .4) / .6).clamp(0, 1),
                  child: filho,
                ),
              ),
            ),
      child: Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 4),
        child: Toque(
          aoTocar: widget.aoTocar,
          rotulo: nome == null ? 'Escolher a categoria' : 'Categoria: $nome',
          child: FormaViva(
            altura: 34,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            cor: widget.corDoIcone != null
                ? c.surfaceContainer
                : nome == null
                ? c.fundoSuave
                : fundoDaCategoria(c, widget.icone),
            cantos: const Quatro.todos(17),
            // Só a largura do texto, sem esticar.
            child: Center(
              widthFactor: 1,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (nome != null) ...[
                    IconeDuotone(
                      widget.icone,
                      tamanho: 20,
                      cor: widget.corDoIcone,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      nome ?? 'Categoria',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Textos.apoioTexto.copyWith(
                        color: nome == null
                            ? widget.cinza
                            : widget.corDoIcone != null
                            ? _textoNaNota(c, widget.corDoIcone!)
                            : textoDaCategoria(c, widget.icone),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// O lugar do ícone na nota que ainda não tem nenhum.
class LugarDoIcone extends StatelessWidget {
  const LugarDoIcone({super.key});

  @override
  Widget build(BuildContext context) {
    final cor = context.cores.textSecondary.withValues(alpha: .6);
    return CustomPaint(
      painter: _Contorno(cor),
      child: SizedBox.square(
        dimension: 28,
        child: Icon(LucideIcons.plus, size: 14, color: cor),
      ),
    );
  }
}

class _Contorno extends CustomPainter {
  const _Contorno(this.cor);
  final Color cor;

  @override
  void paint(Canvas canvas, Size s) {
    final tinta = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final caminho = Cantos.todos(
      9,
    ).getOuterPath((Offset.zero & s).deflate(.75));
    for (final m in caminho.computeMetrics()) {
      // Um número inteiro de traços, pra emenda não aparecer.
      final passo = m.length / (m.length / 7).round();
      for (var d = 0.0; d < m.length - .1; d += passo) {
        canvas.drawPath(m.extractPath(d, d + passo * .55), tinta);
      }
    }
  }

  @override
  bool shouldRepaint(_Contorno o) => o.cor != cor;
}
