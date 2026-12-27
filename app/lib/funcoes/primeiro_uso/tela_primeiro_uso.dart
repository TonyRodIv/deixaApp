import 'dart:math';

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/cantos/cantos.dart';
import '../../base/frase/datas.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/icones/icone_vivo.dart';
import '../../base/janela.dart';
import '../../base/movimento.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/campo.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/noir.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/tela_noir.dart';
import '../../base/pecas/toque.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/rota.dart';
import '../../base/pecas/rolagem_suave.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';
import '../agenda/convite.dart';
import '../perfil/novidades.dart';
import '../lembretes/confirmar.dart';
import '../lembretes/rascunho.dart';
import '../perfil/conta.dart';
import '../perfil/editar_perfil.dart';
import '../perfil/sobre.dart' show IconeDoApp;
import '../perfil/tela_perfil.dart' show EscolheTema, simNao;
import '../perfil/transferir.dart';

/// Sete passos. O painel branco sobe uma vez só, no segundo; dali em diante
/// ele fica parado e o conteúdo anda pro lado.
class TelaPrimeiroUso extends ConsumerStatefulWidget {
  const TelaPrimeiroUso({super.key});

  @override
  ConsumerState<TelaPrimeiroUso> createState() => _TelaPrimeiroUsoState();
}

