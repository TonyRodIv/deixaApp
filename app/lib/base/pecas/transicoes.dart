import 'package:flutter/widgets.dart';

import '../movimento.dart';

/// Pedaço que aparece e some dentro de uma tela: abre o espaço e entra com
/// fade. Interrompe no meio sem pular.
class Aparece extends StatelessWidget {
  const Aparece({
    super.key,
    required this.se,
    required this.child,
    this.vao = 0,
  });
  final bool se;
  final Widget child;

  /// Espaço de cima, que só existe junto com o pedaço.
  final double vao;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    layoutBuilder: empilha,
    duration: Movimento.tempo(context, Tempos.troca),
    switchInCurve: Curvas.entra,
    switchOutCurve: Curvas.fecha,
    transitionBuilder: (f, a) => FadeTransition(
      // O espaço abre antes de o conteúdo aparecer, e na volta ele some antes.
      opacity: a.drive(Tween(begin: -.4, end: 1)),
      child: SizeTransition(
        sizeFactor: a,
        axisAlignment: -1,
        // Desenha uma vez. Os outros quadros só mudam o espaço.
        child: RepaintBoundary(child: f),
      ),
    ),
    child: se
        ? Padding(
            key: const ValueKey(true),
            padding: EdgeInsets.only(top: vao),
            child: child,
          )
        : const SizedBox(key: ValueKey(false), width: double.infinity),
  );
}

/// Troca de conteúdo no mesmo lugar, só com fade. Agenda e notas, abas.
class TrocaNoLugar extends StatelessWidget {
  const TrocaNoLugar({super.key, required this.child, this.alinha});
  final Widget child;
  final Alignment? alinha;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: Movimento.tempo(context, Tempos.troca),
    layoutBuilder: (atual, antes) => Stack(
      alignment: alinha ?? Alignment.topLeft,
      fit: alinha == null ? StackFit.expand : StackFit.loose,
      children: [...semRepetir(antes, atual), ?atual],
    ),
    child: child,
  );
}

/// Passo que anda pro lado. [sentido] é 1 pra frente e -1 pra trás.
class AndaPraLado extends StatelessWidget {
  const AndaPraLado({
    super.key,
    required this.passo,
    required this.sentido,
    required this.child,
    this.distancia = 1,
    this.seguraAltura = true,
  });
  final Object passo;
  final int sentido;
  final double distancia;

  /// Falso deixa o tamanho ser só o de quem entra, desde o começo.
  final bool seguraAltura;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: Movimento.tempo(context, Tempos.passo),
    switchInCurve: Curvas.entra,
    switchOutCurve: Curvas.fecha,
    layoutBuilder: (atual, antes) => Stack(
      alignment: Alignment.topCenter,
      children: [
        for (final a in semRepetir(antes, atual))
          seguraAltura
              ? a
              : Positioned(key: a.key, top: 0, left: 0, right: 0, child: a),
        ?atual,
      ],
    ),
    transitionBuilder: (f, a) => FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: a.drive(
          Tween(
            begin: Offset(
              (f.key == ValueKey(passo) ? sentido : -sentido) * distancia,
              0,
            ),
            end: Offset.zero,
          ),
        ),
        child: f,
      ),
    ),
    child: KeyedSubtree(key: ValueKey(passo), child: child),
  );
}

/// Uma animação que várias peças seguem, uma depois da outra.
class Onda extends InheritedWidget {
  const Onda({
    super.key,
    required this.anima,
    this.de = Offset.zero,
    this.sai = false,
    required super.child,
  });
  final Animation<double> anima;

  /// De onde cada peça vem.
  final Offset de;

  /// Indo embora: todas andam juntas pro lado contrário.
  final bool sai;

  static Onda? perto(BuildContext c) => c.dependOnInheritedWidgetOfExactType();

  @override
  bool updateShouldNotify(Onda velha) =>
      anima != velha.anima || de != velha.de || sai != velha.sai;
}

/// Peça número [ordem] da [Onda]: espera a vez, desliza e aparece.
class NaOnda extends StatelessWidget {
  const NaOnda(this.ordem, {super.key, required this.child});
  final int ordem;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final o = Onda.perto(context);
    if (o == null) return child;
    if (o.sai) {
      return AnimatedBuilder(
        animation: o.anima,
        builder: (_, filho) => Opacity(
          opacity: 1,
          child: Transform.translate(
            offset: o.de * -(1 - o.anima.value),
            child: filho,
          ),
        ),
        child: child,
      );
    }
    // Da oitava em diante vão juntas, pra ninguém esperar.
    final ini = .06 * ordem.clamp(0, 7);
    return AnimatedBuilder(
      animation: o.anima,
      builder: (_, filho) {
        final v = Curvas.entra.transform(
          ((o.anima.value - ini) / .58).clamp(0.0, 1.0),
        );
        return Opacity(
          opacity: v.clamp(0, 1),
          child: Transform.translate(offset: o.de * (1 - v), child: filho),
        );
      },
      child: child,
    );
  }
}

