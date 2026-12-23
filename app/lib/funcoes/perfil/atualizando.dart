import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../base/cantos/cantos.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/movimento.dart';
import '../../base/pecas/noir.dart';
import '../../base/tema/tema.dart';
import '../../dados/atualiza.dart';
import '../casa/abertura.dart';

/// Ocupa a tela enquanto o Android troca a versão. Quem abre e fecha é a
/// [Raiz], pela fase da atualização.
class TelaAtualizando extends ConsumerStatefulWidget {
  const TelaAtualizando({super.key});

  @override
  ConsumerState<TelaAtualizando> createState() => _TelaAtualizandoState();
}

class _TelaAtualizandoState extends ConsumerState<TelaAtualizando> {
  /// Coisas que muita gente não descobre sozinha.
  static const _dicas = [
    Destaque(
      'Escreva do seu jeito',
      '“Ligar pra Ana amanhã 9h” já vira um lembrete com dia e hora.',
      'lembrete',
    ),
    Destaque(
      'Segure uma nota na lista',
      'Dá pra fixar ou excluir sem precisar abrir.',
      'nota',
    ),
    Destaque(
      'Toque na contagem do Início',
      'A agenda mostra só o que falta hoje ou só os atrasados.',
      'agenda',
    ),
    Destaque(
      'Escolha o toque do lembrete',
      'Fica no Perfil, em Avisos, junto com a tela cheia.',
      'hora',
    ),
  ];

  late final AppLifecycleListener _vida;
  late final Timer _troca;
  int _dica = Random().nextInt(_dicas.length);

  /// O Android põe a pergunta dele por cima do app. Voltou, é porque a pessoa
  /// confirmou: a desistência fecha esta tela.
  bool _perguntou = false, _confirmou = false;

  @override
  void initState() {
    super.initState();
    _vida = AppLifecycleListener(
      onInactive: () => _perguntou = true,
      onResume: () {
        if (_perguntou && mounted) setState(() => _confirmou = true);
      },
    );
    _troca = Timer.periodic(const Duration(seconds: 6), (_) {
      setState(() {
        _dica = (_dica + 1) % _dicas.length;
        // Em alguns celulares o Android instala sem perguntar.
        if (!_perguntou) _confirmou = true;
      });
    });
  }

  @override
  void dispose() {
    _vida.dispose();
    _troca.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = ref.watch(atualizaProvider.select((a) => a.qual));
    final v = l?.versao;
    final novo = l?.destaque;
    final titulo = _confirmou
        ? 'Instalando atualização'
        : 'Preparando atualização';
    final apoio = Textos.corpoNota.copyWith(color: Paleta.neutral300);
    return PopScope(
      canPop: false,
      child: AnnotatedRegion(
        value: SystemUiOverlayStyle.light,
        child: FundoNoir(
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(32),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 380),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.asset(
                              Abertura.logo,
                              width: 176,
                              semanticsLabel: 'Deixa',
                            ),
                            const SizedBox(height: 48),
                            Semantics(
                              liveRegion: true,
                              child: AnimatedSwitcher(
                                duration: Movimento.tempo(context, Tempos.tela),
                                child: Text(
                                  titulo,
                                  key: ValueKey(titulo),
                                  textAlign: TextAlign.center,
                                  style: Textos.tituloPainel.copyWith(
                                    color: Paleta.neutral0,
                                  ),
                                ),
                              ),
                            ),
                            if (v != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Versão $v',
                                style: Textos.apoioTexto.copyWith(
                                  color: Paleta.neutral400,
                                ),
                              ),
                            ],
                            const SizedBox(height: 28),
                            const BarraSemFim(),
                            const SizedBox(height: 28),
                            Text(
                              'Leva poucos segundos. O app fecha sozinho, e aí é só '
                              'abrir de novo. Suas notas e lembretes continuam '
                              'aqui.',
                              textAlign: TextAlign.center,
                              style: apoio,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: AnimatedSwitcher(
                      duration: Movimento.tempo(context, Tempos.tela),
                      child: _Cartao(
                        novo ?? _dicas[_dica],
                        key: ValueKey(novo == null ? _dica : -1),
                        novo: novo != null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Uma novidade da versão que está chegando ou uma dica de uso.
class _Cartao extends StatelessWidget {
  const _Cartao(this.o, {super.key, required this.novo});
  final Destaque o;
  final bool novo;

  @override
  Widget build(BuildContext context) {
    final desenho = Center(
      child: IconeDuotone(
        Duotone.values.asNameMap()[o.icone] ?? Duotone.presente,
        tamanho: 36,
      ),
    );
    return Semantics(
      label: novo ? 'Novidade' : 'Dica',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: ShapeDecoration(
          color: Paleta.neutral800,
          shape: Cantos.todos(Raios.xxl),
        ),
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              clipBehavior: Clip.antiAlias,
              decoration: ShapeDecoration(
                color: Paleta.neutral700,
                shape: Cantos.todos(Raios.lg),
              ),
              child: o.foto == null
                  ? desenho
                  : Image.network(
                      o.foto!,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                      frameBuilder: (_, foto, quadro, _) =>
                          quadro == null ? desenho : foto,
                      errorBuilder: (_, _, _) => desenho,
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    o.titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Textos.itemTitulo.copyWith(color: Paleta.neutral0),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    o.texto,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Textos.apoioTexto.copyWith(
                      color: Paleta.neutral300,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// O Android não conta quanto falta, então a barra só mostra que está andando.
class BarraSemFim extends StatefulWidget {
  const BarraSemFim({super.key});

  @override
  State<BarraSemFim> createState() => _BarraSemFimState();
}

class _BarraSemFimState extends State<BarraSemFim>
    with SingleTickerProviderStateMixin {
  late final _a = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Movimento.parado(context)) {
      _a.value = .5;
    } else if (!_a.isAnimating) {
      _a.repeat();
    }
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(size: const Size(220, 6), painter: _Barra(_a)),
  );
}

class _Barra extends CustomPainter {
  _Barra(this.a) : super(repaint: a);
  final Animation<double> a;

  @override
  void paint(Canvas canvas, Size size) {
    final raio = Radius.circular(size.height / 2);
    final trilho = RRect.fromRectAndRadius(Offset.zero & size, raio);
    canvas
      ..drawRRect(trilho, Paint()..color = Paleta.neutral800)
      ..clipRRect(trilho);
    // A ponta sai na frente e o fim alcança: o pedaço cresce e encolhe.
    final ponta = Curves.easeOutCubic.transform((a.value / .8).clamp(0, 1));
    final fim = Curves.easeInOutCubic.transform(
      ((a.value - .15) / .85).clamp(0, 1),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(
        size.width * fim,
        0,
        size.width * ponta,
        size.height,
        raio,
      ),
      Paint()..color = Paleta.neutral0,
    );
  }

  @override
  bool shouldRepaint(_Barra o) => o.a != a;
}
