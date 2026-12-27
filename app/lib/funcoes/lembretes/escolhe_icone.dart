import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../base/icones/categorias_icone.dart';
import '../../base/icones/icone_do_texto.dart';
import '../../base/icones/icone_vivo.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/icones/nomes.dart';
import '../../base/movimento.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/toque.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';

/// Botão com o ícone do lembrete, só com contorno: fica no cabeçalho, à
/// direita, e não briga com os campos. Se o texto muda de assunto, ele troca
/// sozinho e faz o gesto do novo.
class BotaoDoIcone extends StatelessWidget {
  const BotaoDoIcone({
    super.key,
    required this.icone,
    required this.titulo,
    required this.aoEscolher,
  });

  /// O que a pessoa escolheu. Vazio segue o texto.
  final String icone;
  final String titulo;
  final ValueChanged<String> aoEscolher;

  @override
  Widget build(BuildContext context) {
    final atual = Duotone.values.asNameMap()[icone] ?? iconePeloTexto(titulo);
    return Toque(
      rotulo: 'Ícone, ${nomeDoIcone(atual)}. Toque pra trocar.',
      aoTocar: () async {
        final novo = await _escolhe(context, icone, titulo);
        if (novo != null) aoEscolher(novo);
      },
      child: FormaViva(
        largura: 46,
        altura: 46,
        alinha: Alignment.center,
        cor: context.cores.surfaceCard,
        borda: BorderSide(color: context.cores.borderSubtle, width: 1.5),
        cantos: const Quatro.todos(Raios.lg),
        child: IconeVivo(atual, tamanho: 24, entra: false),
      ),
    );
  }
}

/// Nulo se desistiu, vazio pra voltar ao automático.
Future<String?> _escolhe(BuildContext context, String atual, String titulo) =>
    abre(
      context,
      Chegada.painelBaixo,
      (_) => _EscolheIcone(atual: atual, titulo: titulo),
    );

class _EscolheIcone extends StatefulWidget {
  const _EscolheIcone({required this.atual, required this.titulo});
  final String atual, titulo;

  @override
  State<_EscolheIcone> createState() => _EscolheIconeState();
}

class _EscolheIconeState extends State<_EscolheIcone> {
  final _icones = RolaIcones();

  @override
  void dispose() {
    _icones.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PainelBaixo.lista(
    controle: _icones.rolagem,
    topo: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Ícone',
          style: Textos.tituloPainel.copyWith(color: context.cores.textPrimary),
        ),
        const SizedBox(height: 10),
        FiltrosDeIcones(_icones),
        const SizedBox(height: 4),
      ],
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        LinhaDoPadrao(
          icone: iconePeloTexto(widget.titulo),
          titulo: 'Automático',
          apoio: 'Segue o que você escreveu',
          ativo: widget.atual.isEmpty,
          aoTocar: () => Navigator.pop(context, ''),
        ),
        GradeDeIcones(
          _icones,
          atual: widget.atual,
          aoEscolher: (i) => Navigator.pop(context, i.name),
        ),
      ],
    ),
  );
}

/// Liga os filtros, presos no topo do painel, à grade que rola embaixo. Tocar
/// leva até a parte, e a acesa acompanha a rolagem.
class RolaIcones extends ChangeNotifier {
  RolaIcones() {
    rolagem.addListener(_acompanha);
  }

  final rolagem = ScrollController();
  final titulos = {for (final g in CategoriaDeIcone.values) g: GlobalKey()};
  CategoriaDeIcone acesa = CategoriaDeIcone.values.first;

  /// Indo pra categoria tocada: as do caminho não acendem.
  bool _indo = false;

  @override
  void dispose() {
    rolagem.dispose();
    super.dispose();
  }

  /// Onde a rolagem para pra [g] ficar logo abaixo do topo. Todas estão
  /// montadas, porque a grade inteira é uma coluna só.
  double? _onde(CategoriaDeIcone g) {
    final caixa = titulos[g]!.currentContext?.findRenderObject();
    if (caixa == null) return null;
    final v = RenderAbstractViewport.maybeOf(caixa);
    return v?.getOffsetToReveal(caixa, 0).offset;
  }

  void _acompanha() {
    if (_indo) return;
    final p = rolagem.position;
    var g = CategoriaDeIcone.values.first;
    if (p.extentAfter < 1) {
      g = CategoriaDeIcone.values.last;
    } else {
      for (final x in CategoriaDeIcone.values) {
        if ((_onde(x) ?? double.infinity) <= p.pixels + 40) g = x;
      }
    }
    _acende(g);
  }

  void _acende(CategoriaDeIcone g) {
    if (g == acesa) return;
    acesa = g;
    notifyListeners();
  }

  Future<void> vai(BuildContext context, CategoriaDeIcone g) async {
    Vibra.selecao();
    _acende(g);
    final para = _onde(g);
    if (para == null) return;
    final alvo = para.clamp(0.0, rolagem.position.maxScrollExtent);
    if (Movimento.parado(context)) return rolagem.jumpTo(alvo);
    _indo = true;
    await rolagem.animateTo(
      alvo,
      duration: Tempos.tela,
      curve: Curves.easeOutCubic,
    );
    _indo = false;
  }
}

/// As categorias, numa linha que rola de lado.
class FiltrosDeIcones extends StatefulWidget {
  const FiltrosDeIcones(this.icones, {super.key});
  final RolaIcones icones;

  @override
  State<FiltrosDeIcones> createState() => _FiltrosDeIconesState();
}

class _FiltrosDeIconesState extends State<FiltrosDeIcones> {
  final _etiquetas = {for (final g in CategoriaDeIcone.values) g: GlobalKey()};

