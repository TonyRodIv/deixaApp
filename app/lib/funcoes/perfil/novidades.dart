import 'package:flutter/material.dart' show Theme, Brightness;
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/cantos/cantos.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/icones/icone_vivo.dart';
import '../../base/icones/preenchidos.dart';
import '../../base/movimento.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/noir.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/toque.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';
import '../../nativo/nativo.dart';
import '../inicio/barra.dart';
import '../inicio/estado.dart';
import '../lembretes/criar_rapido.dart';
import '../notas/modelos.dart';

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

/// As 3 últimas versões. A primeira é a de agora. Um teste cobra os dois. Toda
/// versão nova entra aqui, com atalho e, se der, uma prévia.
final novidades = <(String, List<Novidade>)>[
  (
    '1.0.2',
    [
      Novidade(
        'Voltar pro Início ficou claro',
        'Fora do Início, o botão da esquerda vira uma casinha. A sua foto é '
            'sempre o Perfil e não muda mais de lugar nem de desenho.',
        previa: (_) => const _Barra(),
        atalho: 'Ver no Perfil',
        icone: LucideIcons.user,
        ir: (_, casa) => casa.vai(Aba.perfil),
      ),
      Novidade(
        'Criar lembrete cresce com o dedo',
        'Puxe um pouco pra cima e o mesmo painel mostra dia, hora, aviso e o '
            'resto. A frase continua no lugar. Puxe pra baixo e ele recolhe.',
        atalho: 'Criar um lembrete',
        icone: LucideIcons.bell_plus,
        ir: (context, _) => abreCriarRapido(context),
      ),
    ],
  ),
  (
    '1.0.1',
    [
      Novidade(
        'Widgets que mudam de formato',
        'São 7 famílias. Estique ou encolha na tela inicial e cada uma mostra '
            'mais ou menos coisa.',
        previa: (_) => const _Widgets(),
        atalho: 'Pôr na tela inicial',
        icone: LucideIcons.plus,
        ir: (context, _) async {
          if (!await Nativo.fixaWidget('AGENDA') && context.mounted) {
            Aviso.mostra(
              context,
              'Segure o dedo na tela inicial do celular e escolha Widgets.',
            );
          }
        },
      ),
      Novidade(
        'A lista anda junto com o dia',
        'Os lembretes deslizam pro mesmo lado da data. Toque nas setas pra '
            'ver.',
        previa: (_) => const _DiaQueAnda(),
        atalho: 'Ver na agenda',
        icone: LucideIcons.list_checks,
        ir: (_, casa) => casa.agenda(),
      ),
      Novidade(
        'Pílulas com ícone de duas camadas',
        'Os ícones do cabeçalho ficaram maiores e no mesmo estilo do resto do '
            'app.',
        previa: (_) => const _Pilulas(),
        atalho: 'Ver no Início',
        icone: LucideIcons.house,
        ir: (_, casa) => casa
          ..lado(notas: false)
          ..vai(Aba.inicio),
      ),
      Novidade(
        'Um X pra sair dos formatos',
        'O B abre os formatos do texto e o X volta pra barra curta.',
        previa: (_) => const _BarraQueAbre(),
        atalho: 'Criar uma nota',
        icone: LucideIcons.file_plus,
        ir: (context, _) => abreModelos(context),
      ),
      const Novidade(
        'Melhor com pouca bateria',
        'Os painéis sobem de baixo mesmo com a economia ligada, e o fundo de '
            'estrelas não some mais. Ligou ou desligou no celular, o app muda '
            'na hora.',
      ),
      const Novidade(
        'Abertura nova',
        'O app abre com o nome, e o Início chega inteiro, sem carregar aos '
            'pedaços.',
      ),
    ],
  ),
  (
    '1.0.0',
    [
      const Novidade(
        'O começo de tudo',
        'Lembretes escritos do jeito que você fala, notas com checklist, fotos '
            'e código, avisos na hora certa e o calendário do celular junto.',
      ),
    ],
  ),
];

