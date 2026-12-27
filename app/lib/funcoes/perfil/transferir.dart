import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/movimento.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';
import '../../dados/transferir.dart';
import '../../nativo/nativo.dart';
import '../inicio/estado.dart';
import 'conta.dart' show contagem;

Future<void> abreImportar(BuildContext context, {bool copia = false}) =>
    abre(context, Chegada.painelAlto, (_) => _Importar(copia));

Future<void> abreExportar(BuildContext context) =>
    abre(context, Chegada.painelAlto, (_) => const _Exportar());

class _Importar extends ConsumerStatefulWidget {
  const _Importar(this.copia);

  /// Vindo do primeiro uso: só a cópia do Deixa, e o app ainda não abriu.
  final bool copia;

  @override
  ConsumerState<_Importar> createState() => _ImportarState();
}

class _ImportarState extends ConsumerState<_Importar> {
  late int _origem = widget.copia ? 2 : 0;
  bool _fotos = true;
  bool _lendo = false;
  bool _substitui = false;

  Future<void> _escolhe() async {
    final l = await Nativo.escolheArquivos(
      _origem == 1
          ? ['text/*', 'application/zip', 'application/octet-stream']
          : ['application/zip', 'application/json', 'application/octet-stream'],
    );
    if (l.isEmpty || !mounted) return;
    setState(() => _lendo = true);
    String fala;
    try {
      final t = leArquivos(l);
      if (t.vazio) {
        fala = 'Não achei nada pra importar. Confira de onde veio o arquivo.';
      } else {
        final minhas = await ref.read(notasProvider.future);
        final meus = await ref.read(lembretesProvider.future);
        // Só sai o que tem do mesmo tipo no arquivo.
        final saem = contagem(
          t.notas.isEmpty ? 0 : minhas.length,
          t.lembretes.isEmpty ? 0 : meus.length,
        );
        final troca = _substitui && saem != contagem(0, 0);
        if (!mounted) return;
        if (troca &&
            !await confirma(
              context,
              titulo: 'Substituir o que você tem?',
              texto:
                  'Vai ser apagado do celular: $saem. No lugar entra: '
                  '${contagem(t.notas.length, t.lembretes.length)}. Não dá '
                  'pra desfazer.',
              sim: 'Substituir',
            )) {
          if (mounted) setState(() => _lendo = false);
          return;
        }
        if (!mounted) return;
        final repo = ref.read(repoProvider);
        final (n, m) = troca
            ? await substituiPeloTrazido(repo, t, fotos: _fotos)
            : await guardaTrazido(
                repo,
                t,
                fotos: _fotos,
                minhas: minhas,
                meus: meus,
              );
        fala = n + m == 0 ? 'Você já tinha tudo que está nesse arquivo' : '';
        if (n + m > 0) {
          if (!mounted) return;
          Vibra.sucesso();
          setState(() => _lendo = false);
          return _chegou(n, m, troca);
        }
      }
    } on Exception {
      fala = 'Não consegui ler o arquivo. Confira de onde ele veio.';
    }
    if (!mounted) return;
    setState(() => _lendo = false);
    Aviso.mostra(context, fala);
  }

  /// Conta o que chegou, fecha tudo e mostra as notas entrando na lista.
  Future<void> _chegou(int notas, int lembretes, bool trocou) async {
    final caixa = ProviderScope.containerOf(context, listen: false);
    final navegador = Navigator.of(context);
    await avisaPronto(
      context,
      titulo: notas == 0
          ? 'Lembretes importados'
          : lembretes == 0
          ? 'Notas importadas'
          : 'Tudo importado',
      texto: trocou
          ? '${contagem(notas, lembretes)} no lugar do que você tinha.'
          : 'Mais ${contagem(notas, lembretes)} no app.',
      ok: widget.copia
          ? 'Continuar'
          : notas > 0
          ? 'Ver as notas'
          : 'Ver os lembretes',
    );
    if (widget.copia) {
      if (navegador.mounted) navegador.pop();
      return;
    }
    if (notas > 0) {
      caixa.read(filtroProvider.notifier).usa('todas');
      caixa.read(chegandoProvider.notifier).usa(true);
      caixa.read(casaProvider.notifier).notas();
    } else {
      caixa.read(casaProvider.notifier).agenda();
    }
    if (navegador.mounted) navegador.popUntil((r) => r.isFirst);
    await Future<void>.delayed(Tempos.tela);
    caixa.read(chegandoProvider.notifier).usa(false);
  }

