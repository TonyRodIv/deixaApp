import 'dart:async';
import 'dart:convert';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'base/frase/datas.dart';
import 'base/movimento.dart';
import 'base/pecas/painel.dart';
import 'base/rota.dart';
import 'base/tema/tema.dart';
import 'base/tema/troca_de_tema.dart';
import 'dados/atualiza.dart';
import 'dados/exemplo.dart';
import 'dados/nuvem.dart';
import 'dados/repositorio.dart';
import 'dados/retrato.dart';
import 'dados/sincroniza.dart';
import 'base/pecas/imagem.dart';
import 'funcoes/casa/abertura.dart';
import 'funcoes/casa/casa.dart';
import 'funcoes/inicio/estado.dart';
import 'funcoes/lembretes/criar_rapido.dart';
import 'funcoes/lembretes/lembrete_aberto.dart';
import 'funcoes/lembretes/tocando.dart';
import 'funcoes/notas/modelos.dart';
import 'funcoes/notas/tela_nota.dart';
import 'funcoes/perfil/atualizando.dart';
import 'funcoes/perfil/sobre.dart';
import 'funcoes/primeiro_uso/tela_primeiro_uso.dart';
import 'nativo/nativo.dart';

final _navegador = GlobalKey<NavigatorState>();

class DeixaApp extends ConsumerWidget {
  const DeixaApp({super.key, this.primeira = const Raiz()});

  /// A escolha do widget usa o mesmo app, sem passar pelo Início.
  final Widget primeira;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = ref.watch(ajustesProvider.select((a) => a.value?.tema));
    Route<void> raiz([RouteSettings? _]) =>
        RotaDeixa<void>(Chegada.fade, (_) => primeira);
    return MaterialApp(
      navigatorKey: _navegador,
      title: 'Deixa',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const _Rolagem(),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: temaClaro,
      darkTheme: temaNoturno,
      themeMode: switch (tema) {
        'claro' => ThemeMode.light,
        'escuro' => ThemeMode.dark,
        _ => ThemeMode.system,
      },
      // Quem faz a troca é o TrocaDeTema.
      themeAnimationStyle: AnimationStyle.noAnimation,
      // O Material fica só pelo estilo de texto padrão. Não desenha nada.
      builder: (_, filho) => TrocaDeTema(
        child: Material(type: MaterialType.transparency, child: filho),
      ),
      onGenerateInitialRoutes: (_) => [raiz()],
      onGenerateRoute: raiz,
    );
  }
}

/// Com o mouse também dá pra puxar a semana e as listas.
class _Rolagem extends MaterialScrollBehavior {
  const _Rolagem();
  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}

/// O alarme toca sem o app aberto, então o Android guarda uma cópia da escolha.
final _toqueProvider = Provider<void>((ref) {
  // O exemplo não mexe nos avisos de verdade.
  if (ref.watch(exemploProvider) != null) return;
  final v = ref.watch(
    ajustesProvider.select((a) {
      final v = a.value;
      return v == null ? null : (v.telaCheia, v.toque, v.vibra);
    }),
  );
  if (v != null) Nativo.toque(cheia: v.$1, som: v.$2, vibra: v.$3);
});

/// Primeiro uso ou o app. Também recebe os toques em avisos e widgets.
class Raiz extends ConsumerStatefulWidget {
  const Raiz({super.key});

  @override
  ConsumerState<Raiz> createState() => _RaizState();
}

class _RaizState extends ConsumerState<Raiz> {
  late final AppLifecycleListener _vida;
  String? _destino;
  Route<void>? _atualizando;

  /// A foto e os dados do Início já estão na mão. Some com o "carregando aos
  /// pedaços" na abertura.
  bool _pronto = false, _preparando = false;

  /// Abriu por um aviso ou widget, que são sempre dos dados de verdade.
  bool _semExemplo = false;

  /// Nunca segura o app: passou do prazo, abre com o que tiver.
  static const _prazo = Duration(milliseconds: 900);

