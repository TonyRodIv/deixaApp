import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:image/image.dart' as img;

import '../../dados/repositorio.dart';
import '../cantos/cantos.dart';
import '../rota.dart';
import '../tema/tema.dart';
import 'aviso.dart';
import 'botoes.dart';
import 'imagem.dart';
import 'noir.dart';

/// Pra onde a foto vai. Isso decide os formatos que a pessoa pode escolher.
enum Corte {
  /// Quadrada, com o círculo por cima.
  perfil,

  /// Só no formato da capa.
  capa,

  /// Nota e lembrete: deitada, quadrada ou em pé.
  livre,
}

/// Enquadra, aproxima e gira. Devolve o nome de um arquivo novo, ou nulo se
/// desistiu. A foto de antes fica como está: apagar é de quem chamou, depois
/// de salvar, com `Repositorio.apagaFotoSemUso`.
Future<String?> ajustaFoto(BuildContext context, String foto, Corte corte) =>
    abre<String>(context, Chegada.fade, (_) => AjustaFoto(foto, corte));

/// Desenha o pedaço [de] da foto já girada [giros] vezes 90° pra direita.
Future<ui.Image> recorta(ui.Image i, int giros, Rect de) {
  final (l, a) = giros.isOdd
      ? (i.height.toDouble(), i.width.toDouble())
      : (i.width.toDouble(), i.height.toDouble());
  final largura = max(1, de.width.round()), altura = max(1, de.height.round());
  final g = ui.PictureRecorder();
  final c = Canvas(g)
    ..scale(largura / de.width, altura / de.height)
    ..translate(-de.left, -de.top);
  switch (giros % 4) {
    case 1:
      c.translate(l, 0);
    case 2:
      c.translate(l, a);
    case 3:
      c.translate(0, a);
  }
  c
    ..rotate(giros % 4 * pi / 2)
    ..drawImage(i, Offset.zero, Paint()..filterQuality = FilterQuality.medium);
  final p = g.endRecording();
  return p.toImage(largura, altura).whenComplete(p.dispose);
}

Uint8List _jpeg((ByteData, int, int) d) => img.encodeJpg(
  img.Image.fromBytes(
    width: d.$2,
    height: d.$3,
    bytes: d.$1.buffer,
    numChannels: 4,
  ),
  quality: 90,
);

enum _Formato { deitada, quadrada, empe }

class AjustaFoto extends StatefulWidget {
  const AjustaFoto(this.foto, this.corte, {super.key});
  final String foto;
  final Corte corte;

  @override
  State<AjustaFoto> createState() => _AjustaFotoState();
}

class _AjustaFotoState extends State<AjustaFoto> {
  ui.Image? _img;
  _Formato _f = _Formato.deitada;
  int _giros = 0;
  bool _salvando = false;

  /// Muda junto com o que obriga a enquadrar de novo.
  GlobalKey<_QuadroState> _quadro = GlobalKey();
  Size _caixa = Size.zero;

  double get _razao => switch (widget.corte) {
    Corte.perfil => 1,
    Corte.capa => MediaQuery.sizeOf(context).width / altoDaCapa(context),
    Corte.livre => switch (_f) {
      _Formato.deitada => 4 / 3,
      _Formato.quadrada => 1,
      _Formato.empe => 3 / 4,
    },
  };

  @override
  void initState() {
    super.initState();
    _le();
  }

