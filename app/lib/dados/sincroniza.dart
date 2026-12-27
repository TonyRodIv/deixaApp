import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../base/movimento.dart';
import 'banco.dart';
import 'bloco.dart';
import 'drive.dart';
import 'exemplo.dart';
import '../nativo/nativo.dart';
import 'nuvem.dart';
import 'repositorio.dart';

/// Notas abertas na tela. O texto delas não é trocado por baixo: a tela
/// gravaria por cima do que chegou.
abstract final class NotasAbertas {
  static final ids = <String>{};
  static void Function()? aoFechar;

  static void fecha(String id) {
    ids.remove(id);
    aoFechar?.call();
  }
}

String marcaDe(List<int> bytes) => md5.convert(bytes).toString();

/// Deixa o celular e o Drive iguais, uma passada por vez.
///
/// Pra cada arquivo existe uma linha em `sincronias` com a marca dele nos dois
/// lados na última vez. É comparando com ela que se sabe quem mudou e o que
/// foi apagado. As regras estão em docs/drive.md.
class Sincronizador {
  Sincronizador(this.repo, this.nuvem, {this.fotos = true});
  final Repositorio repo;
  final Nuvem nuvem;

  /// Na economia de bateria as fotos esperam.
  final bool fotos;

  Banco get _b => repo.b;

  /// Fica falso quando a conta vai sair ou tudo vai ser apagado: a passada
  /// para antes do próximo arquivo.
  bool segue = true;

  /// Ficou pra próxima: a nota estava aberta ou mudou no meio.
  bool sobrou = false;

  /// Quantos arquivos são de um Deixa mais novo que este.
  int deOutraVersao = 0;

  /// Vai mudar de nome só se o formato mudar inteiro.
  static const marca = 'marca.json';
  static const categorias = 'categorias.json';

  static bool _documento(String n) =>
      n == categorias || n.startsWith('notas/') || n.startsWith('lembretes/');
  static String _id(String n) =>
      n.substring(n.indexOf('/') + 1, n.length - '.json'.length);

  Future<void> roda() async {
    final la = {for (final f in await nuvem.lista()) f.nome: f.marca};
    await _confereMarca(la);
    final base = {
      for (final s in await _b.select(_b.sincronias).get()) s.nome: s,
    };
    // As fotos sobem antes: a nota nunca chega no outro aparelho sem elas.
    if (fotos) await _sobeFotos(la);
    final daqui = await _daqui();
    final nomes = {
      ...daqui.keys,
      ...la.keys.where(_documento),
      ...base.keys.where(_documento),
    }.toList();
    await _aosPoucos(nomes, (n) => _um(n, daqui[n], la[n], base[n]));
    await _desceFotos(la);
  }

  /// De quatro em quatro: rápido, sem passar do limite do Google.
  Future<void> _aosPoucos(
    List<String> l,
    Future<void> Function(String) faz,
  ) async {
    for (var i = 0; i < l.length; i += 4) {
      if (!segue) throw const FalhaNoDrive(MotivoDrive.recusou, 'Parou');
      await Future.wait(l.skip(i).take(4).map(faz));
    }
  }

  /// A marca diz se a pasta ainda é a mesma da última vez. Se ela foi limpa,
  /// ou a conta é outra, junta tudo de novo em vez de achar que apagaram.
  Future<void> _confereMarca(Map<String, String> la) async {
    final antes = await _linha(marca);
    final r = la[marca];
    if (r != null && antes?.dela == r) return;
    await _b.delete(_b.sincronias).go();
    if (r != null) return _anota(marca, '', r);
    final nova = utf8.encode(jsonEncode({'versao': 1, 'pasta': novoId()}));
    await nuvem.envia(marca, nova);
    await _anota(marca, '', marcaDe(nova));
  }

  Future<Sincronia?> _linha(String nome) => (_b.select(
    _b.sincronias,
  )..where((t) => t.nome.equals(nome))).getSingleOrNull();

  Future<void> _anota(
    String nome,
    String daqui,
    String dela, [
    String conflito = '',
  ]) => _b
      .into(_b.sincronias)
      .insertOnConflictUpdate(
        Sincronia(nome: nome, daqui: daqui, dela: dela, conflito: conflito),
      );

  Future<void> _esquece(String nome) =>
      (_b.delete(_b.sincronias)..where((t) => t.nome.equals(nome))).go();

  // O que está no celular