  @override
  Widget build(BuildContext context) => PainelAlto(
    titulo: 'Importar',
    rodape: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _substitui
              ? 'O que você já tem é apagado'
              : 'Nada do que você já tem é apagado',
          textAlign: TextAlign.center,
          style: Textos.apoioTexto.copyWith(color: context.cores.textSecondary),
        ),
        const SizedBox(height: 10),
        BotaoLargo(
          _lendo ? 'Importando…' : 'Escolher arquivo',
          aoTocar: _lendo ? null : _escolhe,
        ),
      ],
    ),
    filhos: [
      Secao(
        'De onde vêm',
        child: ListaOpcoes<int>(
          grupo: true,
          opcoes: const [
            Opcao(
              0,
              'Google Keep',
              apoio: 'O arquivo que o Google Takeout gera',
              icone: LucideIcons.lightbulb,
            ),
            Opcao(
              1,
              'Markdown ou texto',
              apoio: 'Um ou mais arquivos',
              icone: LucideIcons.code,
            ),
            Opcao(
              2,
              'Cópia do Deixa',
              apoio: 'O que você exportou daqui',
              icone: LucideIcons.file,
            ),
          ],
          atual: _origem,
          aoEscolher: (v) => setState(() => _origem = v),
        ),
      ),
      const SizedBox(height: 16),
      GrupoLinhas([
        (f) => LinhaAjuste(
          forma: f,
          icone: LucideIcons.image,
          titulo: 'Incluir fotos',
          aoTocar: () => setState(() => _fotos = !_fotos),
          fim: Interruptor(
            ligado: _fotos,
            rotulo: 'Incluir fotos',
            aoMudar: (v) => setState(() => _fotos = v),
          ),
        ),
      ]),
      // No primeiro uso ainda não tem nada pra trocar.
      if (!widget.copia) ...[
        const SizedBox(height: 16),
        Secao(
          'E o que você já tem',
          child: ListaOpcoes<bool>(
            grupo: true,
            opcoes: const [
              Opcao(
                false,
                'Juntar',
                apoio: 'Entra só o que falta',
                icone: LucideIcons.combine,
              ),
              Opcao(
                true,
                'Substituir',
                apoio: 'Apaga o que está no celular e coloca o do arquivo',
                icone: LucideIcons.replace,
              ),
            ],
            atual: _substitui,
            aoEscolher: (v) => setState(() => _substitui = v),
          ),
        ),
      ],
    ],
  );
}

class _Exportar extends ConsumerStatefulWidget {
  const _Exportar();

  @override
  ConsumerState<_Exportar> createState() => _ExportarState();
}

class _ExportarState extends ConsumerState<_Exportar> {
  String _oque = 'tudo';
  Formato _formato = Formato.pdf;
  bool _fotos = true;
  bool _fazendo = false;

  @override
  Widget build(BuildContext context) {
    final notas = _oque == 'lembretes'
        ? const <Nota>[]
        : ref.watch(notasProvider).value ?? const <Nota>[];
    final lembretes = _oque == 'notas'
        ? const <Lembrete>[]
        : ref.watch(lembretesProvider).value ?? const <Lembrete>[];
    final vazio = notas.isEmpty && lembretes.isEmpty;

    Future<void> vai() async {
      setState(() => _fazendo = true);
      var ok = false;
      String? erro;
      try {
        final f = await exporta(
          formato: _formato,
          notas: notas,
          lembretes: lembretes,
          fotos: _fotos,
        );
        ok = await Nativo.guarda(f.nome, f.tipo, f.bytes);
      } on Exception {
        erro = 'Não consegui exportar. Tente de novo.';
      }
      if (!context.mounted) return;
      setState(() => _fazendo = false);
      if (ok) Vibra.sucesso();
      if (ok || erro != null) Aviso.mostra(context, erro ?? 'Arquivo salvo');
    }

    return PainelAlto(
      titulo: 'Exportar',
      rodape: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            vazio
                ? 'Ainda não tem nada pra exportar'
                : contagem(notas.length, lembretes.length),
            style: Textos.apoioTexto.copyWith(
              color: context.cores.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          BotaoLargo(
            _fazendo ? 'Exportando…' : 'Exportar',
            aoTocar: _fazendo || vazio ? null : vai,
          ),
        ],
      ),
      filhos: [
        Secao(
          'O que exportar',
          child: GrupoConectado<String>(
            partes: const [
              Parte('tudo', texto: 'Tudo'),
              Parte('notas', texto: 'Notas'),
              Parte('lembretes', texto: 'Lembretes'),
            ],
            ativo: (v) => v == _oque,
            aoEscolher: (v) => setState(() => _oque = v),
          ),
        ),
        const SizedBox(height: 16),
        Secao(
          'Formato',
          child: ListaOpcoes<Formato>(
            grupo: true,
            opcoes: const [
              Opcao(
                Formato.pdf,
                'PDF',
                apoio: 'Pra ler e imprimir',
                icone: LucideIcons.file_text,
              ),
              Opcao(
                Formato.markdown,
                'Markdown',
                apoio: 'Pra outro app ou pra importar depois',
                icone: LucideIcons.code,
              ),
              Opcao(
                Formato.texto,
                'Texto simples',
                apoio: 'Só o texto, sem formatação',
                icone: LucideIcons.text_align_start,
              ),
            ],
            atual: _formato,
            aoEscolher: (v) => setState(() => _formato = v),
          ),
        ),
        const SizedBox(height: 16),
        if (_formato != Formato.texto)
          GrupoLinhas([
            (f) => LinhaAjuste(
              forma: f,
              icone: LucideIcons.image,
              titulo: 'Incluir fotos',
              aoTocar: () => setState(() => _fotos = !_fotos),
              fim: Interruptor(
                ligado: _fotos,
                rotulo: 'Incluir fotos',
                aoMudar: (v) => setState(() => _fotos = v),
              ),
            ),
          ]),
      ],
    );
  }
}
