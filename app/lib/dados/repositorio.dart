import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../base/frase/datas.dart';
import '../base/frase/repeticao.dart';
import '../base/icones/icone_do_texto.dart';
import '../base/icones/duotone.g.dart';
import '../nativo/nativo.dart';
import 'feriados.dart';
import 'banco.dart';
import 'bloco.dart';

export 'banco.dart' show Categoria, Lembrete, Nota, Feito;

final bancoProvider = Provider<Banco>((ref) {
  final b = Banco();
  ref.onDispose(b.close);
  return b;
});

final repoProvider = Provider((ref) => Repositorio(ref.watch(bancoProvider)));

final categoriasProvider = StreamProvider<List<Categoria>>((ref) {
  final b = ref.watch(bancoProvider);
  return (b.select(
    b.categorias,
  )..orderBy([(t) => OrderingTerm(expression: t.ordem)])).watch();
});
final lembretesProvider = StreamProvider<List<Lembrete>>((ref) {
  final b = ref.watch(bancoProvider);
  return b.select(b.lembretes).watch();
});
final feitosProvider = StreamProvider<List<Feito>>((ref) {
  final b = ref.watch(bancoProvider);
  return b.select(b.feitos).watch();
});
final notasProvider = StreamProvider<List<Nota>>((ref) {
  final b = ref.watch(bancoProvider);
  return (b.select(b.notas)..orderBy([
        (t) => OrderingTerm(expression: t.mudouEm, mode: OrderingMode.desc),
      ]))
      .watch();
});
final ajustesProvider = StreamProvider<Escolhas>((ref) {
  final b = ref.watch(bancoProvider);
  return b
      .select(b.ajustes)
      .watch()
      .map((l) => Escolhas({for (final a in l) a.chave: a.valor}));
});

/// Vira a cada minuto cheio.
final agoraProvider = StreamProvider<DateTime>((ref) async* {
  while (true) {
    final a = DateTime.now();
    yield a;
    await Future<void>.delayed(
      Duration(milliseconds: 60020 - (a.second * 1000 + a.millisecond)),
    );
  }
});

final eventosProvider = FutureProvider<List<EventoCelular>>((ref) async {
  final ligado = ref.watch(
    ajustesProvider.select((a) => a.value?.calendario ?? false),
  );
  final feriados = ref.watch(
    ajustesProvider.select((a) => a.value?.feriados ?? false),
  );
  final h = soDia(DateTime.now());
  return [
    if (feriados)
      for (var a = h.year - 1; a <= h.year + 5; a++) ...feriadosDoAno(a),
    if (ligado && await Nativo.tem('calendario'))
      ...semRepetidos(
        await Nativo.eventos(maisDias(h, -60), maisDias(h, 370)),
        doApp: feriados,
      ),
  ];
});

/// Escolhas da pessoa, com o valor de quem nunca mexeu.
class Escolhas {
  const Escolhas(this._m);
  final Map<String, String> _m;

  bool get comecou => _m['comecou'] == 'sim';
  String get nome => _m['nome'] ?? '';

  /// Arquivo da foto. Vazio usa o desenho padrão.
  String get foto => _m['foto'] ?? '';
  bool get abreEmNotas => _m['abreEm'] == 'notas';

  /// claro, escuro ou sistema
  String get tema => _m['tema'] ?? 'sistema';
  bool get avisos => (_m['avisos'] ?? 'nao') == 'sim';
  bool get resumo => (_m['resumo'] ?? 'nao') == 'sim';
  int get resumoHora => int.parse(_m['resumoHora'] ?? '540');

  /// Dias da semana, domingo é 0.
  Set<int> get resumoDias => {
    for (final d in (_m['resumoDias'] ?? '1,2,3,4,5').split(','))
      if (d.isNotEmpty) int.parse(d),
  };
  bool get resumoLembretes => (_m['resumoLembretes'] ?? 'sim') == 'sim';
  bool get resumoAtrasados => (_m['resumoAtrasados'] ?? 'sim') == 'sim';
  bool get resumoNotas => (_m['resumoNotas'] ?? 'nao') == 'sim';
  bool get calendario => _m['calendario'] == 'sim';