  Future<Map<String, Uint8List>> _daqui() async {
    final feitos = <String, List<Feito>>{};
    for (final f in await _b.select(_b.feitos).get()) {
      (feitos[f.lembreteId] ??= []).add(f);
    }
    return {
      categorias: await _asCategorias(),
      for (final n in await _b.select(_b.notas).get())
        Pacote.daNota(n.id): Pacote.nota(n),
      for (final l in await _b.select(_b.lembretes).get())
        Pacote.doLembrete(l.id): Pacote.lembrete(l, feitos[l.id] ?? const []),
    };
  }

  Future<Uint8List?> _agora(String nome) async {
    if (nome == categorias) return _asCategorias();
    final id = _id(nome);
    if (nome.startsWith('notas/')) {
      final n = await repo.nota(id);
      return n == null ? null : Pacote.nota(n);
    }
    final l = await repo.lembrete(id);
    return l == null ? null : Pacote.lembrete(l, await _feitos(id));
  }

  Future<List<Feito>> _feitos(String id) =>
      (_b.select(_b.feitos)..where((t) => t.lembreteId.equals(id))).get();

  Future<Uint8List> _asCategorias() async => Pacote.categorias(
    await (_b.select(
      _b.categorias,
    )..orderBy([(t) => OrderingTerm(expression: t.ordem)])).get(),
  );

  // Um arquivo

  Future<void> _um(
    String nome,
    Uint8List? bytes,
    String? r,
    Sincronia? base,
  ) async {
    try {
      await _decide(nome, bytes, r, base);
    } on FormatException {
      // De um app mais novo: fica como está dos dois lados.
      deOutraVersao++;
    } on TypeError {
      // Mesmo caso, quando muda um campo e não o número da versão.
      deOutraVersao++;
    }
  }

  Future<void> _decide(
    String nome,
    Uint8List? bytes,
    String? r,
    Sincronia? base,
  ) async {
    final l = bytes == null ? null : marcaDe(bytes);
    if (base != null && base.conflito.isNotEmpty) {
      if (r == null) return _sobe(nome, bytes);
      if (l == null) return _desce(nome, l);
      // A outra versão mudou de novo: a escolha passa a ser com a nova.
      if (r != base.dela) await _separa(nome, base.daqui);
      return;
    }
    if (base == null) {
      if (r == null) return _sobe(nome, bytes);
      if (l == null) return _desce(nome, l);
      if (l == r) return _anota(nome, l, r);
      return _junta(nome, bytes!, base);
    }
    final aqui = l != base.daqui, lah = r != base.dela;
    if (!aqui && !lah) return;
    if (l == null && r == null) return _esquece(nome);
    if (!lah) {
      return l == null ? _apagaDela(nome) : _sobe(nome, bytes);
    }
    if (!aqui) {
      return r == null ? _apagaDaqui(nome, l!) : _desce(nome, l);
    }
    // Apagada de um lado e editada do outro: fica a editada.
    if (r == null) return _sobe(nome, bytes);
    if (l == null) return _desce(nome, l);
    return _junta(nome, bytes!, base);
  }

  Future<void> _sobe(String nome, Uint8List? bytes) async {
    if (bytes == null) return _esquece(nome);
    await nuvem.envia(nome, bytes);
    final m = marcaDe(bytes);
    await _anota(nome, m, m);
  }

  Future<void> _apagaDela(String nome) async {
    await nuvem.apaga(nome);
    await _esquece(nome);
  }

  bool _aberta(String nome) =>
      nome.startsWith('notas/') && NotasAbertas.ids.contains(_id(nome));

  /// Só grava se o celular ainda está como estava quando a passada começou.
  Future<bool> _seIgual(
    String nome,
    String? l,
    Future<void> Function() f,
  ) async {
    final foi = await _b.transaction(() async {
      if (_aberta(nome)) return false;
      final agora = await _agora(nome);
      if ((agora == null ? null : marcaDe(agora)) != l) return false;
      await f();
      return true;
    });
    if (!foi) sobrou = true;
    return foi;
  }

  Future<void> _desce(String nome, String? l) async {
    if (_aberta(nome)) {
      sobrou = true;
      return;
    }
    final bytes = await nuvem.baixa(nome);
    // Lê antes de mexer: arquivo estranho não apaga nada.
    final grava = _abre(nome, bytes);
    await _seIgual(nome, l, () async {
      await grava();
      await _anota(nome, marcaDe((await _agora(nome))!), marcaDe(bytes));
    });
  }

