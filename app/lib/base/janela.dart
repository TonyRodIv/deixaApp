import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Como as telas se arrumam. Quem decide é o tamanho da janela, nunca o
/// aparelho: o mesmo tablet muda ao girar ou ao dividir a tela.
enum Formato {
  /// Uma coluna. Inclui o tablet pequeno em pé.
  celular,

  /// Contexto em cima e um painel embaixo, a partir de 720. O que abre toma a
  /// coluna toda.
  emPe,

  /// Contexto na esquerda e conteúdo na direita, a partir de 840.
  deitado,
}

Formato formatoDoTamanho(Size s) =>
    // Celular deitado é largo, mas baixo demais pra duas colunas.
    s.width >= 840 && s.height >= 480 && s.width >= s.height
    ? Formato.deitado
    : s.width >= 720 && s.height >= 600
    ? Formato.emPe
    : Formato.celular;

/// Usa a janela inteira. Dentro de um painel, o [MediaQuery] conta só o painel.
Formato formatoDe(BuildContext c) {
  MediaQuery.sizeOf(c); // refaz quando a janela muda
  final v = View.of(c);
  return formatoDoTamanho(v.physicalSize / v.devicePixelRatio);
}

bool telaGrande(BuildContext c) => formatoDe(c) != Formato.celular;

/// Tablet, em qualquer layout. O pequeno em pé usa as telas do celular, mas com
/// as folhas soltas no meio e as ferramentas da nota na lateral.
bool ehTablet(BuildContext c) {
  if (telaGrande(c)) return true;
  final v = View.of(c);
  return (v.physicalSize / v.devicePixelRatio).shortestSide >= 600;
}

/// Computador. Muda o jeito de abrir, não o layout.
bool get temMouse => switch (defaultTargetPlatform) {
  TargetPlatform.windows ||
  TargetPlatform.macOS ||
  TargetPlatform.linux => true,
  _ => false,
};

/// O painel da direita tem a própria navegação. Nulo no celular.
final painelDireito = GlobalKey<NavigatorState>();

/// Diz pra quem está dentro o tamanho do painel, sem as bordas da tela.
class NoPainel extends StatelessWidget {
  const NoPainel(this.tamanho, {super.key, required this.child});
  final Size tamanho;
  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      size: tamanho,
      padding: EdgeInsets.zero,
      viewPadding: EdgeInsets.zero,
    ),
    child: child,
  );
}
