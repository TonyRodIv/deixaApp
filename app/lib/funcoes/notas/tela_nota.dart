import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart' show Theme;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/cantos/cantos.dart';
import '../../base/frase/datas.dart';
import '../../base/frase/leitor.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/icones/icone_vivo.dart';
import '../../base/icones/preenchidos.dart';
import '../../base/janela.dart';
import '../../base/movimento.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/campo.dart';
import '../../base/pecas/cortar.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/imagem.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/menu_texto.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/rolagem_suave.dart';
import '../../base/pecas/toque.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/pecas/vidro.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/bloco.dart';
import '../../dados/repositorio.dart';
import '../../dados/sincroniza.dart';
import 'versoes.dart';
import '../../nativo/nativo.dart';
import '../agenda/linha.dart';
import '../inicio/estado.dart';
import '../lembretes/confirmar.dart';
import '../lembretes/lembrete_aberto.dart';
import '../lembretes/rascunho.dart';
import '../perfil/categorias.dart';
import 'adicionar_foto.dart';
import 'barra_formatos.dart';
import 'blocos.dart';
import 'controle.dart';
import 'etiqueta_categoria.dart';
import 'menu_nota.dart';
import 'modelos.dart';
import 'paineis_nota.dart';
import 'tema_nota.dart';
import 'ver_fotos.dart';

/// Com [origem], o card cresce até virar a nota.
Future<void> abreNota(BuildContext context, String id, {Rect? origem}) {
  // A capa começa a ser lida no toque, antes de a tela existir.
  final capa = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(notasProvider).value?.where((n) => n.id == id).firstOrNull?.capa;
  if (capa != null && capa.isNotEmpty) {
    precacheImage(
      Foto.imagem(context, capa, MediaQuery.sizeOf(context).width),
      context,
      onError: (_, _) {},
    );
  }
  return abre(
    context,
    origem == null ? Chegada.lado : Chegada.cresce,
    (_) => TelaNota(id: id),
    origem: origem,
    nome: 'nota:$id',
  );
}

/// Nota nova, em branco ou com um modelo.
Future<void> criaNota(BuildContext context, {Modelo? modelo, String? titulo}) {
  final id = novoId();
  return abre(
    context,
    Chegada.lado,
    (_) => TelaNota(idNovo: id, modelo: modelo, titulo: titulo),
    nome: 'nota:$id',
  );
}

/// Ler e escrever são a mesma tela. Salva sozinha.
class TelaNota extends ConsumerStatefulWidget {
  const TelaNota({super.key, this.id, this.idNovo, this.modelo, this.titulo});
  final String? id;

  /// De uma nota que ainda vai nascer.
  final String? idNovo;
  final Modelo? modelo;
  final String? titulo;

  @override
  ConsumerState<TelaNota> createState() => _TelaNotaState();
}

/// Frase com dia ou hora achada enquanto a pessoa escreve.
typedef _Achado = ({LinhaNota linha, String frase, Leitura leitura});

class _TelaNotaState extends ConsumerState<TelaNota> {
  late final Repositorio _repo;
  late final AppLifecycleListener _vida;
  final _rolagem = ScrollController();
  final _titulo = TextEditingController();
  final _focoTitulo = FocusNode();
  final _barra = ValueNotifier(0);
  final _linhas = <LinhaNota>[];
  final _usadas = <String>{};

  late final String _id = widget.id ?? widget.idNovo ?? novoId();
  Nota? _guardada;
  bool _pronta = false;
  bool _mudou = false;
  bool _excluida = false;
  Timer? _espera;

  /// Vazia, a nota não tem categoria.
  String _categoria = '';
  DateTime _tecla = DateTime(0);

  /// Ícone ou capa, nunca os dois.
  String _capa = '';
  String _icone = '';
  bool _fixada = false;
  TemaDaNota _tema = const TemaDaNota();
  final _chaveMais = GlobalKey();
  bool _menuAberto = false;

