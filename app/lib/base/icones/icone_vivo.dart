import 'dart:math';

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import '../movimento.dart';
import '../tema/tema.dart';
import 'icone_duotone.dart';

/// Como uma camada se mexe depois que o ícone entra.
enum Gesto {
  /// Vai e volta em torno do pivô, perdendo força.
  balanca,

  /// Uma volta em torno do pivô.
  gira,

  /// Cresce e volta.
  pulsa,

  /// Duas batidas seguidas.
  bate,

  /// Sobe e cai no lugar.
  pula,

  /// O traço se desenha de novo. Só serve pra traço.
  risca,

  /// A forma cheia se estica pra direita, a partir do pivô.
  estica,

  /// Cresce em altura, a partir do pivô.
  nasce,

  /// Vira de lado, como moeda ou página.
  vira,

  /// Levanta de um lado só, com o pivô de dobradiça.
  abre,

  /// Anda um pouco e volta. O pivô diz pra onde.
  empurra,

  /// Apaga e acende duas vezes.
  pisca,

  /// Sai por cima e volta por baixo.
  decola,

  /// Entra pela esquerda e freia.
  chega,
}

/// A camada no desenho. Decide a opacidade e a ordem de entrada.
enum Alvo { tudo, detalhe, apoio }

/// Um movimento de uma ou mais camadas, num trecho do tempo.
class Passo {
  const Passo(
    this.camadas,
    this.gesto, {
    this.pivo,
    this.de = 0,
    this.ate = 1,
    this.forca = 1,
  });

  /// Posição no SVG, de baixo pra cima. Vazio é o ícone todo.
  final List<int> camadas;
  final Gesto gesto;

  /// Sem pivô, vale o meio da camada.
  final Offset? pivo;
  final double de, ate, forca;
}

