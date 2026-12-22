import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../base/cantos/cantos.dart';
import '../../base/frase/datas.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/icones/nomes.dart';
import '../../base/movimento.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/campo.dart';
import '../../base/pecas/cortar.dart';
import '../../base/pecas/escolhas.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/imagem.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/toque.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/bloco.dart';
import '../../dados/repositorio.dart';
import '../lembretes/escolhe_icone.dart';
import '../lembretes/fotos_lembrete.dart';

const nomesDosBlocos = [
  (TipoBloco.texto, 'Texto', LucideIcons.text_align_start),
  (TipoBloco.titulo, 'Título', LucideIcons.heading_1),
  (TipoBloco.subtitulo, 'Subtítulo', LucideIcons.heading_2),
  (TipoBloco.lista, 'Lista', LucideIcons.list),
  (TipoBloco.check, 'Checklist', LucideIcons.list_checks),
  (TipoBloco.citacao, 'Citação', LucideIcons.quote),
  (TipoBloco.codigo, 'Código', LucideIcons.code),
  (TipoBloco.fotos, 'Foto', LucideIcons.image),
  (TipoBloco.divisor, 'Divisor', LucideIcons.minus),
];

Text _titulo(BuildContext c, String t) =>
    Text(t, style: Textos.tituloPainel.copyWith(color: c.cores.textPrimary));

