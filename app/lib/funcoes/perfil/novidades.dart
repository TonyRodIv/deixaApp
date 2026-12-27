import 'dart:async';

import 'package:flutter/rendering.dart';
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
import '../../dados/sincroniza.dart';
import '../inicio/estado.dart';
import '../lembretes/criar_rapido.dart';
import 'conta.dart';
import 'previas.dart';
import 'toque.dart';

/// Uma coisa nova. [previa] é obrigatória e usa as peças de verdade do app:
/// assim ela nunca fica diferente do que a pessoa vai encontrar.
class Novidade {
  const Novidade(
    this.titulo,
    this.texto, {
    required this.previa,
    this.atalho,
    this.icone,
    this.ir,
  });
  final String titulo, texto;
  final WidgetBuilder previa;

  /// O botão que leva até a novidade. Recebe o Início já na frente.
  final String? atalho;
  final IconData? icone;
  final void Function(BuildContext context, Casa casa)? ir;
}

/// O que esta versão tem de mais legal, em um título e duas linhas. Aparece pra
/// quem está instalando. Nulo quando não tem nada que mereça: aí vai uma dica.
/// Com foto, ela fica em `tool/destaque.webp`.
const Destaque? destaque = Destaque(
  'Suas notas no Google Drive',
  'Trocou de celular? Entre com a mesma conta e tudo volta.',
  'nuvem',
);

