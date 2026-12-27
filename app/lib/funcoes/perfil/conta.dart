import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
import '../../dados/sincroniza.dart';
import '../../base/frase/datas.dart';
import '../inicio/estado.dart';
import '../notas/versoes.dart';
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
    await caixa.read(sincProvider.notifier).semSincronizar(() async {
      await _esqueceDono(caixa);
      await caixa.read(repoProvider).ajusta({contaGuardada: email});
    });
    caixa.invalidate(nuvemProvider);
    unawaited(caixa.read(sincProvider.notifier).sincroniza(pediu: true));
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
  await caixa.read(sincProvider.notifier).semSincronizar(() async {
    await _esqueceDono(caixa);
    await caixa.read(repoProvider).ajusta({contaGuardada: ''});
    await Drive.sai();
  });
  caixa.invalidate(nuvemProvider);
}

/// Nome, foto e horário eram da conta que saiu.
Future<void> _esqueceDono(ProviderContainer caixa) async {
  final repo = caixa.read(repoProvider);
  final foto = caixa.read(ajustesProvider).value?.contaFoto ?? '';
  await repo.ajusta({
    contaNome: '',
    contaFoto: '',
    'sincronizou': '',
    'avisoSinc': '',
  });
  await repo.apagaFotoSemUso(foto);
}

