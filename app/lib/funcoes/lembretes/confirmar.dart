import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/icones/icone_duotone.dart';
import '../../base/frase/datas.dart';
import '../../base/movimento.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/campo.dart';
import '../../base/pecas/noir.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/tela_noir.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/chamada.dart';
import '../../dados/repositorio.dart';
import '../../nativo/nativo.dart';
import 'campos.dart';
import 'detalhado.dart';
import 'rascunho.dart';

Future<Lembrete> salvaRascunho(WidgetRef ref, Rascunho r) async {
  final repo = ref.read(repoProvider);
  final l = r.fecha();
  // Pede antes de salvar: o Android marca o lugar assim que o lembrete muda.
  if (l.lat != null && l.avisaLocal != 'nao') await Nativo.pede('chegada');
  await repo.salvaLembrete(l);
  for (final f in r.trocadas) {
    await repo.apagaFotoSemUso(f);
  }
  if (r.original == null) {
    recemCriados.add(l.id);
    Timer(const Duration(seconds: 4), () => recemCriados.remove(l.id));
  }
  return l;
}

/// Quem acabou de nascer entra na agenda com o ícone animado.
final recemCriados = <String>{};

/// Conta que salvou. Com os avisos desligados, oferece ligar.
void avisaCriado(
  BuildContext context,
  WidgetRef ref,
  Lembrete l, {
  bool desfaz = false,
}) {
  final a = ref.read(ajustesProvider).value;
  if (a != null && !a.avisos && Nativo.existe) {
    Aviso.mostra(
      context,
      'Salvo. Os avisos estão desligados.',
      icone: l.desenho,
      botao: 'Ligar',
      aoTocar: () => ligaAvisos(ref),
    );
    return;
  }
  final repo = ref.read(repoProvider);
  Aviso.mostra(
    context,
    'Lembrete criado',
    icone: l.desenho,
    botao: desfaz ? 'Desfazer' : null,
    aoTocar: () => repo.excluiLembrete(l.id),
  );
}

Future<bool> confirmaPassado(BuildContext context, Rascunho r) => confirma(
  context,
  titulo: 'Essa hora já passou',
  texto: '${r.resumo} já passou. Se ficar assim, o aviso não toca.',
  sim: 'Salvar assim mesmo',
  nao: 'Trocar a hora',
  perigo: false,
);

/// Etapa 3: a frase inteira em pílulas. Tocar numa troca só aquela parte.
class TelaConfirmar extends ConsumerStatefulWidget {
  const TelaConfirmar(
    this.r, {
    super.key,
    this.aoSalvar,
    this.painel,
    this.altoDoPainel,
  });

  /// O painel de onde veio e a altura dele. A folha encolhe a partir dali, e
  /// voltar faz o caminho inverso.
  final Route<dynamic>? painel;
  final double? altoDoPainel;
  final Rascunho r;

  /// O primeiro uso termina de outro jeito.
  final VoidCallback? aoSalvar;

  @override
  ConsumerState<TelaConfirmar> createState() => _TelaConfirmarState();
}

class _TelaConfirmarState extends ConsumerState<TelaConfirmar> {
  bool _salvando = false;

  /// Depois de salvar, a folha desce em vez de voltar a ser o painel.
  bool _saiu = false;
  Rascunho get r => widget.r;