  Future<void> Function() _abre(String nome, Uint8List bytes) {
    if (nome == categorias) {
      final l = Pacote.abreCategorias(bytes);
      return () => _trocaCategorias(l);
    }
    if (nome.startsWith('notas/')) {
      final n = Pacote.abreNota(bytes);
      return () => repo.salvaNota(n);
    }
    final x = Pacote.abreLembrete(bytes);
    final f = Pacote.abreFeitos(bytes);
    return () => _gravaLembrete(x, f);
  }

  Future<void> _gravaLembrete(Lembrete x, List<Feito> f) async {
    await repo.salvaLembrete(x);
    await (_b.delete(_b.feitos)..where((t) => t.lembreteId.equals(x.id))).go();
    for (final i in f) {
      await _b.into(_b.feitos).insertOnConflictUpdate(i);
    }
  }

  Future<void> _trocaCategorias(List<Categoria> l) async {
    await _b.delete(_b.categorias).go();
    for (final (i, c) in l.indexed) {
      await repo.salvaCategoria(c.copyWith(ordem: i));
    }
  }

  Future<void> _apagaDaqui(String nome, String l) async {
    // Sem categoria nenhuma o app não anda: elas nunca são apagadas em bloco.
    if (nome == categorias) return _sobe(nome, await _asCategorias());
    final id = _id(nome);
    final daNota = nome.startsWith('notas/');
    final n = daNota ? await repo.nota(id) : null;
    final x = daNota ? null : await repo.lembrete(id);
    final foi = await _seIgual(nome, l, () async {
      if (daNota) {
        await repo.excluiNota(id);
      } else {
        await repo.excluiLembrete(id);
        await (_b.delete(
          _b.feitos,
        )..where((t) => t.lembreteId.equals(id))).go();
      }
      await _esquece(nome);
    });
    if (!foi) return;
    for (final f in [if (n != null) ...fotosDaNota(n), ...?x?.nomesDasFotos]) {
      await repo.apagaFotoSemUso(f);
    }
  }

  // Os dois mudaram

  Future<void> _junta(String nome, Uint8List meu, Sincronia? base) async {
    if (_aberta(nome)) {
      sobrou = true;
      return;
    }
    if (nome.startsWith('notas/')) return _juntaNota(nome, meu, base);
    final bytes = await nuvem.baixa(nome);
    final l = marcaDe(meu);
    var foi = false;
    if (nome == categorias) {
      final minhas = Pacote.abreCategorias(meu);
      final dela = Pacote.abreCategorias(bytes);
      // Quem acabou de instalar só tem as que vêm no app.
      final novas = base == null && _saoDoApp(minhas)
          ? dela
          : _une(base == null ? dela : minhas, base == null ? minhas : dela);
      foi = await _seIgual(nome, l, () => _trocaCategorias(novas));
    } else {
      final a = Pacote.abreLembrete(meu), z = Pacote.abreLembrete(bytes);
      // No lembrete vale o mais novo. O que foi concluído, em qualquer um,
      // continua concluído.
      final x = z.mudouEm.isAfter(a.mudouEm) ? z : a;
      final f = <int, Feito>{};
      for (final i in [
        ...Pacote.abreFeitos(bytes),
        ...Pacote.abreFeitos(meu),
      ]) {
        final k = i.quando.millisecondsSinceEpoch;
        f[k] = i.copyWith(pulado: i.pulado || (f[k]?.pulado ?? false));
      }
      foi = await _seIgual(nome, l, () => _gravaLembrete(x, [...f.values]));
    }
    if (foi) await _sobe(nome, await _agora(nome));
  }

  static bool _saoDoApp(List<Categoria> l) =>
      l.length == Banco.iniciais.length &&
      l.every((c) => Banco.iniciais.any((i) => i.$1 == c.id && i.$2 == c.nome));

  static List<Categoria> _une(List<Categoria> vale, List<Categoria> resto) {
    final tem = {for (final c in vale) c.id};
    return [
      ...vale,
      for (final c in resto)
        if (!tem.contains(c.id)) c,
    ];
  }

  Future<void> _juntaNota(String nome, Uint8List meu, Sincronia? base) async {
    final bytes = await nuvem.baixa(nome);
    final minha = Pacote.abreNota(meu), dela = Pacote.abreNota(bytes);
    if (!mesmoConteudo(minha, dela)) {
      return _guardaConflito(nome, bytes, base?.daqui ?? '');
    }
    // Mudou só a cor, a categoria ou o alfinete: não vale uma pergunta.
    if (dela.mudouEm.isAfter(minha.mudouEm)) {
      await _seIgual(nome, marcaDe(meu), () async {
        await repo.salvaNota(dela);
        await _anota(nome, marcaDe((await _agora(nome))!), marcaDe(bytes));
      });
    } else {
      await _sobe(nome, meu);
    }
  }

