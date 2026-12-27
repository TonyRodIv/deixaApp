import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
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
import 'exemplo.dart';

export 'banco.dart' show Categoria, Lembrete, Nota, Feito, Sincronia;

/// O que está guardado no celular.
final bancoRealProvider = Provider<Banco>((ref) {
  final b = Banco();
  ref.onDispose(b.close);
  return b;
});

/// O que o app mostra. Só muda no [Exemplo].
final bancoProvider = Provider<Banco>(
  (ref) => ref.watch(exemploProvider) ?? ref.watch(bancoRealProvider),
);

/// Os dados de exemplo ficam até a pessoa sair deles.
Future<void> ligaExemplo(ProviderContainer c) async {
  final b = c.read(bancoRealProvider);
  await Repositorio(b).ajusta({'exemplo': 'sim'});
  final a = await b.select(b.ajustes).get();
  await c.read(exemploProvider.notifier).liga({
    for (final e in a) e.chave: e.valor,
  });
}

Future<void> desligaExemplo(ProviderContainer c) async {
  final b = c.read(bancoRealProvider);
  c.read(exemploProvider.notifier).desliga();
  await Repositorio(b).ajusta({'exemplo': 'nao'});
}

final repoProvider = Provider(
  (ref) => Repositorio(
    ref.watch(bancoProvider),
    exemplo: ref.watch(exemploProvider) != null,
    real: ref.watch(exemploProvider) == null
        ? null
        : ref.watch(bancoRealProvider),
  ),
);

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

/// Quanto do calendário do celular fica na mão: este mês, os dois seguintes e
/// o anterior. Do dia 25 em diante, o anterior sai.
({DateTime de, DateTime ate}) janelaDoCalendario(DateTime hoje) => (
  de: DateTime(hoje.year, hoje.month - (hoje.day >= 25 ? 0 : 1)),
  ate: DateTime(hoje.year, hoje.month + 3),
);

final eventosProvider = FutureProvider<List<EventoCelular>>((ref) async {
  final exemplo = ref.watch(exemploProvider) != null;
  final ligado = ref.watch(
    ajustesProvider.select((a) => a.value?.calendario ?? false),
  );
  final feriados = ref.watch(
    ajustesProvider.select((a) => a.value?.feriados ?? false),
  );
  final h = soDia(DateTime.now());
  final j = janelaDoCalendario(h);
  return [
    if (feriados)
      for (var a = h.year - 1; a <= h.year + 5; a++) ...feriadosDoAno(a),
    if (exemplo)
      ...eventosDoExemplo(ref.read(exemploProvider.notifier).desde)
    else if (ligado && await Nativo.tem('calendario'))
      ...semRepetidos(await Nativo.eventos(j.de, j.ate), doApp: feriados),
  ];
});

/// Um mês fora da janela, lido só quando a pessoa chega nele.
final eventosDoMesProvider = FutureProvider.autoDispose
    .family<List<EventoCelular>, DateTime>((ref, mes) async {
      if (ref.watch(exemploProvider) != null) return const [];
      final (ligado, feriados) = ref.watch(
        ajustesProvider.select(
          (a) => (a.value?.calendario ?? false, a.value?.feriados ?? false),
        ),
      );
      if (!ligado || !await Nativo.tem('calendario')) return const [];
      return semRepetidos(
        await Nativo.eventos(mes, DateTime(mes.year, mes.month + 1)),
        doApp: feriados,
      );
    });

/// Escolhas da pessoa, com o valor de quem nunca mexeu.
class Escolhas {
  const Escolhas(this._m);
  final Map<String, String> _m;

  bool get comecou => _m['comecou'] == 'sim';

  /// Os dados de exemplo estão na tela. Fica no banco de verdade, pra continuar
  /// valendo depois de fechar o app.
  bool get exemplo => _m['exemplo'] == 'sim';
  String get nome => _m['nome'] ?? '';

  /// Arquivo da foto. Vazio usa o desenho padrão.
  String get foto => _m['foto'] ?? '';
  bool get abreEmNotas => _m['abreEm'] == 'notas';

  /// claro, escuro ou sistema. O app novo começa no claro. Quem já usava e
  /// nunca escolheu continua no do sistema.
  String get tema => _m['tema'] ?? (comecou ? 'sistema' : 'claro');
  bool get avisos => (_m['avisos'] ?? 'nao') == 'sim';

  /// Na hora, o lembrete abre em tela cheia e toca até a pessoa responder.
  bool get telaCheia => _m['telaCheia'] == 'sim';

  /// Um dos [toques], `celular` ou o endereço de um som do aparelho.
  String get toque => _m['toque'] ?? 'sino';
  String get nomeDoToque => _m['nomeDoToque'] ?? '';
  bool get vibra => (_m['vibra'] ?? 'sim') == 'sim';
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

  /// Lado da barra de ferramentas da nota em tela grande.
  bool get ferramentasNaDireita => _m['ferramentas'] == 'direita';
  bool get conviteVisto => _m['conviteVisto'] == 'sim';

  String? vistoDaCuriosidade(String chave) => _m[chave];

  // Conta do Google. As chaves estão em nuvem.dart.
  String get contaNome => _m['googleNome'] ?? '';
  String get contaFoto => _m['googleFoto'] ?? '';
  bool get sincSozinho => (_m['sincSozinho'] ?? 'sim') == 'sim';
  bool get sincSoWifi => _m['sincWifi'] == 'sim';
  bool get sincFotos => (_m['sincFotos'] ?? 'sim') == 'sim';

