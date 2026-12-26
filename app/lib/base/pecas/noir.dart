import 'dart:math';

import 'package:flutter/material.dart' show Theme;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../icones/icone_duotone.dart';
import '../icones/icone_vivo.dart';
import '../movimento.dart';
import '../tema/tema.dart';
import 'toque.dart';

/// Fundo preto do cabeçalho, com o padrão de estrelas. É imagem parada, então
/// fica até na economia de bateria.
class FundoNoir extends StatelessWidget {
  const FundoNoir({super.key, this.child});
  final Widget? child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.cores.surfaceNoir,
    child: Stack(
      children: [
        Positioned(
          left: -4,
          top: -2,
          // Em tela grande o desenho fica no tamanho dele, na esquerda.
          width: min(MediaQuery.sizeOf(context).width, 700) + 8,
          child: RepaintBoundary(
            child: SvgPicture.asset(
              'assets/padroes/estrelas.svg',
              fit: BoxFit.fitWidth,
              excludeFromSemantics: true,
            ),
          ),
        ),
        if (child != null) Positioned.fill(child: child!),
      ],
    ),
  );
}

/// O tamanho das frases acompanha a largura. O design tem 440.
double escalaDaFrase(BuildContext c) =>
    (MediaQuery.sizeOf(c).width / 440).clamp(.72, 1);

/// Nome comprido para no limite, com reticências. Conta letra como a pessoa vê,
/// então emoji não quebra no meio.
String curto(String t, [int limite = 18]) {
  final l = t.characters;
  return l.length <= limite
      ? t
      : '${l.take(limite - 1).toString().trimRight()}…';
}

/// Pílula sobre noir: 48 de altura, texto 28. Mostra até [limite] letras.
class PilulaNoir extends StatelessWidget {
  const PilulaNoir(
    this.texto, {
    super.key,
    this.icone,
    this.foto,
    this.fundo,
    this.frente,
    this.aoTocar,
    this.rotulo,
    this.fator = 1,
    this.limite = 18,
    this.vez,
  });

  /// Mudou: o ícone repete o gesto.
  final Object? vez;

  final String texto;
  final int limite;

  /// Duotone, na mesma cor do texto.
  final Duotone? icone;
  final Widget? foto;
  final Color? fundo;
  final Color? frente;
  final VoidCallback? aoTocar;
  final String? rotulo;
  final double fator;

  @override
  Widget build(BuildContext context) {
    final e = escalaDaFrase(context) * fator;
    final cor = frente ?? Paleta.neutral0;
    final p = AnimatedContainer(
      duration: Movimento.tempo(context, Tempos.troca),
      height: 48 * e,
      padding: EdgeInsets.fromLTRB(
        (foto != null
                ? 4
                : icone != null
                ? 8
                : 16) *
            e,
        0,
        (icone != null || foto != null ? 12 : 16) * e,
        0,
      ),
      decoration: ShapeDecoration(
        color: fundo ?? Paleta.neutral800,
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (foto != null)
            Padding(
              padding: EdgeInsets.only(right: 6 * e),
              child: SizedBox.square(
                dimension: 40 * e,
                child: SobreNoir(child: foto!),
              ),
            )
          else if (icone != null)
            Padding(
              padding: EdgeInsets.only(right: 6 * e),
              child: Theme(
                data: fundo == null ? temaNoturno : temaClaro,
                child: AnimatedSwitcher(
                  duration: Movimento.tempo(context, Tempos.troca),
                  layoutBuilder: empilha,
                  child: vez != null
                      ? IconeVivo(
                          icone!,
                          key: ValueKey(icone),
                          entra: false,
                          vez: vez,
                          tamanho: 32 * e,
                          cor: cor,
                        )
                      : IconeQueAcorda(
                          icone!,
                          key: ValueKey(icone),
                          tamanho: 32 * e,
                          cor: cor,
                        ),
                ),
              ),
            ),
          Flexible(
            child: TextoQueTroca(
              curto(texto, limite),
              estilo: Textos.destaquePilula.copyWith(
                color: cor,
                fontSize: 28 * e,
              ),
            ),
          ),
        ],
      ),
    );
    return aoTocar == null
        ? p
        : Toque(aoTocar: aoTocar, rotulo: rotulo ?? texto, child: p);
  }
}

class PilulaHora extends StatelessWidget {
  const PilulaHora(this.texto, {super.key, this.aoTocar});
  final String texto;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) => PilulaNoir(
    texto,
    icone: Duotone.hora,
    fundo: Paleta.orange200,
    frente: Paleta.orange900,
    aoTocar: aoTocar,
  );
}

