import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/frase/datas.dart';
import '../../base/frase/repeticao.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/movimento.dart';
import '../../base/pecas/campo.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/toque.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';
import '../../dados/retrato.dart';
import '../../nativo/nativo.dart';
import '../agenda/linha.dart' show iconeDaNota;
import '../busca/tela_busca.dart' show bateCom;
import '../lembretes/escolhe_icone.dart' show LinhaDoPadrao;

/// O que o painel devolve. Os dois vazios voltam pro padrão do widget.
typedef EscolhaFeita = ({String escolha, String? dados});

/// O fundo preto da escolha. Espera os dados, sobe o painel e responde pro
/// celular, também quando a pessoa sai sem escolher.
class EscolhaDoWidget extends ConsumerStatefulWidget {
  const EscolhaDoWidget({
    super.key,
    this.pede = Nativo.widget,
    this.responde = Nativo.escolheWidget,
    this.desiste = SystemNavigator.pop,
  });

  final Future<PedidoDeWidget?> Function() pede;
  final Future<void> Function(String escolha, String? dados) responde;
  final Future<void> Function() desiste;

  @override
  ConsumerState<EscolhaDoWidget> createState() => _EscolhaDoWidgetState();
}

class _EscolhaDoWidgetState extends ConsumerState<EscolhaDoWidget> {
  @override
  void initState() {
    super.initState();
    _mostra();
  }

  Future<void> _mostra() async {
    EscolhaFeita? e;
    try {
      final w = await widget.pede();
      if (w != null) {
        Movimento.economia = await Nativo.poucaBateria();
        await Future.wait([
          ref.read(ajustesProvider.future),
          ref.read(categoriasProvider.future),
          ref.read(notasProvider.future),
          ref.read(lembretesProvider.future),
          ref.read(feitosProvider.future),
        ]);
        if (!mounted) return;
        e = await abre<EscolhaFeita>(
          context,
          Chegada.painelAlto,
          (_) => PainelDoWidget(w),
        );
      }
    } catch (_) {
      // Sem os dados não há o que escolher: o widget fica como estava.
    }
    await (e == null ? widget.desiste() : widget.responde(e.escolha, e.dados));
  }

  @override
  Widget build(BuildContext context) {
    // Sem ninguém ouvindo, os dados não chegam.
    ref
      ..watch(ajustesProvider)
      ..watch(categoriasProvider)
      ..watch(notasProvider)
      ..watch(lembretesProvider)
      ..watch(feitosProvider);
    return const AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(color: Paleta.neutral950, child: SizedBox.expand()),
    );
  }
}

/// Uma linha da lista, com o texto da busca montado só se precisar.
class _Item {
  _Item({
    required this.chave,
    required this.icone,
    required this.titulo,
    required this.apoio,
    required this.dados,
    required String Function() resto,
  }) : _resto = resto;

  final String chave;
  final Duotone icone;
  final String titulo;
  final String apoio;
  final Map<String, dynamic> Function() dados;
  final String Function() _resto;
  late final busca = '$titulo ${_resto()}';
}

class PainelDoWidget extends ConsumerStatefulWidget {
  const PainelDoWidget(this.pedido, {super.key});
  final PedidoDeWidget pedido;

  @override
  ConsumerState<PainelDoWidget> createState() => _PainelDoWidgetState();
}

class _PainelDoWidgetState extends ConsumerState<PainelDoWidget> {
  final _texto = TextEditingController();
  late final _agora = DateTime.now();
  late final bool _foto = widget.pedido.tipo == 'FOTO';
  late final bool _lembrete = widget.pedido.tipo == 'AGENDA';
  late final List<_Item> _itens = _lembrete ? _lembretes() : _notas();

  /// Pode ter sido excluído: aí quem vale é o padrão.
  late final _Item? _atual = _itens
      .where((i) => i.chave == widget.pedido.atual)
      .firstOrNull;

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  List<_Item> _notas() => [
    for (final n in notasNaOrdem(ref.read(notasProvider).value ?? const []))
      if (!_foto || fotoDoWidget(n) != null)
        () {
          final icone = iconeDaNota(ref, n);
          return _Item(
            chave: 'nota:${n.id}',
            icone: icone,
            titulo: n.titulo.isEmpty ? 'Sem título' : n.titulo,
            apoio: quandoMexeu(n.mudouEm, _agora),
            resto: () => n.blocos.map((b) => b.texto).join(' '),
            dados: () => notaDoRetrato(
              n,
              icone: icone.name,
              caminho: (f) => Fotos.arquivo(f).path,
            ),
          );
        }(),
  ];