class _TelaPrimeiroUsoState extends ConsumerState<TelaPrimeiroUso>
    with SingleTickerProviderStateMixin {
  late final _folha = AnimationController(vsync: this);
  final _nome = TextEditingController();
  final _frase = ControleFrase();
  int _passo = 0;
  int _sentido = 1;
  bool _resumo = true;
  Rascunho _r = Rascunho();

  /// Conta os toques nos cards, pro desenho repetir o gesto.
  final _vezes = [0, 0];

  Repositorio get _repo => ref.read(repoProvider);

  @override
  void dispose() {
    _folha.dispose();
    _nome.dispose();
    _frase.dispose();
    super.dispose();
  }

  void _vai(int p) {
    FocusManager.instance.primaryFocus?.unfocus();
    if ((p == 0) != (_passo == 0)) {
      final alvo = p == 0 ? 0.0 : 1.0;
      if (Movimento.parado(context)) {
        _folha.value = alvo;
      } else {
        _folha.animateWith(
          SpringSimulation(
            Molas.primeiroPasso,
            _folha.value,
            alvo,
            0,
            snapToEnd: true,
          ),
        );
      }
    }
    setState(() {
      _sentido = p > _passo ? 1 : -1;
      _passo = p;
    });
  }

  void _segue() => _vai(_passo + 1);

  /// Quem acabou de chegar não tem novidade pra ver.
  Future<void> _termina() => _repo.ajusta({
    'comecou': 'sim',
    'novidades': novidades.first.$1,
    'tema': ref.read(ajustesProvider).value?.tema ?? 'claro',
  });

  Future<void> _seguiNome([bool pula = false]) async {
    await _repo.ajusta({'nome': pula ? '' : _nome.text.trim()});
    if (mounted) _segue();
  }

  void _escreve(String t) => setState(() {
    if (_frase.text != t) {
      _frase.value = TextEditingValue(
        text: t,
        selection: TextSelection.collapsed(offset: t.length),
      );
    }
    _r = Rascunho(frase: t);
    _frase.marcas = _r.leitura.marcas;
  });

  Future<void> _cria() async {
    await abre<void>(
      context,
      Chegada.folha,
      (c) => QuadroNoir(
        child: TelaConfirmar(
          _r,
          aoSalvar: () {
            Navigator.pop(c);
            _termina();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final alto = MediaQuery.sizeOf(context).height;
    return PopScope(
      canPop: _passo == 0,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) _vai(_passo - 1);
      },
      child: AnnotatedRegion(
        value: SystemUiOverlayStyle.light,
        child: FundoNoir(
          child: AnimatedBuilder(
            animation: _folha,
            builder: (context, _) {
              final t = _folha.value;
              return Stack(
                children: [
                  if (t < 1)
                    Positioned.fill(
                      child: IgnorePointer(
                        ignoring: t > .1,
                        child: Opacity(
                          opacity: (1 - t * 2.5).clamp(0, 1),
                          child: _boasVindas(),
                        ),
                      ),
                    ),
                  if (t > 0)
                    Positioned.fill(
                      child: _passos(
                        opacidade: ((t - .3) / .6).clamp(0, 1),
                        desce: alto * .7 * (1 - t),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _boasVindas() {
    final m = MediaQuery.of(context);
    Widget linha(String t, String p, Duotone i, Color fundo, Color frente) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: LinhaFrase([
            TextoFrase(t),
            PilulaNoir(p, icone: i, fundo: fundo, frente: frente),
          ]),
        );
    final largo = formatoDe(context) == Formato.deitado;
    final texto = <Widget>[
      linha('Suas', 'notas', Duotone.nota, Paleta.orange200, Paleta.orange900),
      linha(
        'Seus',
        'lembretes',
        Duotone.lembrete,
        Paleta.blue200,
        Paleta.blue900,
      ),
      linha(
        'Tudo no',
        'seu Drive',
        Duotone.nuvem,
        Paleta.green200,
        Paleta.green900,
      ),
      const SizedBox(height: 12),
      Text(
        'Escreva do seu jeito. O app organiza o dia e te avisa na hora.',
        style: Textos.corpoNota.copyWith(color: Paleta.neutral300),
      ),
      const SizedBox(height: 32),
      BotaoLargo('Começar', tom: TomBotao.claroNoNoir, aoTocar: _segue),
      const SizedBox(height: 8),
      BotaoLargo(
        'Importar minha cópia',
        tom: TomBotao.escuroNoNoir,
        aoTocar: () async {
          await abreImportar(context, copia: true);
          if (mounted && (ref.read(notasProvider).value?.isNotEmpty ?? false)) {
            _segue();
          }
        },
      ),
    ];
    if (largo) {
      return Row(
        children: [
          Expanded(
            child: Center(
              child: SizedBox(
                width: 440,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: texto,
                ),
              ),
            ),
          ),
          const Expanded(child: Center(child: _DoisCards())),
        ],
      );
    }
    // Em pé, a coluna fica no meio, na largura das folhas.
    final lado = max(24.0, (m.size.width - 512) / 2);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        lado,
        m.viewPadding.top + 12,
        lado,
        m.viewPadding.bottom + (telaGrande(context) ? 96 : 16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (_, k) => k.maxHeight < 150
                  ? const SizedBox()
                  : const Center(child: _DoisCards()),
            ),
          ),
          ...texto,
        ],
      ),
    );
  }

  Widget _passos({required double opacidade, required double desce}) {
    final m = MediaQuery.of(context);
    final p = max(1, _passo);
    // Tela baixa com letra grande: fica só o título, pros botões caberem.
    final aperta = m.size.height / m.textScaler.scale(1) < 560;
    final nome = _nome.text.trim();
    final (titulo, apoio) = switch (p) {
      1 => (
        'Suas notas no seu Google Drive',
        'Entre com o Google e tudo sincroniza sozinho.',
      ),
      2 => ('Como eu te chamo?', 'É assim que o app te dá bom dia.'),
      3 => ('O que abre primeiro?', 'Dá pra mudar quando quiser, no Perfil.'),
      4 => (
        'Conectar o calendário do celular?',
        'Compromissos e lembretes no mesmo dia, sem ficar trocando de app.',
      ),
      5 => (
        'Posso te avisar na hora certa?',
        'Só o que você marcar. Sem propaganda.',
      ),
      _ => (
        nome.isEmpty ? 'Tudo pronto' : 'Tudo pronto, $nome',
        'Que tal o primeiro lembrete? Escreva do seu jeito, o app entende o dia e a hora.',
      ),
    };
    final (sim, aoSim, nao, aoNao) = switch (p) {
      1 => (
        'Continuar com o Google',
        () async {
          if (await entraComGoogle(context) && mounted) _segue();
        },
        'Usar sem conta',
        _segue,
      ),
      2 => ('Continuar', nome.isEmpty ? null : _seguiNome, null, null),
      3 => ('Continuar', _segue, null, null),
      4 => (
        'Conectar calendário',
        () async {
          if (await conectaCalendario(context, ref) && mounted) _segue();
        },
        'Agora não',
        () {
          _repo.ajusta({'conviteVisto': 'sim'});
          _segue();
        },
      ),
      5 => (
        'Ativar avisos',
        () async {
          final ok = await ligaAvisos(ref);
          await _repo.ajusta({'resumo': simNao(ok && _resumo)});
          if (mounted) _segue();
        },
        'Agora não',
        _segue,
      ),
      _ => (
        'Criar lembrete',
        _r.podeSalvar ? _cria : null,
        'Explorar primeiro',
        _termina,
      ),
    };

    // Deitado, o título desce pro pé da coluna e as escolhas ficam no painel.
    final formato = formatoDe(context);
    final grande = formato != Formato.celular;
    final topo = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: 'Passo $p de 6',
          child: Row(
            spacing: 4,
            children: [
              for (var i = 1; i < 7; i++)
                Expanded(
                  child: AnimatedContainer(
                    duration: Movimento.tempo(context, Tempos.troca),
                    height: 4,
                    decoration: ShapeDecoration(
                      color: i <= p ? Paleta.neutral0 : Paleta.neutral700,
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            BotaoIcone(
              LucideIcons.arrow_left,
              rotulo: 'Voltar',
              fundo: Paleta.neutral800,
              cor: Paleta.neutral0,
              aoTocar: () => _vai(_passo - 1),
            ),
            const Spacer(),
            if (p == 2 || p == 3)
              Toque(
                aoTocar: () => p == 2 ? _seguiNome(true) : _segue(),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Pular',
                    style: Textos.itemTitulo.copyWith(color: Paleta.neutral300),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
    final texto = AnimatedSize(
      duration: Movimento.tempo(context, Tempos.troca),
      curve: Curvas.entra,
      alignment: Alignment.topLeft,
      child: TrocaNoLugar(
        alinha: Alignment.topLeft,
        child: SizedBox(
          key: ValueKey(p),
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: Textos.tituloNota.copyWith(
                  color: Paleta.neutral0,
                  height: 1.2,
                  fontSize: grande ? 34 : null,
                ),
              ),
              if (!aperta) ...[
                const SizedBox(height: 6),
                Text(
                  apoio,
                  style: Textos.corpoNota.copyWith(
                    fontSize: 16,
                    height: 1.35,
                    color: Paleta.neutral300,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    final conteudo = AndaPraLado(
      passo: p,
      sentido: _sentido,
      child: RolagemSuave(
        lista: (_, _) => SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: grande
              ? const EdgeInsets.fromLTRB(0, 40, 0, 16)
              : const EdgeInsets.fromLTRB(24, 28, 24, 16),
          child: _conteudo(p),
        ),
      ),
    );
    final acoes = Column(
      children: [
        BotaoLargo(sim, aoTocar: aoSim),
        Aparece(
          se: nao != null && m.viewInsets.bottom == 0,
          vao: 8,
          child: BotaoLargo(
            nao ?? '',
            tom: TomBotao.secundario,
            aoTocar: aoNao,
          ),
        ),
      ],
    );
    if (grande) {
      final base = m.viewPadding.bottom;
      final painel = Transform.translate(
        offset: Offset(0, desce),
        child: Container(
          padding: EdgeInsets.fromLTRB(
            40,
            0,
            40,
            max(40, m.viewInsets.bottom - 12 - base + 16),
          ),
          clipBehavior: Clip.antiAlias,
          alignment: Alignment.topCenter,
          decoration: ShapeDecoration(
            color: context.cores.surfaceCard,
            shape: Cantos.todos(32),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              children: [
                Expanded(child: conteudo),
                const SizedBox(height: 8),
                acoes,
              ],
            ),
          ),
        ),
      );
      final cima = m.viewPadding.top + 24;
      if (formato == Formato.emPe) {
        return Column(
          children: [
            Opacity(
              opacity: opacidade,
              child: Padding(
                padding: EdgeInsets.fromLTRB(48, cima, 48, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [topo, const SizedBox(height: 30), texto],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + base),
                child: painel,
              ),
            ),
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: (m.size.width * .442).clamp(380, 556),
            child: Opacity(
              opacity: opacidade,
              child: Padding(
                padding: EdgeInsets.fromLTRB(48, cima, 48, 48 + base),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [topo, texto],
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(0, cima - 12, 12, 12 + base),
              child: painel,
            ),
          ),
        ],
      );
    }
    return Column(
      children: [
        Opacity(
          opacity: opacidade,
          child: Padding(
            padding: EdgeInsets.fromLTRB(24, m.viewPadding.top + 12, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [topo, const SizedBox(height: 20), texto],
            ),
          ),
        ),
        Expanded(
          child: Transform.translate(
            offset: Offset(0, desce),
            child: Folha(
              alca: false,
              padding: EdgeInsets.only(
                bottom: max(m.viewPadding.bottom, m.viewInsets.bottom) + 16,
              ),
              child: SizedBox(
                height: double.infinity,
                child: Column(
                  children: [
                    Expanded(child: conteudo),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                      child: acoes,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _conteudo(int p) {
    final c = context.cores;
    final a = ref.watch(ajustesProvider).value ?? const Escolhas({});
    switch (p) {
      case 1:
        return const VantagensDoDrive();
      case 2:
        return Column(
          children: [
            AvatarQueTroca(a.foto, tamanho: 104),
            const SizedBox(height: 20),
            Secao(
              'Seu nome',
              child: CampoNome(
                controle: _nome,
                aoMudar: (_) => setState(() {}),
                aoEnviar: _nome.text.trim().isEmpty ? null : _seguiNome,
              ),
            ),
            const SizedBox(height: 16),
            Secao(
              'Foto',
              child: EscolheFoto(
                foto: a.foto,
                aoMudar: (f) => _repo.ajusta({'foto': f}),
              ),
            ),
          ],
        );
      case 3:
        return Column(
          children: [
            Row(
              spacing: 12,
              children: [
                for (final (i, icone, nome, apoio) in const [
                  (0, Duotone.agenda, 'Agenda', 'O dia e os lembretes'),
                  (1, Duotone.nota, 'Notas', 'O que você escreveu'),
                ])
                  Expanded(
                    child: _CardEscolha(
                      icone: icone,
                      vez: _vezes[i],
                      espera: Duration(milliseconds: 250 + 180 * i),
                      nome: nome,
                      apoio: apoio,
                      ativo: a.abreEmNotas == (i == 1),
                      aoTocar: () {
                        setState(() => _vezes[i]++);
                        _repo.ajusta({'abreEm': i == 1 ? 'notas' : 'agenda'});
                      },
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            const Secao('Aparência', child: EscolheTema()),
          ],
        );
      case 4:
        Widget etiqueta(bool telefone) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: ShapeDecoration(
            color: telefone ? c.accentPrimary : c.surfaceContainer,
            shape: Cantos.todos(Raios.sm),
          ),
          child: Text(
            telefone ? 'Do celular' : 'Lembrete',
            style: Textos.apoioMinimo.copyWith(
              color: telefone ? c.accentOnPrimary : c.textPrimary,
            ),
          ),
        );
        final hoje = diasInteiros[diaDaSemana(DateTime.now())];
        return Secao(
          'Como fica ${hoje == 'sábado' || hoje == 'domingo' ? 'seu' : 'sua'} $hoje',
          vao: 14,
          child: Column(
            children: [
              for (final (i, (icone, nome, hora, tel)) in const [
                (Duotone.agenda, 'Dentista', '14:00 às 15:00', true),
                (Duotone.projetos, 'Atualizar o briefing', '15:30', false),
                (Duotone.agenda, 'Aniversário da Ana', '19:00', true),
              ].indexed) ...[
                if (i > 0)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Tracejado(),
                  ),
                LinhaDado(
                  icone: icone,
                  titulo: nome,
                  apoio: hora,
                  fim: etiqueta(tel),
                ),
              ],
              const SizedBox(height: 24),
              Text(
                'O Deixa só lê. Nada muda no seu calendário.',
                textAlign: TextAlign.center,
                style: Textos.apoioTexto.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        );
      case 5:
        return Column(
          children: [
            const Secao(
              'Como chega',
              child: Bloquinho(
                icone: IconeDoApp(tamanho: 46),
                sobre: 'Deixa · agora',
                titulo: 'Ligar pra Ana em 10 min',
                apoio: '09:00',
              ),
            ),
            const SizedBox(height: 20),
            Secao(
              'De segunda a sexta',
              child: GrupoLinhas([
                (f) => LinhaAjuste(
                  forma: f,
                  icone: LucideIcons.clock,
                  titulo: 'Resumo do dia às ${horaTexto(a.resumoHora)}',
                  aoTocar: () => setState(() => _resumo = !_resumo),
                  fim: Interruptor(
                    ligado: _resumo,
                    rotulo: 'Resumo do dia',
                    aoMudar: (v) => setState(() => _resumo = v),
                  ),
                ),
              ]),
            ),
          ],
        );
      default:
        const ideias = [
          'Comprar pão hoje 18h',
          'Reunião segunda 10h',
          'Pagar a conta dia 5',
        ];
        return Column(
          children: [
            Container(
              constraints: const BoxConstraints(minHeight: 60),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: ShapeDecoration(
                color: c.surfaceContainer,
                shape: Cantos.todos(Raios.lg),
              ),
              child: CampoFrase(
                controle: _frase,
                dica: 'Ligar pra Ana amanhã 9h',
                estilo: Textos.campoPrincipal.copyWith(
                  color: c.textPrimary,
                  height: 1.4,
                ),
                aoMudar: _escreve,
                aoEnviar: (_) {
                  if (_r.podeSalvar) _cria();
                },
              ),
            ),
            const SizedBox(height: 20),
            Secao(
              'Ou toque numa ideia',
              child: GrupoLinhas([
                for (final t in ideias)
                  (f) => Toque(
                    aoTocar: () => _escreve(t),
                    rotulo: t,
                    child: FormaViva(
                      altura: 56,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alinha: Alignment.centerLeft,
                      cor: c.surfaceContainer,
                      cantos: f,
                      child: Text(
                        t,
                        style: Textos.itemTitulo.copyWith(color: c.textPrimary),
                      ),
                    ),
                  ),
              ]),
            ),
          ],
        );
    }
  }
}

/// Agenda ou Notas. O desenho faz um gesto ao chegar e a cada toque.
class _CardEscolha extends StatelessWidget {
  const _CardEscolha({
    required this.icone,
    required this.vez,
    required this.espera,
    required this.nome,
    required this.apoio,
    required this.ativo,
    required this.aoTocar,
  });
  final Duotone icone;
  final int vez;
  final Duration espera;
  final String nome;
  final String apoio;
  final bool ativo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Toque(
      aoTocar: aoTocar,
      rotulo: '$nome, $apoio',
      escolhido: ativo,
      child: FormaViva(
        minimo: const BoxConstraints(minHeight: 162),
        padding: const EdgeInsets.all(16),
        cor: c.surfaceCard,
        cantos: const Quatro.todos(Raios.xl),
        borda: BorderSide(
          color: ativo ? c.accentPrimary : c.borderSubtle,
          width: ativo ? 3 : 1,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconeVivo(icone, tamanho: 46, vez: vez, espera: espera),
                Bolinha(ativo, tamanho: 26),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              nome,
              style: Textos.campoPrincipal.copyWith(color: c.textPrimary),
            ),
            Text(
              apoio,
              style: Textos.apoioTexto.copyWith(color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

/// As duas notas tortas da abertura. Balançam bem devagar.
class _DoisCards extends StatefulWidget {
  const _DoisCards();

  @override
  State<_DoisCards> createState() => _DoisCardsState();
}

class _DoisCardsState extends State<_DoisCards>
    with SingleTickerProviderStateMixin {
  late final _a = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Movimento.reduzido(context)) {
      _a.stop();
    } else if (!_a.isAnimating) {
      _a.repeat();
    }
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  Widget _card(String titulo, String texto, String hora, Widget topo) =>
      Container(
        width: 178,
        height: 150,
        clipBehavior: Clip.antiAlias,
        decoration: ShapeDecoration(
          color: Paleta.neutral800,
          shape: Cantos.todos(Raios.xl),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            topo,
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: 150,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          titulo,
                          style: Textos.itemTitulo.copyWith(
                            color: Paleta.neutral0,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          texto,
                          style: Textos.apoioTexto.copyWith(
                            color: Paleta.neutral300,
                            fontSize: 13,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          hora,
                          style: Textos.apoioMinimo.copyWith(
                            color: Paleta.neutral300,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _a,
        builder: (_, _) {
          final s = sin(_a.value * 2 * pi), k = cos(_a.value * 2 * pi);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 14,
            children: [
              Transform.translate(
                offset: Offset(0, 22 + 4 * s),
                child: Transform.rotate(
                  angle: -.1 + .012 * k,
                  child: _card(
                    'Revisão semanal',
                    'Pendências e o plano de segunda.',
                    'Hoje · 16:40',
                    Image.asset(
                      'assets/fotos/gato.webp',
                      width: 178,
                      height: 58,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
              Transform.translate(
                offset: Offset(0, 4 * k),
                child: Transform.rotate(
                  angle: .08 - .012 * s,
                  child: _card(
                    'Briefing do site',
                    'Páginas, prazos e quem aprova.',
                    'Hoje · 14:20',
                    const Padding(
                      padding: EdgeInsets.fromLTRB(14, 14, 14, 0),
                      child: SobreNoir(child: IconeDuotone(Duotone.projetos)),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}
