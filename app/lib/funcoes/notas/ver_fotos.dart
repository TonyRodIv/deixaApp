import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../base/pecas/botoes.dart';
import '../../base/pecas/imagem.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';

Future<void> abreFotos(BuildContext context, List<String> fotos, [int i = 0]) =>
    abre(context, Chegada.fade, (_) => VerFotos(fotos, inicio: i));

/// Fotos em tela cheia. Pinça aproxima.
class VerFotos extends StatefulWidget {
  const VerFotos(this.fotos, {super.key, this.inicio = 0});
  final List<String> fotos;
  final int inicio;

  @override
  State<VerFotos> createState() => _VerFotosState();
}

class _VerFotosState extends State<VerFotos> {
  late int _i = widget.inicio;
  late final _p = PageController(initialPage: widget.inicio);
  bool _perto = false;

  @override
  void dispose() {
    _p.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
    value: SystemUiOverlayStyle.light,
    child: ColoredBox(
      color: context.cores.bgAtras,
      child: Stack(
        children: [
          PageView.builder(
            controller: _p,
            physics: _perto ? const NeverScrollableScrollPhysics() : null,
            onPageChanged: (i) => setState(() => _i = i),
            itemCount: widget.fotos.length,
            itemBuilder: (_, i) => _Zoom(
              aoMudar: (p) {
                if (p != _perto) setState(() => _perto = p);
              },
              child: Center(
                child: Foto(widget.fotos[i], raio: 0, ajuste: BoxFit.contain),
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.viewPaddingOf(context).top + 12,
            left: 24,
            right: 24,
            child: Row(
              children: [
                BotaoIcone(
                  LucideIcons.x,
                  rotulo: 'Fechar',
                  fundo: Paleta.neutral800,
                  cor: Paleta.neutral0,
                  aoTocar: () => Navigator.pop(context),
                ),
                const Spacer(),
                if (widget.fotos.length > 1)
                  Text(
                    '${_i + 1} de ${widget.fotos.length}',
                    style: Textos.botaoRotulo.copyWith(color: Paleta.neutral0),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Zoom extends StatefulWidget {
  const _Zoom({required this.child, required this.aoMudar});
  final Widget child;
  final ValueChanged<bool> aoMudar;

  @override
  State<_Zoom> createState() => _ZoomState();
}

class _ZoomState extends State<_Zoom> {
  final _t = TransformationController();

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => InteractiveViewer(
    transformationController: _t,
    maxScale: 5,
    onInteractionEnd: (_) =>
        widget.aoMudar(_t.value.getMaxScaleOnAxis() > 1.02),
    child: widget.child,
  );
}
