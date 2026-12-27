import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import '../cantos/cantos.dart';
import '../movimento.dart';
import '../tema/tema.dart';
import 'toque.dart';

/// Os quatro cantos de um botão: cima esquerda, cima direita, baixo esquerda
/// e baixo direita.
@immutable
class Quatro {
  const Quatro(this.ce, this.cd, this.be, this.bd);
  const Quatro.todos(double r) : this(r, r, r, r);
  const Quatro.lados(double esq, double dir) : this(esq, dir, esq, dir);

  /// Botão [i] de [n] num grupo deitado: 18 nas pontas e 8 no meio. O ativo
  /// abre os quatro cantos.
  factory Quatro.grupo(int i, int n, {bool ativo = false}) => Quatro.lados(
    ativo || i == 0 ? Raios.lg : Raios.sm,
    ativo || i == n - 1 ? Raios.lg : Raios.sm,
  );

  /// Linha [i] de [n] num grupo em pé.
  factory Quatro.pilha(int i, int n, {double fora = Raios.lg}) {
    final c = i == 0 ? fora : Raios.sm, b = i == n - 1 ? fora : Raios.sm;
    return Quatro(c, c, b, b);
  }

  final double ce, cd, be, bd;

  /// Como fica com o dedo em cima. Segue o Material 3 Expressive: canto
  /// pequeno vai de 8 pra 4 e o grande fecha até perto da metade.
  Quatro get apertado {
    double f(double r) => r <= Raios.sm ? r / 2 : r * .6;
    return Quatro(f(ce), f(cd), f(be), f(bd));
  }

  static Quatro entre(Quatro a, Quatro b, double t) {
    double l(double x, double y) => (x + (y - x) * t).clamp(0, 200);
    return Quatro(l(a.ce, b.ce), l(a.cd, b.cd), l(a.be, b.be), l(a.bd, b.bd));
  }

  ShapeBorder forma([BorderSide borda = BorderSide.none]) =>
      Cantos.cada(ce, cd, be, bd).copyWith(side: borda);

  @override
  bool operator ==(Object o) =>
      o is Quatro && o.ce == ce && o.cd == cd && o.be == be && o.bd == bd;
  @override
  int get hashCode => Object.hash(ce, cd, be, bd);
}

/// Fundo que muda de forma e de cor com mola: ao apertar (se estiver dentro
/// de um [Toque]) e ao ficar ativo. Dá pra interromper no meio.
class FormaViva extends StatefulWidget {
  const FormaViva({
    super.key,
    required this.cor,
    required this.cantos,
    this.apertado,
    this.child,
    this.largura,
    this.altura,
    this.minimo,
    this.padding,
    this.alinha,
    this.borda = BorderSide.none,
    this.fora,
  });

  final Color cor;
  final Quatro cantos;

  /// Sem dizer, usa [Quatro.apertado].
  final Quatro? apertado;
  final double? largura;
  final double? altura;
  final BoxConstraints? minimo;
  final EdgeInsetsGeometry? padding;
  final AlignmentGeometry? alinha;
  final BorderSide borda;
  final EdgeInsetsGeometry? fora;
  final Widget? child;

  @override
  State<FormaViva> createState() => _FormaVivaState();
}

class _FormaVivaState extends State<FormaViva>
    with SingleTickerProviderStateMixin {
  late final _a = AnimationController.unbounded(vsync: this, value: 1);
  Quatro? _de, _pra;
  late Color _corDe = widget.cor, _corPra = widget.cor;

  Quatro get _agora => Quatro.entre(_de!, _pra!, _a.value);
  Color get _cor => Color.lerp(
    _corDe,
    _corPra,
    Curvas.entra.transform((_a.value * 1.4).clamp(0, 1)),
  )!;

  void _muda() {
    final alvo = Apertado.de(context)
        ? widget.apertado ?? widget.cantos.apertado
        : widget.cantos;
    if (_pra == null) {
      _de = _pra = alvo;
      return;
    }
    if (_pra == alvo && _corPra == widget.cor) return;
    final (q, c) = (_agora, _cor);
    _de = q;
    _corDe = c;
    _pra = alvo;
    _corPra = widget.cor;
    if (Movimento.parado(context) || Movimento.trocandoTema) {
      _a.value = 1;
    } else {
      _a.animateWith(SpringSimulation(Molas.forma, 0, 1, 0, snapToEnd: true));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _muda();
  }

  @override
  void didUpdateWidget(FormaViva velho) {
    super.didUpdateWidget(velho);
    _muda();
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _a,
    builder: (_, filho) => Container(
      width: widget.largura,
      height: widget.altura,
      constraints: widget.minimo,
      padding: widget.padding,
      margin: widget.fora,
      alignment: widget.alinha,
      decoration: ShapeDecoration(
        color: _cor,
        shape: _agora.forma(widget.borda),
      ),
      child: filho,
    ),
    child: widget.child,
  );
}