  /// Os que ainda vêm, do mais perto pro mais longe, e depois os atrasados. O
  /// escolhido aparece mesmo já feito.
  List<_Item> _lembretes() {
    final feitos = ref.read(mapaFeitosProvider);
    final vezes = [
      for (final l in ref.read(lembretesProvider).value ?? const <Lembrete>[])
        if (vezEscolhida(l, feitos, _agora) case final i?)
          if (!i.feito || widget.pedido.atual == 'lembrete:${l.id}') i,
    ];
    final (vem, foi) = (
      vezes.where((i) => i.quando.isAfter(_agora)).toList()
        ..sort((a, b) => a.quando.compareTo(b.quando)),
      vezes.where((i) => !i.quando.isAfter(_agora)).toList()
        ..sort((a, b) => b.quando.compareTo(a.quando)),
    );
    return [
      for (final i in [...vem, ...foi])
        _Item(
          chave: 'lembrete:${i.lembrete!.id}',
          icone: i.desenho,
          titulo: i.titulo,
          apoio: _quando(i),
          resto: () => i.lembrete!.local,
          dados: () => escolhidoDoRetrato(i),
        ),
    ];
  }

  String _quando(ItemAgenda i) {
    final l = i.lembrete!;
    final q = '${diaFalado(i.quando, _agora)} às ${horaDe(i.quando)}';
    if (i.feito) return 'Feito · $q';
    if (i.atrasado(_agora)) return 'Atrasado · $q';
    return l.repetir.isEmpty
        ? maiuscula(q)
        : '${maiuscula(q)} · ${Repeticao.nome(l.repetir, leDia(l.dia))}';
  }

  void _escolhe(_Item? i) => Navigator.pop<EscolhaFeita>(context, (
    escolha: i?.chave ?? '',
    dados: i == null ? null : jsonEncode(i.dados()),
  ));

  Widget _linha(_Item i) {
    final ativo = i == _atual;
    return Toque(
      key: ValueKey(i.chave),
      aoTocar: () => _escolhe(i),
      rotulo: '${i.titulo}, ${i.apoio}',
      escolhido: ativo,
      encolhe: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: LinhaDado(
          icone: i.icone,
          titulo: i.titulo,
          apoio: i.apoio,
          fim: Bolinha(ativo),
        ),
      ),
    );
  }

  Widget _vazio(String q) {
    final (titulo, texto) = q.isNotEmpty
        ? ('Nada com “$q”', 'Tente outra palavra.')
        : _lembrete
        ? ('Nenhum lembrete', 'Os que você criar no app aparecem aqui.')
        : _foto
        ? ('Nenhuma nota com foto', 'Ponha uma foto numa nota e ela aparece.')
        : ('Nenhuma nota ainda', 'As que você criar no app aparecem aqui.');
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: EstadoVazio(
        icone: _lembrete
            ? Duotone.agenda
            : _foto
            ? Duotone.foto
            : Duotone.nota,
        titulo: titulo,
        texto: texto,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final q = _texto.text.trim();
    final List<_Item> achados;
    if (q.isEmpty) {
      // O atual vem na frente, pra não se perder numa lista longa.
      achados = [?_atual, ..._itens.where((i) => i != _atual)];
    } else {
      final noTitulo = _itens.where((i) => bateCom(q, i.titulo)).toSet();
      achados = [
        ...noTitulo,
        ..._itens.where((i) => !noTitulo.contains(i) && bateCom(q, i.busca)),
      ];
    }
    return PainelAlto(
      topo: Column(
        children: [
          CabecalhoPainel(_lembrete ? 'Lembrete' : 'Nota'),
          const SizedBox(height: 16),
          CaixaBusca(
            fim: _texto.text.isEmpty
                ? null
                : Toque(
                    rotulo: 'Limpar',
                    aoTocar: () => setState(_texto.clear),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        LucideIcons.x,
                        size: 18,
                        color: c.textSecondary,
                      ),
                    ),
                  ),
            child: Entrada(
              controle: _texto,
              dica: _lembrete ? 'Buscar lembrete' : 'Buscar nota',
              estilo: Textos.botaoRotulo.copyWith(color: c.textPrimary),
              acao: TextInputAction.search,
              aoMudar: (_) => setState(() {}),
              aoEnviar: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            ),
          ),
        ],
      ),
      filhos: [
        if (q.isEmpty) ...[
          LinhaDoPadrao(
            icone: _lembrete
                ? Duotone.agenda
                : _foto
                ? Duotone.foto
                : Duotone.nota,
            titulo: _lembrete ? 'O próximo' : 'A nota do topo',
            apoio: _lembrete
                ? 'Troca sozinho durante o dia'
                : _foto
                ? 'Fixada ou mais recente, com foto'
                : 'Fixada ou mais recente',
            ativo: _atual == null,
            aoTocar: () => _escolhe(null),
          ),
          if (widget.pedido.lista)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
              child: Text(
                'Neste tamanho aparece a lista de hoje. Diminua o widget pra '
                'ver o escolhido.',
                style: Textos.apoioTexto.copyWith(color: c.textSecondary),
              ),
            ),
          const SizedBox(height: 12),
        ],
        if (achados.isEmpty) _vazio(q) else ...achados.map(_linha),
      ],
    );
  }
}