/// A pessoa pediu. Se não der, diz por quê e lembra que nada se perdeu.
Future<void> sincronizaAgora(BuildContext context) async {
  final caixa = ProviderScope.containerOf(context, listen: false);
  Vibra.leve();
  await caixa.read(sincProvider.notifier).sincroniza(pediu: true);
  final s = caixa.read(sincProvider);
  if (s.fase == FaseSinc.parada) Vibra.sucesso();
  if (s.fase != FaseSinc.falhou || !context.mounted) return;
  Aviso.mostra(context, falaDaFalha(s.falha));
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

String falaDaFalha(MotivoDrive? m) => switch (m) {
  MotivoDrive.semAcesso =>
    'O Deixa perdeu o acesso ao seu Drive. Entre com o Google de novo.',
  MotivoDrive.recusou =>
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
  final noDrive = ref.read(nuvemProvider).conectada;
  final falta = ref.read(sincProvider).falta;
  if (!context.mounted) return;
  final sim = await confirma(
    context,
    topo: Avatar(ref.read(ajustesProvider).value?.foto ?? '', tamanho: 64),
    titulo: 'Sair do Deixa?',
    texto: notas + lembretes == 0
        ? 'Seus ajustes saem deste celular, e o app volta pro começo.'
        : noDrive && !falta
        ? '${contagem(notas, lembretes)} saem deste celular e continuam no '
              'seu Drive. Pra ver de novo, entre com a mesma conta.'
        : '${contagem(notas, lembretes)} vão ser apagados deste celular. '
              '${noDrive ? 'Sincronize' : 'Exporte uma cópia'} antes, se '
              'quiser guardar.',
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
        apoio: 'Envia quando a conexão voltar',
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
      await caixa
          .read(sincProvider.notifier)
          .semSincronizar(caixa.read(nuvemProvider).apagaTudo);
    } catch (e) {
      if (mounted)
        Aviso.mostra(context, falaDaFalha(e is FalhaNoDrive ? e.motivo : null));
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

  Future<void> _escolhe(String chave, bool v) async {
    await ref.read(repoProvider).ajusta({chave: v ? 'sim' : 'nao'});
    // Ligar algo que manda mais coisa vale já. Desligar só vale dali em diante.
    if (chave == 'sincWifi' ? !v : v) {
      unawaited(ref.read(sincProvider.notifier).sincroniza());
    }
  }

  @override
  Widget build(BuildContext context) {
    final conectada = ref.watch(nuvemProvider).conectada;
    final exemplo = ref.watch(exemploProvider) != null;
    final s = ref.watch(sincProvider);
    return PainelAlto(
      titulo: 'Sincronização',
      rodape: conectada
          ? BotaoLargo(
              s.fase == FaseSinc.rodando
                  ? 'Sincronizando...'
                  : s.falha == MotivoDrive.semAcesso
                  ? 'Entrar de novo'
                  : 'Sincronizar agora',
              aoTocar: _ocupado || exemplo || s.fase == FaseSinc.rodando
                  ? null
                  : s.falha == MotivoDrive.semAcesso
                  ? () => _faz(() => entraComGoogle(context))
                  : () => sincronizaAgora(context),
            )
          : BotaoLargo(
              'Continuar com o Google',
              aoTocar: _ocupado
                  ? null
                  : () => _faz(() => entraComGoogle(context)),
            ),
      filhos: conectada
          ? [
              IgnorePointer(
                ignoring: _ocupado,
                child: AnimatedOpacity(
                  opacity: _ocupado ? .4 : 1,
                  duration: Tempos.reconhecer,
                  child: _ligada(context, s, exemplo),
                ),
              ),
            ]
          : [
              Secao(
                'Agora',
                child: GrupoLinhas([
                  (f) => LinhaAjuste(
                    forma: f,
                    icone: LucideIcons.smartphone,
                    titulo: 'Guardado neste aparelho',
                    apoio: contagem(
                      ref.watch(notasProvider).value?.length ?? 0,
                      ref.watch(lembretesProvider).value?.length ?? 0,
                    ),
                  ),
                  _exporta,
                ]),
              ),
              const SizedBox(height: 24),
              const Secao(
                'Com o Google Drive',
                vao: 14,
                child: VantagensDoDrive(),
              ),
            ],
    );
  }

  Widget _exporta(Quatro f) => LinhaAjuste(
    forma: f,
    icone: LucideIcons.upload,
    titulo: 'Exportar uma cópia',
    aoTocar: () => abreExportar(context),
  );

  Widget _ligada(BuildContext context, EstadoSinc s, bool exemplo) {
    final a = ref.watch(ajustesProvider).value ?? const Escolhas({});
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
    LinhaAjuste chave(
      Quatro f,
      IconData icone,
      String titulo,
      String chave,
      bool ligado,
    ) => LinhaAjuste(
      forma: f,
      icone: icone,
      titulo: titulo,
      aoTocar: () => _escolhe(chave, !ligado),
      fim: Interruptor(
        ligado: ligado,
        rotulo: titulo,
        aoMudar: (v) => _escolhe(chave, v),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Dono(a),
        const SizedBox(height: 20),
        const ConviteVersoes(),
        Secao(
          'Google Drive',
          child: GrupoLinhas([(f) => _Situacao(f, s, a, exemplo: exemplo)]),
        ),
        const SizedBox(height: 16),
        const Secao('Espaço no Drive', child: _Espaco()),
        const SizedBox(height: 16),
        Secao(
          'Quando',
          child: GrupoLinhas([
            (f) => chave(
              f,
              LucideIcons.refresh_cw,
              'Sincronizar sozinho',
              'sincSozinho',
              a.sincSozinho,
            ),
            (f) => chave(
              f,
              LucideIcons.wifi,
              'Só no Wi-Fi',
              'sincWifi',
              a.sincSoWifi,
            ),
            (f) => chave(
              f,
              LucideIcons.image,
              'Incluir fotos',
              'sincFotos',
              a.sincFotos,
            ),
          ]),
        ),
        const SizedBox(height: 16),
        Secao(
          'Conta',
          child: GrupoLinhas([
            (f) => LinhaAjuste(
              forma: f,
              icone: LucideIcons.user_cog,
              titulo: 'Trocar de conta',
              aoTocar: () => _faz(() => entraComGoogle(context)),
            ),
            (f) => LinhaAjuste(
              forma: f,
              icone: LucideIcons.unplug,
              titulo: 'Desconectar do Drive',
              seta: false,
              aoTocar: () => _faz(_sai),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        Secao(
          'Seus dados',
          child: GrupoLinhas([
            _exporta,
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
    );
  }
}

/// Foto, nome e e-mail da conta do Google, com o G no canto da foto.
class _Dono extends StatelessWidget {
  const _Dono(this.a);
  final Escolhas a;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final email = Drive.email ?? '';
    return MergeSemantics(
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Avatar(a.contaFoto, tamanho: 60),
              Positioned(
                right: -3,
                bottom: -3,
                child: Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Paleta.neutral0,
                    border: Border.all(
                      width: 2.5,
                      color: c.surfaceCard,
                      strokeAlign: BorderSide.strokeAlignOutside,
                    ),
                  ),
                  child: SvgPicture.asset(
                    'assets/marca/google.svg',
                    width: 16,
                    height: 16,
                    semanticsLabel: 'Conta do Google',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  a.contaNome.isEmpty ? 'Conta do Google' : a.contaNome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Textos.itemTitulo.copyWith(
                    color: c.textPrimary,
                    fontSize: 19,
                  ),
                ),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Textos.apoioTexto.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Como está a sincronização agora, e quando foi a última.
class _Situacao extends ConsumerWidget {
  const _Situacao(this.forma, this.s, this.a, {required this.exemplo});
  final Quatro forma;
  final EstadoSinc s;
  final Escolhas a;
  final bool exemplo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agora = ref.watch(agoraProvider).value ?? DateTime.now();
    final foi = a.sincronizou;
    final ultima = foi == null
        ? 'Ainda não sincronizou'
        : 'Última vez: ${quandoFoi(foi, agora)}';
    final (icone, titulo, apoio) = switch (s) {
      _ when exemplo => (
        LucideIcons.cloud_off,
        'Pausada no exemplo',
        'Saia do exemplo pra sincronizar suas notas',
      ),
      EstadoSinc(fase: FaseSinc.rodando) => (
        LucideIcons.refresh_cw,
        'Sincronizando',
        ultima,
      ),
      EstadoSinc(fase: FaseSinc.falhou) => (
        LucideIcons.cloud_off,
        'Não sincronizou',
        falaDaFalha(s.falha),
      ),
      EstadoSinc(esperaWifi: true) => (
        LucideIcons.wifi_off,
        'Esperando o Wi-Fi',
        ultima,
      ),
      EstadoSinc(deOutraVersao: > 0) => (
        LucideIcons.cloud_download,
        'Falta atualizar o Deixa',
        'Outro aparelho usa uma versão mais nova',
      ),
      _ when s.falta || foi == null => (
        LucideIcons.cloud_upload,
        'Tem mudança pra enviar',
        ultima,
      ),
      _ => (
        LucideIcons.cloud_check,
        'Tudo sincronizado',
        maiuscula(quandoFoi(foi, agora)),
      ),
    };
    return Semantics(
      liveRegion: true,
      child: LinhaAjuste(
        forma: forma,
        icone: icone,
        titulo: titulo,
        apoio: apoio,
      ),
    );
  }
}

/// "hoje às 14:02", "ontem às 09:10", "3 dez às 18:00".
String quandoFoi(DateTime d, DateTime agora) {
  final n = entreDias(d, agora);
  final dia = n == 0
      ? 'hoje'
      : n == 1
      ? 'ontem'
      : diaEMesCurto(d);
  return '$dia ${crase(d.hour)} ${horaDe(d)}';
}

/// "6,2 GB", "48 MB", "12 KB". Como o Google conta: de mil em mil não, de 1024.
String tamanhoFalado(int bytes) {
  const nomes = ['KB', 'MB', 'GB', 'TB'];
  var v = bytes / 1024;
  var i = 0;
  while (v >= 1000 && i < 3) {
    v /= 1024;
    i++;
  }
  final t = v >= 10 || i == 0 ? '${v.ceil()}' : v.toStringAsFixed(1);
  return '${t.replaceAll('.0', '').replaceAll('.', ',')} ${nomes[i]}';
}

final espacoProvider = FutureProvider.autoDispose<EspacoNoDrive?>((ref) async {
  // Mede de novo depois de cada sincronização.
  ref.watch(ajustesProvider.select((a) => a.value?.sincronizou));
  final n = ref.watch(nuvemProvider);
  return n is DriveNuvem ? n.espaco() : null;
}, retry: (_, _) => null);

class _Espaco extends ConsumerWidget {
  const _Espaco();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.cores;
    final v = ref.watch(espacoProvider);
    final e = v.value;
    final total = e?.total;
    final parte = e == null || total == null || total == 0
        ? 0.0
        : (e.usado / total).clamp(.01, 1.0);
    return FormaViva(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      cor: c.surfaceContainer,
      cantos: const Quatro.todos(Raios.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  e == null
                      ? v.hasError
                            ? 'Não deu pra ver agora'
                            : 'Vendo o espaço'
                      : total == null
                      ? '${tamanhoFalado(e.usado)} usados'
                      : '${tamanhoFalado(e.usado)} de ${tamanhoFalado(total)}',
                  style: Textos.itemTitulo.copyWith(color: c.textPrimary),
                ),
              ),
              if (e != null) ...[
                const SizedBox(width: 8),
                Text(
                  'Deixa usa ${tamanhoFalado(e.deixa)}',
                  style: Textos.apoioTexto.copyWith(color: c.textSecondary),
                ),
              ],
            ],
          ),
          if (e == null || total != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                height: 8,
                child: ColoredBox(
                  color: c.surfaceContainerHigh,
                  child: AnimatedFractionallySizedBox(
                    duration: Movimento.tempo(context, Tempos.troca),
                    curve: Curvas.entra,
                    alignment: Alignment.centerLeft,
                    widthFactor: parte,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.textPrimary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