  /// Feriados e datas do Brasil. Já vem ligado.
  bool get feriados => (_m['feriados'] ?? 'sim') == 'sim';
  bool get conviteVisto => _m['conviteVisto'] == 'sim';

  /// Última versão em que a pessoa viu ou dispensou as Novidades.
  String get novidades => _m['novidades'] ?? '';
}

/// Uma linha da agenda: a vez de um lembrete ou um compromisso do celular.
class ItemAgenda {
  const ItemAgenda({
    this.lembrete,
    this.evento,
    required this.quando,
    this.feito = false,
  });
  final Lembrete? lembrete;
  final EventoCelular? evento;
  final DateTime quando;
  final bool feito;

  String get titulo => lembrete?.titulo ?? evento!.titulo;
  bool get diaInteiro => evento?.diaInteiro ?? false;
  bool get feriado => evento?.feriado ?? false;
  Duotone get desenho => lembrete?.desenho ?? evento?.icone ?? Duotone.agenda;
  String get chave =>
      '${lembrete?.id ?? 'e${evento!.id}'}@${quando.millisecondsSinceEpoch}';
  List<String> get fotos => lembrete == null || lembrete!.fotos.isEmpty
      ? const []
      : lembrete!.fotos.split('\n');
  bool atrasado(DateTime agora) =>
      lembrete != null && !feito && quando.isBefore(agora);
}

/// Junta lembretes e feitos num dia. Fora do Riverpod pra poder testar.
List<ItemAgenda> montaDia(
  DateTime dia,
  List<Lembrete> lembretes,
  Map<String, bool> feitos,
  List<EventoCelular> eventos,
) {
  final l = <ItemAgenda>[];
  for (final x in lembretes) {
    for (final m in Repeticao.noDia(x.repetir, leDia(x.dia), x.hora, dia)) {
      final q = DateTime(dia.year, dia.month, dia.day, m ~/ 60, m % 60);
      final pulado = feitos[chaveFeito(x.id, q)];
      if (pulado == true) continue;
      l.add(ItemAgenda(lembrete: x, quando: q, feito: pulado != null));
    }
  }
  final fim = maisDias(dia, 1);
  for (final e in eventos) {
    if (e.inicio.isBefore(fim) &&
        (e.fim.isAfter(dia) || e.inicio.isAtSameMomentAs(dia))) {
      l.add(
        ItemAgenda(evento: e, quando: e.inicio.isBefore(dia) ? dia : e.inicio),
      );
    }
  }
  l.sort((a, b) {
    if (a.diaInteiro != b.diaInteiro) return a.diaInteiro ? -1 : 1;
    final q = a.quando.compareTo(b.quando);
    return q != 0 ? q : a.titulo.compareTo(b.titulo);
  });
  return l;
}

String chaveFeito(String id, DateTime q) =>
    '$id@${q.millisecondsSinceEpoch ~/ 1000}';

/// A próxima vez em aberto. Sem repetição, pode já ter passado.
DateTime? proximaVez(Lembrete l, Map<String, bool> feitos, DateTime agora) {
  final comeco = leDia(l.dia);
  if (l.repetir.isEmpty) {
    final q = comeco.add(Duration(minutes: l.hora));
    return feitos.containsKey(chaveFeito(l.id, q)) ? null : q;
  }
  var d = soDia(agora).isAfter(comeco) ? soDia(agora) : comeco;
  for (var i = 0; i < 400; i++, d = maisDias(d, 1)) {
    for (final m in Repeticao.noDia(l.repetir, comeco, l.hora, d)) {
      final q = DateTime(d.year, d.month, d.day, m ~/ 60, m % 60);
      if (q.isAfter(agora) && !feitos.containsKey(chaveFeito(l.id, q))) {
        return q;
      }
    }
  }
  return null;
}

final mapaFeitosProvider = Provider<Map<String, bool>>(
  (ref) => {
    for (final f in ref.watch(feitosProvider).value ?? const <Feito>[])
      chaveFeito(f.lembreteId, f.quando): f.pulado,
  },
);