/// Um texto sai e só então o outro entra, com um deslize curto. Sem [sentido]
/// é de baixo pra cima, igual ao site. Com ele, vai pro lado: 1 é pra frente
/// no tempo e -1 é pra trás.
class TextoQueTroca extends StatelessWidget {
  const TextoQueTroca(
    this.texto, {
    super.key,
    required this.estilo,
    this.alinha = Alignment.centerLeft,
    this.sentido,
  });
  final int? sentido;
  final String texto;
  final TextStyle estilo;
  final Alignment alinha;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: Movimento.tempo(context, Tempos.troca),
    curve: Curvas.entra,
    alignment: alinha,
    clipBehavior: Clip.none,
    child: AnimatedSwitcher(
      duration: Movimento.tempo(context, Tempos.passo),
      layoutBuilder: (atual, antes) => Stack(
        alignment: alinha,
        clipBehavior: Clip.none,
        children: [
          for (final a in semRepetir(antes, atual))
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Align(alignment: alinha, child: a),
            ),
          ?atual,
        ],
      ),
      transitionBuilder: (filho, a) {
        final entra = filho.key == ValueKey(texto);
        // Quem sai termina antes de quem entra aparecer.
        final v = a.drive(
          CurveTween(curve: Interval(entra ? .35 : .6, 1, curve: Curvas.entra)),
        );
        // Pro lado anda mais: é o que diz se o dia foi ou voltou.
        final longe =
            (sentido == null ? 14.0 : 32.0 * sentido!) * (entra ? 1 : -1);
        return FadeTransition(
          opacity: v,
          child: AnimatedBuilder(
            animation: v,
            builder: (_, filho) => Transform.translate(
              offset: sentido == null
                  ? Offset(0, longe * (1 - v.value))
                  : Offset(longe * (1 - v.value), 0),
              child: filho,
            ),
            child: filho,
          ),
        );
      },
      child: Text(
        texto,
        key: ValueKey(texto),
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        style: estilo,
      ),
    ),
  );
}

/// Trecho cinza da frase, de 32.
class TextoFrase extends StatelessWidget {
  const TextoFrase(this.texto, {super.key});
  final String texto;

  @override
  Widget build(BuildContext context) => TextoQueTroca(
    texto,
    estilo: Textos.tituloNota.copyWith(
      fontSize: 32 * escalaDaFrase(context),
      height: 1.25,
      color: Paleta.neutral300,
    ),
  );
}

/// Uma linha da frase. Se não couber, a letra diminui até 4 e, a partir daí, o
/// texto da pílula corta.
class LinhaFrase extends StatelessWidget {
  const LinhaFrase(this.partes, {super.key});
  final List<Widget> partes;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48 * escalaDaFrase(context),
    child: LayoutBuilder(
      builder: (_, l) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: _AteQuanto(
          // A letra é 28. Com esta folga, ela nunca fica menor que 24.
          l.maxWidth * 28 / 24,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, p) in partes.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                if (p is PilulaNoir) Flexible(child: p) else p,
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

/// Largura máxima da linha. As palavras fixas nunca são cortadas: com a letra
/// do sistema muito grande, elas passam do máximo e a linha encolhe.
class _AteQuanto extends SingleChildRenderObjectWidget {
  const _AteQuanto(this.maximo, {required Row super.child});
  final double maximo;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderAteQuanto(maximo);

  @override
  void updateRenderObject(BuildContext context, _RenderAteQuanto r) =>
      r.maximo = maximo;
}

class _RenderAteQuanto extends RenderProxyBox {
  _RenderAteQuanto(this._maximo);
  double _maximo;
  set maximo(double v) {
    if (v == _maximo) return;
    _maximo = v;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final linha = child! as RenderFlex;
    var fixo = 0.0;
    for (var f = linha.firstChild; f != null; f = linha.childAfter(f)) {
      final cede = ((f.parentData! as FlexParentData).flex ?? 0) > 0;
      var quer = f.getMaxIntrinsicWidth(double.infinity);
      // Um texto longo que vira curto encolhe aos poucos. Até lá, o que ele
      // ocupa é mais do que o texto novo pede.
      if (!cede) quer = max(quer, f.getDryLayout(const BoxConstraints()).width);
      fixo += cede ? min(quer, 120) : quer;
    }
    linha.layout(
      BoxConstraints(maxWidth: max(_maximo, fixo)),
      parentUsesSize: true,
    );
    size = constraints.constrain(linha.size);
  }

  @override
  Size computeDryLayout(BoxConstraints c) =>
      c.constrain(child!.getDryLayout(BoxConstraints(maxWidth: _maximo)));
}

/// Pinta um pedaço com as cores do noturno, pra ficar sobre noir.
class SobreNoir extends StatelessWidget {
  const SobreNoir({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Theme(data: temaNoturno, child: child);
}