/// Grade 3×3 conectada.
Future<TipoBloco?> escolheBloco(BuildContext context) => abre(
  context,
  Chegada.painelBaixo,
  (context) {
    final c = context.cores;
    return PainelBaixo(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _titulo(context, 'Inserir bloco'),
          const SizedBox(height: 14),
          for (var l = 0; l < 3; l++)
            Padding(
              padding: EdgeInsets.only(top: l == 0 ? 0 : 2),
              child: Row(
                spacing: 2,
                children: [
                  for (var k = 0; k < 3; k++)
                    Expanded(
                      child: () {
                        final (tipo, nome, icone) = nomesDosBlocos[l * 3 + k];
                        double canto(int x, int y) =>
                            l == y && k == x ? Raios.lg : Raios.sm;
                        return Toque(
                          aoTocar: () => Navigator.pop(context, tipo),
                          rotulo: nome,
                          child: FormaViva(
                            altura: 52,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            cor: c.surfaceContainer,
                            cantos: Quatro(
                              canto(0, 0),
                              canto(2, 0),
                              canto(0, 2),
                              canto(2, 2),
                            ),
                            child: Row(
                              children: [
                                Icon(icone, size: 18, color: c.textPrimary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      nome,
                                      style: Textos.apoioTexto.copyWith(
                                        color: c.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }(),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  },
);

/// Dia e hora do lembrete, quando a nota não diz nenhum.
Future<DateTime?> escolheQuando(BuildContext context) =>
    abre(context, Chegada.painelBaixo, (_) => const _Quando());

class _Quando extends StatefulWidget {
  const _Quando();

  @override
  State<_Quando> createState() => _QuandoState();
}

class _QuandoState extends State<_Quando> {
  late DateTime _dia;
  int _hora = 540;

  @override
  void initState() {
    super.initState();
    final a = DateTime.now();
    _dia = a.hour >= 9 ? maisDias(soDia(a), 1) : soDia(a);
  }

  @override
  Widget build(BuildContext context) {
    final q = _dia.add(Duration(minutes: _hora));
    final passou = q.isBefore(DateTime.now());
    return PainelBaixo(
      rola: true,

      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _titulo(context, 'Quando eu te lembro?'),
            const SizedBox(height: 14),
            EscolheDia(dia: _dia, aoEscolher: (d) => setState(() => _dia = d)),
            const SizedBox(height: 14),
            EscolheHora(hora: _hora, aoMudar: (h) => setState(() => _hora = h)),
            const SizedBox(height: 20),
            BotaoLargo(
              passou
                  ? 'Essa hora já passou'
                  : '${maiuscula(diaFalado(_dia, DateTime.now()))} às ${horaTexto(_hora)}',
              aoTocar: passou ? null : () => Navigator.pop(context, q),
            ),
          ],
        ),
      ),
    );
  }
}

/// Endereço do link. Vazio tira.
Future<String?> pedeLink(BuildContext context, String atual) async {
  final t = TextEditingController(text: atual);
  if (atual.isEmpty) {
    final area = (await Clipboard.getData('text/plain'))?.text?.trim() ?? '';
    if (RegExp(r'^https?://\S+$').hasMatch(area)) t.text = area;
  }
  if (!context.mounted) return null;
  final r = await abre<String>(context, Chegada.painelBaixo, (context) {
    final c = context.cores;
    void pronto() {
      final u = t.text.trim();
      Navigator.pop(
        context,
        u.isEmpty || u.contains('://') || u.startsWith('mailto:')
            ? u
            : 'https://$u',
      );
    }

    return PainelBaixo(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _titulo(context, 'Link'),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: ShapeDecoration(
              color: c.surfaceContainer,
              shape: Cantos.todos(Raios.lg),
            ),
            child: Entrada(
              controle: t,
              estilo: Textos.itemTitulo.copyWith(color: c.textPrimary),
              dica: 'Cole ou escreva o endereço',
              abreTeclado: true,
              corrige: false,
              maiusculas: TextCapitalization.none,
              tipo: TextInputType.url,
              autofill: const [AutofillHints.url],
              acao: TextInputAction.done,
              aoEnviar: (_) => pronto(),
            ),
          ),
          const SizedBox(height: 16),
          BotaoLargo(
            atual.isEmpty ? 'Adicionar link' : 'Trocar link',
            aoTocar: pronto,
          ),
          if (atual.isNotEmpty) ...[
            const SizedBox(height: 8),
            BotaoLargo(
              'Remover link',
              tom: TomBotao.secundario,
              aoTocar: () => Navigator.pop(context, ''),
            ),
          ],
        ],
      ),
    );
  });
  // O painel ainda usa o texto enquanto desce.
  Future<void>.delayed(const Duration(seconds: 1), t.dispose);
  return r;
}

Future<String?> escolheCategoria(
  BuildContext context,
  List<Categoria> l,
  String atual, {
  String titulo = 'Categoria',
  Future<String?> Function(BuildContext)? nova,
  bool semNenhuma = false,
}) => abre(
  context,
  Chegada.painelBaixo,
  (context) => PainelBaixo(
    rola: true,

    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _titulo(context, titulo),
        const SizedBox(height: 8),
        Flexible(
          child: SingleChildScrollView(
            child: ListaOpcoes<String>(
              opcoes: [
                for (final c in l)
                  Opcao(
                    c.id,
                    c.nome,
                    duotone:
                        Duotone.values.asNameMap()[c.icone] ?? Duotone.nota,
                  ),
                if (semNenhuma) const Opcao('', 'Sem categoria'),
              ],
              atual: atual,
              aoEscolher: (v) => Navigator.pop(context, v),
            ),
          ),
        ),
        if (nova != null) ...[
          const SizedBox(height: 12),
          BotaoLargo(
            'Nova categoria',
            tom: TomBotao.secundario,
            aoTocar: () async {
              final id = await nova(context);
              if (id != null && context.mounted) Navigator.pop(context, id);
            },
          ),
        ],
      ],
    ),
  ),
);

enum AcaoDaCapa { troca, ajusta, remove }

/// Segurou na capa.
Future<AcaoDaCapa?> opcoesDaCapa(BuildContext context, String capa) =>
    abre(context, Chegada.painelBaixo, (context) {
      void vai(AcaoDaCapa a) => Navigator.pop(context, a);
      return PainelBaixo(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Foto(capa, largura: 178, altura: 144, raio: Raios.lg),
              const SizedBox(height: 16),
              Text(
                'Capa da nota',
                textAlign: TextAlign.center,
                style: Textos.tituloPainel.copyWith(
                  color: context.cores.textPrimary,
                  fontSize: 26,
                ),
              ),
              const SizedBox(height: 20),
              GrupoLinhas([
                (f) => LinhaDupla(f, [
                  (LucideIcons.image, 'Trocar', () => vai(AcaoDaCapa.troca)),
                  (LucideIcons.crop, 'Ajustar', () => vai(AcaoDaCapa.ajusta)),
                ]),
              ]),
              const SizedBox(height: 12),
              BotaoLargo(
                'Remover capa',
                tom: TomBotao.perigo,
                aoTocar: () => vai(AcaoDaCapa.remove),
              ),
            ],
          ),
        ),
      );
    });