  /// Onde o cursor estava. Painel aberto tira o foco, mas não o lugar.
  LinhaNota? _atual;
  LinhaNota? _foto;
  final _chaveRodape = GlobalKey();
  Timer? _confere;
  double _teclado = 0;
  bool _formatando = false;
  String _textoDoCursor = '';
  _Achado? _achado;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(repoProvider);
    _vida = AppLifecycleListener(onHide: _salva);
    NotasAbertas.ids.add(_id);
    _focoTitulo.addListener(_focou);
    if (widget.id == null) {
      final m = widget.modelo;
      _categoria = m?.categoria ?? _doFiltro();
      _titulo.text = widget.titulo ?? '';
      // Modelo com itens já é uma nota: sair sem escrever nada também guarda.
      _mudou = _titulo.text.isNotEmpty || (m?.temItens ?? false);
      if (m != null && m.icone.name != m.categoria) _icone = m.icone.name;
      _monta(m?.blocos() ?? []);
      _pronta = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Espera a tela chegar pro teclado não atropelar a transição.
        Timer(Tempos.passo, () {
          if (!mounted) return;
          _titulo.text.isEmpty
              ? _focoTitulo.requestFocus()
              : _linhas.last.foco.requestFocus();
        });
      });
    } else {
      _abre();
    }
  }

  /// Com um filtro ligado, a nota nova já nasce nele.
  String _doFiltro() {
    final f = ref.read(filtroProvider);
    final cats = ref.read(categoriasProvider).value ?? const <Categoria>[];
    return cats.any((c) => c.id == f) ? f : '';
  }

  Future<void> _abre() async {
    // O card já tinha a nota em mãos: assim a tela não pisca vazia.
    final n =
        ref
            .read(notasProvider)
            .value
            ?.where((n) => n.id == widget.id)
            .firstOrNull ??
        await _repo.nota(widget.id!);
    if (!mounted) return;
    if (n == null) {
      Navigator.pop(context);
      return;
    }
    _guardada = n;
    _titulo.text = n.titulo;
    _categoria = n.categoria;
    _capa = n.capa;
    _icone = n.icone;
    _fixada = n.fixada;
    _tema = n.folha;
    _monta(n.blocos);
    setState(() => _pronta = true);
    unawaited(_confereVersoes());
  }

  /// Mudou aqui e em outro aparelho: a pessoa escolhe qual fica.
  Future<void> _confereVersoes() async {
    await Future<void>.delayed(Tempos.troca);
    if (!mounted || ref.read(conflitosProvider)[_id] == null) return;
    final trocou = await abreVersoes(context, _id);
    if (!trocou || !mounted) return;
    final n = await _repo.nota(_id);
    if (n == null || !mounted) return;
    _espera?.cancel();
    _mudou = false;
    final velhas = [..._linhas];
    setState(() {
      _linhas.clear();
      _atual = _foto = null;
      _achado = null;
      _guardada = n;
      _titulo.text = n.titulo;
      _categoria = n.categoria;
      _capa = n.capa;
      _icone = n.icone;
      _fixada = n.fixada;
      _tema = n.folha;
      _monta(n.blocos);
      _mudou = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final l in velhas) {
        l.dispose();
      }
    });
  }

  void _monta(List<Bloco> l) {
    _linhas.addAll([
      for (final b in l) _linha(b),
      if (l.isEmpty || !l.last.temTexto) _linha(Bloco(TipoBloco.texto)),
    ]);
  }

  LinhaNota _linha(Bloco b) {
    final l = LinhaNota(b);
    l.foco.addListener(_focou);
    l.controle?.addListener(() => _moveu(l));
    return l;
  }

  @override
  void dispose() {
    _espera?.cancel();
    _confere?.cancel();
    // Só depois de gravar a sincronização pode trocar o texto.
    _salva(saindo: true).whenComplete(() => NotasAbertas.fecha(_id));
    _vida.dispose();
    _rolagem.dispose();
    _titulo.dispose();
    _focoTitulo.dispose();
    _barra.dispose();
    for (final l in _linhas) {
      l.dispose();
    }
    super.dispose();
  }

  // Guardar

  bool get _vazia =>
      _titulo.text.trim().isEmpty &&
      _capa.isEmpty &&
      _linhas.every(
        (l) => l.bloco.temTexto
            ? l.bloco.tipo == TipoBloco.subtitulo ||
                  l.controle!.limpo.trim().isEmpty
            : l.bloco.fotos.isEmpty,
      );

  void _muda([VoidCallback? f]) {
    _mudou = true;
    _tecla = DateTime.now();
    _espera?.cancel();
    _espera = Timer(const Duration(milliseconds: 500), _salva);
    if (mounted) setState(f ?? () {});
  }

  Future<void> _salva({bool saindo = false}) async {
    _espera?.cancel();
    if (!_pronta || _excluida) return;
    if (_vazia) {
      if (saindo && _guardada != null) await _repo.excluiNota(_id);
      return;
    }
    if (!_mudou) return;
    _mudou = false;
    for (final l in _linhas) {
      l.grava();
    }
    final agora = DateTime.now();
    final n = Nota(
      id: _id,
      titulo: _titulo.text.trim(),
      corpo: Bloco.escreve([for (final l in _linhas) l.bloco]),
      categoria: _categoria,
      fixada: _fixada,
      capa: _capa,
      icone: _icone,
      tema: _tema.escreve(),
      criadaEm: _guardada?.criadaEm ?? agora,
      mudouEm: agora,
    );
    _guardada = n;
    await _repo.salvaNota(n);
  }

  // Foco e cursor

  void _focou() {
    if (!mounted) return;
    final l = _linhas.where((l) => l.foco.hasFocus).firstOrNull;
    setState(() {
      if (l != null) {
        _atual = l;
        if (l != _foto) _foto = null;
      } else if (_focoTitulo.hasFocus) {
        _foto = null;
      }
      if (l?.controle == null) _formatando = false;
    });
    if (l != null || _focoTitulo.hasFocus) _mostraCursor();
  }

  /// O cursor andou sem escrever nada: a barra de formatar se recolhe.
  void _moveu(LinhaNota l) {
    final k = l.controle!;
    if (_formatando &&
        k.selection.isCollapsed &&
        k.text == _textoDoCursor &&
        k.selection.baseOffset != _posicao) {
      _formatando = false;
    }
    _textoDoCursor = k.text;
    _posicao = k.selection.baseOffset;
    _barra.value++;
  }

  int _posicao = -1;

  int get _i {
    final i = _atual == null ? -1 : _linhas.indexOf(_atual!);
    return i < 0 ? _linhas.length - 1 : i;
  }

  void _tira(LinhaNota l) {
    _linhas.remove(l);
    if (_atual == l) _atual = null;
    if (_foto == l) _foto = null;
    if (_achado?.linha == l) _achado = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => l.dispose());
  }

  // Escrever

  void _digitou(LinhaNota l) {
    final k = l.controle!;
    if (!k.text.startsWith(inicioInvisivel)) {
      _apagouNoInicio(l);
    } else if (k.limpo.contains('\n')) {
      _quebra(l);
    }
    if (_linhas.contains(l)) _procura(l);
    _muda();
    _mostraCursor();
  }

  void _apagouNoInicio(LinhaNota l) {
    final i = _linhas.indexOf(l);
    final k = l.controle!..grava();
    final b = l.bloco;
    void volta() => k.troca(b.texto, b.estilos, 0);
    if (b.tipo != TipoBloco.texto) {
      b.tipo = TipoBloco.texto;
      return volta();
    }
    if (i == 0) return volta();
    final antes = _linhas[i - 1];
    if (!antes.bloco.temTexto) {
      volta();
      if (antes.bloco.tipo == TipoBloco.divisor) {
        _tira(antes);
      } else {
        _foto = antes;
      }
      return;
    }
    // Junta com o de cima, com os links apontando pra lista dele.
    final p = antes.controle!..grava();
    final alvo = antes.bloco;
    final estilos = [
      for (final e in b.estilos)
        Estilo.link(e) == 0
            ? e
            : Estilo.comLink(e, alvo.numeroDoLink(b.links[Estilo.link(e) - 1])),
    ];
    final cursor = alvo.texto.length;
    antes.foco.requestFocus();
    p.troca('${alvo.texto}${b.texto}', [...alvo.estilos, ...estilos], cursor);
    _tira(l);
  }

  /// O X do item. O cursor vai pro vizinho, então dá pra apagar vários com o
  /// dedo no mesmo lugar.
  void _apagaItem(LinhaNota l) {
    final i = _linhas.indexOf(l);
    final vizinho = [
      _linhas.elementAtOrNull(i + 1),
      if (i > 0) _linhas[i - 1],
    ].where((x) => x?.bloco.tipo == TipoBloco.check).firstOrNull;
    _muda(() {
      _tira(l);
      if (_linhas.isEmpty) _linhas.add(_linha(Bloco(TipoBloco.texto)));
    });
    if (vizinho == null) {
      FocusManager.instance.primaryFocus?.unfocus();
      return;
    }
    vizinho.controle!.selection = TextSelection.collapsed(
      offset: vizinho.controle!.text.length,
    );
    _vaiPra(vizinho);
  }

  void _quebra(LinhaNota l) {
    final k = l.controle!..grava();
    final fim = k.fimDoNovo;
    final b = l.bloco;
    final texto = b.texto, estilos = b.estilos;
    if (b.tipo == TipoBloco.codigo || b.tipo == TipoBloco.citacao) {
      // Aqui o Enter é do texto. Dois seguidos no fim saem do bloco.
      if (!texto.endsWith('\n\n')) return;
      final n = texto.length - 2;
      k.troca(texto.substring(0, n), estilos.sublist(0, n), n);
      _poe(_linhas.indexOf(l) + 1, Bloco(TipoBloco.texto));
      return;
    }
    final emLista = b.tipo == TipoBloco.lista || b.tipo == TipoBloco.check;
    if (emLista && texto == '\n') {
      b.tipo = TipoBloco.texto;
      return k.troca('', const [], 0);
    }
    final cursor = (fim - 1).clamp(0, texto.length);
    var ini = 0, onde = _linhas.indexOf(l);
    for (final (n, parte) in texto.split('\n').indexed) {
      final fim = ini + parte.length;
      final e = estilos.sublist(ini, fim);
      final aqui = cursor >= ini && cursor <= fim;
      if (n == 0) {
        k.troca(parte, e, min(cursor, parte.length));
      } else {
        final nova = _linha(
          Bloco(
            emLista ? b.tipo : TipoBloco.texto,
            texto: parte,
            estilos: e,
            links: [...b.links],
          ),
        );
        _linhas.insert(++onde, nova);
        if (aqui) {
          nova.controle!.selection = TextSelection.collapsed(
            offset: cursor - ini + 1,
          );
          _vaiPra(nova);
        }
      }
      ini = fim + 1;
    }
    _formatando = false;
  }

  LinhaNota _poe(int i, Bloco b, {bool foca = true}) {
    final l = _linha(b);
    _linhas.insert(i, l);
    if (foca) _vaiPra(l);
    return l;
  }

  /// Põe o cursor numa linha que acabou de nascer. A lista só monta o que está
  /// perto da tela, então pode precisar descer um pouco até ela existir.
  void _vaiPra(LinhaNota l, [int vezes = 4]) {
    _atual = l;
    l.foco.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_linhas.contains(l) || l.foco.hasFocus) return;
      if (vezes == 0 || !_rolagem.hasClients) return;
      if (l.foco.context == null) {
        final p = _rolagem.position;
        _rolagem.jumpTo(min(p.pixels + 200, p.maxScrollExtent));
      }
      _vaiPra(l, vezes - 1);
      setState(() {});
    });
  }

  /// Deixa a linha do cursor entre os botões de cima e a barra de baixo. Segue
  /// o teclado enquanto ele sobe e confere de novo quando ele para.
  void _mostraCursor() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _rolaAteCursor());
    _confere?.cancel();
    _confere = Timer(Tempos.concluir, () => _rolaAteCursor(suave: true));
  }

  void _rolaAteCursor({bool suave = false}) {
    if (!mounted || !_rolagem.hasClients) return;
    final foco = _focoTitulo.hasFocus
        ? _focoTitulo
        : _linhas.where((l) => l.foco.hasFocus).firstOrNull?.foco;
    final campo = foco?.context?.findAncestorStateOfType<EditableTextState>();
    final tela = context.findRenderObject(),
        rodape = _chaveRodape.currentContext?.findRenderObject();
    if (campo == null || tela is! RenderBox || rodape is! RenderBox) return;
    final s = campo.textEditingValue.selection;
    if (!s.isValid) return;
    final r = campo.renderEditable;
    final cursor = r.getLocalRectForCaret(s.extent);
    final cima = r.localToGlobal(cursor.topLeft, ancestor: tela).dy;
    final baixo = cima + cursor.height;
    final teto = MediaQuery.viewPaddingOf(context).top + 72;
    final chao = tela.size.height - rodape.size.height - 6;
    final falta = baixo > chao
        ? baixo - chao
        : cima < teto
        ? cima - teto
        : 0.0;
    if (falta.abs() < 1) return;
    final p = _rolagem.position;
    final alvo = (p.pixels + falta).clamp(p.minScrollExtent, p.maxScrollExtent);
    if ((alvo - p.pixels).abs() < 1) return;
    if (suave && !Movimento.parado(context)) {
      _rolagem.animateTo(alvo, duration: Tempos.concluir, curve: Curvas.entra);
    } else {
      _rolagem.jumpTo(alvo);
    }
  }

  /// Lê só a frase onde o cursor está.
  void _procura(LinhaNota l) {
    final k = l.controle!;
    final texto = k.limpo;
    final cursor = (k.selection.baseOffset - 1).clamp(0, texto.length);
    var ini = 0;
    for (final m in RegExp(r'[.!?]\s+').allMatches(texto)) {
      if (m.end <= cursor) ini = m.end;
    }
    final resto = RegExp(r'[.!?](\s|$)').firstMatch(texto.substring(ini));
    final frase = texto.substring(
      ini,
      resto == null ? null : ini + resto.start,
    );
    _achado = null;
    if (l.bloco.tipo == TipoBloco.codigo || _usadas.contains(frase.trim())) {
      return;
    }
    final leitura = leFrase(frase);
    if (leitura.vazia ||
        leitura.titulo.isEmpty ||
        (leitura.dia == null && leitura.hora == null)) {
      return;
    }
    // O +1 é a letra invisível do começo.
    k.marcas = [
      for (final m in leitura.marcas)
        Marca(m.inicio + ini + 1, m.fim + ini + 1, m.tipo, m.comeco),
    ];
    _achado = (linha: l, frase: frase, leitura: leitura);
  }

  // Formatar

  void _estilo(int e) {
    final k = _atual?.controle;
    if (k == null) return;
    k.alterna(e);
    if (!k.selection.isCollapsed) _mudou = true;
    _muda();
  }

  void _tipo(TipoBloco t) {
    final b = _linhas[_i].bloco;
    if (!b.temTexto) return;
    _muda(() => b.tipo = b.tipo == t ? TipoBloco.texto : t);
  }

  Future<void> _insere() async {
    final i = _i;
    final t = await escolheBloco(context);
    if (t == null || !mounted) return;
    if (t == TipoBloco.fotos) return _colocaFoto();
    final l = _linhas[i];
    if (t == TipoBloco.divisor) {
      _poe(i + 1, Bloco(t), foca: false);
      _poe(i + 2, Bloco(TipoBloco.texto));
    } else if (l.bloco.temTexto && l.controle!.limpo.isEmpty) {
      l.bloco.tipo = t;
      l.foco.requestFocus();
    } else {
      _poe(i + 1, Bloco(t));
    }
    _muda();
  }

  Future<void> _colocaFoto({bool capa = false}) async {
    final i = _i;
    final r = await adicionaFoto(context, capa: capa);
    if (r == null || r.$1.isEmpty || !mounted) return;
    var (fotos, viraCapa) = r;
    if (viraCapa) {
      final capa = await ajustaFoto(context, fotos.first, Corte.capa);
      await Fotos.apaga(fotos.first);
      if (capa == null || !mounted) return;
      fotos = [capa, ...fotos.skip(1)];
    }
    _muda(() {
      if (viraCapa) _usa((icone: '', capa: fotos.first));
      final corpo = viraCapa ? fotos.skip(1).toList() : fotos;
      if (corpo.isEmpty) return;
      final l = _linhas[i];
      final vazia = l.bloco.temTexto && l.controle!.limpo.isEmpty;
      _poe(
        vazia ? i : i + 1,
        Bloco(TipoBloco.fotos, fotos: corpo),
        foca: false,
      );
      if (!_linhas.last.bloco.temTexto) {
        _poe(_linhas.length, Bloco(TipoBloco.texto), foca: false);
      }
    });
    if (viraCapa && _rolagem.hasClients) _rolagem.jumpTo(0);
  }

  void _usa(VisualDaNota v) {
    _icone = v.icone;
    _capa = v.capa;
  }

  Future<void> _trocaCategoria() async {
    final cats = ref.read(categoriasProvider).value ?? const <Categoria>[];
    final c = await escolheCategoria(
      context,
      cats,
      _categoria,
      nova: (context) => novaCategoria(context, cats.length),
      semNenhuma: true,
    );
    if (c != null && mounted) _muda(() => _categoria = c);
  }

  /// A etiqueta não some com a pessoa digitando nem com um painel aberto.
  bool _ocupado() =>
      _menuAberto ||
      !(ModalRoute.of(context)?.isCurrent ?? true) ||
      DateTime.now().difference(_tecla) < const Duration(seconds: 2);

  Future<void> _trocaVisual() async {
    final v = await escolheVisual(
      context,
      atual: (icone: _icone, capa: _capa),
      daCategoria: iconeDaCategoria(ref, _categoria, le: true),
    );
    if (v == null || !mounted) return;
    _muda(() => _usa(v));
    if (_rolagem.hasClients) _rolagem.jumpTo(0);
  }

  Future<void> _link(EditableTextState? e) async {
    e?.hideToolbar();
    final k = _atual?.controle;
    if (k == null) return;
    final s = k.selection;
    final u = await pedeLink(context, k.linkNoCursor ?? '');
    if (u == null || !mounted) return;
    k.selection = s;
    _muda(() => k.poeLink(u));
  }

  Widget _menu(BuildContext context, EditableTextState e) {
    final s = e.textEditingValue.selection;
    if (s.isCollapsed) return MenuDeTexto.comum(context, e);
    return MenuDeTexto(e, [
      AcaoDeTexto(
        'Negrito',
        () => _estilo(Estilo.negrito),
        desenho: (c) => IconeNegrito(cor: c),
      ),
      AcaoDeTexto(
        'Itálico',
        () => _estilo(Estilo.italico),
        icone: LucideIcons.italic,
      ),
      AcaoDeTexto('Link', () => _link(e), icone: LucideIcons.link),
      AcaoDeTexto(
        'Copiar',
        () => e.copySelection(SelectionChangedCause.toolbar),
        icone: LucideIcons.copy,
      ),
      AcaoDeTexto('Excluir', () {
        final t = e.textEditingValue;
        e
          ..userUpdateTextEditingValue(
            TextEditingValue(
              text: t.text.replaceRange(s.start, s.end, ''),
              selection: TextSelection.collapsed(offset: s.start),
            ),
            SelectionChangedCause.toolbar,
          )
          ..hideToolbar();
      }, icone: LucideIcons.trash),
      AcaoDeTexto('Mais formatos', () {
        e.hideToolbar();
        setState(() => _formatando = true);
      }, icone: LucideIcons.a_large_small),
    ]);
  }

  // Lembrete

  Future<void> _lembra(Rascunho r) async {
    _mudou = true;
    await _salva();
    final l = await salvaRascunho(ref, r);
    if (!mounted) return;
    Vibra.sucesso();
    avisaCriado(context, ref, l, desfaz: true);
  }

  Future<void> _aceita(_Achado a) async {
    final r = Rascunho(frase: a.frase, notaId: _id);
    setState(() {
      _usadas.add(a.frase.trim());
      _achado = null;
      a.linha.controle!.marcas = const [];
    });
    await _lembra(r);
  }

  Future<void> _escolhe() async {
    final q = await escolheQuando(context);
    if (q == null || !mounted) return;
    final titulo = _titulo.text.trim();
    final texto = _linhas
        .map((l) => l.controle?.limpo.trim() ?? '')
        .where((t) => t.isNotEmpty)
        .firstOrNull;
    await _lembra(
      Rascunho(notaId: _id)
        ..titulo = titulo.isNotEmpty ? titulo : texto ?? 'Ver a nota'
        ..dia = q
        ..hora = q.hour * 60 + q.minute,
    );
  }

  // Menu da nota

  Future<void> _mais() async {
    final botao = _chaveMais.currentContext;
    final de = botao == null ? null : lugarNaTela(botao);
    if (de == null || _menuAberto) return;
    setState(() => _menuAberto = true);
    final a = await menuDaNota(
      context,
      de: de,
      tema: _tema,
      aoMudar: (t) => _muda(() => _tema = t),
    );
    if (!mounted) return;
    setState(() => _menuAberto = false);
    if (a == null) return;
    switch (a) {
      case AcaoDaNota.categoria:
        await _trocaCategoria();
      case AcaoDaNota.visual:
        await _trocaVisual();
      case AcaoDaNota.excluir:
        await _exclui();
    }
  }

  Future<void> _exclui() async {
    await _salva();
    _excluida = true;
    if (!mounted) return;
    final n = _guardada;
    final ligados = [
      for (final l in ref.read(lembretesProvider).value ?? const <Lembrete>[])
        if (l.notaId == _id) l.id,
    ];
    final fora = Navigator.of(context).overlay!.context;
    Vibra.aviso();
    if (n != null) {
      Aviso.mostra(
        context,
        'Nota excluída',
        botao: 'Desfazer',
        aoTocar: () => _repo.restauraNota(n, ligados),
      );
    }
    Navigator.of(fora).maybePop();
    await _repo.excluiNota(_id);
  }

  // Tela

  Future<void> _removeFoto(LinhaNota l, int n) async {
    final fotos = l.bloco.fotos;
    Vibra.leve();
    final sim = await confirma(
      context,
      titulo: 'Remover esta foto?',
      texto: 'Ela sai da nota. A foto na sua galeria continua lá.',
      sim: 'Remover',
      topo: Foto(fotos[n], largura: 160, altura: 120),
    );
    if (!sim || !mounted) return;
    _muda(() {
      if (fotos.length == 1) {
        _tira(l);
      } else {
        l.bloco.fotos = [...fotos]..removeAt(n);
      }
    });
  }

  Future<void> _naCapa() async {
    Vibra.leve();
    final a = await opcoesDaCapa(context, _capa);
    if (a == null || !mounted) return;
    switch (a) {
      case AcaoDaCapa.troca:
        await _colocaFoto(capa: true);
      case AcaoDaCapa.ajusta:
        final antiga = _capa;
        final nova = await ajustaFoto(context, antiga, Corte.capa);
        if (nova == null || !mounted) return;
        _muda(() => _capa = nova);
        await _salva();
        await _repo.apagaFotoSemUso(antiga);
      case AcaoDaCapa.remove:
        _removeCapa();
    }
  }

  void _removeCapa() {
    final capa = _capa;
    if (_rolagem.hasClients) _rolagem.jumpTo(0);
    _muda(() => _usa((icone: '', capa: '')));
    Aviso.mostra(
      context,
      'Capa removida',
      botao: 'Desfazer',
      aoTocar: () async {
        if (mounted) return _muda(() => _usa((icone: '', capa: capa)));
        // Já saiu da nota: volta direto no que está guardado.
        final n = await _repo.nota(_id) ?? _guardada;
        if (n != null) await _repo.salvaNota(n.copyWith(capa: capa, icone: ''));
      },
    );
  }

  /// Quanto rola até a folha cobrir a capa e o título parar embaixo dos botões.
  double _curso(BuildContext c) =>
      altoDaCapa(c) - 56 - MediaQuery.viewPaddingOf(c).top - 41;

  /// Parou com a folha no meio do caminho: vai pro lado mais perto.
  bool _parou(ScrollEndNotification n) {
    if (n.depth != 0 || _capa.isEmpty) return false;
    if (MediaQuery.viewInsetsOf(context).bottom > 0) return false;
    // O teclado está pra subir: quem manda na rolagem é o cursor.
    if (_confere?.isActive ?? false) return false;
    final o = _rolagem.offset, curso = _curso(context);
    if (o <= .5 || o >= curso - .5) return false;
    final alvo = o < curso / 2 ? 0.0 : curso;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_rolagem.hasClients) return;
      if (Movimento.parado(context)) {
        _rolagem.jumpTo(alvo);
      } else {
        _rolagem.animateTo(alvo, duration: Tempos.troca, curve: Curvas.entra);
      }
    });
    return false;
  }

  @override
  Widget build(BuildContext context) => PopScope(
    // O voltar fecha a barra de formatos antes de sair da nota.
    canPop: !_formatando,
    onPopInvokedWithResult: (saiu, _) {
      if (!saiu) _fechaFormatos();
    },
    child: Theme(
      data: _tema.tema(context),
      child: _tela(context, _tema.cores(context.cores)),
    ),
  );

  /// Tela grande: ferramentas em pé, na beira da nota.
  bool get _emPe => ehTablet(context);

  /// Espaço dos lados do texto. A barra em pé nunca fica por cima dele, e a
  /// linha não passa da largura de leitura.
  EdgeInsets _lados(double largura) {
    if (!_emPe) return EdgeInsets.zero;
    final sobra = (largura - 728) / 2;
    if (sobra >= 72) return EdgeInsets.symmetric(horizontal: sobra);
    final direita =
        ref.watch(ajustesProvider).value?.ferramentasNaDireita ?? false;
    return EdgeInsets.only(left: direita ? 8 : 64, right: direita ? 64 : 8);
  }

  Widget _tela(BuildContext context, Cores c) {
    // O card cresce já na cor da folha.
    RotaDeixa.de(context)?.folha = c.surfaceCard;
    final m = MediaQuery.of(context);
    if (!_pronta) return ColoredBox(color: c.surfaceCard);
    final temCapa = _capa.isNotEmpty;
    final alto = altoDaCapa(context);
    final teclado = m.viewInsets.bottom;
    if (teclado > _teclado) _mostraCursor();
    _teclado = teclado;
    final claro = c.surfaceCard.computeLuminance() > .5;
    final lados = _lados(m.size.width);

    return ColoredBox(
      color: c.surfaceCard,
      child: Stack(
        children: [
          if (temCapa)
            AnimatedBuilder(
              animation: _rolagem,
              builder: (_, filho) {
                final o = _rolagem.hasClients ? _rolagem.offset : 0.0;
                return Positioned(
                  top: -o * .5,
                  left: 0,
                  right: 0,
                  height: alto,
                  // A capa vira a cor da folha enquanto ela chega no alto.
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      color: c.surfaceCard.withValues(
                        alpha: ((o / _curso(context) - .55) / .35).clamp(
                          0.0,
                          1.0,
                        ),
                      ),
                    ),
                    child: filho,
                  ),
                );
              },
              child: Foto(_capa, altura: alto, raio: 0),
            ),
          Padding(
            padding: EdgeInsets.only(bottom: teclado),
            child: NotificationListener<ScrollEndNotification>(
              onNotification: _parou,
              child: RepaintBoundary(
                child: CustomScrollView(
                  controller: _rolagem,
                  slivers: [
                    SliverToBoxAdapter(
                      child: Semantics(
                        label: temCapa
                            ? 'Capa. Segure pra trocar, ajustar ou remover.'
                            : null,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onLongPress: temCapa ? _naCapa : null,
                          child: SizedBox(
                            height: temCapa
                                ? alto - 56
                                : m.viewPadding.top + 78,
                          ),
                        ),
                      ),
                    ),
                    DecoratedSliver(
                      decoration: ShapeDecoration(
                        color: c.surfaceCard,
                        shape: Cantos.painel,
                      ),
                      sliver: SliverMainAxisGroup(
                        slivers: [
                          SliverToBoxAdapter(
                            child: DecoratedBox(
                              decoration: _papel(
                                c,
                                m,
                                cabeca: true,
                                temCapa: temCapa,
                              ),
                              child: Padding(
                                padding: lados,
                                child: _cabeca(c, temCapa),
                              ),
                            ),
                          ),
                          DecoratedSliver(
                            decoration: _papel(c, m),
                            sliver: SliverMainAxisGroup(
                              slivers: [
                                SliverPadding(
                                  padding: lados,
                                  sliver: _corpo(c),
                                ),
                                SliverToBoxAdapter(
                                  child: Padding(
                                    padding: lados,
                                    child: _ligados(c),
                                  ),
                                ),
                                SliverLayoutBuilder(
                                  builder: (context, l) => SliverToBoxAdapter(
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: _tocouEmbaixo,
                                      // Nota curta também precisa ter pra onde subir.
                                      child: SizedBox(
                                        height: max(
                                          140 +
                                              (teclado > 0
                                                  ? 0
                                                  : m.viewPadding.bottom),
                                          l.viewportMainAxisExtent +
                                              (temCapa ? _curso(context) : 0) -
                                              l.precedingScrollExtent,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _rolagem,
            builder: (context, _) {
              final o = _rolagem.hasClients ? _rolagem.offset : 0.0;
              final barra = m.viewPadding.top;
              final folha = alto - 56 - o;
              // Os botões trocam quando a folha chega neles, e o texto só
              // aparece com ela no alto.
              final sobre = temCapa && folha > barra + 48;
              final cheia = !temCapa || o >= _curso(context) - 6;
              final t = ((o / _curso(context) - .6) / .4).clamp(0.0, 1.0);
              return AnnotatedRegion(
                value: sobre || !claro
                    ? SystemUiOverlayStyle.light
                    : SystemUiOverlayStyle.dark,
                child: Stack(
                  // A alça desce bem abaixo dos botões.
                  clipBehavior: Clip.none,
                  children: [
                    _topo(c, sobre, cheia, o > 4),
                    // A alça acompanha a folha e nunca some.
                    if (temCapa)
                      Positioned(
                        top: max(barra + 3, folha + 14 - 52 * t),
                        left: 0,
                        right: 0,
                        child: const IgnorePointer(
                          child: Center(child: Alca()),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _rodape(c, teclado, m.viewPadding.bottom),
          ),
          if (_emPe) _ferramentas(c, m, teclado),
        ],
      ),
    );
  }

  /// Altura da linha da nota, com ou sem desenho. Cresce junto com a letra.
  double _pauta(BuildContext context) {
    final letra = Textos.corpoNota.fontSize!;
    return MediaQuery.textScalerOf(context).scale(letra) * passoDoPapel / letra;
  }

  /// O desenho cobre a folha inteira e some perto do alto da tela, por trás
  /// dos botões.
  Decoration _papel(
    Cores c,
    MediaQueryData m, {
    bool cabeca = false,
    bool temCapa = false,
  }) {
    final passo = _pauta(context);
    final claro = c.surfaceCard.computeLuminance() > .5;
    return PapelDaNota(
      PintaPapel(
        _tema.fundo,
        c.textPrimary.withValues(alpha: _tema.fundo.forca(claro: claro)),
        passo: passo,
        // A linha passa logo abaixo da letra, e a coluna na margem do texto.
        inicio: Offset(
          Espacos.margem + _lados(m.size.width).left,
          passo * 6 / 7,
        ),
      ),
      alto: m.size.height,
      some: m.viewPadding.top + 88,
      cabeca: cabeca,
      acima: cabeca && !temCapa ? m.viewPadding.top + 78 : 0,
      forma: cabeca && temCapa ? Cantos.painel : null,
    );
  }

  void _tocouEmbaixo() {
    if (_foto != null) {
      setState(() => _foto = null);
      return;
    }
    final l = _linhas.last;
    // Já tem texto na última: tocar embaixo dela é querer a linha seguinte.
    if (l.bloco.temTexto && l.controle!.limpo.isEmpty) {
      l.controle!.selection = TextSelection.collapsed(
        offset: l.controle!.text.length,
      );
      l.foco.requestFocus();
    } else {
      setState(() => _poe(_linhas.length, Bloco(TipoBloco.texto)));
    }
  }

  Widget _topo(Cores c, bool sobre, bool cheia, bool rolou) {
    final fundo = sobre ? Paleta.neutral950.withValues(alpha: 0) : null;
    final cheia = ref.watch(notaCheiaProvider);
    final noGoogle = ref.watch(sincProvider).fase != FaseSinc.desligada;
    final guardada = noGoogle && ref.watch(notaNoDriveProvider(_id));
    Widget botao(
      IconData i,
      String nome,
      VoidCallback aoTocar, {
      Quatro forma = const Quatro.todos(Raios.lg),
      Color? cor,
      bool ativo = false,
      Key? chave,
    }) => Vidro(
      key: chave,
      se: sobre,
      forma: forma.forma(),
      child: BotaoIcone(
        i,
        rotulo: nome,
        fundo: ativo ? c.accentPrimary : fundo,
        cor: ativo
            ? c.accentOnPrimary
            : cor ?? (sobre ? Paleta.neutral0 : null),
        forma: forma,
        aoTocar: aoTocar,
      ),
    );
    final barra = MediaQuery.viewPaddingOf(context).top;
    return Stack(
      children: [
        // Os botões flutuam: o texto da nota passa por trás e some num fade,
        // igual ao da barra de baixo.
        Positioned.fill(
          child: IgnorePointer(
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: cheia && rolou ? 1 : 0),
              duration: Movimento.tempo(context, Tempos.reconhecer),
              builder: (_, v, _) => FaixaSuave(
                emCima: true,
                forca: v,
                fim: .95,
                cor: c.surfaceCard,
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(24, barra + 12, 24, 30),
          child: Row(
            children: [
              botao(
                _expande ? LucideIcons.x : LucideIcons.arrow_left,
                _expande ? 'Fechar nota' : 'Voltar',
                () => Navigator.maybePop(context),
              ),
              Expanded(
                child: AnimatedOpacity(
                  duration: Movimento.tempo(context, Tempos.reconhecer),
                  opacity: cheia ? 1 : 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        !noGoogle
                            ? LucideIcons.cloud_off
                            : guardada
                            ? LucideIcons.cloud_check
                            : LucideIcons.cloud_upload,
                        size: 15,
                        color: c.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          !noGoogle
                              ? 'Só neste aparelho'
                              : guardada
                              ? 'No seu Drive'
                              : 'Falta enviar',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Textos.apoioTexto.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              botao(
                LucideIcons.pin,
                _fixada ? 'Desafixar' : 'Fixar',
                () {
                  Vibra.selecao();
                  _muda(() => _fixada = !_fixada);
                },
                forma: const Quatro.lados(Raios.lg, Raios.sm),
                cor: !_fixada
                    ? null
                    : sobre
                    ? c.categoriaNota
                    : _tema.corDoIcone(c) ?? c.categoriaNota,
              ),
              const SizedBox(width: Espacos.grupo),
              botao(
                LucideIcons.ellipsis,
                'Mais opções',
                _mais,
                chave: _chaveMais,
                ativo: _menuAberto,
                forma: _menuAberto
                    ? const Quatro.todos(Raios.lg)
                    : Quatro.lados(Raios.sm, _expande ? Raios.sm : Raios.lg),
              ),
              if (_expande) ...[
                const SizedBox(width: Espacos.grupo),
                botao(
                  cheia ? LucideIcons.minimize_2 : LucideIcons.maximize_2,
                  cheia ? 'Voltar pro painel' : 'Abrir em tela inteira',
                  () => ref.read(notaCheiaProvider.notifier).usa(!cheia),
                  forma: const Quatro.lados(Raios.sm, Raios.lg),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String? get _nomeDaCategoria =>
      (ref.watch(categoriasProvider).value ?? const [])
          .where((c) => c.id == _categoria)
          .firstOrNull
          ?.nome;

  Widget _cabeca(Cores c, bool temCapa) => Padding(
    padding: EdgeInsets.fromLTRB(24, temCapa ? 14 : 0, 24, 10),
    child: Column(
      children: [
        // A alça é desenhada por cima, pra ficar sempre à vista.
        if (temCapa) const SizedBox(height: 23),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!temCapa)
              Toque(
                aoTocar: _trocaVisual,
                rotulo: _icone.isEmpty && _categoria.isEmpty
                    ? 'Pôr ícone ou capa'
                    : 'Trocar o ícone da nota',
                child: Padding(
                  padding: const EdgeInsets.only(top: 6, right: 12),
                  child: TrocaNoLugar(
                    alinha: Alignment.center,
                    child: _icone.isEmpty && _categoria.isEmpty
                        ? const LugarDoIcone(key: ValueKey('lugar'))
                        : IconeVivo(
                            key: ValueKey('$_icone/$_categoria'),
                            Duotone.values.asNameMap()[_icone] ??
                                iconeDaCategoria(ref, _categoria),
                            tamanho: 28,
                            entra: false,
                            cor: _tema.corDoIcone(c),
                          ),
                  ),
                ),
              ),
            Expanded(
              child: Entrada(
                controle: _titulo,
                foco: _focoTitulo,
                dica: 'Título',
                linhas: null,
                tipo: TextInputType.text,
                acao: TextInputAction.next,
                estilo: Textos.tituloNota.copyWith(color: c.textPrimary),
                aoMudar: (_) => _muda(),
                aoEnviar: (_) =>
                    (_linhas
                                .where(
                                  (l) =>
                                      l.bloco.temTexto &&
                                      l.bloco.tipo != TipoBloco.subtitulo,
                                )
                                .firstOrNull ??
                            _linhas.first)
                        .foco
                        .requestFocus(),
              ),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: EtiquetaCategoria(
            nome: _nomeDaCategoria,
            icone: iconeDaCategoria(ref, _categoria),
            nova: widget.id == null,
            corDoIcone: _tema.corDoIcone(c),
            cinza: _tema.apoioNaCaixa(c),
            ocupado: _ocupado,
            aoTocar: _trocaCategoria,
          ),
        ),
      ],
    ),
  );

  Future<void> _ajusta(LinhaNota l) async {
    final antiga = l.bloco.fotos.first;
    final nova = await ajustaFoto(context, antiga, Corte.livre);
    if (nova == null || !mounted) return;
    _muda(() => l.bloco.fotos = [nova, ...l.bloco.fotos.skip(1)]);
    await _salva();
    await _repo.apagaFotoSemUso(antiga);
  }

  Widget _corpo(Cores c) => SliverList.builder(
    itemCount: _linhas.length,
    findChildIndexCallback: (k) {
      final i = _linhas.indexWhere((l) => l.chave == k);
      return i < 0 ? null : i;
    },
    itemBuilder: (context, i) {
      final l = _linhas[i];
      final b = l.bloco;
      final so = _linhas.length == 1 && b.tipo == TipoBloco.texto;
      return Padding(
        key: l.chave,
        padding: EdgeInsets.symmetric(
          horizontal:
              b.temTexto || b.tipo == TipoBloco.fotos && b.tamanho == 'borda'
              ? 0
              : 24,
        ),
        child: NaPauta(
          passo: _pauta(context),
          embaixo: b.tipo == TipoBloco.titulo || b.tipo == TipoBloco.subtitulo,
          child: switch (b.tipo) {
            TipoBloco.fotos => BlocoDeFotos(
              l,
              escolhido: _foto == l,
              aoEscolher: () {
                FocusManager.instance.primaryFocus?.unfocus();
                Vibra.selecao();
                setState(() => _foto = _foto == l ? null : l);
              },
              aoVer: (n) => abreFotos(context, b.fotos, n),
              aoCortar: () => _ajusta(l),
              aoVirarCapa: () => _muda(() {
                _usa((icone: '', capa: b.fotos.first));
                if (b.fotos.length == 1) {
                  _tira(l);
                } else {
                  b.fotos = b.fotos.sublist(1);
                }
                if (_rolagem.hasClients) _rolagem.jumpTo(0);
              }),
              aoTirar: () => _muda(() => _tira(l)),
              aoRemover: (n) => _removeFoto(l, n),
              aoMudar: _muda,
            ),
            TipoBloco.divisor => BlocoDivisor(
              aoTirar: () => _muda(() => _tira(l)),
            ),
            // O vão entre as linhas e a margem também são da linha.
            _ => GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: () {
                l.controle!.selection = TextSelection.collapsed(
                  offset: l.controle!.text.length,
                );
                l.foco.requestFocus();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: BlocoDeTexto(
                  l,
                  aoMudar: () => _digitou(l),
                  aoMarcar: () {
                    Vibra.selecao();
                    _muda(() => b.feito = !b.feito);
                  },
                  menu: _menu,
                  dica: so && l.controle!.limpo.isEmpty
                      ? 'Escreva aqui…'
                      : null,
                  aoTirar: () => _apagaItem(l),
                ),
              ),
            ),
          },
        ),
      );
    },
  );

  /// Lembretes desta nota, no fim do texto.
  Widget _ligados(Cores c) {
    final feitos = ref.watch(mapaFeitosProvider);
    final agora = ref.watch(agoraProvider).value ?? DateTime.now();
    final l = [
      for (final x in ref.watch(lembretesProvider).value ?? const <Lembrete>[])
        if (x.notaId == _id)
          if (proximaVez(x, feitos, agora) case final q?) (x, q),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    return Aparece(
      se: l.isNotEmpty,
      vao: 20,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          spacing: 8,
          children: [
            for (final (x, q) in l)
              Bloquinho(
                icone: IconeDuotone(
                  x.desenho,
                  tamanho: 32,
                  cor: _tema.corDoIcone(c),
                ),
                titulo: x.titulo,
                cinza: _tema.apoioNaCaixa(c),
                apoio: '${maiuscula(diaFalado(q, agora))} às ${horaDe(q)}',
                aoTocar: () =>
                    abreItem(context, ItemAgenda(lembrete: x, quando: q)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _rodape(Cores c, double teclado, double base) => Column(
    key: _chaveRodape,
    mainAxisSize: MainAxisSize.min,
    children: [
      // O fade fica todo acima da barra: atrás dela é liso.
      IgnorePointer(
        child: SizedBox(
          height: 36,
          child: FaixaSuave(emCima: false, forca: 1, cor: c.surfaceCard),
        ),
      ),
      Container(
        width: double.infinity,
        color: c.surfaceCard,
        padding: EdgeInsets.fromLTRB(
          24,
          4,
          24,
          (teclado > 0 ? teclado : base) + 12,
        ),
        child: ValueListenableBuilder(
          valueListenable: _barra,
          builder: (context, _, _) {
            final k = _atual?.controle;
            final link = k?.linkNoCursor;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Aparece(
                  se: link != null && _atual!.foco.hasFocus,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Pilula(
                      icone: LucideIcons.external_link,
                      texto: 'Abrir link',
                      tom: TomBotao.primario,
                      aoTocar: () => Nativo.abreLink(link!),
                    ),
                  ),
                ),
                AnimatedSize(
                  duration: Movimento.tempo(context, Tempos.troca),
                  curve: Curvas.entra,
                  alignment: Alignment.bottomLeft,
                  child: AnimatedSwitcher(
                    duration: Movimento.tempo(context, Tempos.troca),
                    switchInCurve: Curvas.entra,
                    switchOutCurve: const Interval(.4, 1, curve: Curvas.sai),
                    // Largura cheia, senão a que abre espreme a que sai.
                    layoutBuilder: (atual, antes) => SizedBox(
                      width: double.infinity,
                      child: Stack(
                        alignment: Alignment.bottomLeft,
                        children: [
                          for (final a in semRepetir(antes, atual))
                            Positioned(left: 0, right: 0, bottom: 0, child: a),
                          ?atual,
                        ],
                      ),
                    ),
                    transitionBuilder: (f, a) => FadeTransition(
                      opacity: a,
                      child: SlideTransition(
                        position: a.drive(
                          Tween(begin: const Offset(0, .25), end: Offset.zero),
                        ),
                        child: f,
                      ),
                    ),
                    child: _foto != null
                        ? _tamanhoDaFoto(c)
                        : _emPe
                        ? Align(
                            key: const ValueKey('lembrar'),
                            alignment: Alignment.bottomRight,
                            heightFactor: 1,
                            child: _meLembrar(c),
                          )
                        : BarraQueAbre(
                            key: const ValueKey('barra'),
                            fechada: _compacta(c, k),
                            formatos: _formatando && k != null
                                ? _formatos(c, k)
                                : null,
                            negrito: k?.tem(Estilo.negrito) ?? false,
                            aoFechar: _fechaFormatos,
                          ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ],
  );

  /// Só no painel da direita dá pra crescer até a janela.
  bool get _expande =>
      _emPe && RotaDeixa.de(context)?.chegada == Chegada.aoLado;

  /// A barra em pé, no meio da altura, e o botão que troca ela de lado.
  Widget _ferramentas(Cores c, MediaQueryData m, double teclado) {
    final direita =
        ref.watch(ajustesProvider).value?.ferramentasNaDireita ?? false;
    return AnimatedPositionedDirectional(
      duration: Movimento.tempo(context, Tempos.passo),
      curve: Curvas.entra,
      top: m.viewPadding.top + 78,
      bottom: teclado + 84,
      start: direita ? max(0, m.size.width - 62) : 16,
      width: 46,
      child: ValueListenableBuilder(
        valueListenable: _barra,
        builder: (context, _, _) {
          final k = _atual?.controle;
          return BarraEmPe(
            fundo: c.surfaceContainerHigh,
            formatos: _formatando && k != null
                ? (partes: partesDeFormato, ativo: _comFormato, usa: _formata)
                : null,
            negrito: k?.tem(Estilo.negrito) ?? false,
            aoFormatar: _abreFormatos,
            aoFechar: _fechaFormatos,
            aoInserir: _insere,
            aoFoto: _colocaFoto,
            naDireita: direita,
            aoTrocarDeLado: () =>
                _repo.ajusta({'ferramentas': direita ? 'esquerda' : 'direita'}),
          );
        },
      ),
    );
  }

  void _abreFormatos() {
    final k = _atual?.controle;
    if (k == null) {
      _linhas.last.foco.requestFocus();
      // Em pé, os formatos abrem já no primeiro toque.
      if (_emPe) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _atual?.controle != null) {
            setState(() => _formatando = true);
          }
        });
      }
      return;
    }
    if (!_atual!.foco.hasFocus) _atual!.foco.requestFocus();
    setState(() => _formatando = true);
    _estilo(Estilo.negrito);
  }

  Widget _compacta(Cores c, ControleBloco? k) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      SizedBox(
        width: 142,
        child: GrupoConectado<int>(
          altura: 46,
          fundo: c.surfaceContainerHigh,
          partes: [
            Parte(
              0,
              rotulo: 'Formatar',
              desenho: (x) => IconeNegrito(cor: x),
            ),
            const Parte(
              1,
              rotulo: 'Inserir bloco',
              icone: LucideIcons.list_plus,
            ),
            const Parte(2, rotulo: 'Adicionar foto', icone: LucideIcons.image),
          ],
          ativo: (v) => v == 0 && (k?.tem(Estilo.negrito) ?? false),
          aoEscolher: (v) {
            switch (v) {
              case 0:
                _abreFormatos();
              case 1:
                _insere();
              case 2:
                _colocaFoto();
            }
          },
        ),
      ),
      const SizedBox(width: 12),
      Flexible(child: _meLembrar(c)),
    ],
  );

  Widget _formatos(Cores c, ControleBloco k) => GrupoConectado<String>(
    altura: 48,
    fundo: c.surfaceContainerHigh,
    partes: partesDeFormato,
    ativo: _comFormato,
    aoEscolher: _formata,
  );

  static const _tiposDeFormato = {
    'h1': TipoBloco.titulo,
    'lista': TipoBloco.lista,
    'check': TipoBloco.check,
    'citacao': TipoBloco.citacao,
  };
  static const _estilosDeFormato = {
    'b': Estilo.negrito,
    'i': Estilo.italico,
    'u': Estilo.sublinhado,
    's': Estilo.riscado,
  };

  bool _comFormato(String v) {
    final k = _atual?.controle;
    if (k == null) return false;
    final e = _estilosDeFormato[v];
    return e != null ? k.tem(e) : k.bloco.tipo == _tiposDeFormato[v];
  }

  void _formata(String v) {
    final e = _estilosDeFormato[v];
    e != null ? _estilo(e) : _tipo(_tiposDeFormato[v]!);
  }

  void _fechaFormatos() => setState(() => _formatando = false);

  Widget _tamanhoDaFoto(Cores c) {
    final b = _foto!.bloco;
    return Column(
      key: const ValueKey('foto'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tamanho',
          style: Textos.apoioTexto.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: 8),
        GrupoConectado<String>(
          partes: const [
            Parte('pequena', texto: 'Pequena'),
            Parte('normal', texto: 'Normal'),
            Parte('borda', texto: 'Borda a borda'),
          ],
          fonte: 14,
          fundo: c.surfaceContainerHigh,
          ativo: (v) => v == b.tamanho,
          aoEscolher: (v) => _muda(() => b.tamanho = v),
        ),
      ],
    );
  }

  /// Muda conforme o texto: sem dia, com dia achado e já marcado.
  Widget _meLembrar(Cores c) {
    final agora = DateTime.now();
    final feitos = ref.watch(mapaFeitosProvider);
    final achado = _achado;
    (Lembrete, DateTime)? ligado;
    if (achado == null) {
      for (final x
          in ref.watch(lembretesProvider).value ?? const <Lembrete>[]) {
        if (x.notaId != _id) continue;
        final q = proximaVez(x, feitos, agora);
        if (q != null && (ligado == null || q.isBefore(ligado.$2))) {
          ligado = (x, q);
        }
      }
    }
    String dia(DateTime d) => maiuscula(diaFalado(d, agora));
    final r = achado == null ? null : Rascunho(frase: achado.frase);
    final tom = _tema.destaque(c);
    final (icone, texto, aoTocar) = r != null
        ? (
            LucideIcons.bell_plus,
            TextSpan(
              children: [
                TextSpan(
                  text: r.repetir.isEmpty ? dia(r.dia) : r.repetirNome,
                  style: TextStyle(color: tom.dia),
                ),
                const TextSpan(text: ', '),
                TextSpan(
                  text: horaCurta(r.hora),
                  style: TextStyle(color: tom.hora),
                ),
                const TextSpan(text: '?'),
              ],
            ),
            () => _aceita(achado!),
          )
        : ligado != null
        ? (
            LucideIcons.bell_ring,
            TextSpan(
              text:
                  '${dia(ligado.$2)}, ${horaCurta(ligado.$2.hour * 60 + ligado.$2.minute)}',
            ),
            () => abreItem(
              context,
              ItemAgenda(lembrete: ligado!.$1, quando: ligado.$2),
            ),
          )
        : (LucideIcons.bell_plus, const TextSpan(text: 'Me lembrar'), _escolhe);
    final cor = r != null ? tom.texto : c.textPrimary;
    return Toque(
      aoTocar: aoTocar,
      rotulo: r != null
          ? 'Me lembrar ${texto.toPlainText()}'
          : texto.toPlainText(),
      child: FormaViva(
        altura: 56,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        cor: r != null ? tom.fundo : c.surfaceContainerHigh,
        cantos: const Quatro.todos(Raios.xxl),
        child: AnimatedSize(
          duration: Movimento.tempo(context, Tempos.troca),
          curve: Curvas.entra,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icone, size: 20, color: cor),
              const SizedBox(width: 10),
              Flexible(
                child: Text.rich(
                  texto,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Textos.itemTitulo.copyWith(color: cor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
