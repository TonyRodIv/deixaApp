import 'dart:async';

import 'package:flutter/material.dart' show Theme, Brightness;
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/cantos/cantos.dart';
import '../../base/icones/icone_do_texto.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/icones/icone_vivo.dart';
import '../../base/movimento.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/escolhas.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/menu_suspenso.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';
import '../../nativo/nativo.dart';
import '../inicio/estado.dart';
import '../notas/menu_nota.dart';
import '../notas/modelos.dart';
import '../notas/tela_nota.dart';
import '../notas/tema_nota.dart';
import 'editar_perfil.dart';

/// Uma coisa nova. [previa] usa as peças de verdade do app sempre que dá:
/// assim ela nunca fica diferente do que a pessoa vai encontrar.
class Novidade {
  const Novidade(
    this.titulo,
    this.texto, {
    this.previa,
    this.atalho,
    this.icone,
    this.ir,
  });
  final String titulo, texto;
  final WidgetBuilder? previa;

  /// O botão que leva até a novidade. Recebe o Início já na frente.
  final String? atalho;
  final IconData? icone;
  final void Function(BuildContext context, Casa casa)? ir;
}

/// As 3 últimas versões. A primeira é a atual. Um teste cobra os dois. Toda
/// versão nova entra aqui, com atalho e, se der, uma prévia.
final novidades = <(String, List<Novidade>)>[
  (
    '1.1.1',
    [
      Novidade(
        'Suas fotos recentes na nota',
        'Em Adicionar foto, as 6 últimas já aparecem. O Deixa pede acesso às '
            'fotos na primeira vez.',
        atalho: 'Escrever uma nota',
        icone: LucideIcons.image_plus,
        ir: (context, _) =>
            abre<void>(context, Chegada.lado, (_) => const TelaNota()),
      ),
      const Novidade(
        'Um widget de nota só',
        'O Notas mostra a foto quando a nota tem, e o texto quando não tem. No '
            'tamanho quadrado, aparece uma nota só.',
      ),
      const Novidade(
        'Formatos saindo do botão',
        'Toque no B da nota e as opções abrem pro lado, a partir dele. No X, '
            'elas voltam.',
      ),
      Novidade(
        'Ícone nos eventos do celular',
        'O Deixa lê o nome do evento e escolhe um ícone que combina.',
        previa: (_) => const _Eventos(),
        atalho: 'Ver no Calendário',
        icone: LucideIcons.calendar_days,
        ir: (_, casa) => casa.vai(Aba.calendario),
      ),
      Novidade(
        'Apagar dados',
        'Quer começar de novo? No fim do Perfil, dá pra apagar tudo do app.',
        atalho: 'Ver no Perfil',
        icone: LucideIcons.user,
        ir: (_, casa) => casa.vai(Aba.perfil),
      ),
      const Novidade(
        'Mais leve',
        'Notas com foto, painéis e a abertura do app pesam menos. Do calendário '
            'do celular, o Deixa lê só os meses próximos, e os outros quando '
            'você chega neles.',
      ),
    ],
  ),
  (
    '1.0.4',
    [
      Novidade(
        'Escolha o que o widget mostra',
        'Segure o widget e toque em Configurações. Dá pra deixar uma nota '
            'fixa ou acompanhar um lembrete.',
        previa: (_) => const _Widgets(),
        atalho: 'Adicionar à tela inicial',
        icone: LucideIcons.plus,
        ir: (context, _) async {
          if (!await Nativo.fixaWidget('NOTAS') && context.mounted) {
            Aviso.mostra(
              context,
              'Segure o dedo na tela inicial do celular e escolha Widgets.',
            );
          }
        },
      ),
      const Novidade(
        'A mesma conta em todo lugar',
        'O widget agora conta só os lembretes que faltam, igual ao Início.',
      ),
    ],
  ),
  (
    '1.0.3',
    [
      Novidade(
        'Cada nota com a sua cara',
        'Escolha uma cor e um fundo: pontos, linhas ou quadriculado. O card da '
            'nota fica da mesma cor.',
        previa: (_) => const _NotaComTema(),
        atalho: 'Criar uma nota',
        icone: LucideIcons.file_plus,
        ir: (context, _) =>
            abre(context, Chegada.lado, (_) => const TelaNota()),
      ),
      Novidade(
        'Opções no próprio botão',
        'Os três pontinhos da nota abriam um painel embaixo. Agora o menu sai '
            'do botão, com o Tema dentro. Toque em Tema pra ver.',
        previa: (_) => const _MenuNovo(),
      ),
      Novidade(
        'Modelos já preenchidos',
        'Lista de compras, mala de viagem, receita e rotina da semana. Toque '
            'num item da lista e use o X pra apagar.',
        previa: (_) => const _ListaPronta(),
        atalho: 'Ver os modelos',
        icone: LucideIcons.list_checks,
        ir: (context, _) => abreModelos(context),
      ),
      Novidade(
        'Ícone e categoria na nota nova',
        'O quadradinho ao lado do título põe um ícone ou uma capa. A categoria '
            'fica logo embaixo e some se você não usar. Depois, ela está nos '
            'três pontinhos.',
        atalho: 'Escrever uma nota',
        icone: LucideIcons.file_text,
        ir: (context, _) =>
            abre<void>(context, Chegada.lado, (_) => const TelaNota()),
      ),
      Novidade(
        'Corte e gire suas fotos',
        'Vale pra foto do perfil, capa, notas e lembretes.',
        atalho: 'Trocar minha foto',
        icone: LucideIcons.crop,
        ir: (context, _) => abreEditarPerfil(context),
      ),
      Novidade(
        'Segure na capa da nota',
        'Dá pra trocar, ajustar ou remover ali mesmo. Removeu sem querer? '
            'Toque em Desfazer.',
        atalho: 'Ver as notas',
        icone: LucideIcons.file_text,
        ir: (_, casa) => casa.notas(),
      ),
      Novidade(
        'Sua foto também volta',
        'No Perfil, toque de novo na sua foto pra voltar pra tela em que você '
            'estava.',
        atalho: 'Ver no Perfil',
        icone: LucideIcons.user,
        ir: (_, casa) => casa.vai(Aba.perfil),
      ),
      Novidade(
        'Um ponto por lembrete',
        'A semana e o mês mostram até 3 pontos em cada dia, um por lembrete '
            'que falta.',
        atalho: 'Ver no Calendário',
        icone: LucideIcons.calendar_days,
        ir: (_, casa) => casa.vai(Aba.calendario),
      ),
    ],
  ),
];