/// Como a nota aparece: um ícone ou uma foto de capa. Escolher um tira o
/// outro. Os dois vazios usam o ícone da categoria.
typedef VisualDaNota = ({String icone, String capa});

/// Nulo se desistiu.
Future<VisualDaNota?> escolheVisual(
  BuildContext context, {
  required VisualDaNota atual,
  required Duotone daCategoria,
}) => abre(
  context,
  Chegada.painelBaixo,
  (_) => _EscolheVisual(atual, daCategoria),
);

class _EscolheVisual extends StatefulWidget {
  const _EscolheVisual(this.atual, this.daCategoria);
  final VisualDaNota atual;
  final Duotone daCategoria;

  @override
  State<_EscolheVisual> createState() => _EscolheVisualState();
}

class _EscolheVisualState extends State<_EscolheVisual> {
  late bool _capa = widget.atual.capa.isNotEmpty;

  void _vai({String icone = '', String capa = ''}) =>
      Navigator.pop(context, (icone: icone, capa: capa));

  Future<void> _foto(bool galeria) async {
    final f = await tiraFoto(galeria: galeria);
    if (f == null || !mounted) return;
    final capa = await ajustaFoto(context, f, Corte.capa);
    // A inteira era só o rascunho do corte.
    await Fotos.apaga(f);
    if (capa != null && mounted) _vai(capa: capa);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final a = widget.atual;
    final padrao = a.icone.isEmpty && a.capa.isEmpty;
    return PainelBaixo(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Ícone ou capa',
            style: Textos.tituloPainel.copyWith(color: c.textPrimary),
          ),
          Text(
            'A nota usa um dos dois',
            style: Textos.apoioTexto.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: 14),
          GrupoConectado<bool>(
            partes: const [
              Parte(false, texto: 'Ícone', icone: LucideIcons.shapes),
              Parte(true, texto: 'Capa', icone: LucideIcons.image),
            ],
            ativo: (v) => v == _capa,
            aoEscolher: (v) => setState(() => _capa = v),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: AnimatedSize(
              duration: Movimento.tempo(context, Tempos.troca),
              curve: Curvas.entra,
              alignment: Alignment.topCenter,
              child: TrocaNoLugar(
                alinha: Alignment.topCenter,
                child: _capa
                    ? Column(
                        key: const ValueKey(true),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (a.capa.isNotEmpty) ...[
                            Foto(a.capa, altura: 150, raio: Raios.lg),
                            const SizedBox(height: 12),
                          ],
                          GrupoLinhas([
                            (f) => LinhaDupla(f, [
                              (LucideIcons.image, 'Galeria', () => _foto(true)),
                              (
                                LucideIcons.camera,
                                'Câmera',
                                () => _foto(false),
                              ),
                            ]),
                            if (a.capa.isNotEmpty)
                              (f) => LinhaAjuste(
                                forma: f,
                                icone: LucideIcons.x,
                                titulo: 'Remover capa',
                                aoTocar: _vai,
                              ),
                          ]),
                        ],
                      )
                    : Column(
                        key: const ValueKey(false),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          LinhaDoPadrao(
                            icone: widget.daCategoria,
                            titulo: 'Igual à categoria',
                            apoio: nomeDoIcone(widget.daCategoria),
                            ativo: padrao,
                            aoTocar: _vai,
                          ),
                          const SizedBox(height: 12),
                          Flexible(
                            child: GradeDeIcones(
                              atual: a.icone,
                              aoEscolher: (i) => _vai(icone: i.name),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
