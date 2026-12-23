import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/cantos/cantos.dart';
import '../../base/frase/datas.dart';
import '../../base/frase/repeticao.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/movimento.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/campo.dart';
import '../../base/pecas/escolhas.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/toque.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/tema/tema.dart';
import '../../dados/mapa.dart';
import '../../dados/repositorio.dart';
import '../../nativo/nativo.dart';
import '../agenda/linha.dart';
import '../busca/tela_busca.dart' show bateCom;
import 'mapa.dart';
import 'rascunho.dart';

enum Campo { dia, hora, avisar, repetir, local, nota }

/// Campos fechados que abrem um por vez.
class CamposLembrete extends ConsumerStatefulWidget {
  const CamposLembrete({
    super.key,
    required this.r,
    required this.aoMudar,
    this.aberto,
  });
  final Rascunho r;
  final VoidCallback aoMudar;
  final Campo? aberto;

  @override
  ConsumerState<CamposLembrete> createState() => _CamposState();
}

class _CamposState extends ConsumerState<CamposLembrete> {
  late Campo? _aberto = widget.aberto;

  void _abre(Campo c) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _aberto = _aberto == c ? null : c);
  }

  void _muda([bool fecha = false]) {
    if (fecha) setState(() => _aberto = null);
    widget.aoMudar();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.r;
    final notas = ref.watch(notasProvider).value ?? const <Nota>[];
    final nota = notas.where((n) => n.id == r.notaId).firstOrNull;
    final campos = [
      (Campo.dia, LucideIcons.calendar, 'Dia', r.diaNome, true),
      (Campo.hora, LucideIcons.clock, 'Hora', horaTexto(r.hora), true),
      (
        Campo.avisar,
        LucideIcons.bell,
        'Avisar antes',
        r.avisar > 0 ? avisoNome(r.avisar) : 'Não',
        r.avisar > 0,
      ),
      (
        Campo.repetir,
        LucideIcons.repeat,
        'Repetir',
        Repeticao.nome(r.repetir, r.dia),
        r.repetir.isNotEmpty,
      ),
      (
        Campo.local,
        LucideIcons.map_pin,
        'Local',
        r.local.isEmpty ? 'Nenhum' : r.local,
        r.local.isNotEmpty,
      ),
      (
        Campo.nota,
        LucideIcons.file,
        'Nota conectada',
        nota == null
            ? 'Nenhuma'
            : nota.titulo.isEmpty
            ? 'Sem título'
            : nota.titulo,
        nota != null,
      ),
    ];
    return GrupoLinhas([
      for (final (campo, icone, nome, valor, tem) in campos)
        (forma) => _Dobra(
          forma: forma,
          icone: icone,
          nome: nome,
          valor: valor,
          destaque: tem,
          aberto: _aberto == campo,
          aoTocar: () => _abre(campo),
          child: _aberto != campo ? null : conteudo(campo),
        ),
    ]);
  }

  Widget conteudo(Campo campo) => ConteudoCampo(
    campo: campo,
    r: widget.r,
    aoMudar: ({bool fecha = false}) => _muda(fecha),
  );
}