final agendaProvider = Provider.family<List<ItemAgenda>, DateTime>(
  (ref, dia) => montaDia(
    dia,
    ref.watch(lembretesProvider).value ?? const [],
    ref.watch(mapaFeitosProvider),
    ref.watch(eventosProvider).value ?? const [],
  ),
);

/// Atrasados dos últimos 7 dias, do mais recente pro mais antigo.
/// Quem repete só conta no dia de hoje.
final atrasadosProvider = Provider<List<ItemAgenda>>((ref) {
  final agora = ref.watch(agoraProvider).value ?? DateTime.now();
  final hoje = soDia(agora);
  return [
    for (var i = 0; i < 8; i++)
      for (final x in ref.watch(agendaProvider(maisDias(hoje, -i))).reversed)
        if (x.atrasado(agora) && (i == 0 || x.lembrete!.repetir.isEmpty)) x,
  ];
});

/// As fotos moram na pasta do app. O banco guarda só o nome do arquivo.
abstract final class Fotos {
  static String _pasta = '';

  static Future<void> prepara() async {
    final d = Directory(
      p.join((await getApplicationDocumentsDirectory()).path, 'fotos'),
    );
    await d.create(recursive: true);
    _pasta = d.path;
  }

  static File arquivo(String nome) => File(p.join(_pasta, nome));

  static Future<String> guardaBytes(
    List<int> bytes, [
    String ext = '.jpg',
  ]) async {
    final nome = '${novoId()}$ext';
    await arquivo(nome).writeAsBytes(bytes);
    return nome;
  }

  static Future<String> guarda(String caminho) async {
    final ext = p.extension(caminho).toLowerCase();
    final nome = '${novoId()}${ext.isEmpty ? '.jpg' : ext}';
    await File(caminho).copy(arquivo(nome).path);
    return nome;
  }

  static Future<void> apaga(String nome) async {
    final a = arquivo(nome);
    if (nome.isNotEmpty && await a.exists()) await a.delete();
  }
}

final _sorte = Random();
String novoId() =>
    DateTime.now().microsecondsSinceEpoch.toRadixString(36) +
    _sorte.nextInt(1296).toRadixString(36).padLeft(2, '0');

class Repositorio {
  Repositorio(this.b);
  final Banco b;

  // Lembretes
  Future<void> salvaLembrete(Lembrete l) =>
      b.into(b.lembretes).insertOnConflictUpdate(l);

  Future<void> conclui(Lembrete l, DateTime quando, {bool pulado = false}) => b
      .into(b.feitos)
      .insertOnConflictUpdate(
        Feito(lembreteId: l.id, quando: quando, pulado: pulado),
      );

  Future<void> desfaz(Lembrete l, DateTime quando) => (b.delete(
    b.feitos,
  )..where((t) => t.lembreteId.equals(l.id) & t.quando.equals(quando))).go();