  Future<void> _separa(String nome, String daqui) async =>
      _guardaConflito(nome, await nuvem.baixa(nome), daqui);

  Future<void> _guardaConflito(
    String nome,
    Uint8List bytes,
    String daqui,
  ) async {
    Pacote.abreNota(bytes);
    await _anota(nome, daqui, marcaDe(bytes), utf8.decode(bytes));
  }

  // Fotos

  Future<Set<String>> _emUso() async => {
    for (final n in await _b.select(_b.notas).get()) ...fotosDaNota(n),
    for (final l in await _b.select(_b.lembretes).get()) ...l.nomesDasFotos,
    for (final s in await _b.select(_b.sincronias).get())
      if (s.conflito.isNotEmpty)
        ...fotosDaNota(Pacote.abreNota(utf8.encode(s.conflito))),
  }..remove('');

  Future<void> _sobeFotos(Map<String, String> la) async {
    final faltam = [
      for (final f in await _emUso())
        if (!la.containsKey(Pacote.daFoto(f)) && Fotos.tem(f)) f,
    ];
    await _aosPoucos(faltam, (f) async {
      final n = Pacote.daFoto(f);
      final bytes = await Fotos.arquivo(f).readAsBytes();
      await nuvem.envia(n, bytes);
      la[n] = marcaDe(bytes);
      await _anota(n, la[n]!, la[n]!);
    });
  }

  Future<void> _desceFotos(Map<String, String> la) async {
    final uso = await _emUso();
    if (fotos)
      await _aosPoucos(
        [
          for (final f in uso)
            if (la.containsKey(Pacote.daFoto(f)) && !Fotos.tem(f)) f,
        ],
        (f) async {
          final n = Pacote.daFoto(f);
          await Fotos.guardaComo(f, await nuvem.baixa(n));
          await _anota(n, la[n]!, la[n]!);
        },
      );
    // Só sai do Drive a foto que este celular já conhecia. Uma desconhecida
    // pode ser de uma nota que o outro aparelho ainda está mandando.
    final base = await _b.select(_b.sincronias).get();
    await _aosPoucos(
      [
        for (final s in base)
          if (s.nome.startsWith('fotos/') && !uso.contains(s.nome.substring(6)))
            s.nome,
      ],
      (n) async {
        if (la.containsKey(n)) await nuvem.apaga(n);
        await _esquece(n);
      },
    );
  }
}

Iterable<String> fotosDaNota(Nota n) => {
  if (n.capa.isNotEmpty) n.capa,
  ...Bloco.todasFotos(n.lidos),
};

extension FotosDoLembrete on Lembrete {
  List<String> get nomesDasFotos =>
      fotos.isEmpty ? const [] : fotos.split('\n');
}

/// O que a pessoa escreveu ou colocou na nota.
bool mesmoConteudo(Nota a, Nota b) =>
    a.titulo == b.titulo && a.corpo == b.corpo && a.capa == b.capa;

/// As duas versões de uma nota que mudou em dois aparelhos.
typedef Conflito = ({Nota minha, Nota outra});

final _sincroniasProvider = StreamProvider<List<Sincronia>>((ref) {
  final b = ref.watch(bancoProvider);
  return (b.select(b.sincronias)..where((t) => t.nome.like('notas/%'))).watch();
});

/// Pelo id da nota.
final conflitosProvider = Provider<Map<String, Conflito>>((ref) {
  final l = ref.watch(_sincroniasProvider).value ?? const <Sincronia>[];
  if (l.every((s) => s.conflito.isEmpty)) return const {};
  final notas = {
    for (final n in ref.watch(notasProvider).value ?? const <Nota>[]) n.id: n,
  };
  return {
    for (final s in l)
      if (s.conflito.isNotEmpty)
        if (notas[Sincronizador._id(s.nome)] case final n?)
          n.id: (minha: n, outra: Pacote.abreNota(utf8.encode(s.conflito))),
  };
});

/// A nota, do jeito que está agora, já foi pro Drive.
final notaNoDriveProvider = Provider.autoDispose.family<bool, String>((
  ref,
  id,
) {
  final s = (ref.watch(_sincroniasProvider).value ?? const <Sincronia>[])
      .where((s) => s.nome == Pacote.daNota(id))
      .firstOrNull;
  final n = (ref.watch(notasProvider).value ?? const <Nota>[])
      .where((n) => n.id == id)
      .firstOrNull;
  return s != null &&
      n != null &&
      s.conflito.isEmpty &&
      s.daqui == marcaDe(Pacote.nota(n));
});

