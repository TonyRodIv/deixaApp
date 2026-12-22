import 'dart:math';
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart' show Theme, ThemeData;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';

/// Contraste entre duas cores cheias, de 1 a 21, pela conta da WCAG.
double contraste(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (max(x, y) + .05) / (min(x, y) + .05);
}

/// Leva [cor] em direção a [rumo] só o bastante pra dar pra ler em todos os
/// [fundos].
Color legivel(
  Color cor,
  List<Color> fundos,
  Color rumo, {
  double minimo = 4.5,
}) {
  for (var t = 0.0; t < 1; t += .05) {
    final x = Color.lerp(cor, rumo, t)!;
    if (fundos.every((f) => contraste(x, f) >= minimo)) return x;
  }
  return rumo;
}

/// Dia, hora e link são da paleta. Na folha colorida, escurecem ou clareiam até
/// dar pra ler. Na folha comum ficam como são.
Color corNaFolha(Cores c, Color cor, {double minimo = 4.5}) {
  final comum = c.surfaceCard.computeLuminance() > .5
      ? Cores.claro
      : Cores.noturno;
  return c.surfaceCard == comum.surfaceCard
      ? cor
      : legivel(
          cor,
          [c.surfaceCard, c.surfaceContainer],
          c.textPrimary,
          minimo: minimo,
        );
}

enum CorDaNota {
  nenhuma(
    'Sem cor',
    Paleta.neutral0,
    Paleta.neutral0,
    Paleta.neutral0,
    Paleta.neutral0,
    Paleta.neutral0,
  ),
  amarelo(
    'amarela',
    Paleta.yellow50,
    Paleta.yellow100,
    Paleta.yellow200,
    Paleta.yellow800,
    Paleta.yellow900,
  ),
  laranja(
    'laranja',
    Paleta.orange50,
    Paleta.orange100,
    Paleta.orange200,
    Paleta.orange800,
    Paleta.orange900,
  ),
  vermelho(
    'vermelha',
    Paleta.red50,
    Paleta.red100,
    Paleta.red200,
    Paleta.red800,
    Paleta.red900,
  ),
  verde(
    'verde',
    Paleta.green50,
    Paleta.green100,
    Paleta.green200,
    Paleta.green800,
    Paleta.green900,
  ),
  menta(
    'menta',
    Paleta.mint50,
    Paleta.mint100,
    Paleta.mint200,
    Paleta.mint800,
    Paleta.mint900,
  ),
  azul(
    'azul',
    Paleta.blue50,
    Paleta.blue100,
    Paleta.blue200,
    Paleta.blue800,
    Paleta.blue900,
  ),
  roxo(
    'roxa',
    Paleta.purple50,
    Paleta.purple100,
    Paleta.purple200,
    Paleta.purple800,
    Paleta.purple900,
  );

  const CorDaNota(
    this._nome,
    this._t50,
    this._t100,
    this._t200,
    this._t800,
    this._t900,
  );
  final String _nome;
  final Color _t50, _t100, _t200, _t800, _t900;

  String get rotulo => this == nenhuma ? _nome : 'Cor $_nome';

  /// Cor da bolinha no menu. O tom da folha é claro demais pra diferenciar.
  Color bolinha(Cores c) => this == nenhuma
      ? c.surfaceCard
      : c.surfaceCard.computeLuminance() > .5
      ? _t200
      : _t800;
}

enum FundoDaNota {
  liso('Fundo liso'),
  pontos('Fundo de pontos'),
  linhas('Fundo de linhas'),
  quadriculado('Fundo quadriculado');

  const FundoDaNota(this.rotulo);
  final String rotulo;
}

/// Cor e desenho da folha de uma nota. No banco é um texto só, como
/// `azul/pontos`. O que não der pra ler vale como o padrão.
@immutable
class TemaDaNota {
  const TemaDaNota({
    this.cor = CorDaNota.nenhuma,
    this.fundo = FundoDaNota.liso,
  });

  factory TemaDaNota.le(String t) {
    final p = t.split('/');
    return TemaDaNota(
      cor: CorDaNota.values.asNameMap()[p.first] ?? CorDaNota.nenhuma,
      fundo: FundoDaNota.values.asNameMap()[p.last] ?? FundoDaNota.liso,
    );
  }

  final CorDaNota cor;
  final FundoDaNota fundo;

  String escreve() =>
      this == const TemaDaNota() ? '' : '${cor.name}/${fundo.name}';

  TemaDaNota com({CorDaNota? cor, FundoDaNota? fundo}) =>
      TemaDaNota(cor: cor ?? this.cor, fundo: fundo ?? this.fundo);

  static final _prontas = <(CorDaNota, bool), Cores>{};

  /// As cores do app com a folha e as caixas no tom da nota.
  Cores cores(Cores c) {
    if (cor == CorDaNota.nenhuma) return c;
    final claro = c.surfaceCard.computeLuminance() > .5;
    return _prontas[(cor, claro)] ??= () {
      Color mistura(double a) =>
          Color.alphaBlend(cor._t900.withValues(alpha: a), c.surfaceCard);
      final folha = claro ? cor._t50 : mistura(.35);
      final caixa = claro ? cor._t100 : mistura(.6);
      return c.copyWith(
        surfaceCard: folha,
        surfaceContainer: caixa,
        surfaceContainerHigh: caixa,
      );
    }();
  }

  /// O apoio dentro de uma caixa. Na folha, o text/secondary já dá pra ler.
  Color apoioNaCaixa(Cores c) =>
      switch ((cor, c.surfaceCard.computeLuminance() > .5)) {
        (CorDaNota.vermelho || CorDaNota.azul || CorDaNota.roxo, true) =>
          Paleta.neutral700,
        (
          CorDaNota.amarelo ||
              CorDaNota.laranja ||
              CorDaNota.verde ||
              CorDaNota.menta,
          false,
        ) =>
          Paleta.neutral400,
        _ => c.textSecondary,
      };

