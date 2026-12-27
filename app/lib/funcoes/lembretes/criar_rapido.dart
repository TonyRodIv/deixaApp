import 'dart:math';
import 'dart:ui' show lerpDouble;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/pecas/rolagem_suave.dart';
import '../../base/cantos/cantos.dart';
import '../../base/frase/datas.dart';
import '../../base/janela.dart';
import '../../base/movimento.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/campo.dart';
import '../../base/pecas/noir.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/toque.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import 'campos.dart';
import 'confirmar.dart';
import 'detalhado.dart';
import 'escolhe_icone.dart';
import 'fotos_lembrete.dart';
import 'rascunho.dart';

/// Etapa 1: escreve a frase, o app marca o dia e a hora.
Future<void> abreCriarRapido(
  BuildContext context, {
  DateTime? dia,
  String frase = '',
  String? notaId,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  final subiu = ValueNotifier(0.0);
  return Navigator.of(context, rootNavigator: true).push(
    RotaDeixa<void>(
      Chegada.painelBaixo,
      (_) => CriarRapido(
        Rascunho(frase: frase, dia: dia, notaId: notaId),
        subiu: subiu,
      ),
      subiu: subiu,
    ),
  );
}

/// Etapas 1 e 2 num painel só. Puxar pra cima faz ele crescer com o dedo: a
/// frase fica no lugar, os atalhos somem e os campos aparecem.
class CriarRapido extends ConsumerStatefulWidget {
  const CriarRapido(this.r, {super.key, required this.subiu});
  final Rascunho r;
  final ValueNotifier<double> subiu;

  @override
  ConsumerState<CriarRapido> createState() => _CriarRapidoState();
}

class _CriarRapidoState extends ConsumerState<CriarRapido>
    with SingleTickerProviderStateMixin {
  late final _frase = ControleFrase(text: widget.r.frase)
    ..marcas = widget.r.leitura.marcas;
  final _foco = FocusNode();
  late final AnimationController _sobe = AnimationController(vsync: this)
    ..addListener(() => widget.subiu.value = _sobe.value);

  /// Quanto ainda dá pra crescer, em pontos: o painel anda junto com o dedo.
  double _curso = 400;

  /// O teclado que estava aberto quando começou a crescer. O espaço dele some
  /// aos poucos, senão o painel afunda no meio do caminho.
  double _teclado = 0;
  double _comecou = 0;
  bool _puxando = false;
  Campo? _campo;

  Rascunho get r => widget.r;

  @override
  void dispose() {
    _sobe.dispose();
    _frase.dispose();
    _foco.dispose();
    super.dispose();
  }

  void _digitou(String t) {
    setState(() {
      r.le(t);
      _frase.marcas = r.leitura.marcas;
    });
  }

  void _emenda(String t) {
    final novo = '${_frase.text.trimRight()} $t'.trimLeft();
    _frase.value = TextEditingValue(
      text: novo,
      selection: TextSelection.collapsed(offset: novo.length),
    );
    _digitou(novo);
  }

  void _revisa() {
    if (!r.podeSalvar) {
      _foco.requestFocus();
      return;
    }
    Navigator.of(context).pushReplacement(
      RotaDeixa<void>(
        Chegada.folha,
        (_) => QuadroNoir(child: TelaConfirmar(r)),
      ),
    );
  }

  void _expande([Campo? campo]) {
    setState(() => _campo = campo);
    _vai(1);
  }

  void _vai(double alvo, [double velocidade = 0]) {
    if (alvo == 1 && _sobe.value < 1) {
      _teclado = MediaQuery.viewInsetsOf(context).bottom;
      FocusManager.instance.primaryFocus?.unfocus();
    } else if (alvo == 0 && _sobe.value > 0) {
      // Recolhido é pra escrever: o teclado volta junto com a descida.
      _foco.requestFocus();
    }
    if (Movimento.parado(context)) {
      _sobe.value = alvo;
      return;
    }
    _sobe.animateWith(
      SpringSimulation(
        Molas.expandir,
        _sobe.value,
        alvo,
        -velocidade / _curso,
        snapToEnd: true,
      ),
    );
  }

  double get _altura => context.size?.height ?? 600;

  void _comeca() {
    _sobe.stop();
    _comecou = _sobe.value;
  }

  void _anda(double d) {
    final rota = RotaDeixa.de(context);
    if (rota == null) return;
    if (rota.aberta && (d < 0 || _sobe.value > 0)) {
      _sobe.value -= d / _curso;
    } else if (_comecou == 0) {
      rota.arrasta(d / _altura);
    }
  }

  /// Um puxão curto já basta: o painel vai pro lado que o dedo queria.
  void _larga(double v) {
    final rota = RotaDeixa.de(context);
    if (rota == null) return;
    if (_sobe.value == 0) {
      if (_comecou == 0) rota.solta(v / _altura);
      return;
    }
    // O dedo desceu um pouco antes de subir: a rota voltou ao lugar, mas ainda
    // conta como chegando, e o blur espera ela terminar.
    rota.assenta();
    // Recolher pede um gesto mais decidido: a lista também rola pra baixo.
    final cresce = v.abs() > (_comecou < .5 ? 150 : 900)
        ? v < 0
        : _comecou < .5
        ? _sobe.value > .08
        : _sobe.value > .75;
    _vai(cresce ? 1 : 0, v);
  }

  /// A lista rola primeiro. No começo dela, puxar pra baixo recolhe.
  bool _rolou(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    switch (n) {
      case OverscrollNotification(dragDetails: final _?):
        if (_puxando || n.overscroll < 0) {
          if (!_puxando) _comeca();
          _puxando = true;
          _anda(-n.overscroll);
        }
      case ScrollUpdateNotification(dragDetails: final _?) when _puxando:
        _anda(-(n.scrollDelta ?? 0));
      case ScrollEndNotification() when _puxando:
        _puxando = false;
        _larga(n.dragDetails?.primaryVelocity ?? 0);
      default:
    }
    return false;
  }

  /// O app responde ao que falta, em vez de reclamar.
  (String, VoidCallback?) get _resposta {
    final l = r.leitura;
    if (_frase.text.trim().isEmpty) {
      return ('Escreva como você fala. Ex.: Ligar pra Ana amanhã 9h', null);
    }
    if (l.passou) {
      return ('Hoje às ${l.horaTexto} já passou. Vou deixar pra amanhã.', null);
    }
    if (r.titulo.isEmpty) return ('Do que você quer lembrar?', null);
    if (r.temDia && r.temHora) {
      return (
        temMouse
            ? 'Dia e hora reconhecidos.'
            : 'Dia e hora reconhecidos. Puxe pra cima pra ver tudo.',
        null,
      );
    }
    if (l.vazia) {
      return (
        'Quando eu te lembro? Se não disser, '
            '${r.resumo[0].toLowerCase()}${r.resumo.substring(1)}.',
        null,
      );
    }
    return ('A que horas? Se não disser, às ${horaTexto(r.hora)}.', null);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    // Em tela grande, o painel solta das beiras e fica no meio.
    final solto = ehTablet(context);
    final tela = MediaQuery.sizeOf(context).height;
    final base = MediaQuery.viewPaddingOf(context).bottom;
    final aberto = MediaQuery.viewInsetsOf(context).bottom;
    final teto = tela - RotaDeixa.topoDoPainel(context) - (solto ? 24 : 0);
    final anima = RotaDeixa.de(context)?.animation ?? kAlwaysCompleteAnimation;
    final rapido = _rapido(context);
    final campos = CorpoLembrete(
      r,
      aberto: _campo,
      aoMudar: () => setState(() {}),
    );
    return AnimatedBuilder(
      animation: _sobe,
      builder: (context, _) {
        final t = _sobe.value.clamp(0.0, 1.0);
        final teclado = max(aberto, _teclado * (1 - t));
        // Aberto, a lista passa por trás do rodapé e vai até a beira.
        final fundo = solto ? 24.0 : max(teclado, base) + 16;
        // O que sobra pra frase, com o teclado aberto e a letra grande.
        final escala = MediaQuery.textScalerOf(context).scale(1);
        final sobra =
            teto -
            max(teclado, base) -
            lerpDouble(150 + (r.fotos.isEmpty ? 0 : 92), 260, t)! * escala;
        return AnnotatedRegion(
          value: SystemUiOverlayStyle.light,
          child: Stack(
            alignment: solto ? Alignment.center : Alignment.bottomCenter,
            children: [
              Veu(solto ? .45 : .45 * (1 - t)),
              _Chega(
                anima,
                solto: solto,
                embaixo: solto ? teclado : 0,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragStart: temMouse ? null : (_) => _comeca(),
                  onVerticalDragUpdate: temMouse
                      ? null
                      : (d) => _anda(d.primaryDelta!),
                  onVerticalDragEnd: temMouse
                      ? null
                      : (d) => _larga(d.primaryVelocity!),
                  child: Container(
                    width: solto ? 560 : double.infinity,
                    constraints: BoxConstraints(
                      maxHeight: solto ? teto - teclado : teto,
                    ),
                    clipBehavior: Clip.antiAlias,
                    decoration: ShapeDecoration(
                      color: c.surfaceCard,
                      shape: solto
                          ? Cantos.todos(
                              Cantos.raioPainel,
                            ).copyWith(side: BorderSide(color: c.borderSubtle))
                          : Cantos.painel,
                    ),
                    padding: EdgeInsets.only(
                      left: 24,
                      right: 24,
                      bottom: fundo * (1 - t),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (temMouse)
                          const SizedBox(height: 24)
                        else
                          Semantics(
                            button: true,
                            label: t < .5 ? 'Ver tudo' : 'Mostrar menos',
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => t < .5 ? _expande() : _vai(0),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 14),
                                child: Center(child: Alca()),
                              ),
                            ),
                          ),
                        _Abre(
                          t,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 2, bottom: 16),
                            child: CabecalhoPainel(
                              'Novo lembrete',
                              fim: Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 8,
                                children: [
                                  BotaoDoIcone(
                                    icone: r.icone,
                                    titulo: r.titulo,
                                    aoEscolher: (i) =>
                                        setState(() => r.icone = i),
                                  ),
                                  if (temMouse) _tamanho(false),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Container(
                                constraints: BoxConstraints(
                                  minHeight: 56 * t,
                                  maxHeight: max(56, sobra),
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16 * t,
                                  vertical: 14 * t,
                                ),
                                decoration: ShapeDecoration(
                                  color: c.surfaceContainer.withValues(
                                    alpha: t,
                                  ),
                                  shape: Cantos.todos(Raios.lg),
                                ),
                                child: SingleChildScrollView(
                                  child: CampoFrase(
                                    controle: _frase,
                                    foco: _foco,
                                    abreTeclado: true,
                                    dica: 'Ligar pra Ana amanhã 9h',
                                    estilo: Textos.campoPrincipal.copyWith(
                                      color: c.textPrimary,
                                      fontSize: lerpDouble(24, 20, t),
                                      height: 1.4,
                                    ),
                                    aoMudar: _digitou,
                                    aoEnviar: (_) => _revisa(),
                                  ),
                                ),
                              ),
                            ),
                            if (temMouse && t < 1)
                              ClipRect(
                                child: Align(
                                  alignment: Alignment.topRight,
                                  widthFactor: 1 - t,
                                  heightFactor: 1 - t,
                                  child: Opacity(
                                    opacity: (1 - t * 2).clamp(0, 1),
                                    child: Padding(
                                      padding: const EdgeInsets.only(left: 12),
                                      child: _tamanho(true),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        _Abre(1 - t, child: rapido),
                        if (t > 0)
                          Flexible(
                            child: LayoutBuilder(
                              builder: (_, lados) {
                                final cabe = lados.maxHeight;
                                if (t < .5) _curso = max(160, cabe);
                                return SizedBox(
                                  height: cabe * t,
                                  child: NotificationListener<ScrollNotification>(
                                    onNotification: _rolou,
                                    child: RolagemSuave(
                                      assentado: t,
                                      lista: (_, coberto) => ClipRect(
                                        child: OverflowBox(
                                          alignment: Alignment.topCenter,
                                          minHeight: cabe,
                                          maxHeight: cabe,
                                          child: Transform.translate(
                                            offset: Offset(0, 18 * (1 - t)),
                                            child: Opacity(
                                              opacity: ((t - .15) / .65).clamp(
                                                0,
                                                1,
                                              ),
                                              child: ListView(
                                                physics:
                                                    const ClampingScrollPhysics(),
                                                keyboardDismissBehavior:
                                                    ScrollViewKeyboardDismissBehavior
                                                        .onDrag,
                                                padding: EdgeInsets.only(
                                                  top: 16,
                                                  bottom: 12 + coberto,
                                                ),
                                                children: [campos],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      rodape: IgnorePointer(
                                        ignoring: t < .5,
                                        child: Transform.translate(
                                          offset: Offset(0, 24 * (1 - t)),
                                          child: Opacity(
                                            opacity: ((t - .25) / .55).clamp(
                                              0,
                                              1,
                                            ),
                                            child: Padding(
                                              padding: EdgeInsets.only(
                                                top: 12,
                                                bottom: fundo,
                                              ),
                                              child: RodapeLembrete(
                                                r,
                                                'Revisar lembrete',
                                                aoTocar: _revisaDoAlto,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _revisaDoAlto() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await revisaLembrete(context, r);
    // Voltou pra ajustar: a frase da revisão pode ter mudado.
    if (mounted) setState(() {});
  }

  /// Com mouse não dá pra puxar a alça: um botão abre e fecha o resto.
  Widget _tamanho(bool abre) => BotaoIcone(
    abre ? LucideIcons.maximize_2 : LucideIcons.minimize_2,
    rotulo: abre ? 'Ver tudo' : 'Mostrar menos',
    aoTocar: () => abre ? _expande() : _vai(0),
  );

  /// O que só existe no painel pequeno.
  Widget _rapido(BuildContext context) {
    final c = context.cores;
    final l = r.leitura;
    final atalhos = [
      if (_frase.text.trim().isNotEmpty && !l.passou) ...[
        if (l.dia == null) ...['hoje', 'amanhã'],
        if (l.hora == null) ...['às 9h', 'às 14h', 'às 18h'],
      ],
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Aparece(
          se: r.fotos.isNotEmpty,
          vao: 12,
          child: SizedBox(
            height: 80,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: r.fotos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 4),
              itemBuilder: (_, i) => FotoQueAjusta(
                r.fotos[i],
                largura: 104,
                altura: 80,
                forma: Cantos.todos(Raios.lg),
                aoTrocar: (n) => setState(() => r.trocaFoto(r.fotos[i], n)),
                aoTirar: () => setState(() => r.fotos.removeAt(i)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Semantics(
          liveRegion: true,
          child: Text(
            _resposta.$1,
            style: Textos.apoioTexto.copyWith(color: c.textSecondary),
          ),
        ),
        Aparece(
          se: atalhos.isNotEmpty,
          vao: 10,
          child: SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: atalhos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (_, i) => _Atalho(
                atalhos[i],
                hora: atalhos[i].startsWith('às'),
                aoTocar: () => _emenda(atalhos[i]),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Pilula(
                      icone: LucideIcons.repeat,
                      texto: r.repetir.isEmpty ? 'Repetir' : r.repetirNome,
                      aoTocar: () => _expande(Campo.repetir),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    // Vazio é curto e cabe inteiro: o resto fica pra Repetir.
                    // Com a letra grande não cabe, e os dois dividem.
                    flex:
                        r.local.isEmpty &&
                            MediaQuery.textScalerOf(context).scale(10) < 11
                        ? 0
                        : 1,
                    child: Pilula(
                      icone: LucideIcons.map_pin,
                      texto: r.local.isEmpty ? 'Local' : curto(r.local),
                      aoTocar: () => _expande(Campo.local),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Pilula(
                    icone: LucideIcons.image,
                    rotulo: 'Adicionar foto',
                    aoTocar: () async {
                      final f = await escolheFotos();
                      if (mounted) setState(() => r.fotos.addAll(f));
                      _foco.requestFocus();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            BotaoIcone(
              LucideIcons.arrow_right,
              rotulo: 'Revisar lembrete',
              largura: 64,
              fundo: c.accentPrimary,
              cor: c.accentOnPrimary,
              forma: const Quatro.todos(23),
              aoTocar: r.podeSalvar ? _revisa : null,
            ),
          ],
        ),
      ],
    );
  }
}

/// De baixo no celular. Solto, só um passo curto com fade.
class _Chega extends StatelessWidget {
  const _Chega(
    this.anima, {
    required this.solto,
    required this.embaixo,
    required this.child,
  });
  final Animation<double> anima;
  final bool solto;
  final double embaixo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final anda = SlideTransition(
      position: anima.drive(
        Tween(begin: Offset(0, solto ? .12 : 1), end: Offset.zero),
      ),
      child: solto ? child : SobraEmbaixo(child: child),
    );
    return solto
        ? Padding(
            padding: EdgeInsets.only(bottom: embaixo),
            child: FadeTransition(opacity: anima, child: anda),
          )
        : anda;
  }
}

/// Pedaço que abre e fecha junto com o painel. Fechado, sai da tela.
class _Abre extends StatelessWidget {
  const _Abre(this.quanto, {required this.child});
  final double quanto;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final q = quanto.clamp(0.0, 1.0);
    if (q <= 0) return const SizedBox.shrink();
    final suave = Curves.easeOutCubic.transform(q);
    return ClipRect(
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: suave,
        child: Opacity(
          opacity: ((q - .25) / .65).clamp(0, 1),
          child: child,
        ),
      ),
    );
  }
}

class _Atalho extends StatelessWidget {
  const _Atalho(this.texto, {required this.hora, required this.aoTocar});
  final String texto;
  final bool hora;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Toque(
    aoTocar: aoTocar,
    rotulo: texto,
    child: FormaViva(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      alinha: Alignment.center,
      cor: hora ? Paleta.orange200 : Paleta.blue200,
      cantos: const Quatro.todos(20),
      child: Text(
        texto,
        style: Textos.botaoRotulo.copyWith(
          color: hora ? Paleta.orange900 : Paleta.blue900,
        ),
      ),
    ),
  );
}