  Future<void> _troca(Campo campo) async {
    await abre<void>(
      context,
      Chegada.painelBaixo,
      (c) => PainelBaixo(
        rola: true,

        child: StatefulBuilder(
          builder: (c, muda) => SingleChildScrollView(
            child: ConteudoCampo(
              campo: campo,
              r: r,
              aoMudar: ({bool fecha = false}) {
                muda(() {});
                setState(() {});
                if (fecha) Navigator.pop(c);
              },
            ),
          ),
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _trocaTitulo() async {
    final t = TextEditingController(text: r.titulo);
    await abre<void>(
      context,
      Chegada.painelBaixo,
      (c) => PainelBaixo(
        child: Entrada(
          controle: t,
          abreTeclado: true,
          linhas: 3,
          acao: TextInputAction.done,
          tipo: TextInputType.text,
          estilo: Textos.tituloPainel.copyWith(color: c.cores.textPrimary),
          aoMudar: (v) => setState(() => r.titulo = v),
          aoEnviar: (_) => Navigator.pop(c),
        ),
      ),
    );
    t.dispose();
  }

  Future<void> _salva() async {
    if (_salvando || !r.podeSalvar) return;
    if (r.jaPassou && !await confirmaPassado(context, r)) return;
    _salvando = true;
    Vibra.sucesso();
    final l = await salvaRascunho(ref, r);
    if (!mounted) return;
    if (widget.aoSalvar != null) {
      widget.aoSalvar!();
      return;
    }
    final nav = Navigator.of(context);
    avisaCriado(nav.overlay!.context, ref, l);
    // Salvou: o painel de trás já não tem o que fazer.
    if (widget.painel case final p? when p.isActive) {
      p.navigator?.removeRoute(p);
    }
    setState(() => _saiu = true);
    nav.pop();
  }

  static double _entre(double v, double a, double b) =>
      ((v - a) / (b - a)).clamp(0.0, 1.0);

  /// Cada linha da frase entra um pouco depois da de cima.
  List<Widget> _emFila(Animation<double> anima, List<Widget> linhas) => [
    for (final (i, l) in linhas.indexed)
      AnimatedBuilder(
        animation: anima,
        builder: (_, filho) {
          final t = _saiu
              ? 1.0
              : Curvas.entra.transform(
                  _entre(anima.value, .28 + i * .07, .62 + i * .07),
                );
          return Opacity(
            opacity: t.clamp(0, 1),
            child: Transform.translate(
              offset: Offset(0, 22 * (1 - t)),
              child: filho,
            ),
          );
        },
        child: l,
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final cheia = r.abreCheia(ref.watch(ajustesProvider).value);
    final base = MediaQuery.viewPaddingOf(context).bottom;
    final borda = MediaQuery.viewPaddingOf(context);
    final tamanho = MediaQuery.sizeOf(context);
    final parada = Movimento.parado(context);
    final anima = parada
        ? kAlwaysCompleteAnimation
        : ModalRoute.of(context)?.animation ?? kAlwaysCompleteAnimation;
    final topo = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: BotaoIcone(
            LucideIcons.arrow_left,
            rotulo: 'Voltar',
            fundo: Paleta.neutral800,
            cor: Paleta.neutral0,
            aoTocar: () => Navigator.maybePop(context),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: _emFila(anima, [
                const LinhaFrase([TextoFrase('Vou te lembrar de')]),
                LinhaFrase([
                  // Aqui é pra conferir: usa a linha toda antes de cortar.
                  PilulaNoir(r.titulo, limite: 60, aoTocar: _trocaTitulo),
                ]),
                LinhaFrase([
                  PilulaNoir(
                    r.diaNome,
                    icone: Duotone.agenda,
                    fundo: Paleta.blue200,
                    frente: Paleta.blue900,
                    aoTocar: () => _troca(Campo.dia),
                  ),
                  TextoFrase(r.hora ~/ 60 == 1 ? 'à' : 'às'),
                  PilulaHora(
                    horaTexto(r.hora),
                    aoTocar: () => _troca(Campo.hora),
                  ),
                ]),
                LinhaFrase([
                  const TextoFrase('avisando'),
                  PilulaNoir(
                    r.avisar > 0 ? avisoNome(r.avisar) : 'na hora',
                    aoTocar: () => _troca(Campo.avisar),
                  ),
                ]),
                if (r.avisar > 0) const LinhaFrase([TextoFrase('e na hora')]),
                LinhaFrase([
                  const TextoFrase('com'),
                  PilulaNoir(
                    cheia ? 'tela cheia' : 'notificação',
                    icone: cheia ? Duotone.alarme : Duotone.lembrete,
                    aoTocar: () => _troca(Campo.modo),
                  ),
                ]),
                LinhaFrase([
                  PilulaNoir(
                    r.repetirNome,
                    limite: 60,
                    icone: Duotone.repetir,
                    aoTocar: () => _troca(Campo.repetir),
                  ),
                ]),
                if (r.local.isNotEmpty)
                  LinhaFrase([
                    PilulaNoir(
                      r.local,
                      icone: iconeDoLocal(
                        r.lat == null ? appEscrito(r.local) : null,
                      ),
                      aoTocar: () => _troca(Campo.local),
                    ),
                  ]),
                if (r.anotacao.trim().isNotEmpty)
                  LinhaFrase([
                    PilulaNoir(
                      r.anotacao.trim().replaceAll(RegExp(r'\s+'), ' '),
                      icone: Duotone.nota,
                      limite: 60,
                      aoTocar: () => _troca(Campo.anotacao),
                    ),
                  ]),
              ]),
            ),
          ),
        ),
      ],
    );
    final folha = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          'Tudo certo?',
          style: Textos.tituloPainel.copyWith(color: c.textPrimary),
        ),
        const SizedBox(height: 4),
        Text(
          'Toque em qualquer parte pra trocar.',
          style: Textos.apoioTexto.copyWith(
            color: c.textSecondary,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 16),
        BotaoLargo('Confirmar lembrete', aoTocar: r.podeSalvar ? _salva : null),
        const SizedBox(height: 8),
        BotaoLargo(
          'Voltar e ajustar',
          tom: TomBotao.secundario,
          aoTocar: () => widget.aoSalvar != null || widget.painel != null
              ? Navigator.pop(context)
              : Navigator.of(context).pushReplacement(
                  RotaDeixa<void>(Chegada.painelAlto, (_) => TelaDetalhado(r)),
                ),
        ),
      ],
    );
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: AnimatedBuilder(
        animation: anima,
        builder: (context, _) {
          final v = anima.value.clamp(0.0, 1.0);
          final p = _saiu ? 1.0 : Curvas.anda.transform(v);
          final alto = widget.altoDoPainel;
          // Até onde a folha ia no painel, e perto de onde ela para.
          final cheia = alto == null || _saiu ? 0.0 : tamanho.height - alto;
          return Stack(
            children: [
              Positioned.fill(
                child: Opacity(
                  opacity: _saiu ? v : _entre(v, 0, .3),
                  child: const FundoNoir(),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: borda.top + 16),
                  Expanded(
                    child: Opacity(
                      opacity: _saiu ? v : 1,
                      // No começo a folha ainda cobre quase tudo: a frase já
                      // nasce no tamanho certo, por trás dela.
                      child: LayoutBuilder(
                        builder: (_, l) => ClipRect(
                          child: OverflowBox(
                            alignment: Alignment.topCenter,
                            maxHeight: max(l.maxHeight, 240),
                            child: topo,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Transform.translate(
                    offset: Offset(
                      0,
                      _saiu
                          ? 320 * (1 - v)
                          : alto == null
                          ? 90 * (1 - p)
                          : 0,
                    ),
                    child: Opacity(
                      opacity: _saiu ? 1 : _entre(v, 0, .12),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: max(0, cheia + (200 + base - cheia) * p),
                        ),
                        child: Folha(
                          padding: EdgeInsets.fromLTRB(24, 0, 24, base + 16),
                          child: Align(
                            alignment: Alignment.topCenter,
                            heightFactor: 1,
                            child: Opacity(
                              opacity: _saiu ? 1 : _entre(v, .35, .7),
                              child: folha,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Pede tudo que o aviso precisa pra tocar na hora.
Future<bool> ligaAvisos(WidgetRef ref) async {
  final repo = ref.read(repoProvider);
  final ok = await Nativo.pede('avisos');
  if (ok && !await Nativo.tem('exato')) await Nativo.pede('exato');
  await repo.ajusta({'avisos': ok ? 'sim' : 'nao'});
  return ok;
}
