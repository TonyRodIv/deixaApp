import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/icones/icone_duotone.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/rota.dart';
import '../../dados/repositorio.dart';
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