/// O movimento de cada ícone, por camada. O que vem antes carrega o que vem
/// depois. O site lê esta lista: veja `site/fonte/duotone.py`.
List<Passo> gestoDe(Duotone i) => switch (i) {
  Duotone.agenda => const [
    Passo([2, 3], Gesto.pula, ate: .5),
    Passo([4], Gesto.pulsa, de: .25, ate: .65, forca: 3),
    Passo([5], Gesto.pulsa, de: .35, ate: .75, forca: 3),
    Passo([6], Gesto.pulsa, de: .45, ate: .85, forca: 3),
    Passo([7], Gesto.pulsa, de: .55, ate: .95, forca: 3),
    Passo([8], Gesto.pulsa, de: .65, forca: 3),
  ],
  Duotone.aviso => const [
    Passo([], Gesto.balanca, pivo: Offset(12, 20), ate: .7, forca: .5),
    Passo([1, 2], Gesto.bate, pivo: Offset(12, 13), de: .2),
  ],
  Duotone.email => const [
    Passo([], Gesto.pula, ate: .6),
    Passo([1], Gesto.risca, de: .2, ate: .8),
  ],
  Duotone.feito => const [
    Passo([0], Gesto.pulsa, ate: .6, forca: .5),
    Passo([1], Gesto.risca, de: .1, ate: .7),
  ],
  Duotone.nuvem => const [
    Passo([], Gesto.empurra, pivo: Offset(24, 12), ate: .7),
    Passo([1], Gesto.risca, de: .25),
  ],
  Duotone.repetir => const [
    Passo([1, 2], Gesto.gira, pivo: Offset(12, 12), ate: .8),
  ],
  Duotone.agua => const [
    Passo([], Gesto.pula, ate: .65),
    Passo([1], Gesto.risca, de: .3),
  ],
  Duotone.alarme => const [
    Passo([], Gesto.balanca, pivo: Offset(12, 21), ate: .85, forca: .5),
    Passo([1, 2], Gesto.pula, ate: .5, forca: .5),
    Passo([3], Gesto.pulsa, pivo: Offset(12, 13.2), de: .45, forca: 1.2),
  ],
  Duotone.aniversario => const [
    Passo([3], Gesto.balanca, pivo: Offset(12, 6.6), ate: .8, forca: 1.2),
    Passo([3], Gesto.pulsa, pivo: Offset(12, 6.6), de: .3, forca: 1.8),
    Passo([1], Gesto.risca, ate: .6),
  ],
  Duotone.banho => const [
    Passo([1], Gesto.pula, ate: .75, forca: 1.2),
    Passo([1], Gesto.pulsa, de: .3),
  ],
  Duotone.bar => const [
    Passo([], Gesto.balanca, pivo: Offset(12, 20.4), ate: .85, forca: .6),
    Passo([0, 1], Gesto.balanca, pivo: Offset(12, 13.4), de: .1, forca: .35),
  ],
  Duotone.bebe => const [
    Passo([], Gesto.balanca, pivo: Offset(12, 21), ate: .85, forca: .8),
    Passo([1], Gesto.pulsa, pivo: Offset(12, 6.6), de: .45),
    Passo([3], Gesto.risca, de: .2, ate: .9),
  ],
  Duotone.bicicleta => const [
    Passo([], Gesto.chega, ate: .8),
    Passo([4], Gesto.pula, de: .65, forca: .4),
  ],
  Duotone.bola => const [
    Passo([], Gesto.pula, ate: .6),
    Passo([1, 2], Gesto.gira, pivo: Offset(12, 12)),
  ],
  Duotone.cabelo => const [
    Passo([0, 2], Gesto.balanca, pivo: Offset(12, 13.9), forca: .6),
    Passo([1, 3], Gesto.balanca, pivo: Offset(12, 13.9), forca: -.6),
  ],
  Duotone.cafe => const [
    Passo([1], Gesto.risca, ate: .7),
    Passo([1], Gesto.empurra, pivo: Offset(0, -1), de: .3),
  ],
  Duotone.carro => const [
    Passo([], Gesto.chega, ate: .7),
    Passo([0, 2, 3], Gesto.empurra, pivo: Offset(0, -.7), de: .65),
    Passo([3], Gesto.pisca, de: .55),
  ],
  Duotone.casa => const [
    Passo([1], Gesto.pula, ate: .6, forca: .8),
    Passo([2], Gesto.nasce, pivo: Offset(12, 20.8), de: .25, ate: .9),
  ],
  Duotone.chave => const [
    Passo([], Gesto.balanca, pivo: Offset(8.1, 15)),
    Passo([1], Gesto.pulsa, de: .4, forca: 1.4),
  ],
  Duotone.checklist => const [
    Passo([1], Gesto.risca, ate: .45),
    Passo([2], Gesto.risca, de: .3, ate: .6),
    Passo([3], Gesto.risca, de: .5),
  ],
  Duotone.chuva => const [
    Passo([0], Gesto.empurra, pivo: Offset(.9, 0)),
    Passo([2], Gesto.risca, de: .1, ate: .6),
    Passo([1], Gesto.risca, de: .35),
  ],
  Duotone.comida => const [
    Passo([0, 1, 2], Gesto.abre, pivo: Offset(20.2, 16.2), ate: .75),
    Passo([2], Gesto.pula, de: .6, forca: .5),
  ],
  Duotone.compras => const [
    Passo([], Gesto.balanca, pivo: Offset(12, 3), ate: .9, forca: .7),
    Passo([1], Gesto.risca, de: .2, ate: .8),
  ],
  Duotone.computador => const [
    Passo([0, 1], Gesto.nasce, pivo: Offset(12, 16.4), ate: .55),
    Passo([1], Gesto.risca, de: .35),
  ],
  Duotone.conserto => const [
    Passo([], Gesto.abre, pivo: Offset(4.4, 19.8), ate: .45, forca: -1),
    Passo(
      [],
      Gesto.abre,
      pivo: Offset(4.4, 19.8),
      de: .45,
      ate: .9,
      forca: -.7,
    ),
  ],
  Duotone.dinheiro => const [
    Passo([2], Gesto.vira, ate: .85),
    Passo([1], Gesto.pulsa, pivo: Offset(12, 12), de: .4, forca: .7),
  ],
  Duotone.documento => const [
    Passo([1], Gesto.risca, ate: .5),
    Passo([2], Gesto.risca, de: .35),
  ],
  Duotone.encomenda => const [
    Passo([], Gesto.pula, ate: .6),
    Passo([2], Gesto.nasce, pivo: Offset(12, 3), de: .35),
  ],
  Duotone.energia => const [
    Passo([1], Gesto.bate, ate: .8, forca: 1.3),
    Passo([1], Gesto.pisca, ate: .6),
    Passo([0], Gesto.pulsa, de: .3, forca: .4),
  ],
  Duotone.estudo => const [
    Passo([0, 2], Gesto.balanca, pivo: Offset(12, 14), ate: .8, forca: .25),
    Passo([2], Gesto.balanca, pivo: Offset(20.4, 11), de: .15, forca: 2.2),
  ],
  Duotone.fe => const [
    Passo([1], Gesto.pulsa, pivo: Offset(12, 8.6), ate: .7),
    Passo([2], Gesto.pulsa, pivo: Offset(12, 21), de: .3, forca: 1.2),
  ],
  Duotone.feedback => const [
    Passo([], Gesto.pulsa, pivo: Offset(5, 20), ate: .5, forca: .5),
    Passo([1], Gesto.estica, pivo: Offset(7.5, 8.3), de: .05, ate: .6),
    Passo([2], Gesto.estica, pivo: Offset(7.5, 11.8), de: .35, ate: .95),
  ],
  Duotone.filme => const [
    Passo([1, 2], Gesto.abre, pivo: Offset(3, 8.6), ate: .6, forca: -1),
    Passo([3], Gesto.pulsa, de: .5, forca: 1.6),
  ],
  Duotone.foto => const [
    Passo([2], Gesto.pulsa, ate: .6, forca: 1.4),
    Passo([1], Gesto.pulsa, de: .35, forca: 4),
    Passo([1], Gesto.pisca, de: .35),
  ],
  Duotone.geral => const [
    Passo([2], Gesto.balanca, pivo: Offset(10.6, 5.6), ate: .85),
    Passo([3], Gesto.balanca, pivo: Offset(10.6, 5.6), de: .1, forca: .7),
  ],
  Duotone.horainicio => const [
    Passo([2], Gesto.gira, pivo: Offset(12, 12), ate: .85),
  ],
  Duotone.horafim => const [
    Passo([2], Gesto.gira, pivo: Offset(12, 12), ate: .85),
  ],
  Duotone.diainicio => const [
    Passo([2, 3], Gesto.pula, ate: .5),
    Passo([5], Gesto.pulsa, de: .3),
  ],
  Duotone.diafim => const [
    Passo([2, 3], Gesto.pula, ate: .5),
    Passo([5], Gesto.pulsa, de: .3),
  ],
  Duotone.hora => const [
    Passo([1], Gesto.gira, pivo: Offset(12, 12), ate: .85),
    Passo([0], Gesto.pulsa, de: .55, forca: .3),
  ],
  Duotone.ideias => const [
    Passo([1], Gesto.risca, ate: .5),
    Passo([0], Gesto.pulsa, pivo: Offset(12, 16.4), de: .2, ate: .9, forca: .5),
    Passo([1], Gesto.pulsa, de: .5, forca: 1.2),
  ],
  Duotone.internet => const [
    Passo([3], Gesto.pisca, ate: .45),
    Passo([1], Gesto.risca, de: .2, ate: .6),
    Passo([2], Gesto.risca, de: .4),
  ],
  Duotone.jogo => const [
    Passo([], Gesto.balanca, forca: .6),
    Passo([1], Gesto.pulsa, ate: .45, forca: 1.6),
    Passo([2], Gesto.pulsa, de: .35, ate: .9, forca: 1.6),
  ],
  Duotone.leitura => const [
    Passo([1, 3], Gesto.vira, pivo: Offset(12, 12), ate: .65, forca: .5),
    Passo([3], Gesto.risca, de: .5),
  ],
  Duotone.lembrete => const [
    Passo([0, 1], Gesto.balanca, pivo: Offset(12, 3), ate: .85),
    Passo([2], Gesto.balanca, pivo: Offset(12, 3), de: .1, forca: 1.3),
  ],
  Duotone.limpeza => const [
    Passo([], Gesto.balanca, pivo: Offset(12, 3), ate: .9, forca: .8),
    Passo([0, 1], Gesto.balanca, pivo: Offset(12, 14.4), de: .1, forca: .35),
  ],
  Duotone.lixo => const [
    Passo([2], Gesto.abre, pivo: Offset(19.5, 6.6), ate: .65),
    Passo([1], Gesto.risca, de: .35),
  ],
  Duotone.local => const [
    Passo([], Gesto.pula, ate: .6, forca: 1.4),
    Passo([1], Gesto.pulsa, de: .45, forca: 1.6),
  ],
  Duotone.manha => const [
    Passo([1], Gesto.gira, pivo: Offset(12, 12), forca: .5),
    Passo([0], Gesto.pulsa, de: .25, forca: .7),
  ],
  Duotone.musica => const [
    Passo([], Gesto.balanca, forca: .6),
    Passo([0], Gesto.pulsa, ate: .5),
    Passo([1], Gesto.pulsa, de: .3, ate: .8),
  ],
  Duotone.noite => const [
    Passo([0], Gesto.balanca, pivo: Offset(12, 12), forca: .45),
    Passo([1], Gesto.gira, de: .1, ate: .9, forca: .25),
    Passo([1], Gesto.pulsa, de: .1, forca: 2.4),
  ],
  Duotone.nota => const [
    Passo([1], Gesto.risca, ate: .5),
    Passo([2], Gesto.risca, de: .35),
  ],
  Duotone.onibus => const [
    Passo([], Gesto.chega, ate: .7),
    Passo([0, 1], Gesto.empurra, pivo: Offset(0, -.6), de: .65),
    Passo([1], Gesto.pisca, de: .55),
  ],
  Duotone.pessoal => const [
    Passo([1], Gesto.pula, ate: .8),
    Passo([0], Gesto.nasce, pivo: Offset(12, 21), de: .1, ate: .9, forca: .3),
  ],
  Duotone.pet => const [
    Passo([1], Gesto.pula, ate: .5, forca: .7),
    Passo([2], Gesto.pula, de: .12, ate: .62, forca: .7),
    Passo([3], Gesto.pula, de: .24, ate: .74, forca: .7),
    Passo([4], Gesto.pula, de: .36, ate: .86, forca: .7),
    Passo([0], Gesto.pulsa, de: .4, forca: .5),
  ],
  Duotone.planta => const [
    Passo([1, 2], Gesto.nasce, pivo: Offset(12, 14), ate: .5),
    Passo([1], Gesto.balanca, pivo: Offset(12, 12), de: .2, forca: .8),
    Passo(
      [2],
      Gesto.balanca,
      pivo: Offset(12, 12),
      de: .1,
      ate: .95,
      forca: -.8,
    ),
  ],
  Duotone.praia => const [
    Passo([0, 1, 2], Gesto.balanca, pivo: Offset(8.9, 20), forca: .5),
    Passo([3], Gesto.risca, ate: .6),
  ],
  Duotone.presente => const [
    Passo([], Gesto.pula, ate: .55, forca: .8),
    Passo([3], Gesto.pulsa, pivo: Offset(12, 7), de: .2, ate: .8, forca: 1.2),
    Passo([3], Gesto.balanca, pivo: Offset(12, 7), de: .35, forca: .7),
  ],
  Duotone.projetos => const [
    Passo([], Gesto.pula, ate: .6, forca: .8),
    Passo([1], Gesto.empurra, pivo: Offset(0, -1), de: .15, ate: .7),
    Passo([3], Gesto.pulsa, de: .5, forca: 1.6),
  ],
  Duotone.referencias => const [
    Passo([0], Gesto.nasce, pivo: Offset(12, 2.4), ate: .55, forca: .5),
    Passo([1], Gesto.risca, de: .1, ate: .6),
    Passo([2], Gesto.risca, de: .4),
  ],
  Duotone.remedio => const [
    Passo([1], Gesto.empurra, pivo: Offset(1.3, -1.3), ate: .6),
    Passo([0, 2], Gesto.empurra, pivo: Offset(-.6, .6), ate: .6),
    Passo([], Gesto.balanca, de: .5, forca: .5),
  ],
  Duotone.reuniao => const [
    Passo([3], Gesto.pula, ate: .55),
    Passo([2], Gesto.pula, de: .25, ate: .8, forca: .8),
  ],
  Duotone.roupa => const [
    Passo([], Gesto.balanca, pivo: Offset(12, 3), ate: .9, forca: .8),
    Passo([0, 1], Gesto.balanca, pivo: Offset(12, 4), de: .12, forca: .25),
  ],
  Duotone.saude => const [
    Passo([], Gesto.bate, ate: .8),
    Passo([1], Gesto.risca, de: .1, ate: .9),
  ],
  Duotone.sono => const [
    Passo([0, 1], Gesto.pulsa, pivo: Offset(12, 16), forca: .5),
    Passo([1], Gesto.pulsa, pivo: Offset(8, 12), de: .3, forca: .6),
  ],
  Duotone.tarde => const [
    Passo([0], Gesto.empurra, pivo: Offset(0, -1.6), ate: .8),
    Passo([1], Gesto.risca, de: .2, ate: .75),
    Passo([2], Gesto.risca, de: .4),
  ],
  Duotone.telefone => const [
    Passo([0], Gesto.balanca, pivo: Offset(8, 16), ate: .8, forca: .6),
    Passo([1], Gesto.risca, de: .1, ate: .5),
    Passo([2], Gesto.risca, de: .3, ate: .85),
  ],
  Duotone.treino => const [
    Passo([], Gesto.empurra, pivo: Offset(0, -2.4), ate: .75),
    Passo([], Gesto.balanca, de: .35, forca: .3),
    Passo([0, 1], Gesto.pulsa, de: .65, forca: .4),
  ],
  Duotone.natal => const [
    Passo([], Gesto.balanca, pivo: Offset(12, 21.4), ate: .8, forca: .5),
    Passo([2], Gesto.risca, ate: .6),
    Passo([3], Gesto.pulsa, de: .45, forca: 2.4),
  ],
  Duotone.anonovo => const [
    Passo([2], Gesto.risca, ate: .5),
    Passo([0], Gesto.pulsa, de: .3, ate: .8, forca: 2),
    Passo([1], Gesto.pulsa, pivo: Offset(12, 8.8), de: .4, forca: 2),
  ],
  Duotone.carnaval => const [
    Passo([], Gesto.balanca, pivo: Offset(12, 14), ate: .85, forca: .7),
    Passo([1], Gesto.pulsa, pivo: Offset(12, 9.4), de: .3, forca: 2),
  ],
  Duotone.pascoa => const [
    Passo([], Gesto.balanca, pivo: Offset(12, 21.2), ate: .85),
    Passo([2], Gesto.risca, de: .1, ate: .75),
  ],
  Duotone.saojoao => const [
    Passo([0], Gesto.nasce, pivo: Offset(12, 17.4), ate: .55, forca: .6),
    Passo([2], Gesto.pulsa, pivo: Offset(12, 16), de: .25, forca: 2),
  ],
  Duotone.brasil => const [
    Passo([], Gesto.balanca, pivo: Offset(3, 12), ate: .85, forca: .4),
    Passo([2], Gesto.pulsa, de: .35, forca: 1.6),
  ],
  Duotone.coracao => const [Passo([], Gesto.bate)],
  Duotone.vela => const [
    Passo([1], Gesto.balanca, pivo: Offset(12, 9.2), ate: .85, forca: 1.2),
    Passo([1], Gesto.pulsa, pivo: Offset(12, 9.2), de: .3, forca: 1.6),
  ],
  Duotone.pipa => const [
    Passo([], Gesto.balanca, pivo: Offset(12, 21), ate: .85, forca: .7),
    Passo([2], Gesto.risca, ate: .6),
  ],
  Duotone.viagem => const [
    Passo([], Gesto.decola, ate: .85),
    Passo([], Gesto.balanca, de: .7, forca: .3),
  ],
};

