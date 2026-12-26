import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/pecas/forma_viva.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/icones/preenchidos.dart';
import '../../base/movimento.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/imagem.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/drive.dart';
import '../../dados/exemplo.dart';
import '../../dados/nuvem.dart';
import '../../dados/repositorio.dart';
import '../inicio/estado.dart';
import 'transferir.dart';

Future<void> abreConta(BuildContext context) =>
    abre(context, Chegada.painelAlto, (_) => const _Conta());

/// Entra com o Google e liga a pasta privada do Drive (drive.appdata). Com uma
/// conta já conectada, troca. Devolve se deu certo.
Future<bool> entraComGoogle(BuildContext context) async {
  final caixa = ProviderScope.containerOf(context, listen: false);
  try {
    final email = await Drive.entra();
    if (email == null) return false;
    await caixa.read(repoProvider).ajusta({contaGuardada: email});
    caixa.invalidate(nuvemProvider);
    if (context.mounted) Aviso.mostra(context, 'Conectado como $email');
    return true;
  } catch (_) {
    if (context.mounted) {
      Aviso.mostra(
        context,
        'Não deu pra entrar com o Google. Confira a internet e tente de novo.',
      );
    }
    return false;
  }
}

/// Só desconecta. O que está no celular e no Drive continua onde está.
Future<void> saiDoGoogle(ProviderContainer caixa) async {
  await caixa.read(repoProvider).ajusta({contaGuardada: ''});
  await Drive.sai();
  caixa.invalidate(nuvemProvider);
}

/// Volta o app pro primeiro dia. A conta sai junto.
Future<void> _zeraCelular(ProviderContainer caixa) async {
  await saiDoGoogle(caixa);
  await caixa.read(repoProvider).apagaTudo();
  imageCache
    ..clear()
    ..clearLiveImages();
  caixa
    ..invalidate(casaProvider)
    ..invalidate(filtroProvider);
}

String _falaDaFalha(Object e) => switch (e) {
  FalhaNoDrive(motivo: MotivoDrive.semAcesso) =>
    'O Deixa perdeu o acesso ao seu Drive. Entre com o Google de novo.',
  FalhaNoDrive(motivo: MotivoDrive.recusou) =>
    'O Google Drive não respondeu direito. Tente de novo daqui a pouco.',
  _ => 'Não deu pra falar com o Drive. Confira a internet e tente de novo.',
};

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
  final caixa = ProviderScope.containerOf(context, listen: false);
  Vibra.aviso();
  await _zeraCelular(caixa);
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

class _Conta extends ConsumerStatefulWidget {
  const _Conta();

  @override
  ConsumerState<_Conta> createState() => _ContaState();
}

class _ContaState extends ConsumerState<_Conta> {
  /// Entrando ou apagando: nada mais pode ser tocado.
  bool _ocupado = false;

  Future<void> _faz(Future<void> Function() f) async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    try {
      await f();
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _sai() async {
    await saiDoGoogle(ProviderScope.containerOf(context, listen: false));
    if (!mounted) return;
    Aviso.mostra(context, 'Você saiu do Google. Suas notas continuam aqui.');
  }

  /// Primeiro o Drive. Se ele falhar, o celular fica como estava.
  Future<void> _apaga({required bool celular}) async {
    final caixa = ProviderScope.containerOf(context, listen: false);
    final navegador = Navigator.of(context);
    final email = Drive.email;
    final sim = await confirma(
      context,
      titulo: celular ? 'Apagar tudo?' : 'Apagar do Drive?',
      texto: celular
          ? 'Tudo que o Deixa guardou no Drive de $email e neste celular vai '
                'ser apagado. Não dá pra desfazer.'
          : 'Tudo que o Deixa guardou no Drive de $email vai ser apagado, e a '
                'conta sai do app. O que está neste celular continua aqui. Não '
                'dá pra desfazer.',
      sim: celular ? 'Apagar tudo' : 'Apagar do Drive',
    );
    if (!sim || !mounted) return;
    Vibra.aviso();
    try {
      await caixa.read(nuvemProvider).apagaTudo();
    } catch (e) {
      if (mounted) Aviso.mostra(context, _falaDaFalha(e));
      return;
    }
    if (celular) {
      await _zeraCelular(caixa);
      if (navegador.mounted) navegador.popUntil((r) => r.isFirst);
      return;
    }
    // Conectada, a conta mandaria tudo de volta.
    await saiDoGoogle(caixa);
    if (mounted) Aviso.mostra(context, 'Apagado do Drive');
  }

  @override
  Widget build(BuildContext context) {
    final conectada = ref.watch(nuvemProvider).conectada;
    final exemplo = ref.watch(exemploProvider) != null;
    final notas = ref.watch(notasProvider).value?.length ?? 0;
    final lembretes = ref.watch(lembretesProvider).value?.length ?? 0;
    final perigo = context.cores.feedbackOnDanger;

    LinhaAjuste apagar(Quatro f, String titulo, String apoio, bool celular) =>
        LinhaAjuste(
          forma: f,
          icone: LucideIcons.trash,
          desenho: IconePreenchido(
            Preenchido.excluir,
            cor: perigo,
            furo: context.cores.surfaceContainer,
            tamanho: 22,
          ),
          titulo: titulo,
          apoio: apoio,
          cor: perigo,
          seta: false,
          aoTocar: () => _faz(() => _apaga(celular: celular)),
        );

    return PainelAlto(
      titulo: 'Sincronização',
      rodape: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!conectada) ...[
            BotaoLargo(
              'Continuar com o Google',
              aoTocar: _ocupado
                  ? null
                  : () => _faz(() => entraComGoogle(context)),
            ),
            const SizedBox(height: 8),
          ],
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
        if (!conectada)
          const Secao('Com o Google Drive', vao: 14, child: VantagensDoDrive())
        else
          IgnorePointer(
            ignoring: _ocupado,
            child: AnimatedOpacity(
              opacity: _ocupado ? .4 : 1,
              duration: Tempos.reconhecer,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Secao(
                    'Conta do Google',
                    child: GrupoLinhas([
                      (f) => LinhaAjuste(
                        forma: f,
                        icone: LucideIcons.cloud,
                        titulo: 'Conectada',
                        apoio: Drive.email,
                      ),
                      (f) => LinhaAjuste(
                        forma: f,
                        icone: LucideIcons.arrow_left_right,
                        titulo: 'Trocar de conta',
                        aoTocar: () => _faz(() => entraComGoogle(context)),
                      ),
                      (f) => LinhaAjuste(
                        forma: f,
                        icone: LucideIcons.log_out,
                        titulo: 'Sair do Google',
                        seta: false,
                        aoTocar: () => _faz(_sai),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 24),
                  Secao(
                    'Apagar dados',
                    child: GrupoLinhas([
                      (f) => apagar(
                        f,
                        'Apagar do Drive',
                        'O que está neste celular continua',
                        false,
                      ),
                      // O exemplo não mexe nos dados de verdade.
                      if (!exemplo)
                        (f) => apagar(
                          f,
                          'Apagar do Drive e do celular',
                          'O app volta pro começo',
                          true,
                        ),
                    ]),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
