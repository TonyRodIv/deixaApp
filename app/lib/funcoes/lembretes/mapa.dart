import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../base/cantos/cantos.dart';
import '../../base/movimento.dart';
import '../../base/pecas/toque.dart';
import '../../base/tema/tema.dart';
import '../../dados/mapa.dart';
import '../../nativo/nativo.dart';

/// As ruas em volta do lugar, nas cores do app. Tocar abre a rota no app de
/// mapas. O desenho vira uma imagem só: rolar a tela não redesenha as ruas.
class MapaDoLocal extends StatefulWidget {
  const MapaDoLocal({
    super.key,
    required this.nome,
    required this.lat,
    required this.lon,
  });
  final String nome;
  final double lat, lon;

  static const altura = 136.0;

  @override
  State<MapaDoLocal> createState() => _MapaDoLocalState();
}

class _MapaDoLocalState extends State<MapaDoLocal> {
  Vizinhanca? _ruas;
  ui.Image? _foto;
  (double, double, CoresDoMapa)? _feita;
  bool _falhou = false;

  @override
  void initState() {
    super.initState();
    _busca();
  }

  @override
  void didUpdateWidget(MapaDoLocal o) {
    super.didUpdateWidget(o);
    if (o.lat != widget.lat || o.lon != widget.lon) _busca();
  }

  Future<void> _busca() async {
    final (lat, lon) = (widget.lat, widget.lon);
    _falhou = false;
    final v = await Mapas.em(lat, lon);
    if (!mounted || lat != widget.lat || lon != widget.lon) return;
    setState(() {
      _ruas = v ?? _ruas;
      _falhou = v == null;
      _feita = null;
    });
  }

  void _desenha(double largura, double densidade, CoresDoMapa cores) {
    final ruas = _ruas;
    final qual = (largura, densidade, cores);
    if (ruas == null || _feita == qual) return;
    _feita = qual;
    final g = ui.PictureRecorder();
    final t = Size(largura, MapaDoLocal.altura);
    _pinta(Canvas(g)..scale(densidade), t, ruas, cores);
    final quadro = g.endRecording();
    unawaited(
      quadro
          .toImage((t.width * densidade).ceil(), (t.height * densidade).ceil())
          .then((i) {
            quadro.dispose();
            if (!mounted || _feita != qual) return i.dispose();
            final antes = _foto;
            setState(() => _foto = i);
            // A antiga ainda está na tela até o próximo quadro.
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => antes?.dispose(),
            );
          }),
    );
  }

  @override
  void dispose() {
    _foto?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final cores = CoresDoMapa.de(c);
    final densidade = min(MediaQuery.devicePixelRatioOf(context), 3.0);
    return Toque(
      aoTocar: () => Nativo.abreRota(widget.nome, widget.lat, widget.lon),
      rotulo: 'Mapa de ${widget.nome}. Abrir a rota',
      encolhe: false,
      child: Container(
        height: MapaDoLocal.altura,
        clipBehavior: Clip.antiAlias,
        decoration: ShapeDecoration(
          color: cores.quadra,
          shape: Cantos.todos(Raios.xl),
        ),
        child: LayoutBuilder(
          builder: (context, l) {
            _desenha(l.maxWidth, densidade, cores);
            return Stack(
              fit: StackFit.expand,
              children: [
                AnimatedOpacity(
                  duration: Movimento.tempo(context, Tempos.tela),
                  opacity: _foto == null ? 0 : 1,
                  child: RawImage(image: _foto, fit: BoxFit.cover),
                ),
                const Center(child: Alfinete()),
                if (_falhou && _foto == null)
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 10,
                    child: Text(
                      'O mapa aparece quando tiver internet.',
                      textAlign: TextAlign.center,
                      style: Textos.apoioMinimo.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  )
                else if (_foto != null)
                  // Quem fez o mapa pede pra aparecer junto dele.
                  const Positioned(right: 0, bottom: 0, child: CreditoDoMapa()),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Obrigatório em todo mapa.
class CreditoDoMapa extends StatelessWidget {
  const CreditoDoMapa({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 2, 14, 3),
        decoration: ShapeDecoration(
          color: CoresDoMapa.de(c).quadra.withValues(alpha: .85),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(topLeft: Radius.circular(Raios.sm)),
          ),
        ),
        child: Text(
          'OpenFreeMap © OpenMapTiles © OpenStreetMap',
          textScaler: TextScaler.noScaling,
          style: Textos.apoioMinimo.copyWith(
            fontSize: 9,
            color: c.textSecondary,
          ),
        ),
      ),
    );
  }
}

class Alfinete extends StatelessWidget {
  const Alfinete({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 52,
    height: 52,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Paleta.orange400.withValues(alpha: .35),
    ),
    child: Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Paleta.orange400,
      ),
      child: Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Paleta.neutral950,
        ),
      ),
    ),
  );
}

typedef _Cinco = (Color, Color, Color, Color, Color);

