import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../base/cantos/cantos.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/toque.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';
import '../lembretes/fotos_lembrete.dart';

/// Devolve as fotos e se é pra usar como capa.
Future<(List<String>, bool)?> adicionaFoto(
  BuildContext context, {
  bool capa = false,
}) => abre(context, Chegada.painelBaixo, (_) => _AdicionarFoto(capa));

class _AdicionarFoto extends StatefulWidget {
  const _AdicionarFoto(this.capa);
  final bool capa;

  @override
  State<_AdicionarFoto> createState() => _AdicionarFotoState();
}

class _AdicionarFotoState extends State<_AdicionarFoto> {
  static const _quantas = 6;
  late bool _capa = widget.capa;
  List<AssetEntity>? _recentes;
  final _escolhidas = <AssetEntity>[];
  bool _copiando = false, _temAcesso = true, _pedindo = false;
  late final _vida = AppLifecycleListener(
    // Voltou dos ajustes do celular, talvez com o acesso ligado.
    onResume: () {
      if (!_temAcesso && !_pedindo) _le(pede: false);
    },
  );

  @override
  void initState() {
    super.initState();
    _vida;
    _le();
  }

  @override
  void dispose() {
    _vida.dispose();
    super.dispose();
  }

  static const _permissao = PermissionRequestOption(
    androidPermission: AndroidPermission(
      type: RequestType.image,
      mediaLocation: false,
    ),
  );

  Future<void> _libera() async {
    await _le();
    // Quem já negou não vê o pedido de novo: só os ajustes resolvem.
    if (mounted && !_temAcesso) await PhotoManager.openSetting();
  }

  Future<void> _le({bool pede = true}) async {
    _pedindo = true;
    final p = pede
        ? await PhotoManager.requestPermissionExtend(requestOption: _permissao)
        : await PhotoManager.getPermissionState(requestOption: _permissao);
    _pedindo = false;
    var l = <AssetEntity>[];
    if (p.hasAccess) {
      final pastas = await PhotoManager.getAssetPathList(
        type: RequestType.image,
        onlyAll: true,
        filterOption: FilterOptionGroup(
          orders: [const OrderOption(type: OrderOptionType.createDate)],
        ),
      );
      if (pastas.isNotEmpty) {
        l = await pastas.first.getAssetListRange(start: 0, end: _quantas);
      }
    }
    if (!mounted) return;
    setState(() {
      _temAcesso = p.hasAccess;
      _recentes = l;
    });
  }

  void _marca(AssetEntity a) {
    setState(() {
      if (_escolhidas.contains(a)) {
        _escolhidas.remove(a);
      } else {
        if (_capa) _escolhidas.clear();
        _escolhidas.add(a);
      }
    });
  }

  void _pronto(List<String> f) {
    if (f.isNotEmpty && mounted) Navigator.pop(context, (f, _capa));
  }

