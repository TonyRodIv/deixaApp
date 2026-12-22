import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../base/cantos/cantos.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/noir.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';

/// Devolve o nome da foto nova. A original fica guardada até a nota salvar.
Future<String?> cortaFoto(BuildContext context, String foto) =>
    abre<String>(context, Chegada.fade, (_) => _Cortar(foto));

enum _Formato { quadrado, deitada, empe }

class _Cortar extends StatefulWidget {
  const _Cortar(this.foto);
  final String foto;

  @override
  State<_Cortar> createState() => _CortarState();
}

class _CortarState extends State<_Cortar> {
  final _t = TransformationController();
  ui.Image? _img;
  _Formato _f = _Formato.deitada;
  Size _caixa = Size.zero;
  bool _salvando = false;

  double get _razao => switch (_f) {
    _Formato.quadrado => 1,
    _Formato.deitada => 4 / 3,
    _Formato.empe => 3 / 4,
  };

  @override
  void initState() {
    super.initState();
    _le();
  }

  Future<void> _le() async {
    final b = await Fotos.arquivo(widget.foto).readAsBytes();
    final c = await ui.instantiateImageCodec(b);
    final f = await c.getNextFrame();
    if (mounted) setState(() => _img = f.image);
  }

  @override
  void dispose() {
    _t.dispose();
    _img?.dispose();
    super.dispose();
  }

  /// Tamanho em que a foto cobre a caixa toda.
  Size get _coberta {
    final i = _img!;
    final e = [
      _caixa.width / i.width,
      _caixa.height / i.height,
    ].reduce((a, b) => a > b ? a : b);
    return Size(i.width * e, i.height * e);
  }

  Future<void> _salva() async {
    if (_salvando || _img == null) return;
    setState(() => _salvando = true);
    final i = _img!;
    final e = i.width / _coberta.width;
    final a = _t.toScene(Offset.zero) * e;
    final b = _t.toScene(_caixa.bottomRight(Offset.zero)) * e;
    final de = Rect.fromPoints(a, b);
    final g = ui.PictureRecorder();
    Canvas(g).drawImageRect(
      i,
      de,
      Offset.zero & de.size,
      Paint()..filterQuality = FilterQuality.high,
    );
    final nova = await g.endRecording().toImage(
      de.width.round(),
      de.height.round(),
    );
    final bytes = await nova.toByteData(format: ui.ImageByteFormat.png);
    nova.dispose();
    final nome = await Fotos.guardaBytes(bytes!.buffer.asUint8List(), '.png');
    if (mounted) Navigator.pop(context, nome);
  }

  @override
  Widget build(BuildContext context) {
    final p = MediaQuery.viewPaddingOf(context);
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
                style: Textos.itemTitulo.copyWith(color: Paleta.neutral300),
              ),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: _razao,
                    child: LayoutBuilder(
                      builder: (_, c) {
                        _caixa = c.biggest;
                        if (_img == null) return const SizedBox();
                        final t = _coberta;
                        return ClipPath(
                          clipper: ShapeBorderClipper(
                            shape: Cantos.todos(Raios.xl),
                          ),
                          child: InteractiveViewer(
                            transformationController: _t,
                            constrained: false,
                            maxScale: 5,
                            minScale: 1,
                            child: RawImage(
                              image: _img,
                              width: t.width,
                              height: t.height,
                              fit: BoxFit.fill,
                              filterQuality: FilterQuality.medium,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              SobreNoir(
                child: GrupoConectado<_Formato>(
                  partes: const [
                    Parte(_Formato.deitada, texto: 'Deitada'),
                    Parte(_Formato.quadrado, texto: 'Quadrada'),
                    Parte(_Formato.empe, texto: 'Em pé'),
                  ],
                  ativo: (f) => f == _f,
                  aoEscolher: (f) => setState(() {
                    _f = f;
                    _t.value = Matrix4.identity();
                  }),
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