@immutable
class CoresDoMapa {
  const CoresDoMapa._(this._c);
  factory CoresDoMapa.de(Cores c) => CoresDoMapa._(
    c.surfaceCard.computeLuminance() > .5
        ? (
            c.surfaceContainer,
            c.surfaceCard,
            Paleta.green100,
            Paleta.blue100,
            c.textSecondary,
          )
        : (
            c.surfaceContainer,
            Paleta.neutral700,
            Paleta.green900,
            Paleta.blue900,
            Paleta.neutral300,
          ),
  );
  final _Cinco _c;

  Color get quadra => _c.$1;
  Color get rua => _c.$2;
  Color get verde => _c.$3;
  Color get agua => _c.$4;
  Color get nome => _c.$5;

  @override
  bool operator ==(Object o) => o is CoresDoMapa && o._c == _c;

  @override
  int get hashCode => _c.hashCode;
}

double _grossura(Traco t) => switch (t) {
  Traco.rodovia => 13,
  Traco.avenida => 11,
  Traco.rua => 7,
  Traco.viela => 2.5,
  Traco.trilho => 1.5,
  _ => 4,
};

void _pinta(Canvas canvas, Size t, Vizinhanca v, CoresDoMapa c) {
  canvas
    ..drawColor(c.quadra, BlendMode.src)
    ..translate(t.width / 2, t.height / 2);
  _ruas(canvas, v, c);
  // O alfinete e o crédito já ocupam o lugar deles.
  _nomes(canvas, t, v, c, [
    const Rect.fromLTRB(-34, -34, 34, 34),
    Rect.fromLTRB(t.width / 2 - 230, t.height / 2 - 20, t.width / 2, 200),
  ]);
}

/// Um quadrado do mapa que anda, com o zero no meio. Fora dele nada é pintado:
/// quem cobre o resto é o vizinho.
void pintaQuadrado(Canvas canvas, Vizinhanca v, CoresDoMapa c) {
  const t = Size.square(Mapas.lado);
  canvas.clipRect(
    Rect.fromCenter(
      center: Offset.zero,
      width: t.width + 1,
      height: t.height + 1,
    ),
  );
  _ruas(canvas, v, c);
  _nomes(canvas, t, v, c, []);
}

void _ruas(Canvas canvas, Vizinhanca v, CoresDoMapa c) {
  final caminhos = {for (final x in Traco.values) x: Path()};
  for (final (x, pontos) in v.linhas) {
    final area = x.index <= Traco.agua.index;
    final p = caminhos[x]!..moveTo(pontos[0], pontos[1]);
    if (area) p.fillType = PathFillType.evenOdd;
    for (var i = 2; i < pontos.length; i += 2) {
      p.lineTo(pontos[i], pontos[i + 1]);
    }
    if (area) p.close();
  }
  for (final MapEntry(key: x, value: p) in caminhos.entries) {
    canvas.drawPath(
      p,
      Paint()
        ..isAntiAlias = true
        ..style = x.index <= Traco.agua.index
            ? PaintingStyle.fill
            : PaintingStyle.stroke
        ..strokeWidth = _grossura(x)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = switch (x) {
          Traco.verde => c.verde,
          Traco.agua || Traco.rio => c.agua,
          Traco.trilho => c.nome.withValues(alpha: .35),
          _ => c.rua,
        },
    );
  }
}

void _nomes(
  Canvas canvas,
  Size t,
  Vizinhanca v,
  CoresDoMapa c,
  List<Rect> ocupado,
) {
  for (final n in v.nomes) {
    final letra = Textos.apoioMinimo.copyWith(fontSize: 10, height: 1);
    TextPainter monta(Paint p) => TextPainter(
      text: TextSpan(
        text: n.texto,
        style: TextStyle(
          fontFamily: letra.fontFamily,
          fontSize: letra.fontSize,
          height: letra.height,
          fontWeight: letra.fontWeight,
          fontVariations: letra.fontVariations,
          foreground: p,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final cheio = monta(Paint()..color = c.nome);
    final (w, h) = (cheio.width, cheio.height);
    final area = Rect.fromCenter(
      center: Offset(n.x, n.y),
      width: w * cos(n.angulo).abs() + h * sin(n.angulo).abs(),
      height: w * sin(n.angulo).abs() + h * cos(n.angulo).abs(),
    ).inflate(6);
    final cabe =
        w <= n.cabe + 8 &&
        area.left > -t.width / 2 &&
        area.right < t.width / 2 &&
        area.top > -t.height / 2 &&
        area.bottom < t.height / 2;
    if (!cabe || ocupado.any(area.overlaps)) {
      cheio.dispose();
      continue;
    }
    ocupado.add(area);
    final borda = monta(
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..color = c.rua,
    );
    canvas
      ..save()
      ..translate(n.x, n.y)
      ..rotate(n.angulo);
    borda
      ..paint(canvas, Offset(-w / 2, -h / 2))
      ..dispose();
    cheio
      ..paint(canvas, Offset(-w / 2, -h / 2))
      ..dispose();
    canvas.restore();
  }
}