/// Lista inteira que vira outra: a velha some rápido e a nova entra em onda.
/// [sentido] é 1 pra frente no tempo, -1 pra trás e 0 sem lado.
class TrocaLista extends StatefulWidget {
  const TrocaLista({
    super.key,
    required this.grupo,
    this.sentido = 0,
    required this.sliver,
  });

  /// Quando muda (outro dia, outro filtro), a lista troca.
  final Object grupo;
  final int sentido;

  /// Precisa receber os dados de fora. Se ler sozinho, a lista velha já
  /// aparece com o conteúdo da nova.
  final Widget sliver;

  @override
  State<TrocaLista> createState() => _TrocaListaState();
}

class _TrocaListaState extends State<TrocaLista>
    with SingleTickerProviderStateMixin {
  /// Os mesmos momentos do [TextoQueTroca], pra lista andar com a data.
  static const _corte = .3;
  late final _a = AnimationController(
    vsync: this,
    duration: Tempos.tela,
    value: 1,
  );
  late final _sai = _a.drive(
    TweenSequence([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.0).chain(CurveTween(curve: Curvas.sai)),
        weight: _corte,
      ),
      TweenSequenceItem(tween: ConstantTween(0.0), weight: 1 - _corte),
    ]),
  );
  late final _entra = _a.drive(CurveTween(curve: const Interval(_corte, 1)));
  static const _cheia = AlwaysStoppedAnimation(1.0);
  Widget? _velha;
  Object? _grupoVelho;

  @override
  void initState() {
    super.initState();
    _a.addListener(() {
      if (_velha != null && _a.value >= _corte) setState(() => _velha = null);
    });
  }

  @override
  void didUpdateWidget(TrocaLista velho) {
    super.didUpdateWidget(velho);
    if (velho.grupo == widget.grupo) return;
    if (Movimento.reduzido(context)) {
      _velha = null;
      _a.value = 1;
      return;
    }
    // Tocou de novo antes de a primeira sumir: ela continua saindo.
    if (_velha != null) return;
    _velha = velho.sliver;
    _grupoVelho = velho.grupo;
    _a.forward(from: 0);
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final velha = _velha;
    // Parada, segue a onda de fora: é a tela inteira que está trocando.
    final fora = Onda.perto(context);
    final segue = fora != null && !_a.isAnimating;
    return Onda(
      anima: segue
          ? fora.anima
          : velha != null
          ? _sai
          : _entra,
      sai: segue ? fora.sai : velha != null,
      de: segue
          ? fora.de
          : widget.sentido == 0
          ? const Offset(0, 16)
          : Offset(48.0 * widget.sentido, 0),
      child: SliverFadeTransition(
        key: ValueKey(velha != null ? _grupoVelho : widget.grupo),
        opacity: velha != null ? _sai : _cheia,
        sliver: velha ?? widget.sliver,
      ),
    );
  }
}

/// Conteúdo de uma linha que vira outro. O de antes sobe e some, e o novo vem
/// de baixo crescendo de leve. [ordem] atrasa um pouco, pra frase trocar
/// linha por linha.
class TrocaLinha extends StatelessWidget {
  const TrocaLinha({
    super.key,
    required this.chave,
    this.ordem = 0,
    required this.child,
  });
  final Object chave;
  final int ordem;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: Movimento.tempo(context, Tempos.tela),
    layoutBuilder: (atual, antes) => Stack(
      alignment: Alignment.topLeft,
      clipBehavior: Clip.none,
      children: [...semRepetir(antes, atual), ?atual],
    ),
    transitionBuilder: (filho, a) {
      final entra = filho.key == ValueKey(chave);
      final v = a.drive(
        CurveTween(
          curve: entra
              ? Interval(.25 + .1 * ordem, 1, curve: Curvas.entra)
              : Interval(.65 - .1 * ordem, 1 - .1 * ordem, curve: Curvas.sai),
        ),
      );
      return FadeTransition(
        opacity: v,
        child: AnimatedBuilder(
          animation: v,
          builder: (_, filho) => Transform.translate(
            offset: Offset(0, (entra ? 18 : -14) * (1 - v.value)),
            child: Transform.scale(
              scale: 1 - .06 * (1 - v.value),
              alignment: Alignment.centerLeft,
              child: filho,
            ),
          ),
          child: filho,
        ),
      );
    },
    child: KeyedSubtree(key: ValueKey(chave), child: child),
  );
}

