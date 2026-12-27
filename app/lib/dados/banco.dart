import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'banco.g.dart';

@DataClassName('Categoria')
class Categorias extends Table {
  TextColumn get id => text()();
  TextColumn get nome => text()();

  /// Nome do ícone duotone.
  TextColumn get icone => text()();
  IntColumn get ordem => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Lembrete')
class Lembretes extends Table {
  TextColumn get id => text()();
  TextColumn get titulo => text()();

  /// AAAA-MM-DD. Em quem repete, é a primeira vez.
  TextColumn get dia => text()();

  /// Minutos desde a meia-noite.
  IntColumn get hora => integer()();

  /// Minutos antes da hora.
  IntColumn get avisar => integer().withDefault(const Constant(10))();
  TextColumn get repetir => text().withDefault(const Constant(''))();
  TextColumn get local => text().withDefault(const Constant(''))();
  RealColumn get lat => real().nullable()();
  RealColumn get lon => real().nullable()();

  /// `chegar`, `sair` ou `nao`. Só vale com endereço.
  TextColumn get avisaLocal => text().withDefault(const Constant('chegar'))();

  /// Texto livre do lembrete, sem criar uma nota.
  TextColumn get anotacao => text().withDefault(const Constant(''))();

  /// `cheia` ou `aviso`. Vazio segue o Perfil.
  TextColumn get modoAviso => text().withDefault(const Constant(''))();
  TextColumn get notaId => text().nullable()();

  /// Nome do duotone que a pessoa escolheu. Vazio segue o texto do título.
  TextColumn get icone => text().withDefault(const Constant(''))();

  /// Nomes de arquivo separados por quebra de linha.
  TextColumn get fotos => text().withDefault(const Constant(''))();
  DateTimeColumn get mudouEm => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Cada vez concluída. Quem repete tem uma linha por dia.
@DataClassName('Feito')
class Feitos extends Table {
  TextColumn get lembreteId => text()();
  DateTimeColumn get quando => dateTime()();

  /// A vez foi pulada ou remarcada: some da agenda sem contar como feita.
  BoolColumn get pulado => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {lembreteId, quando};
}

@DataClassName('Nota')
class Notas extends Table {
  TextColumn get id => text()();
  TextColumn get titulo => text()();

  /// Blocos em JSON. Ver `Bloco`.
  TextColumn get corpo => text()();
  TextColumn get categoria => text().withDefault(const Constant('ideias'))();
  BoolColumn get fixada => boolean().withDefault(const Constant(false))();
  TextColumn get capa => text().withDefault(const Constant(''))();

  /// Desenho escolhido pra nota. Vazio usa o da categoria. Nota tem ícone ou
  /// capa: escolher um tira o outro.
  TextColumn get icone => text().withDefault(const Constant(''))();

  /// Cor e fundo da folha, como `azul/pontos`. Vazio é sem cor e liso. Ver
  /// `TemaDaNota`.
  TextColumn get tema => text().withDefault(const Constant(''))();
  DateTimeColumn get criadaEm => dateTime()();
  DateTimeColumn get mudouEm => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Ajuste')
class Ajustes extends Table {
  TextColumn get chave => text()();
  TextColumn get valor => text()();

  @override
  Set<Column> get primaryKey => {chave};
}

/// Como cada arquivo do Drive estava na última sincronização. Ver
/// `Sincronizador`.
@DataClassName('Sincronia')
class Sincronias extends Table {
  TextColumn get nome => text()();

  /// Marca do conteúdo neste celular e no Drive.
  TextColumn get daqui => text()();
  TextColumn get dela => text()();

  /// A versão do outro aparelho, até a pessoa escolher qual fica.
  TextColumn get conflito => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {nome};
}

@DriftDatabase(
  tables: [Categorias, Lembretes, Feitos, Notas, Ajustes, Sincronias],
)
class Banco extends _$Banco {
  Banco([QueryExecutor? e]) : super(e ?? driftDatabase(name: 'deixa'));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _semeia();
    },
    // Daqui pra frente só se acrescenta: tem nota de verdade no celular.
    onUpgrade: (m, de, _) async {
      if (de < 2) await m.addColumn(notas, notas.tema);
      if (de < 3) await m.addColumn(lembretes, lembretes.avisaLocal);
      if (de < 4) {
        await m.addColumn(lembretes, lembretes.anotacao);
        await m.addColumn(lembretes, lembretes.modoAviso);
      }
      if (de < 5) await m.createTable(sincronias);
    },
  );

  /// As categorias de quem está começando.
  static const iniciais = [
    ('pessoal', 'Pessoal'),
    ('projetos', 'Projetos'),
    ('ideias', 'Ideias'),
    ('agenda', 'Agenda'),
    ('feedback', 'Feedback'),
    ('leitura', 'Leitura'),
    ('referencias', 'Referências'),
  ];

  Future<void> _semeia() async {
    await batch((b) {
      for (final (i, (id, nome)) in iniciais.indexed) {
        b.insert(
          categorias,
          CategoriasCompanion.insert(id: id, nome: nome, icone: id, ordem: i),
        );
      }
    });
  }

  /// Volta ao primeiro dia: sem notas, lembretes nem ajustes.
  Future<void> recomeca() => transaction(() async {
    for (final t in allTables) {
      await delete(t).go();
    }
    await _semeia();
  });
}

/// O que os lembretes ganharam depois da primeira versão. Cópia e arquivo
/// antigos não têm.
const lembreteDeAntes = {
  'avisaLocal': 'chegar',
  'anotacao': '',
  'modoAviso': '',
};