Future<void> abreNovidades(BuildContext context) {
  _viu(ProviderScope.containerOf(context).read(repoProvider));
  return abre(context, Chegada.painelAlto, (_) => const _Novidades());
}

Future<void> _viu(Repositorio r) => r.ajusta({'novidades': novidades.first.$1});

/// Aparece no Perfil depois de atualizar. Some ao abrir ou ao dispensar.
class ConviteNovidades extends ConsumerWidget {
  const ConviteNovidades({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(ajustesProvider).value;
    final c = context.cores;
    return Aparece(
      se: a != null && a.comecou && a.novidades != novidades.first.$1,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Bloquinho(
          icone: const IconeVivo(Duotone.anonovo, tamanho: 36),
          titulo: 'O Deixa atualizou',
          apoio: 'Veja o que mudou',
          fim: Row(
            children: [
              BotaoIcone(
                LucideIcons.x,
                rotulo: 'Agora não',
                fundo: c.surfaceContainer,
                largura: 40,
                tamanho: 18,
                cor: c.textSecondary,
                aoTocar: () => _viu(ref.read(repoProvider)),
              ),
              Pilula(
                texto: 'Ver',
                tom: TomBotao.primario,
                aoTocar: () => abreNovidades(context),
              ),
            ],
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
                      i == 0 ? 'Versão $versao, a de agora' : 'Versão $versao',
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

class _DiaQueAnda extends StatefulWidget {
  const _DiaQueAnda();

  @override
  State<_DiaQueAnda> createState() => _DiaQueAndaState();
}

class _DiaQueAndaState extends State<_DiaQueAnda> {
  static const _dias = [
    (
      'Agenda de quinta',
      [
        ('09:00', Duotone.pessoal, 'Ligar pra Ana'),
        ('14:30', Duotone.ideias, 'Organizar ideias'),
      ],
    ),
    (
      'Agenda de sexta',
      [
        ('10:00', Duotone.agenda, 'Planejar a semana'),
        ('18:00', Duotone.lembrete, 'Buscar encomenda'),
      ],
    ),
    (
      'Agenda de sábado',
      [
        ('11:00', Duotone.pessoal, 'Almoço em família'),
        ('16:00', Duotone.hora, 'Regar as plantas'),
      ],
    ),
  ];
  int _dia = 0, _sentido = 1;

  void _anda(int d) => setState(() {
    _sentido = d;
    _dia = (_dia + d) % _dias.length;
  });

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final (titulo, itens) = _dias[_dia];
    Widget seta(IconData i, String r, int d) => BotaoIcone(
      i,
      rotulo: r,
      fundo: c.surfaceContainerHigh,
      largura: 44,
      altura: 44,
      aoTocar: () => _anda(d),
    );
    return Container(
      color: c.surfaceContainer,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: TextoQueTroca(
                    titulo,
                    sentido: _sentido,
                    estilo: Textos.campoPrincipal.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              seta(LucideIcons.chevron_left, 'Dia anterior', -1),
              const SizedBox(width: Espacos.grupo),
              seta(LucideIcons.chevron_right, 'Próximo dia', 1),
            ],
          ),
          const SizedBox(height: 8),
          ClipRect(
            child: AndaPraLado(
              passo: _dia,
              sentido: _sentido,
              distancia: .4,
              child: Column(
                children: [
                  for (final (i, (hora, icone, nome)) in itens.indexed) ...[
                    if (i > 0) const Tracejado(),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          Text(
                            hora,
                            style: Textos.apoioTexto.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 14),
                          IconeDuotone(icone),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              nome,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Textos.itemTitulo.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Antes e agora, lado a lado.
class _Pilulas extends StatelessWidget {
  const _Pilulas();

  @override
  Widget build(BuildContext context) {
    Widget linha(String quando, Widget pilula) => Row(
      children: [
        SizedBox(
          width: 64,
          child: Text(
            quando,
            style: Textos.apoioTexto.copyWith(color: Paleta.neutral300),
          ),
        ),
        Flexible(
          child: FittedBox(fit: BoxFit.scaleDown, child: pilula),
        ),
      ],
    );
    return SobreNoir(
      child: ColoredBox(
        color: Paleta.neutral950,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              linha(
                'Antes',
                const PilulaNoir(
                  '3 lembretes',
                  foto: Icon(
                    LucideIcons.bell,
                    size: 24,
                    color: Paleta.neutral0,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              linha(
                'Agora',
                const PilulaNoir('3 lembretes', icone: Duotone.lembrete),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarraQueAbre extends StatefulWidget {
  const _BarraQueAbre();

  @override
  State<_BarraQueAbre> createState() => _BarraQueAbreState();
}

class _BarraQueAbreState extends State<_BarraQueAbre> {
  bool _aberta = false;
  String _formato = 'b';

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    Widget negrito(Color x) => IconeNegrito(cor: x);
    return Container(
      color: c.surfaceContainer,
      padding: const EdgeInsets.all(20),
      child: AnimatedSwitcher(
        duration: Movimento.tempo(context, Tempos.troca),
        switchInCurve: Curvas.entra,
        switchOutCurve: const Interval(.4, 1, curve: Curvas.sai),
        layoutBuilder: (atual, antes) => Stack(
          alignment: Alignment.centerLeft,
          children: [...semRepetir(antes, atual), ?atual],
        ),
        child: _aberta
            ? Row(
                key: const ValueKey(true),
                children: [
                  Toque(
                    aoTocar: () => setState(() => _aberta = false),
                    rotulo: 'Fechar formatos',
                    child: FormaViva(
                      altura: 46,
                      largura: 44,
                      alinha: Alignment.center,
                      cor: c.accentPrimary,
                      cantos: const Quatro.todos(24),
                      child: Icon(
                        LucideIcons.x,
                        size: 20,
                        color: c.accentOnPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: GrupoConectado<String>(
                      altura: 46,
                      fundo: c.surfaceContainerHigh,
                      partes: [
                        Parte('b', rotulo: 'Negrito', desenho: negrito),
                        const Parte(
                          'i',
                          rotulo: 'Itálico',
                          icone: LucideIcons.italic,
                        ),
                        const Parte(
                          'u',
                          rotulo: 'Sublinhado',
                          icone: LucideIcons.underline,
                        ),
                        const Parte(
                          'h',
                          rotulo: 'Título',
                          icone: LucideIcons.heading_1,
                        ),
                        const Parte(
                          'l',
                          rotulo: 'Lista',
                          icone: LucideIcons.list,
                        ),
                      ],
                      ativo: (v) => v == _formato,
                      aoEscolher: (v) => setState(() => _formato = v),
                    ),
                  ),
                ],
              )
            : SizedBox(
                key: const ValueKey(false),
                width: 142,
                child: GrupoConectado<int>(
                  altura: 46,
                  fundo: c.surfaceContainerHigh,
                  partes: [
                    Parte(0, rotulo: 'Formatar', desenho: negrito),
                    const Parte(
                      1,
                      rotulo: 'Inserir bloco',
                      icone: LucideIcons.list_plus,
                    ),
                    const Parte(
                      2,
                      rotulo: 'Colocar foto',
                      icone: LucideIcons.image,
                    ),
                  ],
                  ativo: (_) => false,
                  aoEscolher: (v) {
                    if (v == 0) setState(() => _aberta = true);
                  },
                ),
              ),
      ),
    );
  }
}

/// O botão da esquerda antes e depois de sair do Início.
class _Barra extends StatefulWidget {
  const _Barra();

  @override
  State<_Barra> createState() => _BarraState();
}

class _BarraState extends State<_Barra> {
  bool _fora = false;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Container(
      color: c.surfaceContainer,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          GrupoConectado<bool>(
            altura: 46,
            fundo: c.surfaceContainerHigh,
            partes: const [
              Parte(false, texto: 'No Início'),
              Parte(true, texto: 'No Perfil'),
            ],
            ativo: (v) => v == _fora,
            aoEscolher: (v) => setState(() => _fora = v),
          ),
          const SizedBox(height: 20),
          BarraDesenho(emCasa: !_fora),
        ],
      ),
    );
  }
}