/// Duotone que entra por camada e faz o gesto dele, uma vez só. Fica em
/// estado vazio, no lembrete recém-criado e nas opções do primeiro uso.
class IconeVivo extends StatefulWidget {
  const IconeVivo(
    this.icone, {
    super.key,
    this.tamanho = 24,
    this.espera = Duration.zero,
    this.entra = true,
    this.vez,
    this.cor,
    this.calmo = false,
  });

  /// Gesto menor e um pouco mais lento, pro que se mexe sem ninguém tocar.
  final bool calmo;

  /// Uma cor só nas duas camadas, como no [IconeDuotone].
  final Color? cor;

  final Duotone icone;
  final double tamanho;

  /// Espera a tela chegar antes de começar.
  final Duration espera;

  /// Falso: já aparece montado e só faz o gesto.
  final bool entra;

  /// Mudou e não é nulo: repete o gesto.
  final Object? vez;

  @override
  State<IconeVivo> createState() => _IconeVivoState();
}

class _IconeVivoState extends State<IconeVivo>
    with SingleTickerProviderStateMixin {
  static const _entrada = .3;
  late final _a = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.calmo ? 1570 : 1400),
  );
  bool _comecou = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_comecou) return;
    _comecou = true;
    if (Movimento.reduzido(context)) {
      _a.value = 1;
    } else if (widget.entra) {
      _toca(0);
    } else {
      _a.value = widget.vez == null ? 1 : _entrada;
      if (widget.vez != null) _toca(_entrada);
    }
  }

  Future<void> _toca(double de) async {
    if (widget.espera > Duration.zero && de == 0) {
      await Future<void>.delayed(widget.espera);
    }
    if (mounted) _a.forward(from: de).ignore();
  }

  @override
  void didUpdateWidget(IconeVivo velho) {
    super.didUpdateWidget(velho);
    if (Movimento.reduzido(context)) return;
    if (velho.icone != widget.icone) {
      _toca(0);
    } else if (widget.vez != null && velho.vez != widget.vez) {
      _toca(_entrada);
    }
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.square(widget.tamanho),
        painter: _Pintor(
          widget.icone,
          context.cores,
          _a,
          _entrada,
          widget.cor,
          widget.calmo,
        ),
      ),
    ),
  );
}

