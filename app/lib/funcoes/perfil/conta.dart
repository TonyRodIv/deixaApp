import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/icones/icone_duotone.dart';
import '../../base/movimento.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/imagem.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/rota.dart';
import '../../dados/drive.dart';
import '../../dados/exemplo.dart';
import '../../dados/nuvem.dart';
import '../../dados/repositorio.dart';
import '../inicio/estado.dart';
import 'transferir.dart';

Future<void> abreConta(BuildContext context) =>
    abre(context, Chegada.painelAlto, (_) => const _Conta());

/// Entra com o Google e liga a pasta privada do Drive (drive.appdata).
/// Falta só o cadastro do app no Google Cloud: docs/drive.md.
Future<void> entraComGoogle(BuildContext context) async {
  // Sem o cadastro, tentar só daria erro.
  if (Drive.clienteWeb.isEmpty) {
    return Aviso.mostra(
      context,
      'Ainda não dá pra entrar com o Google. Por enquanto, tudo fica neste '
      'aparelho.',
    );
  }
  try {
    final conta = await Drive.entra();
    if (conta == null || !context.mounted) return;
    ProviderScope.containerOf(context, listen: false).invalidate(nuvemProvider);
    Aviso.mostra(context, 'Conectado como ${conta.email}.');
  } catch (_) {
    if (!context.mounted) return;
    Aviso.mostra(
      context,
      'Não deu pra entrar com o Google agora. Tenta de novo daqui a pouco.',
    );
  }
}

/// "25 notas e 7 lembretes"
String contagem(int notas, int lembretes) => notas + lembretes == 0
    ? 'Nada ainda'
    : [
        if (notas > 0) notas == 1 ? '1 nota' : '$notas notas',
        if (lembretes > 0)
          lembretes == 1 ? '1 lembrete' : '$lembretes lembretes',
      ].join(' e ');

/// Entra e sai do app com dados inventados. Eles moram só na memória, mas
/// voltam a cada abertura até a pessoa sair.
Future<void> trocaExemplo(BuildContext context, WidgetRef ref) async {
  final caixa = ProviderScope.containerOf(context, listen: false);
  final nav = Navigator.of(context);
  if (caixa.read(exemploProvider) != null) {
    await desligaExemplo(caixa);
  } else {
    await ligaExemplo(caixa);
  }
  nav.popUntil((r) => r.isFirst);
  caixa
    ..invalidate(filtroProvider)
    ..read(casaProvider.notifier).vai(Aba.inicio);
}

/// Sem conta, nada fica guardado fora do celular: sair apaga tudo, e o painel
/// avisa antes.
Future<void> sai(BuildContext context, WidgetRef ref) async {
  // Direto do banco: a lista de notas só carrega quando alguém abre Notas.
  final b = ref.read(bancoProvider);
  final notas = (await b.select(b.notas).get()).length;
  final lembretes = (await b.select(b.lembretes).get()).length;
  if (!context.mounted) return;
  final sim = await confirma(
    context,
    topo: Avatar(ref.read(ajustesProvider).value?.foto ?? '', tamanho: 64),
    titulo: 'Deseja sair?',
    texto: notas + lembretes == 0
        ? 'Seus ajustes saem deste celular, e o app volta pro começo.'
        : 'Você vai perder tudo. Pra não perder, exporte uma cópia dos seus '
              'dados antes.',
    sim: 'Sair',
    nao: 'Continuar aqui',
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
