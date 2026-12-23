import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/cantos/cantos.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/icones/icone_vivo.dart';
import '../../base/movimento.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/atualiza.dart';
import '../../dados/repositorio.dart';
import '../inicio/estado.dart';
import 'toque.dart';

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

/// O que esta versão tem de mais legal, em um título e duas linhas. Aparece pra
/// quem está instalando. Nulo quando não tem nada que mereça: aí vai uma dica.
/// Com foto, ela fica em `tool/destaque.webp`.
const Destaque? destaque = Destaque(
  'Lembrete em tela cheia',
  'Ele toca até você responder. Ligue no Perfil, em Avisos.',
  'lembrete',
);

/// As 3 últimas versões. A primeira é a atual. Um teste cobra os dois. Toda
/// versão nova entra aqui, com atalho e, se der, uma prévia.
final novidades = <(String, List<Novidade>)>[
  (
    '2.0.3',
    [
      Novidade(
        'Lembrete em tela cheia',
        'Na hora, ele ocupa a tela e toca até você responder. Ligue e escolha '
            'o toque no Perfil.',
        atalho: 'Escolher o toque',
        icone: LucideIcons.bell_ring,
        ir: (c, casa) {
          casa.vai(Aba.perfil);
          abreToque(c);
        },
      ),
      Novidade(
        'Só o que falta hoje',
        'Toque na contagem do Início pra ver só os lembretes de hoje ou só os '
            'atrasados.',
        atalho: 'Ver a agenda',
        icone: LucideIcons.list_checks,
        ir: (_, casa) => casa.foca(Foco.hoje),
      ),
      const Novidade(
        'Notas importadas na sua frente',
        'Depois de importar, o app já mostra o que chegou.',
      ),
      const Novidade(
        'Checklist com espaço',
        'Com linhas ou quadriculado na nota, os itens ficam do tamanho normal '
            'e o fundo se ajusta a eles.',
      ),
      const Novidade(
        'Melhorias visuais',
        'Painéis mais fluidos, menu mais limpo e correção do tema que voltava '
            'pro claro.',
      ),
    ],
  ),
  (
    '2.0.2',
    [
      const Novidade(
        'Dia e hora mais fáceis de ler',
        'Ao escrever um lembrete, as palavras coloridas não encostam mais nas '
            'outras.',
      ),
      Novidade(
        'Fixe ou exclua sem abrir a nota',
        'Segure uma nota na lista pra fixar, desafixar ou excluir.',
        atalho: 'Ver as notas',
        icone: LucideIcons.file_text,
        ir: (_, casa) => casa.notas(),
      ),
      Novidade(
        'Capa da nota mais fácil de mexer',
        'Segure na capa: Trocar e Ajustar ficam lado a lado.',
      ),
      Novidade(
        'Sair avisa o que você perde',
        'Antes de sair, o app avisa que tudo some e lembra de exportar uma '
            'cópia.',
        atalho: 'Ver no Perfil',
        icone: LucideIcons.user,
        ir: (_, casa) => casa.vai(Aba.perfil),
      ),
    ],
  ),
  (
    '2.0.1',
    [
      const Novidade(
        'O Deixa se atualiza sozinho',
        'A versão nova baixa no Wi-Fi e aparece no Perfil. Você só toca pra '
            'instalar.',
      ),
      Novidade(
        'Sobre no fim do Perfil',
        'Veja a versão do app e procure atualizações quando quiser.',
        atalho: 'Ver no Perfil',
        icone: LucideIcons.user,
        ir: (_, casa) => casa.vai(Aba.perfil),
      ),
      Novidade(
        'Categorias com cor e ícone',
        'O nome da categoria na nota ganhou a cor dela. Na hora de trocar, '
            'cada uma mostra o próprio ícone.',
        atalho: 'Ver as notas',
        icone: LucideIcons.file_text,
        ir: (_, casa) => casa.notas(),
      ),
      const Novidade(
        'Mais espaço no tablet em pé',
        'O que você abre usa a tela toda, com os botões na lateral. Deitado, '
            'continuam as duas colunas.',
      ),
      const Novidade(
        'Tela firme no celular',
        'O app fica em pé mesmo com o celular virado. No tablet, ele gira.',
      ),
      const Novidade(
        'Linhas e quadriculado mais leves',
        'O desenho do fundo da nota aparece menos, e o texto fica na frente.',
      ),
    ],
  ),
];

Future<void> abreNovidades(BuildContext context) {
  _viu(ProviderScope.containerOf(context).read(repoProvider));
  return abre(context, Chegada.painelAlto, (_) => const _Novidades());
}

Future<void> _viu(Repositorio r) => r.ajusta({'novidades': novidades.first.$1});

/// Tem versão nova pra ver ou pra instalar. É o pontinho na foto da barra.
final temNovidadeProvider = Provider<bool>((ref) {
  final fase = ref.watch(atualizaProvider.select((a) => a.fase));
  if (fase == Fase.pronta) return true;
  return ref.watch(
    ajustesProvider.select((a) {
      final v = a.value;
      return v != null && v.comecou && v.novidades != novidades.first.$1;
    }),
  );
});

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
              Navigator.of(context).popUntil((r) => r.isFirst);
              final nav = Navigator.of(context, rootNavigator: true);
              n.ir!(nav.overlay!.context, casa);
            },
          ),
        ],
      ],
    );
  }
}