class _Dobra extends StatelessWidget {
  const _Dobra({
    required this.forma,
    required this.icone,
    required this.nome,
    required this.valor,
    required this.destaque,
    required this.aberto,
    required this.aoTocar,
    this.child,
  });
  final Quatro forma;
  final IconData icone;
  final String nome;
  final String valor;
  final bool destaque;
  final bool aberto;
  final VoidCallback aoTocar;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return FormaViva(
      cor: c.surfaceContainer,
      cantos: aberto ? const Quatro.todos(Raios.lg) : forma,
      child: AnimatedSize(
        duration: Movimento.tempo(context, Tempos.troca),
        curve: Curvas.entra,
        alignment: Alignment.topCenter,
        child: Column(
          children: [
            Semantics(
              expanded: aberto,
              child: Toque(
                aoTocar: aoTocar,
                rotulo: '$nome, $valor',
                encolhe: false,
                child: SizedBox(
                  height: 56,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Icon(icone, size: 20, color: c.textPrimary),
                        const SizedBox(width: 12),
                        // O nome fica com o que precisa, até um limite, e o
                        // valor vai pra outra ponta.
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.sizeOf(context).width * .42,
                          ),
                          child: Text(
                            nome,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Textos.itemTitulo.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            valor,
                            textAlign: TextAlign.end,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Textos.apoioTexto.copyWith(
                              fontSize: 15,
                              color: destaque ? c.textPrimary : c.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        AnimatedRotation(
                          turns: aberto ? .5 : 0,
                          duration: Movimento.tempo(context, Tempos.concluir),
                          child: Icon(
                            LucideIcons.chevron_down,
                            size: 18,
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (child != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                child: child,
              ),
          ],
        ),
      ),
    );
  }
}

/// O miolo de cada campo. Também aparece sozinho, na confirmação.
class ConteudoCampo extends ConsumerWidget {
  const ConteudoCampo({
    super.key,
    required this.campo,
    required this.r,
    required this.aoMudar,
  });
  final Campo campo;
  final Rascunho r;
  final void Function({bool fecha}) aoMudar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.cores;
    final hoje = soDia(DateTime.now());
    switch (campo) {
      case Campo.dia:
        final segunda = maisDias(
          hoje,
          (8 - diaDaSemana(hoje)) % 7 == 0 ? 7 : (8 - diaDaSemana(hoje)) % 7,
        );
        return Column(
          children: [
            GrupoConectado<DateTime>(
              altura: 46,
              fonte: 14,
              fundo: c.surfaceContainerHigh,
              partes: [
                Parte(hoje, texto: 'Hoje'),
                Parte(maisDias(hoje, 1), texto: 'Amanhã'),
                // Domingo, amanhã já é segunda.
                if (segunda != maisDias(hoje, 1))
                  Parte(segunda, texto: 'Segunda')
                else
                  Parte(maisDias(hoje, 2), texto: 'Terça'),
                Parte(maisDias(hoje, 7), texto: 'Em 7 dias'),
              ],
              ativo: (d) => d == r.dia,
              aoEscolher: (d) {
                r.dia = d;
                aoMudar(fecha: true);
              },
            ),
            const SizedBox(height: 12),
            EscolheDia(
              dia: r.dia,
              aoEscolher: (d) {
                r.dia = d;
                aoMudar(fecha: true);
              },
            ),
          ],
        );
      case Campo.hora:
        return EscolheHora(
          hora: r.hora,
          aoMudar: (h) {
            r.hora = h;
            aoMudar();
          },
        );
      case Campo.avisar:
        return EscolheAvisoAntes(
          r.avisar,
          aoEscolher: (v) {
            r.avisar = v;
            aoMudar();
          },
        );
      case Campo.repetir:
        final regras = [
          ...Repeticao.opcoes.keys,
          if (r.repetir.startsWith('cada:')) r.repetir,
        ];
        return ListaOpcoes<String>(
          opcoes: [
            for (final x in regras)
              Opcao(x, x.isEmpty ? 'Nunca' : Repeticao.nome(x, r.dia)),
          ],
          atual: r.repetir,
          aoEscolher: (x) {
            r.repetir = x;
            aoMudar(fecha: true);
          },
        );
      case Campo.local:
        return EscolheLocal(r: r, aoMudar: aoMudar);
      case Campo.nota:
        final notas = ref.watch(notasProvider).value ?? const <Nota>[];
        if (notas.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              'Você ainda não tem notas.',
              style: Textos.apoioTexto.copyWith(color: c.textSecondary),
            ),
          );
        }
        return EscolheNota(
          notas: notas,
          atual: r.notaId,
          aoEscolher: (n) {
            r.notaId = n;
            aoMudar(fecha: true);
          },
        );
    }
  }
}

/// Escreve o lugar. Com o endereço, dá pra avisar ao chegar ou ao sair.
class EscolheLocal extends StatefulWidget {
  const EscolheLocal({super.key, required this.r, required this.aoMudar});
  final Rascunho r;
  final void Function({bool fecha}) aoMudar;

  @override
  State<EscolheLocal> createState() => _EscolheLocalState();
}

class _EscolheLocalState extends State<EscolheLocal> {
  late final _texto = TextEditingController(text: widget.r.local);
  Timer? _espera;
  List<Lugar> _lugares = const [];
  bool _buscou = false;

  @override
  void dispose() {
    _espera?.cancel();
    _texto.dispose();
    super.dispose();
  }

  void _digitou(String t) {
    widget.r
      ..local = t.trim()
      ..lat = null
      ..lon = null;
    widget.aoMudar();
    _espera?.cancel();
    _espera = Timer(const Duration(milliseconds: 600), () async {
      if (t.trim().length < 4) return;
      final l = await Nativo.lugares(t.trim());
      if (mounted) {
        setState(() {
          _lugares = l;
          _buscou = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final r = widget.r;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: ShapeDecoration(
            color: c.surfaceContainerHigh,
            shape: Cantos.todos(Raios.lg),
          ),
          child: Entrada(
            controle: _texto,
            dica: 'Escritório, mercado ou um endereço',
            estilo: Textos.itemTitulo.copyWith(color: c.textPrimary),
            aoMudar: _digitou,
            aoEnviar: (_) => widget.aoMudar(fecha: true),
            acao: TextInputAction.done,
            maiusculas: TextCapitalization.words,
          ),
        ),
        for (final l in _lugares)
          Toque(
            aoTocar: () {
              final nome = _texto.text.trim();
              // Se escreveu o endereço todo, guarda o nome curto dele.
              final curto = nome.length > 24 || nome.contains(RegExp(r'\d'))
                  ? l.nome
                  : nome;
              setState(() => _lugares = const []);
              r
                ..local = curto
                ..lat = l.lat
                ..lon = l.lon;
              _texto.text = curto;
              // Já deixa o mapa guardado, pra ele abrir sem internet depois.
              unawaited(Mapas.em(l.lat, l.lon));
              FocusManager.instance.primaryFocus?.unfocus();
              // Continua aberto: o mapa e as opções de aviso aparecem aqui.
              widget.aoMudar();
            },
            rotulo: 'Usar ${l.endereco}',
            encolhe: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
              child: Row(
                children: [
                  Icon(LucideIcons.map_pin, size: 18, color: c.textSecondary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l.endereco,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Textos.apoioTexto.copyWith(color: c.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if ((r.lat, r.lon) case (final lat?, final lon?)) ...[
          const SizedBox(height: 10),
          MapaDoLocal(nome: r.local, lat: lat, lon: lon),
          const SizedBox(height: 10),
          EscolheAvisoDoLocal(
            r.avisaLocal,
            aoEscolher: (v) {
              setState(() => r.avisaLocal = v);
              widget.aoMudar();
              if (v != 'nao') unawaited(Nativo.pede('chegada'));
            },
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
          child: Text(
            r.lat != null
                ? switch (r.avisaLocal) {
                    'chegar' => 'Avisa quando você chegar, no dia do lembrete.',
                    'sair' => 'Avisa quando você sair, no dia do lembrete.',
                    _ => 'O lugar fica no lembrete, sem aviso.',
                  }
                : _buscou && _lugares.isEmpty && r.local.isNotEmpty
                ? 'Endereço não encontrado. O nome fica salvo mesmo assim.'
                : 'Escolha um endereço pra avisar ao chegar ou ao sair.',
            style: Textos.apoioTexto.copyWith(color: c.textSecondary),
          ),
        ),
      ],
    );
  }
}

/// Ao chegar, ao sair ou nada. Também é a prévia das Novidades.
class EscolheAvisoDoLocal extends StatelessWidget {
  const EscolheAvisoDoLocal(this.atual, {super.key, required this.aoEscolher});
  final String atual;
  final ValueChanged<String> aoEscolher;

  @override
  Widget build(BuildContext context) => GrupoConectado<String>(
    altura: 46,
    fonte: 14,
    fundo: context.cores.surfaceContainerHigh,
    partes: const [
      Parte('chegar', texto: 'Ao chegar'),
      Parte('sair', texto: 'Ao sair'),
      Parte('nao', texto: 'Não avisar'),
    ],
    ativo: (v) => v == atual,
    aoEscolher: aoEscolher,
  );
}

/// Digita e a nota aparece. Vazio, mostra as três mexidas por último.
class EscolheNota extends ConsumerStatefulWidget {
  const EscolheNota({
    super.key,
    required this.notas,
    required this.atual,
    required this.aoEscolher,
  });
  final List<Nota> notas;
  final String? atual;
  final ValueChanged<String?> aoEscolher;

  @override
  ConsumerState<EscolheNota> createState() => _EscolheNotaState();
}

class _EscolheNotaState extends ConsumerState<EscolheNota> {
  final _texto = TextEditingController();

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  static String _nome(Nota n) => n.titulo.isEmpty ? 'Sem título' : n.titulo;

  Widget _linha(Nota n, {bool conectada = false}) {
    final c = context.cores;
    return Toque(
      key: ValueKey(n.id),
      aoTocar: () => widget.aoEscolher(conectada ? null : n.id),
      rotulo: conectada ? 'Desconectar ${_nome(n)}' : 'Conectar ${_nome(n)}',
      encolhe: false,
      child: SizedBox(
        height: 52,
        child: Row(
          children: [
            const SizedBox(width: 4),
            IconeDuotone(iconeDaNota(ref, n), tamanho: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _nome(n),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Textos.itemTitulo.copyWith(color: c.textPrimary),
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              conectada ? LucideIcons.x : LucideIcons.plus,
              size: 18,
              color: c.textSecondary,
            ),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final q = _texto.text.trim();
    final atual = widget.notas.where((n) => n.id == widget.atual).firstOrNull;
    final outras = widget.notas.where((n) => n.id != widget.atual);
    // Quem tem o texto no título vem antes de quem só fala do assunto.
    final titulo = outras.where((n) => bateCom(q, n.titulo)).toList();
    final achadas = q.isEmpty
        ? ([
            ...outras,
          ]..sort((a, b) => b.mudouEm.compareTo(a.mudouEm))).take(3).toList()
        : [
            ...titulo,
            for (final n in outras)
              if (!titulo.contains(n) &&
                  bateCom(q, n.lidos.map((b) => b.texto).join(' ')))
                n,
          ].take(5).toList();
    Widget rotulo(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 2),
      child: Text(t, style: Textos.apoioTexto.copyWith(color: c.textSecondary)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (atual != null) ...[
          _linha(atual, conectada: true),
          const SizedBox(height: 6),
        ],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: ShapeDecoration(
            color: c.surfaceContainerHigh,
            shape: Cantos.todos(Raios.lg),
          ),
          child: Row(
            children: [
              Icon(LucideIcons.search, size: 18, color: c.textSecondary),
              const SizedBox(width: 10),
              Expanded(
                child: Entrada(
                  controle: _texto,
                  dica: atual == null ? 'Digite o nome da nota' : 'Trocar nota',
                  estilo: Textos.itemTitulo.copyWith(color: c.textPrimary),
                  aoMudar: (_) => setState(() {}),
                  acao: TextInputAction.done,
                ),
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: Movimento.tempo(context, Tempos.troca),
          curve: Curvas.entra,
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (achadas.isEmpty && q.isNotEmpty)
                rotulo('Nenhuma nota com “$q”.')
              else if (achadas.isNotEmpty) ...[
                if (q.isEmpty) rotulo('Mais recentes'),
                for (final n in achadas) _linha(n),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Quanto tempo antes avisar. Na hora não é escolha: avisa sempre.
class EscolheAvisoAntes extends StatefulWidget {
  const EscolheAvisoAntes(this.atual, {super.key, required this.aoEscolher});
  final int atual;
  final ValueChanged<int> aoEscolher;

  @override
  State<EscolheAvisoAntes> createState() => _EscolheAvisoAntesState();
}

class _EscolheAvisoAntesState extends State<EscolheAvisoAntes> {
  late bool _outro = !avisosProntos.containsKey(widget.atual);
  late int _unidade = partesDoAviso(widget.atual).$2;
  late final _numero = TextEditingController(
    text: _outro ? '${partesDoAviso(widget.atual).$1}' : '',
  );
  final _foco = FocusNode();

  /// Até 30 dias.
  static const _maximo = {1: 999, 60: 99, 1440: 30};

  @override
  void dispose() {
    _numero.dispose();
    _foco.dispose();
    super.dispose();
  }

  void _manda() {
    final n = int.tryParse(_numero.text) ?? 0;
    if (n > 0) widget.aoEscolher(n * _unidade);
  }

  void _troca(int u) {
    setState(() => _unidade = u);
    final n = int.tryParse(_numero.text) ?? 0;
    if (n > _maximo[u]!) _numero.text = '${_maximo[u]}';
    _manda();
  }

  void _abreOutro() {
    if (_outro) return;
    final (n, u) = widget.atual > 0 ? partesDoAviso(widget.atual) : (30, 1);
    _numero.value = TextEditingValue(
      text: '$n',
      selection: TextSelection(baseOffset: 0, extentOffset: '$n'.length),
    );
    setState(() {
      _outro = true;
      _unidade = u;
    });
    _manda();
    _foco.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GrupoConectado<int>(
          altura: 46,
          fonte: 14,
          fundo: c.surfaceContainerHigh,
          partes: [
            for (final MapEntry(:key, :value) in avisosProntos.entries)
              Parte(key, texto: value),
          ],
          ativo: (v) => !_outro && v == widget.atual,
          aoEscolher: (v) {
            _foco.unfocus();
            setState(() => _outro = false);
            widget.aoEscolher(v);
          },
        ),
        const SizedBox(height: 8),
        GrupoConectado<bool>(
          altura: 46,
          fonte: 14,
          fundo: c.surfaceContainerHigh,
          partes: const [Parte(true, texto: 'Personalizado')],
          ativo: (_) => _outro,
          aoEscolher: (_) => _abreOutro(),
        ),
        Aparece(
          se: _outro,
          vao: 8,
          child: Row(
            children: [
              Semantics(
                label: 'Quanto tempo antes',
                child: Container(
                  width: 76,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    color: c.surfaceContainerHigh,
                    shape: Cantos.todos(Raios.lg),
                  ),
                  child: Entrada(
                    controle: _numero,
                    foco: _foco,
                    centro: true,
                    tipo: TextInputType.number,
                    acao: TextInputAction.done,
                    corrige: false,
                    formatos: [
                      FilteringTextInputFormatter.digitsOnly,
                      TextInputFormatter.withFunction(
                        (antes, novo) =>
                            (int.tryParse(novo.text) ?? 0) > _maximo[_unidade]!
                            ? antes
                            : novo,
                      ),
                    ],
                    aoMudar: (_) => _manda(),
                    estilo: Textos.itemTitulo.copyWith(color: c.textPrimary),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GrupoConectado<int>(
                  altura: 46,
                  fonte: 14,
                  fundo: c.surfaceContainerHigh,
                  partes: const [
                    Parte(1, texto: 'Minutos'),
                    Parte(60, texto: 'Horas'),
                    Parte(1440, texto: 'Dias'),
                  ],
                  ativo: (u) => u == _unidade,
                  aoEscolher: _troca,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
          child: Text(
            'Na hora do lembrete, o aviso toca sempre.',
            style: Textos.apoioTexto.copyWith(color: c.textSecondary),
          ),
        ),
      ],
    );
  }
}