  Future<void> _copia() async {
    setState(() => _copiando = true);
    final f = <String>[];
    for (final a in _escolhidas) {
      // Miniatura grande em vez do original: 2400 de lado basta e ocupa pouco.
      final b = await a.thumbnailDataWithSize(
        const ThumbnailSize(2400, 2400),
        quality: 88,
      );
      if (b != null) f.add(await Fotos.guardaBytes(b));
    }
    _pronto(f);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final l = _recentes;
    final n = _escolhidas.length;
    return PainelBaixo(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Adicionar foto',
                  style: Textos.tituloPainel.copyWith(color: c.textPrimary),
                ),
              ),
              if (n > 0)
                Text(
                  n == 1 ? '1 escolhida' : '$n escolhidas',
                  style: Textos.apoioTexto.copyWith(
                    color: c.textSecondary,
                    fontSize: 15,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          GrupoConectado<bool>(
            partes: const [
              Parte(false, texto: 'No texto', icone: LucideIcons.image),
              Parte(true, texto: 'Como capa', icone: LucideIcons.panel_top),
            ],
            ativo: (v) => v == _capa,
            aoEscolher: (v) => setState(() {
              _capa = v;
              if (v && _escolhidas.length > 1) {
                _escolhidas.removeRange(0, _escolhidas.length - 1);
              }
            }),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 112,
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: Cantos.todos(Raios.xl)),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.zero,
                separatorBuilder: (_, _) => const SizedBox(width: 4),
                itemCount: 1 + (l?.length ?? _quantas),
                itemBuilder: (_, i) => SizedBox(
                  width: 112,
                  child: Builder(
                    builder: (_) {
                      if (i == 0) {
                        return Toque(
                          aoTocar: () async {
                            final f = await tiraFoto();
                            if (f != null) _pronto([f]);
                          },
                          rotulo: 'Câmera',
                          child: ColoredBox(
                            color: c.surfaceContainer,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  LucideIcons.camera,
                                  size: 24,
                                  color: c.textPrimary,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Câmera',
                                  style: Textos.botaoRotulo.copyWith(
                                    color: c.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      if (l == null)
                        return ColoredBox(color: c.surfaceContainer);
                      final a = l[i - 1];
                      return _Miniatura(
                        a,
                        key: ValueKey(a.id),
                        ordem: _escolhidas.indexOf(a) + 1,
                        aoTocar: () => _marca(a),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          if (!_temAcesso) ...[
            const SizedBox(height: 12),
            Text(
              'Pra mostrar suas fotos recentes aqui, permita o acesso.',
              textAlign: TextAlign.center,
              style: Textos.apoioTexto.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: 10),
            Pilula(
              icone: LucideIcons.images,
              texto: 'Permitir acesso',
              aoTocar: _libera,
            ),
          ],
          const SizedBox(height: 16),
          BotaoLargo(
            _capa
                ? 'Usar como capa'
                : n < 2
                ? 'Adicionar foto'
                : 'Adicionar $n fotos',
            aoTocar: n == 0 || _copiando ? null : _copia,
          ),
          const SizedBox(height: 8),
          BotaoLargo(
            'Ver galeria inteira',
            tom: TomBotao.secundario,
            aoTocar: () async {
              if (_capa) {
                final f = await tiraFoto(galeria: true);
                _pronto([?f]);
              } else {
                _pronto(await escolheFotos());
              }
            },
          ),
        ],
      ),
    );
  }
}

class _Miniatura extends StatefulWidget {
  const _Miniatura(
    this.foto, {
    super.key,
    required this.ordem,
    required this.aoTocar,
  });
  final AssetEntity foto;
  final int ordem;
  final VoidCallback aoTocar;

  @override
  State<_Miniatura> createState() => _MiniaturaState();
}

class _MiniaturaState extends State<_Miniatura> {
  late final Future<Uint8List?> _dados = widget.foto.thumbnailDataWithSize(
    const ThumbnailSize.square(300),
  );

  @override
  Widget build(BuildContext context) {
    final sim = widget.ordem > 0;
    return Toque(
      aoTocar: widget.aoTocar,
      rotulo: 'Foto',
      escolhido: sim,
      child: Stack(
        fit: StackFit.expand,
        children: [
          FutureBuilder(
            future: _dados,
            builder: (_, s) => s.data == null
                ? ColoredBox(color: context.cores.surfaceContainer)
                : Image.memory(
                    s.data!,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                  ),
          ),
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                color: sim
                    ? Paleta.neutral0
                    : Paleta.neutral950.withValues(alpha: .4),
                shape: const CircleBorder(
                  side: BorderSide(color: Paleta.neutral0, width: 2),
                ),
              ),
              child: sim
                  ? Text(
                      '${widget.ordem}',
                      style: Textos.apoioTexto.copyWith(
                        color: Paleta.neutral900,
                        fontWeight: FontWeight.w700,
                        fontVariations: const [FontVariation('wght', 700)],
                        height: 1.1,
                      ),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