  Future<void> _prepara() async {
    if (_preparando) return;
    _preparando = true;
    final a = ref.read(ajustesProvider).value;
    try {
      if ((a?.exemplo ?? false) && !_semExemplo) {
        final caixa = ProviderScope.containerOf(context, listen: false);
        await ligaExemplo(caixa);
        if (!mounted) return;
        if (_semExemplo) ref.read(exemploProvider.notifier).desliga();
      }
      await Future.wait([
        voltaConta(ProviderScope.containerOf(context, listen: false)),
        if (a?.comecou ?? false) ...[
          ref.read(lembretesProvider.future),
          ref.read(notasProvider.future),
          if (a!.foto.isNotEmpty)
            precacheImage(Avatar.imagem(context, a.foto), context),
        ],
      ]).timeout(_prazo);
    } catch (_) {
      // Abre assim mesmo.
    }
    if (mounted) setState(() => _pronto = true);
    if (mounted) {
      // Deixa a animação de abertura terminar antes de puxar a sincronização.
      unawaited(
        Future.delayed(Tempos.tela, () {
          if (mounted) ref.read(sincProvider.notifier).sincroniza();
        }),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _vida = AppLifecycleListener(
      onResume: () {
        _voltou();
        if (_pronto) ref.read(sincProvider.notifier).sincroniza();
      },
      onHide: () => ref.read(sincProvider.notifier).aoSair(),
    );
    Nativo.ouve(_vai);
    _voltou();
    Nativo.destinoInicial().then((d) {
      if (d != null) _vai(d);
    });
  }

  @override
  void dispose() {
    _vida.dispose();
    super.dispose();
  }

  Future<void> _voltou() async {
    Movimento.economia = await Nativo.poucaBateria();
    await _aplica();
    if (!mounted) return;
    unawaited(ref.read(atualizaProvider.notifier).sozinho());
    if (Atualizador.existe) unawaited(Nativo.vigiaVersao());
    ref
      ..invalidate(agoraProvider)
      ..invalidate(eventosProvider)
      ..invalidate(eventosDoMesProvider)
      ..invalidate(retratoProvider);
  }

  Future<void> _aplica() async {
    final l = jsonDecode(await Nativo.pendentes()) as List;
    if (l.isNotEmpty && mounted) {
      // Aviso e widget são sempre dos dados de verdade.
      final repo = ref.read(exemploProvider) == null
          ? ref.read(repoProvider)
          : Repositorio(ref.read(bancoRealProvider));
      await repo.aplicaPendentes(l);
    }
  }

  /// "lembrete:id@hora", "tocando:id@hora", "nota:id" ou o nome de um lugar.
  Future<void> _vai(String destino) async {
    if (destino == 'pendentes') return _aplica();
    _semExemplo = true;
    // Só uma pausa: na próxima abertura ele volta. Quem tira é o Perfil.
    ref.read(exemploProvider.notifier).desliga();
    if (!(ref.read(ajustesProvider).value?.comecou ?? false)) {
      // O banco ainda está abrindo: guarda e vai assim que der.
      _destino = destino;
      return;
    }
    final nav = _navegador.currentState;
    if (nav == null) return;
    final casa = ref.read(casaProvider.notifier);
    final i = destino.indexOf(':');
    final tipo = i < 0 ? destino : destino.substring(0, i);
    final resto = i < 0 ? '' : destino.substring(i + 1);
    final arroba = resto.lastIndexOf('@');
    final id = arroba < 0 ? resto : resto.substring(0, arroba);
    final quando = arroba < 0
        ? DateTime.now()
        : DateTime.fromMillisecondsSinceEpoch(
            int.parse(resto.substring(arroba + 1)),
          );
    // O lembrete tocando entra por cima e devolve a pessoa pra onde estava.
    if (tipo != 'tocando') nav.popUntil((r) => r.isFirst);
    final c = nav.overlay!.context;
    switch (tipo) {
      case 'tocando':
        await nav.push(
          RotaDeixa<void>(
            Chegada.fade,
            (_) => QuadroNoir(child: TelaTocando(id, quando)),
          ),
        );
      case 'lembrete':
        final l = await _aberto(id);
        if (l != null && c.mounted) {
          await abreItem(c, ItemAgenda(lembrete: l, quando: quando));
        }
      case 'nota':
        if (await ref.read(repoProvider).nota(id) != null && c.mounted) {
          await abreNota(c, id);
        }
      case 'criar':
        await abreCriarRapido(c);
      case 'criarNota':
        await abreModelos(c);
      case 'versao':
        casa.vai(Aba.perfil);
        unawaited(ref.read(atualizaProvider.notifier).procura());
        await abreSobre(c);
      case 'agenda':
        casa.agenda(resto.isEmpty ? null : leDia(resto));
      case 'notas':
        casa.notas();
      case 'calendario':
        if (resto.isNotEmpty) casa.dia(leDia(resto));
        casa.vai(Aba.calendario);
    }
  }

  /// Entra quando a instalação começa e sai se ela não foi até o fim. Dando
  /// certo, o Android fecha o app.
  void _mostraAtualizando(bool instala) {
    final nav = _navegador.currentState;
    if (nav == null || instala == (_atualizando != null)) return;
    if (instala) {
      nav.push(
        _atualizando = RotaDeixa<void>(
          Chegada.fade,
          (_) => const TelaAtualizando(),
        ),
      );
    } else {
      if (_atualizando!.isCurrent) {
        nav.pop();
      } else {
        nav.removeRoute(_atualizando!);
      }
      _atualizando = null;
    }
  }

  Future<Lembrete?> _aberto(String id) => ref.read(repoProvider).lembrete(id);

  @override
  Widget build(BuildContext context) {
    ref.watch(retratoProvider);
    ref
      ..listen(sincProvider, (_, _) {})
      ..watch(_toqueProvider)
      ..listen(
        atualizaProvider.select((a) => a.fase == Fase.instalando),
        (_, instala) => _mostraAtualizando(instala),
      );
    final comecou = ref.watch(ajustesProvider.select((a) => a.value?.comecou));
    if (comecou == true && _destino != null) {
      final d = _destino!;
      _destino = null;
      WidgetsBinding.instance.addPostFrameCallback((_) => _vai(d));
    }
    if (comecou != null) _prepara();
    return AnimatedSwitcher(
      duration: Movimento.tempo(context, Tempos.troca),
      layoutBuilder: (atual, antes) => Stack(
        fit: StackFit.expand,
        children: [...semRepetir(antes, atual), ?atual],
      ),
      child: switch (comecou) {
        null => const Abertura(),
        _ when !_pronto => const Abertura(),
        false => const QuadroNoir(soPequeno: true, child: TelaPrimeiroUso()),
        true => const TelaCasa(),
      },
    );
  }
}