/// Fica com uma das duas. A outra sai, e a escolhida vai pros dois lugares.
Future<void> resolveConflito(
  Repositorio repo,
  String id, {
  required bool minha,
}) async {
  final b = repo.b;
  final nome = Pacote.daNota(id);
  final antes = await repo.nota(id);
  final s = await (b.select(
    b.sincronias,
  )..where((t) => t.nome.equals(nome))).getSingleOrNull();
  if (s == null || s.conflito.isEmpty) return;
  final outra = Pacote.abreNota(utf8.encode(s.conflito));
  await b.transaction(() async {
    if (!minha) await repo.salvaNota(outra);
    final fica = await repo.nota(id);
    await b
        .into(b.sincronias)
        .insertOnConflictUpdate(
          s.copyWith(
            conflito: '',
            // Vazio conta como "mudou aqui", e a próxima passada envia.
            daqui: minha || fica == null ? '' : marcaDe(Pacote.nota(fica)),
          ),
        );
  });
  final perdeu = minha ? outra : antes;
  if (perdeu == null) return;
  for (final f in fotosDaNota(perdeu)) {
    await repo.apagaFotoSemUso(f);
  }
}

enum FaseSinc { desligada, parada, rodando, falhou }

class EstadoSinc {
  const EstadoSinc(
    this.fase, {
    this.falha,
    this.deOutraVersao = 0,
    this.falta = false,
    this.esperaWifi = false,
  });
  final FaseSinc fase;
  final MotivoDrive? falha;
  final int deOutraVersao;

  /// Mudou alguma coisa aqui que ainda não foi pro Drive.
  final bool falta;
  final bool esperaWifi;

  EstadoSinc comFalta() => EstadoSinc(
    fase,
    falha: falha,
    deOutraVersao: deOutraVersao,
    falta: true,
    esperaWifi: esperaWifi,
  );
}

final sincProvider = NotifierProvider<Sincronizando, EstadoSinc>(
  Sincronizando.new,
);

/// Decide a hora: ao abrir, ao sair, uns segundos depois de editar e quando a
/// pessoa pede. Na economia de bateria, editar não chama.
class Sincronizando extends Notifier<EstadoSinc> {
  static const espera = Duration(seconds: 8);

  Timer? _relogio;
  Future<void>? _indo;
  Sincronizador? _agora;
  bool _sujo = false, _viva = true, _preso = false;
  int _erros = 0;

  @override
  EstadoSinc build() {
    _relogio?.cancel();
    _erros = 0;
    _viva = true;
    final nuvem = ref.watch(nuvemProvider);
    final exemplo = ref.watch(exemploProvider) != null;
    if (!nuvem.conectada || exemplo) {
      return const EstadoSinc(FaseSinc.desligada);
    }
    final b = ref.watch(bancoRealProvider);
    final ouve = b
        .tableUpdates(
          TableUpdateQuery.onAllTables([
            b.notas,
            b.lembretes,
            b.feitos,
            b.categorias,
          ]),
        )
        .listen((_) => _editou());
    NotasAbertas.aoFechar = () {
      if (_sujo) _editou();
    };
    ref.onDispose(() {
      _viva = false;
      _agora?.segue = false;
      _relogio?.cancel();
      NotasAbertas.aoFechar = null;
      ouve.cancel();
    });
    return const EstadoSinc(FaseSinc.parada);
  }

  void _editou() {
    _sujo = true;
    if (!state.falta) state = state.comFalta();
    if (!Movimento.economia) _marca(espera);
  }

  void _marca(Duration d) {
    _relogio?.cancel();
    _relogio = Timer(d, sincroniza);
  }

  /// Saindo do app: só se ficou algo por enviar.
  Future<void> aoSair() async {
    if (_sujo) await sincroniza();
  }

  /// Uma por vez. Quem pediu espera a que está indo e roda de novo só se ela
  /// não tiver feito tudo.
  Future<void> sincroniza({bool pediu = false}) async {
    while (_indo != null) {
      if (!pediu) return _indo;
      await _indo;
    }
    if (_preso || !_viva) return;
    await (_indo = _passa(pediu).whenComplete(() => _indo = null));
  }