  /// Na nota colorida, ícone é claro ou escuro. Nulo deixa a cor de sempre.
  Color? corDoIcone(Cores c) => cor == CorDaNota.nenhuma ? null : c.textPrimary;

  static final _temas = <(CorDaNota, bool), ThemeData>{};

  /// Tudo que está dentro da nota lê `context.cores` daqui.
  ThemeData tema(BuildContext context) {
    final fora = Theme.of(context);
    if (cor == CorDaNota.nenhuma) return fora;
    final c = context.cores;
    return _temas[(cor, c.surfaceCard.computeLuminance() > .5)] ??= fora
        .copyWith(extensions: [cores(c)]);
  }

  @override
  bool operator ==(Object o) =>
      o is TemaDaNota && o.cor == cor && o.fundo == fundo;
  @override
  int get hashCode => Object.hash(cor, fundo);
}

extension NotaComTema on Nota {
  TemaDaNota get folha => TemaDaNota.le(tema);
}

/// Altura da linha do corpo no papel desenhado.
const passoDoPapel = 28.0;

/// O desenho do papel: pontos, linhas ou quadriculado. Serve na nota inteira e
/// nas amostras do menu.
class PintaPapel extends CustomPainter {
  const PintaPapel(
    this.fundo,
    this.cor, {
    this.passo = passoDoPapel,
    this.ponto = 2.5,
    this.inicio = Offset.zero,
  });
  final FundoDaNota fundo;
  final Color cor;
  final double passo, ponto;

  /// Onde passam a primeira coluna e a primeira linha.
  final Offset inicio;

  @override
  void paint(Canvas canvas, Size size) => pinta(canvas, Offset.zero & size);

  /// Pinta [area], mas só o pedaço que fica dentro de [avista].
  void pinta(Canvas canvas, Rect area, {Rect? avista}) {
    final v = avista == null ? area : area.intersect(avista);
    if (fundo == FundoDaNota.liso || v.isEmpty) return;
    List<double> marcas(double origem, double de, double ate) => [
      for (
        var x = origem + max(0, ((de - origem) / passo).ceil()) * passo;
        x <= ate;
        x += passo
      )
        x,
    ];
    final ys = marcas(area.top + inicio.dy, v.top, v.bottom);
    final xs = marcas(area.left + inicio.dx % passo, v.left, v.right);
    final p = Paint()
      ..color = cor
      ..strokeWidth = 1;
    if (fundo == FundoDaNota.pontos) {
      canvas.drawPoints(
        PointMode.points,
        [
          for (final y in ys)
            for (final x in xs) Offset(x, y),
        ],
        p
          ..strokeWidth = ponto
          ..strokeCap = StrokeCap.round,
      );
      return;
    }
    canvas.drawPoints(PointMode.lines, [
      for (final y in ys) ...[Offset(v.left, y), Offset(v.right, y)],
      if (fundo == FundoDaNota.quadriculado)
        for (final x in xs) ...[Offset(x, v.top), Offset(x, v.bottom)],
    ], p);
  }

  @override
  bool shouldRepaint(PintaPapel o) =>
      o.fundo != fundo ||
      o.cor != cor ||
      o.passo != passo ||
      o.ponto != ponto ||
      o.inicio != inicio;
}

/// O papel atrás do texto, dentro da rolagem: anda junto sem recalcular nada.
/// [alto] é a altura à vista, e fora dela não se pinta. Só funciona com a
/// rolagem dentro de um RepaintBoundary, que é de onde a conta começa.
class PapelDaNota extends Decoration {
  const PapelDaNota(this.desenho, {required this.alto});
  final PintaPapel desenho;
  final double alto;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _Papel(this);

  @override
  bool operator ==(Object o) =>
      o is PapelDaNota && o.alto == alto && !desenho.shouldRepaint(o.desenho);
  @override
  int get hashCode => Object.hash(alto, desenho.fundo, desenho.cor);
}

class _Papel extends BoxPainter {
  _Papel(this.p);
  final PapelDaNota p;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final area = offset & configuration.size!;
    p.desenho.pinta(
      canvas,
      area,
      avista: Rect.fromLTRB(area.left, 0, area.right, p.alto),
    );
  }
}

/// Arredonda a altura pra cima até fechar um número inteiro de linhas do
/// papel. Assim o parágrafo seguinte continua em cima da linha.
class NaPauta extends SingleChildRenderObjectWidget {
  const NaPauta({
    super.key,
    required this.passo,
    this.embaixo = false,
    super.child,
  });

  /// Nulo não arredonda.
  final double? passo;

  /// Título encosta na linha de baixo. O resto fica no meio.
  final bool embaixo;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPauta(passo, embaixo);

  @override
  void updateRenderObject(BuildContext context, RenderObject r) =>
      (r as _RenderPauta).muda(passo, embaixo);
}

class _RenderPauta extends RenderShiftedBox {
  _RenderPauta(this.passo, this.embaixo) : super(null);
  double? passo;
  bool embaixo;

  void muda(double? p, bool e) {
    if (p == passo && e == embaixo) return;
    passo = p;
    embaixo = e;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final f = child!..layout(constraints, parentUsesSize: true);
    final h = f.size.height, p = passo;
    // Meio ponto de folga, pra fração não virar uma linha a mais.
    final alto = p == null ? h : max(1, ((h - .5) / p).ceil()) * p;
    size = constraints.constrain(Size(f.size.width, alto));
    (f.parentData! as BoxParentData).offset = Offset(
      0,
      max(0, size.height - h) * (embaixo ? 1 : .5),
    );
  }
}
