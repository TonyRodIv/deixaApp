import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../base/cantos/cantos.dart';
import '../../base/janela.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/painel.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/mapa.dart';
import '../../nativo/nativo.dart';
import 'mapa.dart';

/// Pede a permissão, se precisar, e diz onde o celular está. Quando não dá, a
/// pessoa fica sabendo o motivo.
Future<Lugar?> ondeEstou(BuildContext context) async {
  final pode = await Nativo.pede('local');
  final l = pode ? await Nativo.localAtual() : null;
  if (l == null && context.mounted) {
    Aviso.mostra(
      context,
      pode
          ? 'Não encontramos seu local. Confira se a localização está ligada.'
          : 'Libere a localização nos ajustes do celular.',
    );
  }
  return l;
}

/// Um painel com o mapa solto e o alfinete parado no meio.
Future<Lugar?> escolheNoMapa(
  BuildContext context, {
  double? lat,
  double? lon,
  String texto = '',
}) => abre<Lugar>(
  context,
  Chegada.painelAlto,
  (_) => EscolheNoMapa(lat: lat, lon: lon, texto: texto),
);

class EscolheNoMapa extends StatefulWidget {
  const EscolheNoMapa({super.key, this.lat, this.lon, this.texto = ''});
  final double? lat, lon;

  /// O que já estava escrito. Serve pra começar perto.
  final String texto;

  @override
  State<EscolheNoMapa> createState() => _EscolheNoMapaState();
}

class _EscolheNoMapaState extends State<EscolheNoMapa> {
  /// Sem nenhuma pista, começa pelo centro de São Paulo.
  static const _longe = (-23.5505, -46.6333);
  static const _menor = .45, _maior = 2.2;

  /// O meio da tela, em quadrados. Nulo até saber por onde começar.
  (double, double)? _meio;
  double _zoom = 1, _zoomDoToque = 1;
  final _quadros = <(int, int), Vizinhanca?>{};
  Size _tamanho = Size.zero;