/// Avisa os ícones de baixo que o app terminou de abrir.
class AoAbrir extends InheritedWidget {
  const AoAbrir({super.key, required this.chegada, required super.child});
  final Animation<double> chegada;

  @override
  bool updateShouldNotify(AoAbrir velho) => velho.chegada != chegada;
}

/// Ícone parado que faz o gesto uma vez, quando a abertura do app termina. Quem
/// aparece depois disso já nasce quieto.
class IconeQueAcorda extends StatefulWidget {
  const IconeQueAcorda(this.icone, {super.key, this.tamanho = 24, this.cor});
  final Duotone icone;
  final double tamanho;
  final Color? cor;

  @override
  State<IconeQueAcorda> createState() => _IconeQueAcordaState();
}

class _IconeQueAcordaState extends State<IconeQueAcorda> {
  Animation<double>? _chegada;
  bool _acordou = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final a = context.dependOnInheritedWidgetOfExactType<AoAbrir>()?.chegada;
    if (a == _chegada) return;
    _chegada?.removeStatusListener(_mudou);
    _chegada = a?..addStatusListener(_mudou);
  }

  void _mudou(AnimationStatus s) {
    if (s.isCompleted && mounted) setState(() => _acordou = true);
  }

  @override
  void dispose() {
    _chegada?.removeStatusListener(_mudou);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IconeVivo(
    widget.icone,
    tamanho: widget.tamanho,
    cor: widget.cor,
    entra: false,
    calmo: true,
    vez: _acordou ? true : null,
  );
}