Future<void> abreNovidades(BuildContext context) {
  _viu(ProviderScope.containerOf(context).read(repoProvider));
  return abre(context, Chegada.painelAlto, (_) => const _Novidades());
}

Future<void> _viu(Repositorio r) => r.ajusta({'novidades': novidades.first.$1});

/// Por quanto tempo o convite já ficou à vista, em segundos. Vale até o app
/// fechar, então o X que apareceu continua lá.
class _TempoDoConvite extends Notifier<int> {
  static const espera = 20;

  @override
  int build() => 0;
  void passa() => state++;
}

final _tempoDoConvite = NotifierProvider<_TempoDoConvite, int>(
  _TempoDoConvite.new,
);

/// Aparece no Perfil depois de atualizar. Some ao abrir ou ao dispensar.
class ConviteNovidades extends ConsumerWidget {
  const ConviteNovidades({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(ajustesProvider).value;
    return Aparece(
      se: a != null && a.comecou && a.novidades != novidades.first.$1,
      child: const Padding(
        padding: EdgeInsets.only(bottom: 16),
        child: _Convite(),
      ),
    );
  }
}

class _Convite extends ConsumerStatefulWidget {
  const _Convite();

  @override
  ConsumerState<_Convite> createState() => _ConviteState();
}

class _ConviteState extends ConsumerState<_Convite> {
  Timer? _conta;
  late final AppLifecycleListener _vida;
  bool _naFrente = true;