  Future<void> _le() async {
    try {
      final b = await Fotos.arquivo(widget.foto).readAsBytes();
      final c = await ui.instantiateImageCodec(b);
      final f = await c.getNextFrame();
      c.dispose();
      if (!mounted) return f.image.dispose();
      setState(() => _img = f.image);
    } on Exception {
      if (!mounted) return;
      Aviso.mostra(context, 'Não deu pra abrir esta foto');
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _img?.dispose();
    super.dispose();
  }

  void _denovo(VoidCallback f) => setState(() {
    f();
    _quadro = GlobalKey();
  });

  Future<void> _salva() async {
    final i = _img, q = _quadro.currentState;
    if (_salvando || i == null || q == null) return;
    setState(() => _salvando = true);
    final nova = await recorta(i, _giros, q.pedaco);
    // PNG guarda o que é transparente. O resto fica bem menor em JPEG.
    final png = widget.foto.toLowerCase().endsWith('.png');
    final dados = await nova.toByteData(
      format: png ? ui.ImageByteFormat.png : ui.ImageByteFormat.rawRgba,
    );
    final (l, a) = (nova.width, nova.height);
    nova.dispose();
    final nome = png
        ? await Fotos.guardaBytes(dados!.buffer.asUint8List(), '.png')
        : await Fotos.guardaBytes(await compute(_jpeg, (dados!, l, a)));
    if (mounted) {
      Navigator.pop(context, nome);
    } else {
      await Fotos.apaga(nome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = MediaQuery.viewPaddingOf(context);
    final livre = widget.corte == Corte.livre;
    void gira() => _denovo(() => _giros = (_giros + 1) % 4);
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: context.cores.bgAtras,
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, p.top + 24, 24, p.bottom + 16),
          child: Column(
            children: [
              Text(
                'Arraste e aproxime pra enquadrar',
                textAlign: TextAlign.center,
                style: Textos.itemTitulo.copyWith(color: Paleta.neutral300),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: _razao,
                    child: LayoutBuilder(
                      builder: (_, k) {
                        if (_img == null) return const SizedBox();
                        if (_caixa != k.biggest) {
                          _caixa = k.biggest;
                          _quadro = GlobalKey();
                        }
                        return _Quadro(
                          key: _quadro,
                          imagem: _img!,
                          giros: _giros,
                          caixa: _caixa,
                          redondo: widget.corte == Corte.perfil,
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SobreNoir(
                child: livre
                    ? Row(
                        children: [
                          BotaoIcone(
                            LucideIcons.rotate_cw,
                            rotulo: 'Girar',
                            largura: 48,
                            altura: 48,
                            aoTocar: gira,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: GrupoConectado<_Formato>(
                              partes: const [
                                Parte(_Formato.deitada, texto: 'Deitada'),
                                Parte(_Formato.quadrada, texto: 'Quadrada'),
                                Parte(_Formato.empe, texto: 'Em pé'),
                              ],
                              ativo: (f) => f == _f,
                              aoEscolher: (f) {
                                if (f != _f) _denovo(() => _f = f);
                              },
                            ),
                          ),
                        ],
                      )
                    : Pilula(
                        icone: LucideIcons.rotate_cw,
                        texto: 'Girar',
                        altura: 48,
                        aoTocar: gira,
                      ),
              ),
              const SizedBox(height: 16),
              BotaoLargo(
                'Usar assim',
                tom: TomBotao.claroNoNoir,
                aoTocar: _img == null || _salvando ? null : _salva,
              ),
              const SizedBox(height: 8),
              BotaoLargo(
                'Cancelar',
                tom: TomBotao.escuroNoNoir,
                aoTocar: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A foto dentro da moldura. Começa cobrindo tudo e no meio.
class _Quadro extends StatefulWidget {
  const _Quadro({
    super.key,
    required this.imagem,
    required this.giros,
    required this.caixa,
    required this.redondo,
  });
  final ui.Image imagem;
  final int giros;
  final Size caixa;
  final bool redondo;

  @override
  State<_Quadro> createState() => _QuadroState();
}

class _QuadroState extends State<_Quadro> {
  late final Size _girada = widget.giros.isOdd
      ? Size(widget.imagem.height * 1.0, widget.imagem.width * 1.0)
      : Size(widget.imagem.width * 1.0, widget.imagem.height * 1.0);
  late final double _escala = max(
    widget.caixa.width / _girada.width,
    widget.caixa.height / _girada.height,
  );
  late final _t = TransformationController(
    Matrix4.translationValues(
      (widget.caixa.width - _girada.width * _escala) / 2,
      (widget.caixa.height - _girada.height * _escala) / 2,
      0,
    ),
  );

  /// O que está na moldura, em pontos da foto girada.
  Rect get pedaco {
    final a = _t.toScene(Offset.zero) / _escala;
    final b = _t.toScene(widget.caixa.bottomRight(Offset.zero)) / _escala;
    return Rect.fromPoints(a, b).intersect(Offset.zero & _girada);
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipPath(
    clipper: ShapeBorderClipper(shape: Cantos.todos(Raios.xl)),
    child: Stack(
      fit: StackFit.expand,
      children: [
        InteractiveViewer(
          transformationController: _t,
          constrained: false,
          maxScale: 5,
          minScale: 1,
          child: RotatedBox(
            quarterTurns: widget.giros,
            child: RawImage(
              image: widget.imagem,
              width: widget.imagem.width * _escala,
              height: widget.imagem.height * _escala,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
        if (widget.redondo)
          const IgnorePointer(child: CustomPaint(painter: _Circulo())),
      ],
    ),
  );
}

/// Escurece o que o círculo do perfil não mostra.
class _Circulo extends CustomPainter {
  const _Circulo();

  @override
  void paint(Canvas canvas, Size s) => canvas.drawPath(
    Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & s)
      ..addOval(Offset.zero & s),
    Paint()..color = Paleta.neutral950.withValues(alpha: .6),
  );

  @override
  bool shouldRepaint(_Circulo o) => false;
}
