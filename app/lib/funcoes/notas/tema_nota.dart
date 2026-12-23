import 'dart:math';
import 'dart:ui' as ui show Gradient;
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

  /// Trocando de claro pra noturno, as cores passam por um cinza no meio do
  /// caminho. Esse cinza não pode ficar guardado.
  static T _guarda<K, T>(Map<K, T> onde, K chave, Cores c, T Function() faz) {
    final parada =
        c.accentPrimary == Cores.claro.accentPrimary ||
        c.accentPrimary == Cores.noturno.accentPrimary;
    return parada ? onde[chave] ??= faz() : faz();
  }

  /// As cores do app com a folha e as caixas no tom da nota.
  Cores cores(Cores c) {
    if (cor == CorDaNota.nenhuma) return c;
    final claro = c.surfaceCard.computeLuminance() > .5;
    return _guarda(_prontas, (cor, claro), c, () {
      Color mistura(double a) =>
          Color.alphaBlend(cor._t900.withValues(alpha: a), c.surfaceCard);
      final folha = claro ? cor._t50 : mistura(.35);
      final caixa = claro ? cor._t100 : mistura(.6);
      return c.copyWith(
        surfaceCard: folha,
        surfaceContainer: caixa,
        surfaceContainerHigh: caixa,
      );
    });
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

  static final _icones = <(CorDaNota, bool), Color>{};

  /// Na nota colorida, o ícone é da família da nota: 700 no claro, 400 no
  /// noturno. Nulo deixa a cor de sempre. Recebe as cores já no tom da nota.
  Color? corDoIcone(Cores c) {
    final claro = c.surfaceCard.computeLuminance() > .5;
    final tom = switch (cor) {
      CorDaNota.nenhuma => null,
      CorDaNota.amarelo => claro ? Paleta.yellow700 : Paleta.yellow400,
      CorDaNota.laranja => claro ? Paleta.orange700 : Paleta.orange400,
      CorDaNota.vermelho => claro ? Paleta.red700 : Paleta.red400,
      CorDaNota.verde => claro ? Paleta.green700 : Paleta.green400,
      CorDaNota.menta => claro ? Paleta.mint700 : Paleta.mint400,
      CorDaNota.azul => claro ? Paleta.blue700 : Paleta.blue400,
      CorDaNota.roxo => claro ? Paleta.purple700 : Paleta.purple400,
    };
    return tom == null
        ? null
        : _guarda(
            _icones,
            (cor, claro),
            c,
            () => legivel(
              tom,
              [c.surfaceCard, c.surfaceContainer],
              c.textPrimary,
              minimo: 3,
            ),
          );
  }

  /// Botão que chama atenção dentro da nota, com o dia e a hora escritos nele.
  /// Na nota colorida ele é o tom forte dela, e não o preto do app.
  ({Color fundo, Color texto, Color dia, Color hora}) destaque(Cores c) {
    final claro = c.surfaceCard.computeLuminance() > .5;
    final comum = cor == CorDaNota.nenhuma;
    final fundo = comum ? c.accentPrimary : (claro ? cor._t900 : cor._t200);
    final texto = comum
        ? c.accentOnPrimary
        : claro
        ? Paleta.neutral0
        : Paleta.neutral950;
    Color le(Color x) => legivel(x, [fundo], texto);
    return (
      fundo: fundo,
      texto: texto,
      dia: le(claro ? Paleta.blue300 : Paleta.blue700),
      hora: le(claro ? Paleta.orange300 : Paleta.orange700),
    );
  }

  static final _temas = <(CorDaNota, bool), ThemeData>{};

  /// Tudo que está dentro da nota lê `context.cores` daqui.
  ThemeData tema(BuildContext context) {
    final fora = Theme.of(context);
    if (cor == CorDaNota.nenhuma) return fora;
    final c = context.cores;
    return _guarda(
      _temas,
      (cor, c.surfaceCard.computeLuminance() > .5),
      c,
      () => fora.copyWith(extensions: [cores(c)]),
    );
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

/// O quanto o desenho aparece. Risco contínuo pesa mais que ponto, e o
/// quadriculado tem o dobro de riscos: cada um entra mais fraco.
extension ForcaDoFundo on FundoDaNota {
  double forca({required bool claro}) => switch (this) {
    FundoDaNota.linhas => claro ? .045 : .055,
    FundoDaNota.quadriculado => claro ? .035 : .045,
    _ => claro ? .07 : .09,
  };
}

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
  ///
  /// Com [some], o desenho vai de nada, no alto da tela, até inteiro nessa
  /// altura. [emenda] diz onde começa a contagem das linhas.
  void pinta(
    Canvas canvas,
    Rect area, {
    Rect? avista,
    double some = 0,
    double? emenda,
    Iterable<double>? linhas,
  }) {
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
    var y0 = (emenda ?? area.top) + inicio.dy;
    // Acima da emenda, as linhas continuam no mesmo passo.
    if (y0 > area.top) y0 -= ((y0 - area.top) / passo).floor() * passo;
    final ys = linhas == null
        ? marcas(emenda == null ? area.top + inicio.dy : y0, v.top, v.bottom)
        : [
            for (final y in linhas)
              if (y >= v.top && y <= v.bottom) y,
          ];
    final xs = marcas(area.left + inicio.dx % passo, v.left, v.right);
    final p = Paint()
      ..color = cor
      ..strokeWidth = 1;
    if (some > 0 && v.top < some) {
      // A transparência já está no degradê: a tinta entra cheia.
      p
        ..color = cor.withValues(alpha: 1)
        ..shader = ui.Gradient.linear(Offset.zero, Offset(0, some), [
          cor.withValues(alpha: 0),
          cor,
        ]);
    }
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
  const PapelDaNota(
    this.desenho, {
    required this.alto,
    required this.some,
    this.cabeca = false,
    this.acima = 0,
    this.forma,
    this.linhas,
  });
  final PintaPapel desenho;

  /// Onde o texto pôs cada linha. O papel segue o texto, e não o contrário.
  final LinhasDoPapel? linhas;
  final double alto;

  /// Altura, a partir do alto da tela, em que o desenho termina de aparecer.
  final double some;

  /// Conta as linhas de baixo pra cima, pra emendar com o papel do texto.
  final bool cabeca;

  /// Quanto o desenho passa do alto da peça, por trás dos botões.
  final double acima;

  /// O canto da folha, quando a nota tem capa.
  final ShapeBorder? forma;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _Papel(this);

  @override
  bool operator ==(Object o) =>
      o is PapelDaNota &&
      o.alto == alto &&
      o.some == some &&
      o.cabeca == cabeca &&
      o.acima == acima &&
      o.forma == forma &&
      o.linhas == linhas &&
      !desenho.shouldRepaint(o.desenho);
  @override
  int get hashCode =>
      Object.hash(alto, some, cabeca, acima, desenho.fundo, desenho.cor);
}

class _Papel extends BoxPainter {
  _Papel(this.p);
  final PapelDaNota p;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final peca = offset & configuration.size!;
    final area = Rect.fromLTRB(
      peca.left,
      peca.top - p.acima,
      peca.right,
      peca.bottom,
    );
    if (p.forma case final f?) {
      canvas
        ..save()
        ..clipPath(
          f.getOuterPath(
            Rect.fromLTRB(area.left, area.top, area.right, area.bottom + 100),
          ),
        );
    }
    p.desenho.pinta(
      canvas,
      area,
      avista: Rect.fromLTRB(area.left, 0, area.right, p.alto),
      some: p.some,
      emenda: p.cabeca ? peca.bottom : null,
      linhas: p.linhas?._ate(peca.top, p.alto, p.desenho.passo),
    );
    if (p.forma != null) canvas.restore();
  }
}

/// Os blocos da nota contam aqui onde ficou cada linha deles.
class LinhasDoPapel {
  final _blocos = <_RenderPauta>{};

  /// Alturas na tela, com a lista começando em [topo]. Depois do último bloco
  /// segue de [passo] em [passo], até [fim].
  Iterable<double> _ate(double topo, double fim, double passo) sync* {
    var baixo = topo, pe = 0.0;
    for (final b in _blocos) {
      final y = b._naLista;
      if (y == null || b.passo == null) continue;
      for (final l in b._linhas) {
        yield topo + y + l;
      }
      baixo = max(baixo, topo + y + b.size.height);
      pe = b.passo! / 7;
    }
    for (var y = baixo + passo - pe; y <= fim; y += passo) {
      yield y;
    }
  }
}

/// Um item de checklist no papel: uma linha e o respiro dela.
const passoDoCheck = passoDoPapel + 12;

/// Arredonda a altura pra cima até fechar um número inteiro de linhas do
/// papel. Assim o parágrafo seguinte continua em cima da linha. O item de
/// checklist fica do tamanho dele, e é o papel que se ajusta.
class NaPauta extends SingleChildRenderObjectWidget {
  const NaPauta({
    super.key,
    required this.passo,
    this.embaixo = false,
    this.check = false,
    this.linhas,
    super.child,
  });
  final bool check;
  final LinhasDoPapel? linhas;

  /// Nulo não arredonda.
  final double? passo;

  /// Título encosta na linha de baixo. O resto fica no meio.
  final bool embaixo;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPauta(passo, embaixo, check, linhas);

  @override
  void updateRenderObject(BuildContext context, RenderObject r) =>
      (r as _RenderPauta).muda(passo, embaixo, check);
}

class _RenderPauta extends RenderShiftedBox {
  _RenderPauta(this.passo, this.embaixo, this.check, this.onde) : super(null);
  double? passo;
  bool embaixo, check;
  final LinhasDoPapel? onde;
  List<double> _linhas = const [];

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    onde?._blocos.add(this);
  }

  @override
  void detach() {
    onde?._blocos.remove(this);
    super.detach();
  }

  /// Distância do começo da lista. Nulo se está guardado fora da tela.
  double? get _naLista {
    for (RenderObject? r = this; r != null; r = r.parent) {
      if (r.parentData case final SliverMultiBoxAdaptorParentData d) {
        return d.keptAlive ? null : d.layoutOffset;
      }
    }
    return null;
  }

  void muda(double? p, bool e, bool c) {
    if (p == passo && e == embaixo && c == check) return;
    passo = p;
    embaixo = e;
    check = c;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final f = child!..layout(constraints, parentUsesSize: true);
    final h = f.size.height, p = passo;
    if (p != null && check) {
      size = constraints.constrain(f.size);
      (f.parentData! as BoxParentData).offset = Offset.zero;
      final n = max(1, ((h - 12) / p).round());
      _linhas = [
        for (var i = 0; i < n - 1; i++) 6 + (i + 6 / 7) * p,
        h - p / 7,
      ];
      return;
    }
    // Meio ponto de folga, pra fração não virar uma linha a mais.
    final alto = p == null ? h : max(1, ((h - .5) / p).ceil()) * p;
    size = constraints.constrain(Size(f.size.width, alto));
    _linhas = [
      if (p != null)
        for (var y = p * 6 / 7; y < alto; y += p) y,
    ];
    (f.parentData! as BoxParentData).offset = Offset(
      0,
      max(0, size.height - h) * (embaixo ? 1 : .5),
    );
  }
}