/// As 3 últimas versões. A primeira é a atual. Um teste cobra os dois. Toda
/// versão nova entra aqui, com atalho e prévia.
final novidades = <(String, List<Novidade>)>[
  (
    '2.1.1',
    [
      Novidade(
        'Suas notas no Google Drive',
        'Notas, fotos e lembretes ficam guardados na sua conta e aparecem em '
            'outro aparelho com o mesmo login. Continua opcional.',
        previa: (_) => const PreviaDrive(),
        atalho: 'Abrir Sincronização',
        icone: LucideIcons.cloud,
        ir: (c, _) => abreConta(c),
      ),
      Novidade(
        'Você escolhe qual versão fica',
        'Se a mesma nota mudar em dois aparelhos antes de sincronizar, o app '
            'guarda as duas e pergunta.',
        previa: (_) => const PreviaVersoes(),
      ),
      Novidade(
        'Aviso de falta de sincronização',
        'Depois de 12 horas sem conseguir sincronizar, o Início mostra há '
            'quanto tempo. Tudo continua salvo no celular.',
        previa: (_) => const PreviaSemSincronizar(),
      ),
      Novidade(
        'Curiosidades nos feriados',
        'Abra um feriado no Calendário pra ver uma. No dia seguinte aparece '
            'outra.',
        previa: (_) => const PreviaCuriosidade(),
        atalho: 'Ver o calendário',
        icone: LucideIcons.calendar,
        ir: (_, casa) => casa.vai(Aba.calendario),
      ),
      Novidade(
        'Atalhos na escolha de ícone',
        'Toque em uma categoria e a lista vai até ela. O painel cresce '
            'quando você rola.',
        previa: (_) => const PreviaAtalhos(),
      ),
      Novidade(
        'Listas com o fim suave',
        'O que rola passa desfocado atrás do título e dos botões, em vez de '
            'ser cortado.',
        previa: (_) => const PreviaFimSuave(),
      ),
    ],
  ),
  (
    '2.1.0',
    [
      Novidade(
        'Notificação ou tela cheia',
        'Agora você escolhe em cada lembrete como ele avisa. O que está no '
            'Perfil vale pros novos.',
        previa: (_) => const PreviaModo(),
        atalho: 'Criar lembrete',
        icone: LucideIcons.alarm_clock,
        ir: (c, _) => abreCriarRapido(c),
      ),
      Novidade(
        'Anotação no lembrete',
        'Guarde telefone, link ou detalhe junto do lembrete. O link abre no '
            'toque.',
        previa: (_) => const PreviaAnotacao(),
        atalho: 'Criar lembrete',
        icone: LucideIcons.text_align_start,
        ir: (c, _) => abreCriarRapido(c),
      ),
      Novidade(
        'Local atual e escolha no mapa',
        'Use onde você está ou arraste o mapa até o ponto certo. A busca '
            'mostra primeiro os lugares perto de você.',
        previa: (_) => const PreviaEscolheLocal(),
        atalho: 'Criar lembrete',
        icone: LucideIcons.map_pin,
        ir: (c, _) => abreCriarRapido(c),
      ),
      Novidade(
        'Compromissos com todos os dados',
        'O evento do calendário do celular mostra início, término, anfitrião, '
            'pessoas e o app da reunião, como Discord ou Google Meet.',
        previa: (_) => const PreviaEvento(),
        atalho: 'Ver o calendário',
        icone: LucideIcons.calendar,
        ir: (_, casa) => casa.vai(Aba.calendario),
      ),
      Novidade(
        'Entrar com o Google',
        'Conecte sua conta em Sincronização, com a foto e o nome dela.',
        previa: (_) => const PreviaConta(),
        atalho: 'Abrir Sincronização',
        icone: LucideIcons.cloud,
        ir: (c, _) => abreConta(c),
      ),
      Novidade(
        'Nota criada dentro do lembrete',
        'Em Nota, toque em Criar nota simples. Ela já fica conectada e '
            'aparece em Notas.',
        previa: (_) => const PreviaNotaSimples(),
      ),
      Novidade(
        'Ícones por categoria',
        'Os ícones estão separados por assunto, e chegou o de alarme.',
        previa: (_) => const PreviaIcones(),
      ),
      Novidade(
        'Abrir e fechar sem travar',
        'As animações não pulam mais o começo quando você acabou de abrir o '
            'app.',
        previa: (_) => const PreviaAnimacao(),
      ),
      Novidade(
        'Aviso de versão nova',
        'Quando sair uma atualização, você recebe uma notificação, mesmo com '
            'o app fechado.',
        previa: (_) => const PreviaVersaoNova(),
      ),
      Novidade(
        'Tela cheia mais confiável',
        'O lembrete em tela cheia não atrasa mais com o celular parado e não '
            'some quando a tela apaga.',
        previa: (_) => const PreviaTocando(),
      ),
      Novidade(
        'Topo igual nos dois temas',
        'O topo do Início, do Calendário e do Perfil é quase preto também no '
            'tema claro.',
        previa: (_) => const PreviaTopo(claro: true),
      ),
    ],
  ),
  (
    '2.0.5',
    [
      Novidade(
        'Todo lembrete avisa na hora',
        'Antes, quem deixava 10 minutos antes não recebia nada na hora. Agora '
            'o aviso antes é um extra, e você escolhe quanto tempo.',
        previa: (_) => const PreviaAvisoAntes(),
        atalho: 'Criar lembrete',
        icone: LucideIcons.bell,
        ir: (c, _) => abreCriarRapido(c),
      ),
      Novidade(
        'Aviso ao chegar ou ao sair',
        'Com um endereço no lembrete, escolha se ele avisa quando você chega, '
            'quando você sai ou se não avisa.',
        previa: (_) => const PreviaAvisoDoLocal(),
        atalho: 'Criar lembrete',
        icone: LucideIcons.map_pin,
        ir: (c, _) => abreCriarRapido(c),
      ),
      Novidade(
        'Tela cheia com o celular bloqueado',
        'O lembrete aparece por cima do bloqueio e toca mesmo no silencioso. '
            'O sino e o relógio agora se mexem.',
        previa: (_) => const PreviaTocando(),
        atalho: 'Ver a tela cheia',
        icone: LucideIcons.bell_ring,
        ir: (c, casa) {
          casa.vai(Aba.perfil);
          abreToque(c);
        },
      ),
      Novidade(
        'Fundo da nota por igual',
        'Linhas, grade e pontos têm o mesmo tamanho na folha toda, e ligar o '
            'fundo não tira o texto do lugar.',
        previa: (_) => const PreviaPapel(),
      ),
      Novidade(
        'Tema escuro mais escuro',
        'O topo do Início, do Calendário e do Perfil agora é quase preto e se '
            'separa melhor do painel.',
        previa: (_) => const PreviaTopo(),
      ),
      Novidade(
        'Digite a hora',
        'Toque na hora ou nos minutos do lembrete e escreva o número. As '
            'setas continuam de 5 em 5.',
        previa: (_) => const PreviaHora(),
      ),
      Novidade(
        'Nomes longos sem letra miúda',
        'No topo da tela, o nome comprido agora é cortado e a letra fica do '
            'tamanho normal.',
        previa: (_) => const PreviaNomeLongo(),
      ),
      Novidade(
        'Configurações sempre à vista',
        'Ao rolar o Perfil, o título fica preso no alto.',
        previa: (_) => const PreviaConfiguracoes(),
        atalho: 'Ver no Perfil',
        icone: LucideIcons.user,
        ir: (_, casa) => casa.vai(Aba.perfil),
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
  // Uma nota com duas versões espera a escolha da pessoa.
  if (ref.watch(conflitosProvider).isNotEmpty) return true;
  return ref.watch(
    ajustesProvider.select((a) {
      final v = a.value;
      return v != null && v.comecou && v.novidades != novidades.first.$1;
    }),
  );
});

final temConviteNovidadesProvider = Provider<bool>((ref) {
  final a = ref.watch(ajustesProvider).value;
  return a != null && a.comecou && a.novidades != novidades.first.$1;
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
class CartaoNovidades extends ConsumerStatefulWidget {
  const CartaoNovidades({super.key});

  @override
  ConsumerState<CartaoNovidades> createState() => _ConviteState();
}

class _ConviteState extends ConsumerState<CartaoNovidades> {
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
    var q = 0;
    for (final (i, p) in _partes.indexed) {
      final b = p.currentContext?.findRenderObject();
      // Conta o topo preso: é onde a parte encosta nele.
      final onde = b == null
          ? null
          : RenderAbstractViewport.maybeOf(b)?.getOffsetToReveal(b, 0).offset;
      if (onde != null && onde <= n.metrics.pixels + 80) q = i;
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
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: ClipPath(
            clipper: ShapeBorderClipper(shape: Cantos.todos(Raios.xl)),
            child: n.previa(context),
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