/// Tira a cor aos poucos, até preto e branco. Desfazer traz ela de volta.
class SemCor extends StatelessWidget {
  const SemCor({super.key, required this.se, required this.child});
  final bool se;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: se ? 1 : 0),
    duration: Movimento.tempo(context, Tempos.troca),
    curve: Curvas.entra,
    builder: (_, t, filho) {
      final c = 1 - t, r = .2126 * t, g = .7152 * t, b = .0722 * t;
      // Com cor, não filtra nada: a lista tem um destes por lembrete.
      return ImageFiltered(
        enabled: t > 0,
        imageFilter: ColorFilter.matrix([
          r + c, g, b, 0, 0, //
          r, g + c, b, 0, 0,
          r, g, b + c, 0, 0,
          0, 0, 0, 1, 0,
        ]),
        child: filho,
      );
    },
    child: child,
  );
}

/// Lista que percebe sozinha o que entrou e o que saiu. Quem sai some com
/// fade e os de baixo sobem.
class ListaViva<T> extends StatefulWidget {
  const ListaViva({
    super.key,
    required this.itens,
    required this.chave,
    required this.construtor,
  });

  final List<T> itens;
  final String Function(T) chave;
  final Widget Function(BuildContext, T, bool ultimo) construtor;

  @override
  State<ListaViva<T>> createState() => _ListaVivaState<T>();
}

class _Vivo<T> {
  _Vivo(this.item, {this.sai = false, this.nova = false});
  T item;
  bool sai;
  final bool nova;
}

class _ListaVivaState<T> extends State<ListaViva<T>> {
  late List<_Vivo<T>> _l = [for (final i in widget.itens) _Vivo(i)];

  @override
  void didUpdateWidget(ListaViva<T> velho) {
    super.didUpdateWidget(velho);
    final novos = {for (final i in widget.itens) widget.chave(i): i};
    final antes = {for (final v in _l) widget.chave(v.item): v};
    final r = <_Vivo<T>>[
      for (final i in widget.itens)
        (antes[widget.chave(i)]?..item = i) ?? _Vivo(i, nova: true),
    ];
    for (final v in r) {
      v.sai = false;
    }
    // Quem saiu fica no lugar dele até terminar de sumir.
    for (final (n, v) in _l.indexed) {
      if (novos.containsKey(widget.chave(v.item))) continue;
      v.sai = true;
      final depoisDe = n == 0 ? -1 : r.indexOf(_l[n - 1]);
      r.insert(depoisDe + 1, v);
    }
    _l = r;
  }

  @override
  Widget build(BuildContext context) {
    final ultimo = _l.lastWhere((v) => !v.sai, orElse: () => _l.last);
    return SliverList.builder(
      itemCount: _l.length,
      findChildIndexCallback: (k) {
        final i = _l.indexWhere(
          (v) => widget.chave(v.item) == (k as ValueKey).value,
        );
        return i < 0 ? null : i;
      },
      itemBuilder: (context, i) {
        final v = _l[i];
        return _Some(
          key: ValueKey(widget.chave(v.item)),
          sai: v.sai,
          entra: v.nova,
          aoSumir: () {
            if (mounted) setState(() => _l.remove(v));
          },
          child: NaOnda(
            i,
            child: widget.construtor(context, v.item, v == ultimo),
          ),
        );
      },
    );
  }
}

class _Some extends StatefulWidget {
  const _Some({
    super.key,
    required this.sai,
    required this.entra,
    required this.aoSumir,
    required this.child,
  });
  final bool sai;
  final bool entra;
  final VoidCallback aoSumir;
  final Widget child;

  @override
  State<_Some> createState() => _SomeState();
}

class _SomeState extends State<_Some> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(
    vsync: this,
    duration: Tempos.troca,
    value: widget.entra ? 0 : 1,
  );
  late final _curva = CurvedAnimation(parent: _a, curve: Curvas.entra);

  @override
  void initState() {
    super.initState();
    if (widget.entra) _a.forward();
  }

  @override
  void didUpdateWidget(_Some velho) {
    super.didUpdateWidget(velho);
    if (widget.sai && !velho.sai) {
      _a.reverse().whenComplete(() {
        if (mounted && widget.sai) widget.aoSumir();
      });
    } else if (!widget.sai && velho.sai) {
      _a.forward();
    }
  }

  @override
  void dispose() {
    _curva.dispose();
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: widget.sai,
    child: FadeTransition(
      opacity: _curva,
      child: SizeTransition(
        sizeFactor: _curva,
        axisAlignment: -1,
        child: RepaintBoundary(child: widget.child),
      ),
    ),
  );
}