/// Uma camada do SVG, pronta pra pintar.
class CamadaDoIcone {
  CamadaDoIcone(
    this.caminho,
    this.traco,
    this.alvo,
    this.opacidade, {
    this.segunda = false,
  });

  /// Pinta com a segunda cor do ícone.
  final bool segunda;
  final Path caminho;

  /// Zero é forma cheia.
  final double traco;
  final Alvo alvo;

  /// Nulo segue o token da camada.
  final double? opacidade;

  late final Offset centro = caminho.getBounds().center;

  bool get eBase => alvo == Alvo.tudo;

  static final _guardadas = <Duotone, List<CamadaDoIcone>>{};
  static List<CamadaDoIcone> de(Duotone i) => _guardadas[i] ??= _le(i.svg);

  static List<CamadaDoIcone> _le(String svg) {
    String? pega(String tag, String nome) =>
        RegExp(' $nome="([^"]*)"').firstMatch(tag)?[1];
    final l = <CamadaDoIcone>[];
    for (final m in RegExp('<path [^>]*>').allMatches(svg)) {
      final tag = m[0]!;
      final op = pega(tag, 'opacity');
      final fixa = double.tryParse(op ?? '');
      l.add(
        CamadaDoIcone(
          caminhoDe(pega(tag, 'd')!),
          double.parse(pega(tag, 'stroke-width') ?? '0'),
          op == '{base}' || (fixa != null && l.isEmpty)
              ? Alvo.tudo
              : op == '{apoio}'
              ? Alvo.apoio
              : Alvo.detalhe,
          op == null ? 1 : fixa,
          segunda: tag.contains('{cor2}'),
        ),
      );
    }
    return l;
  }