  @override
  void initState() {
    super.initState();
    final agora = WidgetsBinding.instance.lifecycleState;
    _naFrente = agora == null || agora == AppLifecycleState.resumed;
    _vida = AppLifecycleListener(
      onStateChange: (s) {
        _naFrente = s == AppLifecycleState.resumed;
        _confere();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _aVista = ModalRoute.isCurrentOf(context) ?? true;
    _confere();
  }

  bool _aVista = true;

  /// Só conta com o Perfil aberto, sem nada por cima e o app na frente.
  void _confere() {
    _conta?.cancel();
    if (!_naFrente || !_aVista) return;
    _conta = Timer.periodic(const Duration(seconds: 1), (t) {
      if (ref.read(_tempoDoConvite) >= _TempoDoConvite.espera) {
        return t.cancel();
      }
      ref.read(_tempoDoConvite.notifier).passa();
    });
  }

  @override
  void dispose() {
    _conta?.cancel();
    _vida.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final comX =
        ref.watch(_tempoDoConvite.select((s) => s >= _TempoDoConvite.espera)) ||
        MediaQuery.accessibleNavigationOf(context);
    return Bloquinho(
      icone: const IconeVivo(Duotone.anonovo, tamanho: 36),
      titulo: 'O Deixa foi atualizado',
      apoio: 'Veja o que mudou',
      aoTocar: () => abreNovidades(context),
      // O lugar do X existe desde o começo: ele chega sem mexer no texto.
      fim: SizedBox(
        width: 46,
        height: 46,
        child: Aparece(
          se: comX,
          child: BotaoIcone(
            LucideIcons.x,
            rotulo: 'Dispensar novidades',
            fundo: c.surfaceContainer,
            tamanho: 18,
            cor: c.textSecondary,
            aoTocar: () => _viu(ref.read(repoProvider)),
          ),
        ),
      ),
    );
  }
}

class _Novidades extends ConsumerStatefulWidget {
  const _Novidades();

  @override
  ConsumerState<_Novidades> createState() => _NovidadesState();
}

class _NovidadesState extends ConsumerState<_Novidades> {
  int _qual = 0;
  bool _indo = false;
  final _partes = [for (final _ in novidades) GlobalKey()];

  /// Leva até a versão. Tudo continua na mesma lista.
  Future<void> _vai(int i) async {
    setState(() => _qual = i);
    _indo = true;
    await Scrollable.ensureVisible(
      _partes[i].currentContext!,
      duration: Movimento.tempo(context, Tempos.tela),
      curve: Curvas.entra,
    );
    _indo = false;
  }

  /// Rolando com o dedo, a etiqueta acompanha a versão que está no alto.
  bool _rolou(ScrollUpdateNotification n) {
    if (_indo || n.metrics.axis != Axis.vertical) return false;
    final lista = n.context?.findRenderObject();
    if (lista is! RenderBox) return false;
    final alto = lista.localToGlobal(Offset.zero).dy + 80;
    var q = 0;
    for (final (i, p) in _partes.indexed) {
      final b = p.currentContext?.findRenderObject();
      if (b is RenderBox && b.localToGlobal(Offset.zero).dy <= alto) q = i;
    }
    if (n.metrics.extentAfter < 1) q = _partes.length - 1;
    if (q != _qual) setState(() => _qual = q);
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollUpdateNotification>(
        onNotification: _rolou,
        child: PainelAlto(
          topo: Column(
            children: [
              const CabecalhoPainel('Novidades'),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: novidades.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => Etiqueta(
                    novidades[i].$1,
                    ativo: i == _qual,
                    aoTocar: () => _vai(i),
                  ),
                ),
              ),
            ],
          ),
          filhos: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, (versao, itens)) in novidades.indexed) ...[
                  Padding(
                    key: _partes[i],
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      i == 0 ? 'Versão $versao · Atual' : 'Versão $versao',
                      style: Textos.apoioTexto.copyWith(
                        color: context.cores.textSecondary,
                      ),
                    ),
                  ),
                  for (final n in itens)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 32),
                      child: _Item(n, ref),
                    ),
                ],
              ],
            ),
          ],
        ),
      );
}

class _Item extends StatelessWidget {
  const _Item(this.n, this.ref);
  final Novidade n;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (n.previa case final p?)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: Cantos.todos(Raios.xl)),
              child: p(context),
            ),
          ),
        Text(
          n.titulo,
          style: Textos.campoPrincipal.copyWith(color: c.textPrimary),
        ),
        const SizedBox(height: 4),
        Text(
          n.texto,
          style: Textos.apoioTexto.copyWith(
            color: c.textSecondary,
            fontSize: 16,
          ),
        ),
        if (n.atalho case final a?) ...[
          const SizedBox(height: 14),
          Pilula(
            icone: n.icone,
            texto: a,
            aoTocar: () {
              final casa = ref.read(casaProvider.notifier);
              final nav = Navigator.of(context)..popUntil((r) => r.isFirst);
              n.ir!(nav.overlay!.context, casa);
            },
          ),
        ],
      ],
    );
  }
}