  @override
  void initState() {
    super.initState();
    widget.icones.addListener(_mudou);
  }

  @override
  void dispose() {
    widget.icones.removeListener(_mudou);
    super.dispose();
  }

  void _mudou() {
    setState(() {});
    final c = _etiquetas[widget.icones.acesa]!.currentContext;
    // Só de lado: a grade não pode andar junto.
    final linha = c == null ? null : Scrollable.maybeOf(c)?.position;
    linha?.ensureVisible(
      c!.findRenderObject()!,
      alignment: .5,
      duration: Movimento.tempo(context, Tempos.troca),
      curve: Curvas.entra,
    );
  }

  @override
  Widget build(BuildContext context) => _linhaDeFiltros([
    for (final g in CategoriaDeIcone.values)
      Etiqueta(
        g.curto,
        key: _etiquetas[g],
        ativo: widget.icones.acesa == g,
        aoTocar: () => widget.icones.vai(context, g),
      ),
  ]);
}

Widget _linhaDeFiltros(List<Widget> filhos) => SizedBox(
  height: 48,
  child: SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    child: Row(spacing: 6, children: filhos),
  ),
);

/// Todos os ícones, separados por assunto.
class GradeDeIcones extends StatelessWidget {
  const GradeDeIcones(
    this.icones, {
    super.key,
    required this.atual,
    required this.aoEscolher,
  });
  final RolaIcones icones;
  final String atual;
  final ValueChanged<Duotone> aoEscolher;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final g in CategoriaDeIcone.values)
        _Parte(g, atual, aoEscolher, chave: icones.titulos[g]),
    ],
  );
}

/// Dentro de uma tela que já rola: a categoria acesa mostra só os dela.
class GradeFixaDeIcones extends StatefulWidget {
  const GradeFixaDeIcones({
    super.key,
    required this.atual,
    required this.aoEscolher,
  });
  final String atual;
  final ValueChanged<Duotone> aoEscolher;

  @override
  State<GradeFixaDeIcones> createState() => _GradeFixaDeIconesState();
}

class _GradeFixaDeIconesState extends State<GradeFixaDeIcones> {
  /// Nula é tudo.
  CategoriaDeIcone? _acesa;

  void _vai(CategoriaDeIcone? g) {
    Vibra.selecao();
    setState(() => _acesa = g);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _linhaDeFiltros([
        Etiqueta('Todos', ativo: _acesa == null, aoTocar: () => _vai(null)),
        for (final g in CategoriaDeIcone.values)
          Etiqueta(g.curto, ativo: _acesa == g, aoTocar: () => _vai(g)),
      ]),
      AnimatedSize(
        duration: Movimento.tempo(context, Tempos.troca),
        curve: Curvas.entra,
        alignment: Alignment.topCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, g)
                in (_acesa == null ? CategoriaDeIcone.values : [_acesa!])
                    .indexed)
              _Parte(g, widget.atual, widget.aoEscolher, cima: i == 0 ? 8 : 20),
          ],
        ),
      ),
    ],
  );
}

class _Parte extends StatelessWidget {
  const _Parte(
    this.g,
    this.atual,
    this.aoEscolher, {
    this.chave,
    this.cima = 20,
  });
  final CategoriaDeIcone g;
  final String atual;
  final ValueChanged<Duotone> aoEscolher;
  final Key? chave;
  final double cima;

  static const _grade = SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 62,
    mainAxisExtent: 54,
    mainAxisSpacing: 6,
    crossAxisSpacing: 6,
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        key: chave,
        padding: EdgeInsets.only(top: cima, bottom: 8),
        child: Semantics(
          header: true,
          child: Text(
            g.nome,
            style: Textos.apoioTexto.copyWith(
              color: context.cores.textSecondary,
            ),
          ),
        ),
      ),
      GridView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: _grade,
        itemCount: g.icones.length,
        itemBuilder: (context, n) => _icone(context, g.icones[n]),
      ),
    ],
  );

  Widget _icone(BuildContext context, Duotone i) {
    final c = context.cores;
    final ativo = i.name == atual;
    return Toque(
      aoTocar: () => aoEscolher(i),
      rotulo: nomeDoIcone(i),
      escolhido: ativo,
      child: FormaViva(
        alinha: Alignment.center,
        cor: ativo ? c.surfaceContainerHigh : c.surfaceContainer,
        cantos: Quatro.todos(ativo ? Raios.lg : Raios.md),
        borda: ativo
            ? BorderSide(color: c.accentPrimary, width: 2)
            : BorderSide.none,
        child: IconeDuotone(i, tamanho: 26),
      ),
    );
  }
}

/// A escolha que volta pro ícone de sempre, acima da grade.
class LinhaDoPadrao extends StatelessWidget {
  const LinhaDoPadrao({
    super.key,
    required this.icone,
    required this.titulo,
    required this.apoio,
    required this.ativo,
    required this.aoTocar,
  });
  final Duotone icone;
  final String titulo;
  final String apoio;
  final bool ativo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Toque(
      aoTocar: aoTocar,
      rotulo: '$titulo, $apoio',
      escolhido: ativo,
      child: FormaViva(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        cor: c.surfaceContainer,
        cantos: const Quatro.todos(Raios.lg),
        child: Row(
          children: [
            IconeDuotone(icone, tamanho: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: Textos.itemTitulo.copyWith(color: c.textPrimary),
                  ),
                  Text(
                    apoio,
                    style: Textos.apoioTexto.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ),
            Bolinha(ativo),
          ],
        ),
      ),
    );
  }
}
