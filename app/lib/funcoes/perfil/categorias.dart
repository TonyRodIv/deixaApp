import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/cantos/cantos.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/icones/icone_vivo.dart';
import '../../base/movimento.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/campo.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';
import '../lembretes/escolhe_icone.dart';
import '../notas/paineis_nota.dart';

Future<void> abreCategorias(BuildContext context) =>
    abre(context, Chegada.painelAlto, (_) => const _Categorias());

class _Categorias extends ConsumerStatefulWidget {
  const _Categorias();

  @override
  ConsumerState<_Categorias> createState() => _CategoriasState();
}

class _CategoriasState extends ConsumerState<_Categorias> {
  /// A ordem solta agora, enquanto o banco não responde.
  List<Categoria>? _ordem;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    ref.listen(categoriasProvider, (_, _) => setState(() => _ordem = null));
    final l = _ordem ?? ref.watch(categoriasProvider).value ?? const [];
    final notas = ref.watch(notasProvider).value ?? const <Nota>[];
    return PainelAlto(
      titulo: 'Categorias',
      rodape: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Segure e arraste pra mudar a ordem',
            style: Textos.apoioTexto.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: 10),
          BotaoLargo(
            'Nova categoria',
            aoTocar: () => abre<void>(
              context,
              Chegada.painelAlto,
              (_) => _Categoria(ordem: l.length),
            ),
          ),
        ],
      ),
      filhos: [
        ReorderableList(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: l.length,
          onReorderStart: (_) => Vibra.leve(),
          onReorder: (de, para) {
            // Descendo, o índice conta o próprio item que saiu.
            if (para > de) para--;
            final novo = [...l];
            novo.insert(para, novo.removeAt(de));
            setState(() => _ordem = novo);
            ref.read(repoProvider).ordenaCategorias(novo);
          },
          proxyDecorator: (filho, _, a) => ScaleTransition(
            scale: a.drive(Tween(begin: 1, end: 1.02)),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: c.surfaceContainer,
                shape: Cantos.todos(Raios.lg),
              ),
              child: filho,
            ),
          ),
          itemBuilder: (context, i) {
            final x = l[i];
            final n = notas.where((n) => n.categoria == x.id).length;
            return ReorderableDelayedDragStartListener(
              key: ValueKey(x.id),
              index: i,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: LinhaDado(
                      icone:
                          Duotone.values.asNameMap()[x.icone] ?? Duotone.nota,
                      titulo: x.nome,
                      apoio: n == 1 ? '1 nota' : '$n notas',
                      aoTocar: () => abre<void>(
                        context,
                        Chegada.painelAlto,
                        (_) => _Categoria(original: x, ordem: x.ordem),
                      ),
                      fim: ReorderableDragStartListener(
                        index: i,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Icon(
                            LucideIcons.grip_vertical,
                            size: 20,
                            color: c.textSecondary,
                            semanticLabel: 'Arrastar',
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (i < l.length - 1) const Tracejado(),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Cria e devolve o id, ou nulo se desistiu.
Future<String?> novaCategoria(BuildContext context, int ordem) =>
    abre<String>(context, Chegada.painelAlto, (_) => _Categoria(ordem: ordem));

/// Criar ou editar uma categoria.
class _Categoria extends ConsumerStatefulWidget {
  const _Categoria({this.original, required this.ordem});
  final Categoria? original;
  final int ordem;

  @override
  ConsumerState<_Categoria> createState() => _CategoriaState();
}

class _CategoriaState extends ConsumerState<_Categoria> {
  late final _nome = TextEditingController(text: widget.original?.nome);
  late String _icone = widget.original?.icone ?? Duotone.nota.name;

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  Future<void> _salva() async {
    final nome = _nome.text.trim();
    if (nome.isEmpty) return;
    final id = widget.original?.id ?? novoId();
    await ref
        .read(repoProvider)
        .salvaCategoria(
          Categoria(id: id, nome: nome, icone: _icone, ordem: widget.ordem),
        );
    if (mounted) Navigator.pop(context, widget.original == null ? id : null);
  }

  Future<void> _exclui() async {
    final x = widget.original!;
    final outras = [
      for (final c in ref.read(categoriasProvider).value ?? const <Categoria>[])
        if (c.id != x.id) c,
    ];
    if (outras.isEmpty) {
      Aviso.mostra(context, 'Você precisa ter pelo menos uma categoria');
      return;
    }
    final tem = (ref.read(notasProvider).value ?? const <Nota>[]).any(
      (n) => n.categoria == x.id,
    );
    String? destino = outras.first.id;
    if (tem) {
      destino = await escolheCategoria(
        context,
        outras,
        '',
        titulo: 'Mover as notas pra qual categoria?',
      );
    } else if (!await confirma(
      context,
      titulo: 'Excluir ${x.nome}?',
      texto: 'Nenhuma nota usa essa categoria.',
      sim: 'Excluir',
    )) {
      return;
    }
    if (destino == null) return;
    Vibra.aviso();
    await ref.read(repoProvider).excluiCategoria(x.id, destino);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final d = Duotone.values.asNameMap()[_icone] ?? Duotone.nota;
    return PainelAlto(
      titulo: widget.original == null ? 'Nova categoria' : 'Editar categoria',
      rodape: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BotaoLargo(
            'Salvar',
            aoTocar: _nome.text.trim().isEmpty ? null : _salva,
          ),
          if (widget.original != null) ...[
            const SizedBox(height: 8),
            BotaoLargo(
              'Excluir categoria',
              tom: TomBotao.perigo,
              aoTocar: _exclui,
            ),
          ],
        ],
      ),
      filhos: [
        const SizedBox(height: 8),
        Center(child: IconeVivo(d, key: ValueKey(d), tamanho: 60)),
        const SizedBox(height: 20),
        Secao(
          'Nome',
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: ShapeDecoration(
              color: c.surfaceContainer,
              shape: Cantos.todos(Raios.lg),
            ),
            child: Entrada(
              controle: _nome,
              dica: 'Receitas, viagem, faculdade',
              abreTeclado: widget.original == null,
              estilo: Textos.itemTitulo.copyWith(color: c.textPrimary),
              acao: TextInputAction.done,
              aoMudar: (_) => setState(() {}),
              aoEnviar: (_) => _salva(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Secao(
          'Ícone',
          child: GradeDeIcones(
            solta: false,
            atual: _icone,
            aoEscolher: (i) => setState(() => _icone = i.name),
          ),
        ),
      ],
    );
  }
}