  /// A última sincronização que deu certo.
  DateTime? get sincronizou => _data('sincronizou');

  /// De quando contar as 12 horas pro aviso do Início.
  DateTime? get avisoSinc => _data('avisoSinc');

  /// O lembrete do local em que a pessoa chegou, e a que horas foi.
  (String, DateTime)? get chegou {
    final p = (_m['chegou'] ?? '').split('|');
    return p.length < 2
        ? null
        : (p[0], DateTime.fromMillisecondsSinceEpoch(int.parse(p[1])));
  }

  DateTime? _data(String chave) => switch (int.tryParse(_m[chave] ?? '')) {
    null => null,
    final n => DateTime.fromMillisecondsSinceEpoch(n),
  };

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

final agendaProvider = Provider.family<List<ItemAgenda>, DateTime>((ref, dia) {
  final eventos = ref.watch(eventosProvider).value ?? const [];
  final j = janelaDoCalendario(DateTime.now());
  final fora = dia.isBefore(j.de) || !dia.isBefore(j.ate);
  return montaDia(
    dia,
    ref.watch(lembretesProvider).value ?? const [],
    ref.watch(mapaFeitosProvider),
    !fora
        ? eventos
        : [
            ...eventos.where((e) => e.feriado),
            ...?ref
                .watch(eventosDoMesProvider(DateTime(dia.year, dia.month)))
                .value,
          ],
  );
});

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
  static bool tem(String nome) => arquivo(nome).existsSync();

  @visibleForTesting
  static set pasta(String v) => _pasta = v;

  /// Com o nome que já veio. Grava do lado e troca, pra não sobrar metade.
  static Future<void> guardaComo(String nome, List<int> bytes) async {
    if (p.basename(nome) != nome) return;
    final meio = arquivo('$nome.tmp');
    await meio.writeAsBytes(bytes, flush: true);
    await meio.rename(arquivo(nome).path);
  }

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

  static Future<void> apagaTudo() async {
    // Sem [prepara], a pasta seria outra qualquer.
    if (_pasta.isEmpty) return;
    await for (final a in Directory(_pasta).list()) {
      if (a is File) await a.delete();
    }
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
  Repositorio(this.b, {this.exemplo = false, this.real});
  final Banco b;

  /// Com o exemplo ligado, os ajustes também vão pra cá. Tema e avisos são do
  /// app, não do exemplo, e o [b] some quando ele fecha.
  final Banco? real;

  /// No exemplo, nenhum arquivo é apagado: pode ser foto de verdade.
  final bool exemplo;

  // Lembretes
  /// Com `toCompanion(false)`, o que ficou vazio também é gravado: sem isso, a
  /// nota ou o endereço retirados voltavam.
  Future<void> salvaLembrete(Lembrete l) =>
      b.into(b.lembretes).insertOnConflictUpdate(l.toCompanion(false));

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
  Future<void> salvaNota(Nota n) =>
      b.into(b.notas).insertOnConflictUpdate(n.toCompanion(false));

  Future<Nota?> nota(String id) =>
      (b.select(b.notas)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> excluiNota(String id) => b.transaction(() async {
    await (b.update(b.lembretes)..where((t) => t.notaId.equals(id))).write(
      const LembretesCompanion(notaId: Value(null)),
    );
    await (b.delete(b.notas)..where((t) => t.id.equals(id))).go();
  });

  Future<List<String>> lembretesDaNota(String id) async => [
    for (final l in await (b.select(
      b.lembretes,
    )..where((t) => t.notaId.equals(id))).get())
      l.id,
  ];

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
    if (foto.isEmpty || exemplo) return;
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

  /// Sem volta. As fotos saem depois do banco: se algo falhar no meio, sobra
  /// arquivo, nunca uma nota sem a foto dela.
  Future<void> apagaTudo() async {
    if (exemplo) return;
    await b.recomeca();
    await Fotos.apagaTudo();
  }

  // Ajustes
  Future<void> ajusta(Map<String, String> m) async {
    for (final b in [?real, b]) {
      await b.batch((x) {
        x.insertAllOnConflictUpdate(b.ajustes, [
          for (final e in m.entries) Ajuste(chave: e.key, valor: e.value),
        ]);
      });
    }
  }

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
        case 'chegou':
          await ajusta({'chegou': '${chaveFeito(x.id, q)}|${e['em']}'});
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

/// Se o lembrete abre em tela cheia. Sem escolha, vale a do Perfil.
bool resolveCheia(String modo, bool padrao) =>
    modo.isEmpty ? padrao : modo == 'cheia';

extension LembreteUtil on Lembrete {
  Duotone get desenho =>
      Duotone.values.asNameMap()[icone] ?? iconePeloTexto(titulo);
}

final _lidos = Expando<List<Bloco>>();

extension NotaUtil on Nota {
  /// Cópia nova, pra quem vai mexer.
  List<Bloco> get blocos => Bloco.le(corpo);

  /// Só pra ler: card, busca e widget. O texto é aberto uma vez por nota.
  List<Bloco> get lidos => _lidos[this] ??= List.unmodifiable(blocos);

  /// O ícone que a pessoa escolheu, se escolheu.
  Duotone? get desenho => Duotone.values.asNameMap()[icone];
}
