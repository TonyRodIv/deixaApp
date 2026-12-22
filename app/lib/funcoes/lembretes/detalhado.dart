import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/cantos/cantos.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/campo.dart';
import '../../base/pecas/painel.dart';
import '../../base/janela.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';
import 'campos.dart';
import 'confirmar.dart';
import 'escolhe_icone.dart';
import 'fotos_lembrete.dart';
import 'rascunho.dart';

Future<void> abreEditar(BuildContext context, Lembrete l) => abre(
  context,
  Chegada.painelAlto,
  (_) => TelaDetalhado(Rascunho(original: l)),
);

/// A frase completa sobe a partir do painel e volta pra ele.
Future<void> revisaLembrete(BuildContext context, Rascunho r) =>
    Navigator.of(context, rootNavigator: true).push(
      RotaDeixa<void>(
        Chegada.folha,
        (_) => QuadroNoir(
          child: TelaConfirmar(
            r,
            painel: ModalRoute.of(context),
            altoDoPainel: ehTablet(context)
                ? null
                : RotaDeixa.topoDoPainel(context),
          ),
        ),
      ),
    );

/// Editar, e voltar da revisão pra ajustar. Criar cresce no próprio painel.
class TelaDetalhado extends ConsumerStatefulWidget {
  const TelaDetalhado(this.r, {super.key, this.aberto});
  final Rascunho r;
  final Campo? aberto;

  @override
  ConsumerState<TelaDetalhado> createState() => _TelaDetalhadoState();
}

class _TelaDetalhadoState extends ConsumerState<TelaDetalhado> {
  Rascunho get r => widget.r;
  bool get _edita => r.original != null;

  late final _texto = ControleFrase(text: _edita ? r.titulo : r.frase)
    ..marcas = _edita ? const [] : r.leitura.marcas;

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  Future<void> _segue() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_edita) {
      await revisaLembrete(context, r);
      // Voltou pra ajustar: a frase da revisão pode ter mudado.
      if (mounted) setState(() {});
      return;
    }
    if (r.jaPassou && !await confirmaPassado(context, r)) return;
    await salvaRascunho(ref, r);
    if (!mounted) return;
    Navigator.pop(context);
    Aviso.mostra(context, 'Lembrete salvo');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return PainelAlto(
      titulo: _edita ? 'Editar lembrete' : 'Novo lembrete',
      fimDoTitulo: BotaoDoIcone(
        icone: r.icone,
        titulo: r.titulo,
        aoEscolher: (i) => setState(() => r.icone = i),
      ),
      rodape: RodapeLembrete(
        r,
        _edita ? 'Salvar alterações' : 'Revisar lembrete',
        aoTocar: _segue,
      ),
      filhos: [
        Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: ShapeDecoration(
            color: c.surfaceContainer,
            shape: Cantos.todos(Raios.lg),
          ),
          child: CampoFrase(
            controle: _texto,
            dica: 'Do que você quer lembrar?',
            estilo: Textos.campoPrincipal.copyWith(
              color: c.textPrimary,
              height: 1.4,
            ),
            aoMudar: (t) => setState(() {
              if (_edita) {
                r.titulo = t;
              } else {
                r.le(t);
                _texto.marcas = r.leitura.marcas;
              }
            }),
          ),
        ),
        const SizedBox(height: 16),
        CorpoLembrete(r, aberto: widget.aberto, aoMudar: () => setState(() {})),
      ],
    );
  }
}

/// O resumo em uma linha e o botão que segue.
class RodapeLembrete extends StatelessWidget {
  const RodapeLembrete(this.r, this.botao, {super.key, required this.aoTocar});
  final Rascunho r;
  final String botao;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        r.resumo,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: Textos.apoioTexto.copyWith(color: context.cores.textSecondary),
      ),
      const SizedBox(height: 10),
      BotaoLargo(botao, aoTocar: r.podeSalvar ? aoTocar : null),
    ],
  );
}

/// Os campos fechados e as fotos.
class CorpoLembrete extends StatelessWidget {
  const CorpoLembrete(this.r, {super.key, required this.aoMudar, this.aberto});
  final Rascunho r;
  final Campo? aberto;
  final VoidCallback aoMudar;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CamposLembrete(r: r, aberto: aberto, aoMudar: aoMudar),
      const SizedBox(height: 16),
      FotosDoLembrete(
        fotos: r.fotos,
        aoMudar: (f) {
          r.fotos = f;
          aoMudar();
        },
        aoTrocar: (antiga, nova) {
          r.trocaFoto(antiga, nova);
          aoMudar();
        },
      ),
    ],
  );
}