  /// Só o que o Figma exporta: M, L, H, V, C e Z em coordenada absoluta.
  static Path caminhoDe(String d) {
    final p = Path();
    var x = 0.0, y = 0.0;
    for (final m in RegExp('([A-Za-z])([^A-Za-z]*)').allMatches(d)) {
      final n = [
        for (final v in RegExp(r'-?\d*\.?\d+').allMatches(m[2]!))
          double.parse(v[0]!),
      ];
      switch (m[1]) {
        case 'M':
          p.moveTo(x = n[0], y = n[1]);
        case 'L':
          for (var i = 0; i < n.length; i += 2) {
            p.lineTo(x = n[i], y = n[i + 1]);
          }
        case 'H':
          p.lineTo(x = n.last, y);
        case 'V':
          p.lineTo(x, y = n.last);
        case 'C':
          for (var i = 0; i < n.length; i += 6) {
            p.cubicTo(
              n[i],
              n[i + 1],
              n[i + 2],
              n[i + 3],
              x = n[i + 4],
              y = n[i + 5],
            );
          }
        case 'Z':
          p.close();
        case final outro:
          throw FormatException('Comando $outro no ícone.');
      }
    }
    return p;
  }
}

/// O ícone montado, sem movimento. [cor] pinta tudo de uma cor só.
class PintorParado extends CustomPainter {
  const PintorParado(this.icone, this.cores, this.cor);
  final Duotone icone;
  final Cores cores;
  final Color? cor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    for (final c in CamadaDoIcone.de(icone)) {
      final op =
          c.opacidade ??
          (c.eBase ? cores.opacidadeBase : cores.opacidadeApoio).toDouble();
      final base =
          cor ?? (c.segunda ? icone.cor2 ?? icone.cor : icone.cor)(cores);
      final tinta = Paint()..color = base.withValues(alpha: base.a * op);
      if (c.traco > 0) {
        tinta
          ..style = PaintingStyle.stroke
          ..strokeWidth = c.traco
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
      }
      canvas.drawPath(c.caminho, tinta);
    }
  }

  @override
  bool shouldRepaint(PintorParado o) =>
      o.icone != icone || o.cores != cores || o.cor != cor;
}