  Future<Lembrete?> lembrete(String id) =>
      (b.select(b.lembretes)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> excluiLembrete(String id) => b.transaction(() async {
    await (b.delete(b.lembretes)..where((t) => t.id.equals(id))).go();
  });

  /// Muda só esta vez. Em quem repete, a vez original some e nasce uma avulsa.
  Future<Lembrete> remarca(Lembrete l, DateTime quando, DateTime novo) async {
    final m = novo.hour * 60 + novo.minute;
    if (l.repetir.isEmpty) {
      final x = l.copyWith(
        dia: chaveDia(novo),
        hora: m,
        mudouEm: DateTime.now(),
      );
      await salvaLembrete(x);
      return x;
    }
    final x = l.copyWith(
      id: novoId(),
      dia: chaveDia(novo),
      hora: m,
      repetir: '',
      mudouEm: DateTime.now(),
    );
    await b.transaction(() async {
      await conclui(l, quando, pulado: true);
      await salvaLembrete(x);
    });
    return x;
  }

  // Notas
  Future<void> salvaNota(Nota n) => b.into(b.notas).insertOnConflictUpdate(n);

  Future<Nota?> nota(String id) =>
      (b.select(b.notas)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> excluiNota(String id) => b.transaction(() async {
    await (b.update(b.lembretes)..where((t) => t.notaId.equals(id))).write(
      const LembretesCompanion(notaId: Value(null)),
    );
    await (b.delete(b.notas)..where((t) => t.id.equals(id))).go();
  });

  /// Volta atrás de [excluiNota], com os lembretes que apontavam pra ela.
  Future<void> restauraNota(Nota n, List<String> lembretes) =>
      b.transaction(() async {
        await salvaNota(n);
        await (b.update(b.lembretes)..where((t) => t.id.isIn(lembretes))).write(
          LembretesCompanion(notaId: Value(n.id)),
        );
      });

  Future<void> fixa(Nota n, bool sim) => (b.update(
    b.notas,
  )..where((t) => t.id.equals(n.id))).write(NotasCompanion(fixada: Value(sim)));

  /// Apaga o arquivo da foto só se nada guardado ainda aponta pra ele.
  Future<void> apagaFotoSemUso(String foto) async {
    if (foto.isEmpty) return;
    final nota =
        await (b.select(b.notas)
              ..where((t) => t.capa.equals(foto) | t.corpo.contains(foto))
              ..limit(1))
            .get();
    final lembrete =
        await (b.select(b.lembretes)
              ..where((t) => t.fotos.contains(foto))
              ..limit(1))
            .get();
    final perfil =
        await (b.select(b.ajustes)
              ..where((t) => t.valor.equals(foto))
              ..limit(1))
            .get();
    if (nota.isEmpty && lembrete.isEmpty && perfil.isEmpty) {
      await Fotos.apaga(foto);
    }
  }

  // Categorias
  Future<void> salvaCategoria(Categoria c) =>
      b.into(b.categorias).insertOnConflictUpdate(c);

  Future<void> ordenaCategorias(List<Categoria> l) => b.batch((x) {
    for (final (i, c) in l.indexed) {
      x.update(
        b.categorias,
        CategoriasCompanion(ordem: Value(i)),
        where: (t) => t.id.equals(c.id),
      );
    }
  });

  /// O que estava nela passa pra [destino].
  Future<void> excluiCategoria(String id, String destino) =>
      b.transaction(() async {
        await (b.update(b.notas)..where((t) => t.categoria.equals(id))).write(
          NotasCompanion(categoria: Value(destino)),
        );
        await (b.delete(b.categorias)..where((t) => t.id.equals(id))).go();
      });

  // Ajustes
  Future<void> ajusta(Map<String, String> m) => b.batch((x) {
    x.insertAllOnConflictUpdate(b.ajustes, [
      for (final e in m.entries) Ajuste(chave: e.key, valor: e.value),
    ]);
  });

  /// Conclusões e adiamentos feitos no aviso ou no widget.
  Future<void> aplicaPendentes(List<dynamic> l) async {
    // Adiar quem repete cria um avulso. O que vier depois é com ele.
    final trocou = <String, String>{};
    for (final e in l) {
      final x = await lembrete(
        trocou['${e['id']}@${e['quando']}'] ?? e['id'] as String,
      );
      if (x == null) continue;
      final q = DateTime.fromMillisecondsSinceEpoch(e['quando'] as int);
      switch (e['acao']) {
        case 'concluir':
          await conclui(x, q);
        case 'desfazer':
          await desfaz(x, q);
        case 'adiar':
          final novo = await remarca(
            x,
            q,
            DateTime.fromMillisecondsSinceEpoch(e['novo'] as int),
          );
          trocou['${e['id']}@${e['novo']}'] = novo.id;
      }
    }
  }
}

extension LembreteUtil on Lembrete {
  Duotone get desenho =>
      Duotone.values.asNameMap()[icone] ?? iconePeloTexto(titulo);
}

extension NotaUtil on Nota {
  List<Bloco> get blocos => Bloco.le(corpo);

  /// O ícone que a pessoa escolheu, se escolheu.
  Duotone? get desenho => Duotone.values.asNameMap()[icone];
}