/// A Agenda em dois tamanhos, desenhada pelo próprio widget.
class _Widgets extends StatelessWidget {
  const _Widgets();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).brightness == Brightness.dark ? 'n' : 'c';
    Widget peca(String f, int flex) => Expanded(
      flex: flex,
      child: Image.asset(
        'assets/novidades/agenda_${f}_$t.webp',
        excludeFromSemantics: true,
      ),
    );
    return Container(
      color: context.cores.surfaceContainerHigh,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Row(
        children: [peca('m', 219), const SizedBox(width: 10), peca('p', 510)],
      ),
    );
  }
}

class _Eventos extends StatelessWidget {
  const _Eventos();

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Container(
      color: c.surfaceContainer,
      padding: const EdgeInsets.all(20),
      child: Column(
        spacing: 16,
        children: [
          for (final t in const [
            'Dentista',
            'Aniversário da Bia',
            'Voo pra Recife',
          ])
            Row(
              spacing: 14,
              children: [
                IconeDuotone(iconePeloTexto(t), tamanho: 28),
                Expanded(
                  child: Text(
                    t,
                    style: Textos.itemTitulo.copyWith(color: c.textPrimary),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Uma nota pequena que muda junto com a escolha.
class _NotaComTema extends StatefulWidget {
  const _NotaComTema();

  @override
  State<_NotaComTema> createState() => _NotaComTemaState();
}

class _NotaComTemaState extends State<_NotaComTema> {
  TemaDaNota _tema = const TemaDaNota(
    cor: CorDaNota.azul,
    fundo: FundoDaNota.pontos,
  );

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final n = _tema.cores(c);
    final claro = c.surfaceCard.computeLuminance() > .5;
    return Container(
      color: c.surfaceContainer,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          FormaViva(
            largura: double.infinity,
            cor: n.surfaceCard,
            cantos: const Quatro.todos(Raios.lg),
            child: CustomPaint(
              painter: PintaPapel(
                _tema.fundo,
                n.textPrimary.withValues(alpha: claro ? .07 : .09),
                inicio: const Offset(16, 14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ideias pro quarto',
                      style: Textos.campoPrincipal.copyWith(
                        color: n.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Prateleira em cima da mesa',
                      style: Textos.apoioTexto.copyWith(color: n.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          EscolheTema(
            tema: _tema,
            fundo: c.surfaceContainerHigh,
            aoMudar: (t) => setState(() => _tema = t),
          ),
        ],
      ),
    );
  }
}

/// O menu de verdade, sem as ações que abrem outra tela.
class _MenuNovo extends StatefulWidget {
  const _MenuNovo();

  @override
  State<_MenuNovo> createState() => _MenuNovoState();
}

class _MenuNovoState extends State<_MenuNovo> {
  TemaDaNota _tema = const TemaDaNota(cor: CorDaNota.menta);

  @override
  Widget build(BuildContext context) => Container(
    color: _tema.cores(context.cores).surfaceContainer,
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        BotaoIcone(
          LucideIcons.ellipsis,
          rotulo: 'Mais opções',
          fundo: context.cores.accentPrimary,
          cor: context.cores.accentOnPrimary,
          aoTocar: () {},
        ),
        const SizedBox(height: 8),
        MenuSuspenso(
          child: MenuDaNota(
            tema: _tema,
            aoMudar: (t) => setState(() => _tema = t),
            aoEscolher: (_) {},
          ),
        ),
      ],
    ),
  );
}

class _ListaPronta extends StatefulWidget {
  const _ListaPronta();

  @override
  State<_ListaPronta> createState() => _ListaProntaState();
}

class _ListaProntaState extends State<_ListaPronta> {
  static final _secao = modelos.first.secoes.first;
  final _feitos = {_secao.itens.first};

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Container(
      color: c.surfaceContainer,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _secao.titulo,
            style: Textos.itemTitulo.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: 6),
          for (final i in _secao.itens)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  CaixaCheck(
                    solta: true,
                    tamanho: 26,
                    feito: _feitos.contains(i),
                    rotulo: i,
                    aoTocar: () =>
                        setState(() => _feitos.remove(i) || _feitos.add(i)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      i,
                      style: Textos.corpoNota.copyWith(
                        color: _feitos.contains(i)
                            ? c.textSecondary
                            : c.textPrimary,
                        decoration: _feitos.contains(i)
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