  /// Pra sair da conta ou apagar: para a que está indo e não deixa começar
  /// outra. Sem isso, ela veria o celular vazio e apagaria o Drive.
  Future<T> semSincronizar<T>(Future<T> Function() f) async {
    _preso = true;
    _relogio?.cancel();
    _agora?.segue = false;
    try {
      await _indo;
      return await f();
    } finally {
      _preso = false;
    }
  }

  Future<void> _passa(bool pediu) async {
    if (state.fase == FaseSinc.desligada) return;
    _relogio?.cancel();
    final nuvem = ref.read(nuvemProvider);
    final repo = Repositorio(ref.read(bancoRealProvider));
    final a = Escolhas({
      for (final x in await repo.b.select(repo.b.ajustes).get())
        x.chave: x.valor,
    });
    if (!_viva) return;
    if (!pediu) {
      if (!a.sincSozinho) return;
      if (a.sincSoWifi && !await Nativo.noWifi()) {
        if (_viva) {
          state = EstadoSinc(FaseSinc.parada, falta: _sujo, esperaWifi: true);
        }
        return;
      }
    }
    if (!_viva) return;
    _sujo = false;
    state = const EstadoSinc(FaseSinc.rodando);
    final s = _agora = Sincronizador(
      repo,
      nuvem,
      fotos: a.sincFotos && (pediu || !Movimento.economia),
    );
    try {
      await s.roda();
      if (!_viva) return;
      _erros = 0;
      if (s.sobrou) _sujo = true;
      await repo.ajusta({
        'sincronizou': '${DateTime.now().millisecondsSinceEpoch}',
        'avisoSinc': '',
      });
      if (!_viva) return;
      state = EstadoSinc(
        FaseSinc.parada,
        deOutraVersao: s.deOutraVersao,
        falta: _sujo,
      );
    } catch (e) {
      debugPrint('Sincronização: $e');
      if (!_viva) return;
      _sujo = true;
      final motivo = e is FalhaNoDrive ? e.motivo : MotivoDrive.recusou;
      state = EstadoSinc(FaseSinc.falhou, falha: motivo, falta: true);
      // Quem tentou na hora e não conseguiu já sabe: o aviso volta só daqui a
      // 12 horas.
      if (pediu || (a.sincronizou == null && a.avisoSinc == null)) {
        await repo.ajusta({
          'avisoSinc': '${DateTime.now().millisecondsSinceEpoch}',
        });
      }
      // Sem acesso, só entrando de novo. O resto tenta mais tarde.
      if (_viva && motivo != MotivoDrive.semAcesso && !Movimento.economia) {
        _erros++;
        _marca(Duration(minutes: _erros > 4 ? 15 : 1 << (_erros - 1)));
      }
    } finally {
      _agora = null;
    }
    if (_viva && !_preso && state.fase == FaseSinc.parada) {
      await guardaDono(repo, nuvem, a);
    }
  }
}

/// Já tentou nesta abertura. Tem conta sem foto, e não dá pra pedir sempre.
bool _pediuDono = false;

/// Nome e foto da conta, uma vez só. Se um deles faltou, tenta de novo na
/// próxima abertura. Sem eles, a tela mostra o e-mail.
Future<void> guardaDono(Repositorio repo, Nuvem nuvem, Escolhas a) async {
  if (nuvem is! DriveNuvem) return;
  if (a.contaNome.isNotEmpty && (a.contaFoto.isNotEmpty || _pediuDono)) return;
  _pediuDono = true;
  try {
    final (:nome, :foto) = await nuvem.quem();
    if (nome.isEmpty) return;
    await repo.ajusta({
      contaNome: nome,
      contaFoto: foto == null ? '' : await Fotos.guardaBytes(foto),
    });
  } catch (e) {
    debugPrint('Google: sem o nome da conta. $e');
  }
}

/// Há mais de 12 horas o app tenta sozinho e não consegue. Devolve desde
/// quando, ou nulo se está tudo certo.
({DateTime? desde, bool semAcesso})? semSincronizar(
  EstadoSinc s,
  Escolhas a,
  DateTime agora,
) {
  if (!a.sincSozinho || !(s.fase == FaseSinc.falhou || s.esperaWifi)) {
    return null;
  }
  final conta = [
    ?a.sincronizou,
    ?a.avisoSinc,
  ].fold<DateTime?>(null, (x, y) => x == null || y.isAfter(x) ? y : x);
  if (conta == null || agora.difference(conta).inHours < 12) return null;
  return (desde: a.sincronizou, semAcesso: s.falha == MotivoDrive.semAcesso);
}
