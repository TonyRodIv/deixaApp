import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/icones/icone_duotone.dart';
import '../../base/movimento.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/rota.dart';
import '../../dados/exemplo.dart';
import '../../dados/repositorio.dart';
import '../inicio/estado.dart';
import 'transferir.dart';

Future<void> abreConta(BuildContext context) =>
    abre(context, Chegada.painelAlto, (_) => const _Conta());

/// Falta o cadastro do app no Google. Até lá, conta a verdade.
void entraComGoogle(BuildContext context) => Aviso.mostra(
  context,
  'Ainda não dá pra entrar com o Google. Por enquanto, tudo fica neste aparelho.',
);

/// "25 notas e 7 lembretes"
String contagem(int notas, int lembretes) => notas + lembretes == 0
    ? 'Nada ainda'
    : [
        if (notas > 0) notas == 1 ? '1 nota' : '$notas notas',
        if (lembretes > 0)
          lembretes == 1 ? '1 lembrete' : '$lembretes lembretes',
      ].join(' e ');

/// Entra e sai do app com dados inventados, que moram só na memória.
Future<void> trocaExemplo(BuildContext context, WidgetRef ref) async {
  final caixa = ProviderScope.containerOf(context, listen: false);
  final nav = Navigator.of(context);
  final x = caixa.read(exemploProvider.notifier);
  if (caixa.read(exemploProvider) != null) {
    x.desliga();
  } else {
    final a = await caixa
        .read(bancoProvider)
        .select(caixa.read(bancoProvider).ajustes)
        .get();
    await x.liga({for (final e in a) e.chave: e.valor});
  }
  nav.popUntil((r) => r.isFirst);
  caixa
    ..invalidate(filtroProvider)
    ..read(casaProvider.notifier).vai(Aba.inicio);
}

/// Sem conta não há de onde sair: aqui a pessoa apaga tudo e recomeça.
Future<void> apagaDados(BuildContext context, WidgetRef ref) async {
  final notas = ref.read(notasProvider).value?.length ?? 0;
  final lembretes = ref.read(lembretesProvider).value?.length ?? 0;
  final sim = await confirma(
    context,
    titulo: 'Apagar tudo do Deixa?',
    texto: [
      if (notas + lembretes > 0) 'Você tem ${contagem(notas, lembretes)}.',
      'Notas, lembretes, fotos e ajustes saem deste celular, e o app volta pro '
          'começo. Não dá pra desfazer. Pra guardar uma cópia, exporte antes.',
    ].join(' '),
    sim: 'Apagar dados',
  );
  if (!sim || !context.mounted) return;
  final repo = ref.read(repoProvider);
  final caixa = ProviderScope.containerOf(context, listen: false);
  Vibra.aviso();
  await repo.apagaTudo();
  imageCache
    ..clear()
    ..clearLiveImages();
  caixa
    ..invalidate(casaProvider)
    ..invalidate(filtroProvider);
}

/// O que se ganha com a conta. Usado aqui e no primeiro uso.
class VantagensDoDrive extends StatelessWidget {
  const VantagensDoDrive({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      LinhaDado(
        icone: Duotone.nota,
        titulo: 'Numa pasta privada',
        apoio: 'O app não vê mais nada do seu Drive',
      ),
      Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Tracejado()),
      LinhaDado(
        icone: Duotone.agenda,
        titulo: 'Em qualquer aparelho',
        apoio: 'Trocou de celular, é só entrar',
      ),
      Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Tracejado()),
      LinhaDado(
        icone: Duotone.hora,
        titulo: 'Funciona sem internet',
        apoio: 'Sobe quando a conexão voltar',
      ),
    ],
  );
}

class _Conta extends ConsumerWidget {
  const _Conta();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notas = ref.watch(notasProvider).value?.length ?? 0;
    final lembretes = ref.watch(lembretesProvider).value?.length ?? 0;
    return PainelAlto(
      titulo: 'Sincronização',
      rodape: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BotaoLargo(
            'Continuar com o Google',
            aoTocar: () => entraComGoogle(context),
          ),
          const SizedBox(height: 8),
          BotaoLargo(
            'Exportar uma cópia',
            tom: TomBotao.secundario,
            aoTocar: () => abreExportar(context),
          ),
        ],
      ),
      filhos: [
        Secao(
          'Agora',
          child: GrupoLinhas([
            (f) => LinhaAjuste(
              forma: f,
              icone: LucideIcons.smartphone,
              titulo: 'Guardado neste aparelho',
              apoio: contagem(notas, lembretes),
            ),
          ]),
        ),
        const SizedBox(height: 24),
        const Secao('Com o Google Drive', vao: 14, child: VantagensDoDrive()),
      ],
    );
  }
}
