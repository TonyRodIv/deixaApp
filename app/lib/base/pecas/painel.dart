import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../cantos/cantos.dart';
import '../icones/icone_duotone.dart';
import '../icones/icone_vivo.dart';
import '../janela.dart';
import '../movimento.dart';
import '../rota.dart';
import '../tema/tema.dart';
import 'botoes.dart';
import 'rolagem_suave.dart';

/// Alça de 60×5 no topo do painel.
class Alca extends StatelessWidget {
  const Alca({super.key, this.largura = 60});
  final double largura;

  @override
  Widget build(BuildContext context) => Container(
    width: largura,
    height: 5,
    decoration: ShapeDecoration(
      color: context.cores.textSecondary.withValues(alpha: .35),
      shape: const StadiumBorder(),
    ),
  );
}

/// Fechar à esquerda e título no centro.
class CabecalhoPainel extends StatelessWidget {
  const CabecalhoPainel(this.titulo, {super.key, this.fim});
  final String titulo;
  final Widget? fim;

  static TextStyle estilo(BuildContext c) =>
      Textos.itemTitulo.copyWith(color: c.cores.textPrimary, fontSize: 18);

  @override
  Widget build(BuildContext context) => Row(
    children: [
      BotaoIcone(
        LucideIcons.x,
        rotulo: 'Fechar',
        aoTocar: () => Navigator.maybePop(context),
      ),
      Expanded(
        child: Text(
          titulo,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: estilo(context),
        ),
      ),
      ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 46),
        child: fim,
      ),
    ],
  );
}

/// Painel que ocupa quase tudo, com a tela anterior menor atrás. É uma camada
/// por cima, não parte da tela: rolar não muda o tamanho dele.
class PainelAlto extends StatelessWidget {
  const PainelAlto({
    super.key,
    this.titulo,
    required this.filhos,
    this.rodape,
    this.fimDoTitulo,
    this.topo,
    this.topoEncolhe = false,
  });

  final String? titulo;
  final bool topoEncolhe;

  /// No lugar do cabeçalho padrão.
  final Widget? topo;
  final Widget? fimDoTitulo;
  final List<Widget> filhos;
  final Widget? rodape;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final alto = RotaDeixa.topoDoPainel(context);
    final base = MediaQuery.viewPaddingOf(context).bottom;
    final teclado = MediaQuery.viewInsetsOf(context).bottom;
    if (telaGrande(context)) return _grande(context, c);

    return PuxaPainel(
      child: AnnotatedRegion(
        value: SystemUiOverlayStyle.light,
        child: Padding(
          padding: EdgeInsets.only(top: alto),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: ShapeDecoration(
              color: c.surfaceCard,
              shape: Cantos.painel,
            ),
            child: ListaComTopo(
              topoEncolhe: topoEncolhe,
              topo: _PuxaPeloTopo(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
                  child: Column(
                    children: [
                      const Alca(),
                      const SizedBox(height: 16),
                      topo ?? CabecalhoPainel(titulo ?? '', fim: fimDoTitulo),
                    ],
                  ),
                ),
              ),
              slivers: (coberto) => [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    0,
                    24,
                    24 + (rodape == null ? base + teclado : coberto),
                  ),
                  sliver: SliverList.list(children: filhos),
                ),
              ],
              rodape: rodape == null
                  ? null
                  : Padding(
                      padding: EdgeInsets.fromLTRB(
                        24,
                        12,
                        24,
                        (teclado > 0 ? teclado : base) + 16,
                      ),
                      child: rodape,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  /// No painel da direita ocupa o lugar inteiro. Por cima de um quadro, vira
  /// outro quadro.
  Widget _grande(BuildContext context, Cores c) {
    final aoLado = RotaDeixa.de(context)?.chegada == Chegada.aoLado;
    final teclado = aoLado ? MediaQuery.viewInsetsOf(context).bottom : 0.0;
    // Só conta quando o painel ocupa a tela inteira.
    final borda = aoLado ? MediaQuery.viewPaddingOf(context) : EdgeInsets.zero;
    Widget meio(Widget w) => Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 688),
        child: w,
      ),
    );
    final corpo = LayoutBuilder(
      builder: (_, l) => ListaComTopo(
        topoEncolhe: topoEncolhe,
        topo: Padding(
          padding: EdgeInsets.fromLTRB(24, 24 + borda.top, 24, 16),
          child: meio(topo ?? CabecalhoPainel(titulo ?? '', fim: fimDoTitulo)),
        ),
        slivers: (coberto) => [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              max(24, (l.maxWidth - 688) / 2),
              0,
              max(24, (l.maxWidth - 688) / 2),
              24 + (rodape == null ? max(teclado, borda.bottom) : coberto),
            ),
            sliver: SliverList.list(children: filhos),
          ),
        ],
        rodape: rodape == null
            ? null
            : Padding(
                padding: EdgeInsets.fromLTRB(
                  24,
                  12,
                  24,
                  24 + max(teclado, borda.bottom),
                ),
                child: meio(rodape!),
              ),
      ),
    );
    return aoLado
        ? ColoredBox(color: c.surfaceCard, child: corpo)
        : QuadroNoMeio(cheio: true, child: corpo);
  }
}