class _Pintor extends CustomPainter {
  _Pintor(this.icone, this.cores, this.a, this.entrada, this.cor, this.calmo)
    : super(repaint: a);
  final Color? cor;
  final bool calmo;
  final Duotone icone;
  final Cores cores;
  final Animation<double> a;
  final double entrada;

  static final _mola = SpringSimulation(Molas.forma, 0, 1, 0);

  /// Quanto da entrada já passou pra uma camada que começa em [atraso].
  double _entra(double atraso) =>
      a.isCompleted ? 1 : _mola.x(max(0, a.value * 1.4 - atraso)).clamp(0, 1.2);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final passos = gestoDe(icone);
    final g = a.isCompleted
        ? 1.0
        : ((a.value - entrada) / (1 - entrada)).clamp(0.0, 1.0);
    final camadas = CamadaDoIcone.de(icone);

    for (final (n, c) in camadas.indexed) {
      final e = _entra(
        c.eBase
            ? 0
            : c.alvo == Alvo.apoio
            ? .06
            : .12,
      );
      if (e <= 0) continue;
      var risco = 1.0, brilho = 1.0;
      canvas.save();
      for (final p in passos) {
        if (p.camadas.isNotEmpty && !p.camadas.contains(n)) continue;
        final t = ((g - p.de) / (p.ate - p.de)).clamp(0.0, 1.0);
        switch (p.gesto) {
          case Gesto.risca:
            // Antes da vez dela, a linha espera apagada.
            if (g > 0) risco = Curves.easeInOutCubic.transform(t);
          case Gesto.pisca:
            brilho = 1 - .7 * sin(2 * pi * t).abs();
          default:
            final pivo =
                p.pivo ?? (p.camadas.isEmpty ? const Offset(12, 12) : c.centro);
            _mexe(
              canvas,
              p.gesto,
              pivo,
              t,
              p.forca,
              comecou: g > 0,
              calmo: calmo,
            );
        }
      }
      if (risco <= 0) {
        canvas.restore();
        continue;
      }
      if (c.traco > 0) {
        risco = min(risco, e.clamp(0, 1));
      } else if (e != 1) {
        final centro = c.centro;
        final z = c.eBase ? .84 + .16 * e : .5 + .5 * e;
        canvas
          ..translate(centro.dx, centro.dy)
          ..scale(z)
          ..translate(-centro.dx, -centro.dy);
      }
      final op =
          c.opacidade ??
          (c.eBase ? cores.opacidadeBase : cores.opacidadeApoio).toDouble();
      final tinta = Paint()
        ..color =
            (cor != null
                    ? (_) => cor!
                    : c.segunda
                    ? icone.cor2 ?? icone.cor
                    : icone.cor)(cores)
                .withValues(alpha: op * brilho * min(1, e * 1.5));
      if (c.traco > 0) {
        tinta
          ..style = PaintingStyle.stroke
          ..strokeWidth = c.traco
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
      }
      canvas
        ..drawPath(risco < 1 ? _ate(c.caminho, risco) : c.caminho, tinta)
        ..restore();
    }
  }

  static Path _ate(Path p, double t) {
    final r = Path();
    for (final m in p.computeMetrics()) {
      r.addPath(m.extractPath(0, m.length * t), Offset.zero);
    }
    return r;
  }

  static void _mexe(
    Canvas canvas,
    Gesto g,
    Offset p,
    double t,
    double f, {
    required bool comecou,
    required bool calmo,
  }) {
    // Estes dois partem de fora do lugar: esperam a vez já recolhidos.
    final recolhe = g == Gesto.estica || g == Gesto.nasce;
    if (t >= 1 || !comecou || (t <= 0 && !recolhe)) return;
    void escala(double x, [double? y]) => canvas
      ..translate(p.dx, p.dy)
      ..scale(x, y ?? x)
      ..translate(-p.dx, -p.dy);
    void roda(double r) => canvas
      ..translate(p.dx, p.dy)
      ..rotate(r)
      ..translate(-p.dx, -p.dy);

    switch (g) {
      case Gesto.balanca:
        // Calmo, sai do lugar aos poucos e balança três vezes, não cinco.
        roda(
          calmo
              ? .2 * f * sin(t * pi * 3) * sin(pi * sqrt(t)) * (1 - t * .5)
              : .26 * f * sin(t * pi * 5) * pow(1 - t, 1.6),
        );
      case Gesto.gira:
        final curva = calmo ? Curves.easeInOutSine : Curves.easeInOutCubic;
        roda(2 * pi * f * curva.transform(t));
      case Gesto.pulsa:
        escala(1 + (calmo ? .08 : .16) * f * sin(pi * t));
      case Gesto.bate:
        escala(1 + .14 * f * pow(sin(2 * pi * t), 2) * (1 - t * .5));
      case Gesto.pula:
        // Sobe, cai e dá um quique baixo.
        canvas.translate(
          0,
          f *
              (t < .62
                  ? -2.6 * sin(pi * t / .62)
                  : -.7 * sin(pi * (t - .62) / .38)),
        );
      case Gesto.estica:
        escala(max(.001, Curves.easeInOutCubic.transform(t)), 1);
      case Gesto.nasce:
        escala(1, 1 - .45 * f * (1 - Curves.easeOutBack.transform(t)));
      case Gesto.vira:
        final x = cos(2 * pi * f * Curves.easeInOutCubic.transform(t)).abs();
        escala(max(.001, x), 1);
      case Gesto.abre:
        roda(.36 * f * sin(pi * t));
      case Gesto.empurra:
        canvas.translate(p.dx * f * sin(pi * t), p.dy * f * sin(pi * t));
      case Gesto.decola:
        final x = t < .5
            ? 26 * Curves.easeInCubic.transform(t * 2)
            : -26 * (1 - Curves.easeOutCubic.transform(t * 2 - 1));
        canvas
          ..clipRect(const Rect.fromLTWH(0, 0, 24, 24))
          ..translate(x, -x);
      case Gesto.chega:
        canvas
          ..clipRect(const Rect.fromLTWH(0, 0, 24, 24))
          ..translate(-24 * (1 - Curves.easeOutBack.transform(t)), 0);
      case Gesto.risca || Gesto.pisca:
    }
  }

  @override
  bool shouldRepaint(_Pintor o) =>
      o.icone != icone || o.cores != cores || o.cor != cor;
}