  Lugar? _lugar;
  bool _buscando = false, _movendo = false;
  Timer? _espera;
  int _vez = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_comeca());
  }

  @override
  void dispose() {
    _espera?.cancel();
    super.dispose();
  }

  Future<void> _comeca() async {
    if ((widget.lat, widget.lon) case (final a?, final o?)) return _vai(a, o);
    if (widget.texto.trim().length >= 4) {
      final l = await Nativo.lugares(widget.texto.trim());
      if (!mounted) return;
      if (l.firstOrNull case final p?) return _vai(p.lat, p.lon);
    }
    final l = await Nativo.pede('local') ? await Nativo.localAtual() : null;
    if (!mounted) return;
    _vai(l?.lat ?? _longe.$1, l?.lon ?? _longe.$2);
  }

  void _vai(double lat, double lon) {
    setState(() => _meio = Mapas.ponto(lat, lon));
    _busca();
    _parou();
  }

  Future<void> _aqui() async {
    final l = await ondeEstou(context);
    if (l != null && mounted) _vai(l.lat, l.lon);
  }

  /// Os quadrados que encostam na tela.
  Iterable<(int, int)> get _aVista sync* {
    final m = _meio;
    if (m == null || _tamanho.isEmpty) return;
    final dx = _tamanho.width / 2 / (Mapas.lado * _zoom);
    final dy = _tamanho.height / 2 / (Mapas.lado * _zoom);
    for (var j = (m.$2 - dy).floor(); j <= (m.$2 + dy).floor(); j++) {
      if (j < 0 || j >= Mapas.quantos) continue;
      for (var i = (m.$1 - dx).floor(); i <= (m.$1 + dx).floor(); i++) {
        yield (i, j);
      }
    }
  }

  void _busca() {
    for (final k in _aVista) {
      if (_quadros.containsKey(k)) continue;
      _quadros[k] = null;
      unawaited(
        Mapas.quadrado(k.$1, k.$2).then((v) {
          if (!mounted) return;
          // Sem internet: tenta de novo quando a pessoa mexer.
          setState(() => v == null ? _quadros.remove(k) : _quadros[k] = v);
        }),
      );
    }
  }

  void _pegou(ScaleStartDetails d) {
    _espera?.cancel();
    _zoomDoToque = _zoom;
    setState(() => _movendo = true);
  }

  void _andou(ScaleUpdateDetails d) {
    final m = _meio;
    if (m == null) return;
    setState(() {
      final antes = _zoom;
      _zoom = (_zoomDoToque * d.scale).clamp(_menor, _maior);
      var x = m.$1 - d.focalPointDelta.dx / (Mapas.lado * _zoom);
      var y = m.$2 - d.focalPointDelta.dy / (Mapas.lado * _zoom);
      // O ponto entre os dedos fica no lugar.
      final f = d.localFocalPoint - _tamanho.center(Offset.zero);
      final k = (1 / antes - 1 / _zoom) / Mapas.lado;
      x += f.dx * k;
      y += f.dy * k;
      _meio = (x, y.clamp(0.0, Mapas.quantos.toDouble()));
    });
    _busca();
  }

  /// Soltou o dedo: pergunta que endereço é esse.
  void _parou() {
    _espera?.cancel();
    final vez = ++_vez;
    setState(() {
      _movendo = false;
      _buscando = true;
    });
    _espera = Timer(const Duration(milliseconds: 350), () async {
      final (lat, lon) = Mapas.lugar(_meio!.$1, _meio!.$2);
      final l = await Nativo.enderecoDe(lat, lon);
      if (!mounted || vez != _vez) return;
      setState(() {
        _buscando = false;
        // Sem endereço, o ponto continua valendo.
        _lugar = Lugar(l?.nome ?? 'Local no mapa', l?.endereco ?? '', lat, lon);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final cores = CoresDoMapa.de(c);
    final l = _lugar;
    final pronto = l != null && !_buscando && !_movendo;
    // No celular, tudo que sobra entre o título e o endereço é mapa.
    final tela = MediaQuery.sizeOf(context).height;
    final alto = telaGrande(context)
        ? (tela * .48).clamp(240.0, 520.0)
        : max(240.0, tela - MediaQuery.viewPaddingOf(context).vertical - 294);
    return PainelAlto(
      titulo: 'Escolher no mapa',
      rodape: BotaoLargo(
        'Usar este local',
        aoTocar: pronto ? () => Navigator.pop(context, l) : null,
      ),
      filhos: [
        Container(
          height: alto,
          clipBehavior: Clip.antiAlias,
          decoration: ShapeDecoration(
            color: cores.quadra,
            shape: Cantos.todos(Raios.xl),
          ),
          child: LayoutBuilder(
            builder: (context, lados) {
              if (_tamanho != lados.biggest) {
                _tamanho = lados.biggest;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) _busca();
                });
              }
              return Stack(
                fit: StackFit.expand,
                children: [
                  Semantics(
                    label: 'Mapa. Arraste até o lugar certo.',
                    child: RawGestureDetector(
                      behavior: HitTestBehavior.opaque,
                      gestures: {
                        _SoDoMapa:
                            GestureRecognizerFactoryWithHandlers<_SoDoMapa>(
                              _SoDoMapa.new,
                              (g) => g
                                ..onStart = _pegou
                                ..onUpdate = _andou
                                ..onEnd = (_) => _parou(),
                            ),
                      },
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _MapaSolto(_meio, _zoom, {
                            for (final k in _aVista) k: ?_quadros[k],
                          }, cores),
                        ),
                      ),
                    ),
                  ),
                  if (_meio != null)
                    const IgnorePointer(child: Center(child: Alfinete())),
                  Positioned(
                    right: 12,
                    top: 12,
                    child: BotaoIcone(
                      LucideIcons.locate_fixed,
                      rotulo: 'Ir pro local atual',
                      fundo: c.surfaceCard,
                      aoTocar: _aqui,
                    ),
                  ),
                  const Positioned(right: 0, bottom: 0, child: CreditoDoMapa()),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                pronto ? l.nome : 'Buscando o endereço',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Textos.itemTitulo.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: 2),
              Text(
                !pronto
                    ? 'Arraste o mapa até o lugar certo.'
                    : l.endereco.isEmpty
                    ? 'Endereço não encontrado. O ponto fica salvo mesmo assim.'
                    : l.endereco,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Textos.apoioTexto.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Fica com o dedo assim que ele encosta. Sem isto, arrastar pra baixo fechava
/// o painel em vez de andar no mapa.
class _SoDoMapa extends ScaleGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _MapaSolto extends CustomPainter {
  _MapaSolto(this.meio, this.zoom, this.quadros, this.cores);
  final (double, double)? meio;
  final double zoom;
  final Map<(int, int), Vizinhanca> quadros;
  final CoresDoMapa cores;

  /// O desenho de cada quadrado é feito uma vez. Andar só muda o lugar dele.
  static final _prontos = Expando<(CoresDoMapa, ui.Picture)>();

  static ui.Picture _desenho(Vizinhanca v, CoresDoMapa c) {
    if (_prontos[v.linhas] case (final cor, final p) when cor == c) return p;
    final g = ui.PictureRecorder();
    pintaQuadrado(Canvas(g), v, c);
    final p = g.endRecording();
    _prontos[v.linhas] = (c, p);
    return p;
  }

  @override
  void paint(Canvas canvas, Size s) {
    final m = meio;
    if (m == null) return;
    canvas
      ..clipRect(Offset.zero & s)
      ..translate(s.width / 2, s.height / 2)
      ..scale(zoom);
    for (final MapEntry(key: (i, j), value: v) in quadros.entries) {
      canvas
        ..save()
        ..translate((i + .5 - m.$1) * Mapas.lado, (j + .5 - m.$2) * Mapas.lado)
        ..drawPicture(_desenho(v, cores))
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_MapaSolto o) =>
      o.meio != meio ||
      o.zoom != zoom ||
      o.cores != cores ||
      o.quadros.length != quadros.length ||
      quadros.keys.any((k) => o.quadros[k] != quadros[k]);
}