/// A mola da rota pode passar de 1, e curva não aceita.
final _ate1 = Animatable<double>.fromCallback((v) => v.clamp(0.0, 1.0));

/// Painel no meio da janela, com largura de leitura. Em tela grande, folha de
/// ponta a ponta fica longe da mão e do olho.
class QuadroNoMeio extends StatelessWidget {
  const QuadroNoMeio({
    super.key,
    required this.child,
    this.escurece = .45,
    this.cheio = false,
    this.padding = EdgeInsets.zero,
  });
  final Widget child;
  final double escurece;

  /// Ocupa a altura toda, mesmo com pouco conteúdo.
  final bool cheio;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final a = (RotaDeixa.de(context)?.animation ?? kAlwaysCompleteAnimation)
        .drive(_ate1)
        .drive(CurveTween(curve: Curvas.entra));
    final altura = MediaQuery.sizeOf(context).height;
    final teclado = MediaQuery.viewInsetsOf(context).bottom;
    return Stack(
      children: [
        Veu(escurece),
        Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + teclado),
          child: Center(
            child: FadeTransition(
              opacity: a,
              child: SlideTransition(
                position: a.drive(
                  Tween(begin: const Offset(0, .06), end: Offset.zero),
                ),
                child: Container(
                  width: 560,
                  height: cheio ? altura * .82 : null,
                  constraints: BoxConstraints(maxHeight: altura * .86),
                  clipBehavior: Clip.antiAlias,
                  padding: padding,
                  decoration: ShapeDecoration(
                    color: context.cores.surfaceCard,
                    shape: Cantos.todos(Cantos.raioPainel).copyWith(
                      side: BorderSide(color: context.cores.borderSubtle),
                    ),
                  ),
                  child: MediaQuery.removeViewInsets(
                    context: context,
                    removeBottom: true,
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Telas de uma coisa só, sobre o preto: primeiro uso, confirmação e lembrete
/// tocando. Em tela grande ficam no meio, no tamanho de um celular grande.
class QuadroNoir extends StatelessWidget {
  const QuadroNoir({super.key, required this.child, this.soPequeno = false});

  /// A tela já tem um desenho próprio pra janela grande.
  final bool soPequeno;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!ehTablet(context) || (soPequeno && telaGrande(context))) {
      return child;
    }
    final m = MediaQuery.of(context);
    final s = Size(min(560, m.size.width), min(m.size.height - 48, 880));
    final sobra = (m.size.height - s.height) / 2;
    return FadeTransition(
      opacity: RotaDeixa.de(context)?.animation ?? kAlwaysCompleteAnimation,
      child: ColoredBox(
        color: context.cores.surfaceNoir,
        child: Center(
          child: SizedBox.fromSize(
            size: s,
            child: ClipPath(
              clipper: ShapeBorderClipper(
                shape: Cantos.todos(Cantos.raioPainel),
              ),
              child: MediaQuery(
                data: m.copyWith(
                  size: s,
                  padding: EdgeInsets.zero,
                  viewPadding: EdgeInsets.zero,
                  viewInsets: EdgeInsets.only(
                    bottom: max(0, m.viewInsets.bottom - sobra),
                  ),
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Escurece a tela de trás. Tocar nele fecha o painel.
class Veu extends StatelessWidget {
  const Veu(this.escurece, {super.key});
  final double escurece;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: Semantics(
      label: 'Fechar',
      button: true,
      child: GestureDetector(
        onTap: () => Navigator.maybePop(context),
        child: FadeTransition(
          opacity: RotaDeixa.de(context)?.animation ?? kAlwaysCompleteAnimation,
          child: ColoredBox(
            color: Paleta.neutral950.withValues(alpha: escurece),
          ),
        ),
      ),
    ),
  );
}

/// Painel da altura do conteúdo, com a tela escurecida atrás.
class PainelBaixo extends StatefulWidget {
  const PainelBaixo({super.key, required this.child, this.escurece = .45})
    : rola = false,
      topo = null,
      rodape = null,
      controle = null;

  /// O conteúdo tem rolagem. O [topo] fica preso, dentro do fade.
  const PainelBaixo.lista({
    super.key,
    required this.child,
    this.topo,
    this.rodape,
    this.controle,
    this.escurece = .45,
  }) : rola = true;

  final Widget? topo, rodape;
  final ScrollController? controle;

  /// Abre com até 72% da tela e, ao rolar, cresce até o alto.
  final bool rola;
  final Widget child;
  final double escurece;

  @override
  State<PainelBaixo> createState() => _PainelBaixoState();
}

class _PainelBaixoState extends State<PainelBaixo> {
  bool _cresceu = false;

  bool _rolou(ScrollUpdateNotification n) {
    if (!_cresceu &&
        widget.rola &&
        n.metrics.axis == Axis.vertical &&
        n.metrics.pixels > 4) {
      setState(() => _cresceu = true);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final rota = RotaDeixa.de(context);
    final anima = rota?.animation ?? kAlwaysCompleteAnimation;
    final altura = MediaQuery.sizeOf(context).height;
    final base = MediaQuery.viewPaddingOf(context).bottom;
    final teclado = MediaQuery.viewInsetsOf(context).bottom;
    final fundo = (teclado > 0 ? teclado : base) + 16;
    final tablet = ehTablet(context);
    if (tablet) {
      return QuadroNoMeio(
        escurece: widget.escurece,
        padding: widget.rola ? EdgeInsets.zero : const EdgeInsets.all(24),
        child: widget.rola ? _lista(24, tablet: true) : widget.child,
      );
    }
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Veu(widget.escurece),
        SlideTransition(
          position: anima.drive(
            Tween(begin: const Offset(0, 1), end: Offset.zero),
          ),
          child: SobraEmbaixo(
            child: PuxaPainel(
              doTamanho: true,
              child: AnimatedContainer(
                duration: Movimento.tempo(context, Tempos.tela),
                curve: Curves.easeOutCubic,
                width: double.infinity,
                constraints: BoxConstraints(
                  maxHeight: !widget.rola || _cresceu || teclado > 0
                      ? altura - RotaDeixa.topoDoPainel(context)
                      : altura * .72,
                ),
                decoration: ShapeDecoration(
                  color: c.surfaceCard,
                  shape: Cantos.painel,
                ),
                clipBehavior: widget.rola ? Clip.antiAlias : Clip.none,
                padding: widget.rola
                    ? EdgeInsets.zero
                    : EdgeInsets.fromLTRB(24, 14, 24, fundo),
                child: widget.rola
                    ? NotificationListener<ScrollUpdateNotification>(
                        onNotification: _rolou,
                        child: _lista(fundo),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Alca(),
                          const SizedBox(height: 14),
                          Flexible(child: widget.child),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _lista(double fundo, {bool tablet = false}) => ListaComTopo(
    controle: widget.controle,
    encolhe: true,
    topo: _PuxaPeloTopo(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, tablet ? 24 : 14, 24, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!tablet) ...[
              const Center(child: Alca()),
              const SizedBox(height: 14),
            ],
            ?widget.topo,
          ],
        ),
      ),
    ),
    slivers: (coberto) => [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          widget.rodape == null ? fundo : coberto,
        ),
        sliver: SliverToBoxAdapter(child: widget.child),
      ),
    ],
    rodape: widget.rodape == null
        ? null
        : Padding(
            padding: EdgeInsets.fromLTRB(24, 12, 24, fundo),
            child: widget.rodape,
          ),
  );
}

/// Deu certo: o que aconteceu e um botão só. Fechar de outro jeito também
/// segue em frente.
Future<void> avisaPronto(
  BuildContext context, {
  required String titulo,
  required String texto,
  required String ok,
}) => abre<void>(
  context,
  Chegada.painelBaixo,
  (c) => PainelBaixo(
    child: DesenhoPronto(titulo, texto, ok, aoFechar: () => Navigator.pop(c)),
  ),
);

/// Só o desenho. Também é a prévia das Novidades.
class DesenhoPronto extends StatelessWidget {
  const DesenhoPronto(
    this.titulo,
    this.texto,
    this.ok, {
    super.key,
    required this.aoFechar,
  });
  final String titulo, texto, ok;
  final VoidCallback aoFechar;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const IconeVivo(Duotone.feito, tamanho: 64),
      const SizedBox(height: 12),
      Text(
        titulo,
        textAlign: TextAlign.center,
        style: Textos.tituloPainel.copyWith(
          color: context.cores.textPrimary,
          fontSize: 26,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        texto,
        textAlign: TextAlign.center,
        style: Textos.apoioTexto.copyWith(
          color: context.cores.textSecondary,
          fontSize: 16,
          height: 1.35,
        ),
      ),
      const SizedBox(height: 24),
      BotaoLargo(ok, aoTocar: aoFechar),
    ],
  );
}

/// Pergunta curta com um botão de sim e um de não.
Future<bool> confirma(
  BuildContext context, {
  required String titulo,
  required String texto,
  required String sim,
  String nao = 'Cancelar',
  Widget? topo,
  bool perigo = true,
}) async =>
    await abre<bool>(
      context,
      Chegada.painelBaixo,
      (c) => PainelBaixo(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (topo != null) ...[topo, const SizedBox(height: 12)],
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: Textos.tituloPainel.copyWith(
                color: c.cores.textPrimary,
                fontSize: 26,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: Textos.apoioTexto.copyWith(
                color: c.cores.textSecondary,
                fontSize: 16,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 24),
            BotaoLargo(
              sim,
              tom: perigo ? TomBotao.perigo : TomBotao.primario,
              aoTocar: () => Navigator.pop(c, true),
            ),
            const SizedBox(height: 8),
            BotaoLargo(
              nao,
              tom: TomBotao.secundario,
              aoTocar: () => Navigator.pop(c, false),
            ),
          ],
        ),
      ),
    ) ??
    false;

/// Puxar pra baixo fecha o painel, com o dedo em qualquer lugar. Se tem lista
/// dentro, ela rola primeiro e puxar vale quando está no começo.
///
/// Só fecha, nunca cresce. Quem cresce é a folha que faz parte da tela: a do
/// Início, das notas, do Perfil e do Calendário.
class PuxaPainel extends StatefulWidget {
  const PuxaPainel({super.key, required this.child, this.doTamanho = false});
  final Widget child;

  /// A rota do painel baixo mede a altura dele, não a da tela. Assim ele segue
  /// o dedo, pequeno ou grande.
  final bool doTamanho;

  @override
  State<PuxaPainel> createState() => _PuxaPainelState();
}

class _PuxaPainelState extends State<PuxaPainel> {
  bool _puxando = false;

  /// O gesto começou com a lista já no começo. Quem vinha rolando só para ali.
  bool _noComeco = false;

  double _naRota(double v) => widget.doTamanho
      ? v / (context.size?.height ?? 600)
      : v / MediaQuery.sizeOf(context).height;

  void _anda(double d) {
    final rota = RotaDeixa.de(context);
    if (rota == null || (rota.aberta && d < 0)) return;
    rota.arrasta(_naRota(d));
  }

  /// Dentro da lista, fechar pede mais: puxar pra baixo também é rolar.
  void _larga(double v, {bool naLista = false}) => RotaDeixa.de(context)?.solta(
    _naRota(v),
    puxao: _naRota(naLista ? 1400 : 900),
    minimo: _naRota(naLista ? 90 : 24),
    passa: naLista ? .6 : .67,
  );

  bool _rolou(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    switch (n) {
      case ScrollStartNotification():
        _noComeco = n.metrics.extentBefore < 1;
      case OverscrollNotification(dragDetails: final _?):
        if (_puxando || n.overscroll < 0 && _noComeco) {
          _puxando = true;
          _anda(-n.overscroll);
        }
      case ScrollUpdateNotification(dragDetails: final _?) when _puxando:
        _anda(-(n.scrollDelta ?? 0));
      case ScrollEndNotification() when _puxando:
        _puxando = false;
        _larga(n.dragDetails?.primaryVelocity ?? 0, naLista: true);
      default:
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onVerticalDragUpdate: (d) => _anda(d.primaryDelta!),
    onVerticalDragEnd: (d) => _larga(d.primaryVelocity!),
    child: NotificationListener<ScrollNotification>(
      onNotification: _rolou,
      child: widget.child,
    ),
  );
}

/// O topo fica dentro da lista, mas arrastar por ele mexe no painel, mesmo com
/// a lista já rolada.
class _PuxaPeloTopo extends StatelessWidget {
  const _PuxaPeloTopo({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.findAncestorStateOfType<_PuxaPainelState>();
    if (p == null) return child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragUpdate: (d) => p._anda(d.primaryDelta!),
      onVerticalDragEnd: (d) => p._larga(d.primaryVelocity!),
      child: child,
    );
  }
}
