// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'banco.dart';

// ignore_for_file: type=lint
class $CategoriasTable extends Categorias
    with TableInfo<$CategoriasTable, Categoria> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconeMeta = const VerificationMeta('icone');
  @override
  late final GeneratedColumn<String> icone = GeneratedColumn<String>(
    'icone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ordemMeta = const VerificationMeta('ordem');
  @override
  late final GeneratedColumn<int> ordem = GeneratedColumn<int>(
    'ordem',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nome, icone, ordem];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categorias';
  @override
  VerificationContext validateIntegrity(
    Insertable<Categoria> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('icone')) {
      context.handle(
        _iconeMeta,
        icone.isAcceptableOrUnknown(data['icone']!, _iconeMeta),
      );
    } else if (isInserting) {
      context.missing(_iconeMeta);
    }
    if (data.containsKey('ordem')) {
      context.handle(
        _ordemMeta,
        ordem.isAcceptableOrUnknown(data['ordem']!, _ordemMeta),
      );
    } else if (isInserting) {
      context.missing(_ordemMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Categoria map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Categoria(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      icone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icone'],
      )!,
      ordem: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordem'],
      )!,
    );
  }

  @override
  $CategoriasTable createAlias(String alias) {
    return $CategoriasTable(attachedDatabase, alias);
  }
}

class Categoria extends DataClass implements Insertable<Categoria> {
  final String id;
  final String nome;

  /// Nome do ícone duotone.
  final String icone;
  final int ordem;
  const Categoria({
    required this.id,
    required this.nome,
    required this.icone,
    required this.ordem,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nome'] = Variable<String>(nome);
    map['icone'] = Variable<String>(icone);
    map['ordem'] = Variable<int>(ordem);
    return map;
  }

  CategoriasCompanion toCompanion(bool nullToAbsent) {
    return CategoriasCompanion(
      id: Value(id),
      nome: Value(nome),
      icone: Value(icone),
      ordem: Value(ordem),
    );
  }

  factory Categoria.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Categoria(
      id: serializer.fromJson<String>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      icone: serializer.fromJson<String>(json['icone']),
      ordem: serializer.fromJson<int>(json['ordem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nome': serializer.toJson<String>(nome),
      'icone': serializer.toJson<String>(icone),
      'ordem': serializer.toJson<int>(ordem),
    };
  }

  Categoria copyWith({String? id, String? nome, String? icone, int? ordem}) =>
      Categoria(
        id: id ?? this.id,
        nome: nome ?? this.nome,
        icone: icone ?? this.icone,
        ordem: ordem ?? this.ordem,
      );
  Categoria copyWithCompanion(CategoriasCompanion data) {
    return Categoria(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      icone: data.icone.present ? data.icone.value : this.icone,
      ordem: data.ordem.present ? data.ordem.value : this.ordem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Categoria(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('icone: $icone, ')
          ..write('ordem: $ordem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nome, icone, ordem);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Categoria &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.icone == this.icone &&
          other.ordem == this.ordem);
}

class CategoriasCompanion extends UpdateCompanion<Categoria> {
  final Value<String> id;
  final Value<String> nome;
  final Value<String> icone;
  final Value<int> ordem;
  final Value<int> rowid;
  const CategoriasCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.icone = const Value.absent(),
    this.ordem = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriasCompanion.insert({
    required String id,
    required String nome,
    required String icone,
    required int ordem,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nome = Value(nome),
       icone = Value(icone),
       ordem = Value(ordem);
  static Insertable<Categoria> custom({
    Expression<String>? id,
    Expression<String>? nome,
    Expression<String>? icone,
    Expression<int>? ordem,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (icone != null) 'icone': icone,
      if (ordem != null) 'ordem': ordem,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriasCompanion copyWith({
    Value<String>? id,
    Value<String>? nome,
    Value<String>? icone,
    Value<int>? ordem,
    Value<int>? rowid,
  }) {
    return CategoriasCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      icone: icone ?? this.icone,
      ordem: ordem ?? this.ordem,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (icone.present) {
      map['icone'] = Variable<String>(icone.value);
    }
    if (ordem.present) {
      map['ordem'] = Variable<int>(ordem.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriasCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('icone: $icone, ')
          ..write('ordem: $ordem, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LembretesTable extends Lembretes
    with TableInfo<$LembretesTable, Lembrete> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LembretesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tituloMeta = const VerificationMeta('titulo');
  @override
  late final GeneratedColumn<String> titulo = GeneratedColumn<String>(
    'titulo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _diaMeta = const VerificationMeta('dia');
  @override
  late final GeneratedColumn<String> dia = GeneratedColumn<String>(
    'dia',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _horaMeta = const VerificationMeta('hora');
  @override
  late final GeneratedColumn<int> hora = GeneratedColumn<int>(
    'hora',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avisarMeta = const VerificationMeta('avisar');
  @override
  late final GeneratedColumn<int> avisar = GeneratedColumn<int>(
    'avisar',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
  );
  static const VerificationMeta _repetirMeta = const VerificationMeta(
    'repetir',
  );
  @override
  late final GeneratedColumn<String> repetir = GeneratedColumn<String>(
    'repetir',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _localMeta = const VerificationMeta('local');
  @override
  late final GeneratedColumn<String> local = GeneratedColumn<String>(
    'local',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lonMeta = const VerificationMeta('lon');
  @override
  late final GeneratedColumn<double> lon = GeneratedColumn<double>(
    'lon',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avisaLocalMeta = const VerificationMeta(
    'avisaLocal',
  );
  @override
  late final GeneratedColumn<String> avisaLocal = GeneratedColumn<String>(
    'avisa_local',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('chegar'),
  );
  static const VerificationMeta _anotacaoMeta = const VerificationMeta(
    'anotacao',
  );
  @override
  late final GeneratedColumn<String> anotacao = GeneratedColumn<String>(
    'anotacao',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _modoAvisoMeta = const VerificationMeta(
    'modoAviso',
  );
  @override
  late final GeneratedColumn<String> modoAviso = GeneratedColumn<String>(
    'modo_aviso',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _notaIdMeta = const VerificationMeta('notaId');
  @override
  late final GeneratedColumn<String> notaId = GeneratedColumn<String>(
    'nota_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _iconeMeta = const VerificationMeta('icone');
  @override
  late final GeneratedColumn<String> icone = GeneratedColumn<String>(
    'icone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _fotosMeta = const VerificationMeta('fotos');
  @override
  late final GeneratedColumn<String> fotos = GeneratedColumn<String>(
    'fotos',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _mudouEmMeta = const VerificationMeta(
    'mudouEm',
  );
  @override
  late final GeneratedColumn<DateTime> mudouEm = GeneratedColumn<DateTime>(
    'mudou_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    titulo,
    dia,
    hora,
    avisar,
    repetir,
    local,
    lat,
    lon,
    avisaLocal,
    anotacao,
    modoAviso,
    notaId,
    icone,
    fotos,
    mudouEm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lembretes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Lembrete> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('titulo')) {
      context.handle(
        _tituloMeta,
        titulo.isAcceptableOrUnknown(data['titulo']!, _tituloMeta),
      );
    } else if (isInserting) {
      context.missing(_tituloMeta);
    }
    if (data.containsKey('dia')) {
      context.handle(
        _diaMeta,
        dia.isAcceptableOrUnknown(data['dia']!, _diaMeta),
      );
    } else if (isInserting) {
      context.missing(_diaMeta);
    }
    if (data.containsKey('hora')) {
      context.handle(
        _horaMeta,
        hora.isAcceptableOrUnknown(data['hora']!, _horaMeta),
      );
    } else if (isInserting) {
      context.missing(_horaMeta);
    }
    if (data.containsKey('avisar')) {
      context.handle(
        _avisarMeta,
        avisar.isAcceptableOrUnknown(data['avisar']!, _avisarMeta),
      );
    }
    if (data.containsKey('repetir')) {
      context.handle(
        _repetirMeta,
        repetir.isAcceptableOrUnknown(data['repetir']!, _repetirMeta),
      );
    }
    if (data.containsKey('local')) {
      context.handle(
        _localMeta,
        local.isAcceptableOrUnknown(data['local']!, _localMeta),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    }
    if (data.containsKey('lon')) {
      context.handle(
        _lonMeta,
        lon.isAcceptableOrUnknown(data['lon']!, _lonMeta),
      );
    }
    if (data.containsKey('avisa_local')) {
      context.handle(
        _avisaLocalMeta,
        avisaLocal.isAcceptableOrUnknown(data['avisa_local']!, _avisaLocalMeta),
      );
    }
    if (data.containsKey('anotacao')) {
      context.handle(
        _anotacaoMeta,
        anotacao.isAcceptableOrUnknown(data['anotacao']!, _anotacaoMeta),
      );
    }
    if (data.containsKey('modo_aviso')) {
      context.handle(
        _modoAvisoMeta,
        modoAviso.isAcceptableOrUnknown(data['modo_aviso']!, _modoAvisoMeta),
      );
    }
    if (data.containsKey('nota_id')) {
      context.handle(
        _notaIdMeta,
        notaId.isAcceptableOrUnknown(data['nota_id']!, _notaIdMeta),
      );
    }
    if (data.containsKey('icone')) {
      context.handle(
        _iconeMeta,
        icone.isAcceptableOrUnknown(data['icone']!, _iconeMeta),
      );
    }
    if (data.containsKey('fotos')) {
      context.handle(
        _fotosMeta,
        fotos.isAcceptableOrUnknown(data['fotos']!, _fotosMeta),
      );
    }
    if (data.containsKey('mudou_em')) {
      context.handle(
        _mudouEmMeta,
        mudouEm.isAcceptableOrUnknown(data['mudou_em']!, _mudouEmMeta),
      );
    } else if (isInserting) {
      context.missing(_mudouEmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Lembrete map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Lembrete(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      titulo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titulo'],
      )!,
      dia: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dia'],
      )!,
      hora: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hora'],
      )!,
      avisar: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}avisar'],
      )!,
      repetir: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repetir'],
      )!,
      local: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      ),
      lon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lon'],
      ),
      avisaLocal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avisa_local'],
      )!,
      anotacao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anotacao'],
      )!,
      modoAviso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modo_aviso'],
      )!,
      notaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota_id'],
      ),
      icone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icone'],
      )!,
      fotos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fotos'],
      )!,
      mudouEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}mudou_em'],
      )!,
    );
  }

  @override
  $LembretesTable createAlias(String alias) {
    return $LembretesTable(attachedDatabase, alias);
  }
}

class Lembrete extends DataClass implements Insertable<Lembrete> {
  final String id;
  final String titulo;

  /// AAAA-MM-DD. Em quem repete, é a primeira vez.
  final String dia;

  /// Minutos desde a meia-noite.
  final int hora;

  /// Minutos antes da hora.
  final int avisar;
  final String repetir;
  final String local;
  final double? lat;
  final double? lon;

  /// `chegar`, `sair` ou `nao`. Só vale com endereço.
  final String avisaLocal;

  /// Texto livre do lembrete, sem criar uma nota.
  final String anotacao;

  /// `cheia` ou `aviso`. Vazio segue o Perfil.
  final String modoAviso;
  final String? notaId;

  /// Nome do duotone que a pessoa escolheu. Vazio segue o texto do título.
  final String icone;

  /// Nomes de arquivo separados por quebra de linha.
  final String fotos;
  final DateTime mudouEm;
  const Lembrete({
    required this.id,
    required this.titulo,
    required this.dia,
    required this.hora,
    required this.avisar,
    required this.repetir,
    required this.local,
    this.lat,
    this.lon,
    required this.avisaLocal,
    required this.anotacao,
    required this.modoAviso,
    this.notaId,
    required this.icone,
    required this.fotos,
    required this.mudouEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['titulo'] = Variable<String>(titulo);
    map['dia'] = Variable<String>(dia);
    map['hora'] = Variable<int>(hora);
    map['avisar'] = Variable<int>(avisar);
    map['repetir'] = Variable<String>(repetir);
    map['local'] = Variable<String>(local);
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lon != null) {
      map['lon'] = Variable<double>(lon);
    }
    map['avisa_local'] = Variable<String>(avisaLocal);
    map['anotacao'] = Variable<String>(anotacao);
    map['modo_aviso'] = Variable<String>(modoAviso);
    if (!nullToAbsent || notaId != null) {
      map['nota_id'] = Variable<String>(notaId);
    }
    map['icone'] = Variable<String>(icone);
    map['fotos'] = Variable<String>(fotos);
    map['mudou_em'] = Variable<DateTime>(mudouEm);
    return map;
  }

  LembretesCompanion toCompanion(bool nullToAbsent) {
    return LembretesCompanion(
      id: Value(id),
      titulo: Value(titulo),
      dia: Value(dia),
      hora: Value(hora),
      avisar: Value(avisar),
      repetir: Value(repetir),
      local: Value(local),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lon: lon == null && nullToAbsent ? const Value.absent() : Value(lon),
      avisaLocal: Value(avisaLocal),
      anotacao: Value(anotacao),
      modoAviso: Value(modoAviso),
      notaId: notaId == null && nullToAbsent
          ? const Value.absent()
          : Value(notaId),
      icone: Value(icone),
      fotos: Value(fotos),
      mudouEm: Value(mudouEm),
    );
  }

  factory Lembrete.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Lembrete(
      id: serializer.fromJson<String>(json['id']),
      titulo: serializer.fromJson<String>(json['titulo']),
      dia: serializer.fromJson<String>(json['dia']),
      hora: serializer.fromJson<int>(json['hora']),
      avisar: serializer.fromJson<int>(json['avisar']),
      repetir: serializer.fromJson<String>(json['repetir']),
      local: serializer.fromJson<String>(json['local']),
      lat: serializer.fromJson<double?>(json['lat']),
      lon: serializer.fromJson<double?>(json['lon']),
      avisaLocal: serializer.fromJson<String>(json['avisaLocal']),
      anotacao: serializer.fromJson<String>(json['anotacao']),
      modoAviso: serializer.fromJson<String>(json['modoAviso']),
      notaId: serializer.fromJson<String?>(json['notaId']),
      icone: serializer.fromJson<String>(json['icone']),
      fotos: serializer.fromJson<String>(json['fotos']),
      mudouEm: serializer.fromJson<DateTime>(json['mudouEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'titulo': serializer.toJson<String>(titulo),
      'dia': serializer.toJson<String>(dia),
      'hora': serializer.toJson<int>(hora),
      'avisar': serializer.toJson<int>(avisar),
      'repetir': serializer.toJson<String>(repetir),
      'local': serializer.toJson<String>(local),
      'lat': serializer.toJson<double?>(lat),
      'lon': serializer.toJson<double?>(lon),
      'avisaLocal': serializer.toJson<String>(avisaLocal),
      'anotacao': serializer.toJson<String>(anotacao),
      'modoAviso': serializer.toJson<String>(modoAviso),
      'notaId': serializer.toJson<String?>(notaId),
      'icone': serializer.toJson<String>(icone),
      'fotos': serializer.toJson<String>(fotos),
      'mudouEm': serializer.toJson<DateTime>(mudouEm),
    };
  }

  Lembrete copyWith({
    String? id,
    String? titulo,
    String? dia,
    int? hora,
    int? avisar,
    String? repetir,
    String? local,
    Value<double?> lat = const Value.absent(),
    Value<double?> lon = const Value.absent(),
    String? avisaLocal,
    String? anotacao,
    String? modoAviso,
    Value<String?> notaId = const Value.absent(),
    String? icone,
    String? fotos,
    DateTime? mudouEm,
  }) => Lembrete(
    id: id ?? this.id,
    titulo: titulo ?? this.titulo,
    dia: dia ?? this.dia,
    hora: hora ?? this.hora,
    avisar: avisar ?? this.avisar,
    repetir: repetir ?? this.repetir,
    local: local ?? this.local,
    lat: lat.present ? lat.value : this.lat,
    lon: lon.present ? lon.value : this.lon,
    avisaLocal: avisaLocal ?? this.avisaLocal,
    anotacao: anotacao ?? this.anotacao,
    modoAviso: modoAviso ?? this.modoAviso,
    notaId: notaId.present ? notaId.value : this.notaId,
    icone: icone ?? this.icone,
    fotos: fotos ?? this.fotos,
    mudouEm: mudouEm ?? this.mudouEm,
  );
  Lembrete copyWithCompanion(LembretesCompanion data) {
    return Lembrete(
      id: data.id.present ? data.id.value : this.id,
      titulo: data.titulo.present ? data.titulo.value : this.titulo,
      dia: data.dia.present ? data.dia.value : this.dia,
      hora: data.hora.present ? data.hora.value : this.hora,
      avisar: data.avisar.present ? data.avisar.value : this.avisar,
      repetir: data.repetir.present ? data.repetir.value : this.repetir,
      local: data.local.present ? data.local.value : this.local,
      lat: data.lat.present ? data.lat.value : this.lat,
      lon: data.lon.present ? data.lon.value : this.lon,
      avisaLocal: data.avisaLocal.present
          ? data.avisaLocal.value
          : this.avisaLocal,
      anotacao: data.anotacao.present ? data.anotacao.value : this.anotacao,
      modoAviso: data.modoAviso.present ? data.modoAviso.value : this.modoAviso,
      notaId: data.notaId.present ? data.notaId.value : this.notaId,
      icone: data.icone.present ? data.icone.value : this.icone,
      fotos: data.fotos.present ? data.fotos.value : this.fotos,
      mudouEm: data.mudouEm.present ? data.mudouEm.value : this.mudouEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Lembrete(')
          ..write('id: $id, ')
          ..write('titulo: $titulo, ')
          ..write('dia: $dia, ')
          ..write('hora: $hora, ')
          ..write('avisar: $avisar, ')
          ..write('repetir: $repetir, ')
          ..write('local: $local, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('avisaLocal: $avisaLocal, ')
          ..write('anotacao: $anotacao, ')
          ..write('modoAviso: $modoAviso, ')
          ..write('notaId: $notaId, ')
          ..write('icone: $icone, ')
          ..write('fotos: $fotos, ')
          ..write('mudouEm: $mudouEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    titulo,
    dia,
    hora,
    avisar,
    repetir,
    local,
    lat,
    lon,
    avisaLocal,
    anotacao,
    modoAviso,
    notaId,
    icone,
    fotos,
    mudouEm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Lembrete &&
          other.id == this.id &&
          other.titulo == this.titulo &&
          other.dia == this.dia &&
          other.hora == this.hora &&
          other.avisar == this.avisar &&
          other.repetir == this.repetir &&
          other.local == this.local &&
          other.lat == this.lat &&
          other.lon == this.lon &&
          other.avisaLocal == this.avisaLocal &&
          other.anotacao == this.anotacao &&
          other.modoAviso == this.modoAviso &&
          other.notaId == this.notaId &&
          other.icone == this.icone &&
          other.fotos == this.fotos &&
          other.mudouEm == this.mudouEm);
}

class LembretesCompanion extends UpdateCompanion<Lembrete> {
  final Value<String> id;
  final Value<String> titulo;
  final Value<String> dia;
  final Value<int> hora;
  final Value<int> avisar;
  final Value<String> repetir;
  final Value<String> local;
  final Value<double?> lat;
  final Value<double?> lon;
  final Value<String> avisaLocal;
  final Value<String> anotacao;
  final Value<String> modoAviso;
  final Value<String?> notaId;
  final Value<String> icone;
  final Value<String> fotos;
  final Value<DateTime> mudouEm;
  final Value<int> rowid;
  const LembretesCompanion({
    this.id = const Value.absent(),
    this.titulo = const Value.absent(),
    this.dia = const Value.absent(),
    this.hora = const Value.absent(),
    this.avisar = const Value.absent(),
    this.repetir = const Value.absent(),
    this.local = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.avisaLocal = const Value.absent(),
    this.anotacao = const Value.absent(),
    this.modoAviso = const Value.absent(),
    this.notaId = const Value.absent(),
    this.icone = const Value.absent(),
    this.fotos = const Value.absent(),
    this.mudouEm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LembretesCompanion.insert({
    required String id,
    required String titulo,
    required String dia,
    required int hora,
    this.avisar = const Value.absent(),
    this.repetir = const Value.absent(),
    this.local = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.avisaLocal = const Value.absent(),
    this.anotacao = const Value.absent(),
    this.modoAviso = const Value.absent(),
    this.notaId = const Value.absent(),
    this.icone = const Value.absent(),
    this.fotos = const Value.absent(),
    required DateTime mudouEm,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       titulo = Value(titulo),
       dia = Value(dia),
       hora = Value(hora),
       mudouEm = Value(mudouEm);
  static Insertable<Lembrete> custom({
    Expression<String>? id,
    Expression<String>? titulo,
    Expression<String>? dia,
    Expression<int>? hora,
    Expression<int>? avisar,
    Expression<String>? repetir,
    Expression<String>? local,
    Expression<double>? lat,
    Expression<double>? lon,
    Expression<String>? avisaLocal,
    Expression<String>? anotacao,
    Expression<String>? modoAviso,
    Expression<String>? notaId,
    Expression<String>? icone,
    Expression<String>? fotos,
    Expression<DateTime>? mudouEm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (titulo != null) 'titulo': titulo,
      if (dia != null) 'dia': dia,
      if (hora != null) 'hora': hora,
      if (avisar != null) 'avisar': avisar,
      if (repetir != null) 'repetir': repetir,
      if (local != null) 'local': local,
      if (lat != null) 'lat': lat,
      if (lon != null) 'lon': lon,
      if (avisaLocal != null) 'avisa_local': avisaLocal,
      if (anotacao != null) 'anotacao': anotacao,
      if (modoAviso != null) 'modo_aviso': modoAviso,
      if (notaId != null) 'nota_id': notaId,
      if (icone != null) 'icone': icone,
      if (fotos != null) 'fotos': fotos,
      if (mudouEm != null) 'mudou_em': mudouEm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LembretesCompanion copyWith({
    Value<String>? id,
    Value<String>? titulo,
    Value<String>? dia,
    Value<int>? hora,
    Value<int>? avisar,
    Value<String>? repetir,
    Value<String>? local,
    Value<double?>? lat,
    Value<double?>? lon,
    Value<String>? avisaLocal,
    Value<String>? anotacao,
    Value<String>? modoAviso,
    Value<String?>? notaId,
    Value<String>? icone,
    Value<String>? fotos,
    Value<DateTime>? mudouEm,
    Value<int>? rowid,
  }) {
    return LembretesCompanion(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      dia: dia ?? this.dia,
      hora: hora ?? this.hora,
      avisar: avisar ?? this.avisar,
      repetir: repetir ?? this.repetir,
      local: local ?? this.local,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      avisaLocal: avisaLocal ?? this.avisaLocal,
      anotacao: anotacao ?? this.anotacao,
      modoAviso: modoAviso ?? this.modoAviso,
      notaId: notaId ?? this.notaId,
      icone: icone ?? this.icone,
      fotos: fotos ?? this.fotos,
      mudouEm: mudouEm ?? this.mudouEm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (titulo.present) {
      map['titulo'] = Variable<String>(titulo.value);
    }
    if (dia.present) {
      map['dia'] = Variable<String>(dia.value);
    }
    if (hora.present) {
      map['hora'] = Variable<int>(hora.value);
    }
    if (avisar.present) {
      map['avisar'] = Variable<int>(avisar.value);
    }
    if (repetir.present) {
      map['repetir'] = Variable<String>(repetir.value);
    }
    if (local.present) {
      map['local'] = Variable<String>(local.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lon.present) {
      map['lon'] = Variable<double>(lon.value);
    }
    if (avisaLocal.present) {
      map['avisa_local'] = Variable<String>(avisaLocal.value);
    }
    if (anotacao.present) {
      map['anotacao'] = Variable<String>(anotacao.value);
    }
    if (modoAviso.present) {
      map['modo_aviso'] = Variable<String>(modoAviso.value);
    }
    if (notaId.present) {
      map['nota_id'] = Variable<String>(notaId.value);
    }
    if (icone.present) {
      map['icone'] = Variable<String>(icone.value);
    }
    if (fotos.present) {
      map['fotos'] = Variable<String>(fotos.value);
    }
    if (mudouEm.present) {
      map['mudou_em'] = Variable<DateTime>(mudouEm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LembretesCompanion(')
          ..write('id: $id, ')
          ..write('titulo: $titulo, ')
          ..write('dia: $dia, ')
          ..write('hora: $hora, ')
          ..write('avisar: $avisar, ')
          ..write('repetir: $repetir, ')
          ..write('local: $local, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('avisaLocal: $avisaLocal, ')
          ..write('anotacao: $anotacao, ')
          ..write('modoAviso: $modoAviso, ')
          ..write('notaId: $notaId, ')
          ..write('icone: $icone, ')
          ..write('fotos: $fotos, ')
          ..write('mudouEm: $mudouEm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FeitosTable extends Feitos with TableInfo<$FeitosTable, Feito> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeitosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _lembreteIdMeta = const VerificationMeta(
    'lembreteId',
  );
  @override
  late final GeneratedColumn<String> lembreteId = GeneratedColumn<String>(
    'lembrete_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quandoMeta = const VerificationMeta('quando');
  @override
  late final GeneratedColumn<DateTime> quando = GeneratedColumn<DateTime>(
    'quando',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _puladoMeta = const VerificationMeta('pulado');
  @override
  late final GeneratedColumn<bool> pulado = GeneratedColumn<bool>(
    'pulado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pulado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [lembreteId, quando, pulado];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'feitos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Feito> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('lembrete_id')) {
      context.handle(
        _lembreteIdMeta,
        lembreteId.isAcceptableOrUnknown(data['lembrete_id']!, _lembreteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lembreteIdMeta);
    }
    if (data.containsKey('quando')) {
      context.handle(
        _quandoMeta,
        quando.isAcceptableOrUnknown(data['quando']!, _quandoMeta),
      );
    } else if (isInserting) {
      context.missing(_quandoMeta);
    }
    if (data.containsKey('pulado')) {
      context.handle(
        _puladoMeta,
        pulado.isAcceptableOrUnknown(data['pulado']!, _puladoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {lembreteId, quando};
  @override
  Feito map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Feito(
      lembreteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lembrete_id'],
      )!,
      quando: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}quando'],
      )!,
      pulado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pulado'],
      )!,
    );
  }

  @override
  $FeitosTable createAlias(String alias) {
    return $FeitosTable(attachedDatabase, alias);
  }
}

class Feito extends DataClass implements Insertable<Feito> {
  final String lembreteId;
  final DateTime quando;

  /// A vez foi pulada ou remarcada: some da agenda sem contar como feita.
  final bool pulado;
  const Feito({
    required this.lembreteId,
    required this.quando,
    required this.pulado,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['lembrete_id'] = Variable<String>(lembreteId);
    map['quando'] = Variable<DateTime>(quando);
    map['pulado'] = Variable<bool>(pulado);
    return map;
  }

  FeitosCompanion toCompanion(bool nullToAbsent) {
    return FeitosCompanion(
      lembreteId: Value(lembreteId),
      quando: Value(quando),
      pulado: Value(pulado),
    );
  }

  factory Feito.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Feito(
      lembreteId: serializer.fromJson<String>(json['lembreteId']),
      quando: serializer.fromJson<DateTime>(json['quando']),
      pulado: serializer.fromJson<bool>(json['pulado']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'lembreteId': serializer.toJson<String>(lembreteId),
      'quando': serializer.toJson<DateTime>(quando),
      'pulado': serializer.toJson<bool>(pulado),
    };
  }

  Feito copyWith({String? lembreteId, DateTime? quando, bool? pulado}) => Feito(
    lembreteId: lembreteId ?? this.lembreteId,
    quando: quando ?? this.quando,
    pulado: pulado ?? this.pulado,
  );
  Feito copyWithCompanion(FeitosCompanion data) {
    return Feito(
      lembreteId: data.lembreteId.present
          ? data.lembreteId.value
          : this.lembreteId,
      quando: data.quando.present ? data.quando.value : this.quando,
      pulado: data.pulado.present ? data.pulado.value : this.pulado,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Feito(')
          ..write('lembreteId: $lembreteId, ')
          ..write('quando: $quando, ')
          ..write('pulado: $pulado')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(lembreteId, quando, pulado);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Feito &&
          other.lembreteId == this.lembreteId &&
          other.quando == this.quando &&
          other.pulado == this.pulado);
}

class FeitosCompanion extends UpdateCompanion<Feito> {
  final Value<String> lembreteId;
  final Value<DateTime> quando;
  final Value<bool> pulado;
  final Value<int> rowid;
  const FeitosCompanion({
    this.lembreteId = const Value.absent(),
    this.quando = const Value.absent(),
    this.pulado = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FeitosCompanion.insert({
    required String lembreteId,
    required DateTime quando,
    this.pulado = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : lembreteId = Value(lembreteId),
       quando = Value(quando);
  static Insertable<Feito> custom({
    Expression<String>? lembreteId,
    Expression<DateTime>? quando,
    Expression<bool>? pulado,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (lembreteId != null) 'lembrete_id': lembreteId,
      if (quando != null) 'quando': quando,
      if (pulado != null) 'pulado': pulado,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FeitosCompanion copyWith({
    Value<String>? lembreteId,
    Value<DateTime>? quando,
    Value<bool>? pulado,
    Value<int>? rowid,
  }) {
    return FeitosCompanion(
      lembreteId: lembreteId ?? this.lembreteId,
      quando: quando ?? this.quando,
      pulado: pulado ?? this.pulado,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (lembreteId.present) {
      map['lembrete_id'] = Variable<String>(lembreteId.value);
    }
    if (quando.present) {
      map['quando'] = Variable<DateTime>(quando.value);
    }
    if (pulado.present) {
      map['pulado'] = Variable<bool>(pulado.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FeitosCompanion(')
          ..write('lembreteId: $lembreteId, ')
          ..write('quando: $quando, ')
          ..write('pulado: $pulado, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotasTable extends Notas with TableInfo<$NotasTable, Nota> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tituloMeta = const VerificationMeta('titulo');
  @override
  late final GeneratedColumn<String> titulo = GeneratedColumn<String>(
    'titulo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _corpoMeta = const VerificationMeta('corpo');
  @override
  late final GeneratedColumn<String> corpo = GeneratedColumn<String>(
    'corpo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoriaMeta = const VerificationMeta(
    'categoria',
  );
  @override
  late final GeneratedColumn<String> categoria = GeneratedColumn<String>(
    'categoria',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ideias'),
  );
  static const VerificationMeta _fixadaMeta = const VerificationMeta('fixada');
  @override
  late final GeneratedColumn<bool> fixada = GeneratedColumn<bool>(
    'fixada',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("fixada" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _capaMeta = const VerificationMeta('capa');
  @override
  late final GeneratedColumn<String> capa = GeneratedColumn<String>(
    'capa',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _iconeMeta = const VerificationMeta('icone');
  @override
  late final GeneratedColumn<String> icone = GeneratedColumn<String>(
    'icone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _temaMeta = const VerificationMeta('tema');
  @override
  late final GeneratedColumn<String> tema = GeneratedColumn<String>(
    'tema',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _criadaEmMeta = const VerificationMeta(
    'criadaEm',
  );
  @override
  late final GeneratedColumn<DateTime> criadaEm = GeneratedColumn<DateTime>(
    'criada_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mudouEmMeta = const VerificationMeta(
    'mudouEm',
  );
  @override
  late final GeneratedColumn<DateTime> mudouEm = GeneratedColumn<DateTime>(
    'mudou_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    titulo,
    corpo,
    categoria,
    fixada,
    capa,
    icone,
    tema,
    criadaEm,
    mudouEm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Nota> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('titulo')) {
      context.handle(
        _tituloMeta,
        titulo.isAcceptableOrUnknown(data['titulo']!, _tituloMeta),
      );
    } else if (isInserting) {
      context.missing(_tituloMeta);
    }
    if (data.containsKey('corpo')) {
      context.handle(
        _corpoMeta,
        corpo.isAcceptableOrUnknown(data['corpo']!, _corpoMeta),
      );
    } else if (isInserting) {
      context.missing(_corpoMeta);
    }
    if (data.containsKey('categoria')) {
      context.handle(
        _categoriaMeta,
        categoria.isAcceptableOrUnknown(data['categoria']!, _categoriaMeta),
      );
    }
    if (data.containsKey('fixada')) {
      context.handle(
        _fixadaMeta,
        fixada.isAcceptableOrUnknown(data['fixada']!, _fixadaMeta),
      );
    }
    if (data.containsKey('capa')) {
      context.handle(
        _capaMeta,
        capa.isAcceptableOrUnknown(data['capa']!, _capaMeta),
      );
    }
    if (data.containsKey('icone')) {
      context.handle(
        _iconeMeta,
        icone.isAcceptableOrUnknown(data['icone']!, _iconeMeta),
      );
    }
    if (data.containsKey('tema')) {
      context.handle(
        _temaMeta,
        tema.isAcceptableOrUnknown(data['tema']!, _temaMeta),
      );
    }
    if (data.containsKey('criada_em')) {
      context.handle(
        _criadaEmMeta,
        criadaEm.isAcceptableOrUnknown(data['criada_em']!, _criadaEmMeta),
      );
    } else if (isInserting) {
      context.missing(_criadaEmMeta);
    }
    if (data.containsKey('mudou_em')) {
      context.handle(
        _mudouEmMeta,
        mudouEm.isAcceptableOrUnknown(data['mudou_em']!, _mudouEmMeta),
      );
    } else if (isInserting) {
      context.missing(_mudouEmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Nota map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Nota(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      titulo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titulo'],
      )!,
      corpo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}corpo'],
      )!,
      categoria: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categoria'],
      )!,
      fixada: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}fixada'],
      )!,
      capa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}capa'],
      )!,
      icone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icone'],
      )!,
      tema: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tema'],
      )!,
      criadaEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}criada_em'],
      )!,
      mudouEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}mudou_em'],
      )!,
    );
  }

  @override
  $NotasTable createAlias(String alias) {
    return $NotasTable(attachedDatabase, alias);
  }
}

class Nota extends DataClass implements Insertable<Nota> {
  final String id;
  final String titulo;

  /// Blocos em JSON. Ver `Bloco`.
  final String corpo;
  final String categoria;
  final bool fixada;
  final String capa;

  /// Desenho escolhido pra nota. Vazio usa o da categoria. Nota tem ícone ou
  /// capa: escolher um tira o outro.
  final String icone;

  /// Cor e fundo da folha, como `azul/pontos`. Vazio é sem cor e liso. Ver
  /// `TemaDaNota`.
  final String tema;
  final DateTime criadaEm;
  final DateTime mudouEm;
  const Nota({
    required this.id,
    required this.titulo,
    required this.corpo,
    required this.categoria,
    required this.fixada,
    required this.capa,
    required this.icone,
    required this.tema,
    required this.criadaEm,
    required this.mudouEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['titulo'] = Variable<String>(titulo);
    map['corpo'] = Variable<String>(corpo);
    map['categoria'] = Variable<String>(categoria);
    map['fixada'] = Variable<bool>(fixada);
    map['capa'] = Variable<String>(capa);
    map['icone'] = Variable<String>(icone);
    map['tema'] = Variable<String>(tema);
    map['criada_em'] = Variable<DateTime>(criadaEm);
    map['mudou_em'] = Variable<DateTime>(mudouEm);
    return map;
  }

  NotasCompanion toCompanion(bool nullToAbsent) {
    return NotasCompanion(
      id: Value(id),
      titulo: Value(titulo),
      corpo: Value(corpo),
      categoria: Value(categoria),
      fixada: Value(fixada),
      capa: Value(capa),
      icone: Value(icone),
      tema: Value(tema),
      criadaEm: Value(criadaEm),
      mudouEm: Value(mudouEm),
    );
  }

  factory Nota.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Nota(
      id: serializer.fromJson<String>(json['id']),
      titulo: serializer.fromJson<String>(json['titulo']),
      corpo: serializer.fromJson<String>(json['corpo']),
      categoria: serializer.fromJson<String>(json['categoria']),
      fixada: serializer.fromJson<bool>(json['fixada']),
      capa: serializer.fromJson<String>(json['capa']),
      icone: serializer.fromJson<String>(json['icone']),
      tema: serializer.fromJson<String>(json['tema']),
      criadaEm: serializer.fromJson<DateTime>(json['criadaEm']),
      mudouEm: serializer.fromJson<DateTime>(json['mudouEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'titulo': serializer.toJson<String>(titulo),
      'corpo': serializer.toJson<String>(corpo),
      'categoria': serializer.toJson<String>(categoria),
      'fixada': serializer.toJson<bool>(fixada),
      'capa': serializer.toJson<String>(capa),
      'icone': serializer.toJson<String>(icone),
      'tema': serializer.toJson<String>(tema),
      'criadaEm': serializer.toJson<DateTime>(criadaEm),
      'mudouEm': serializer.toJson<DateTime>(mudouEm),
    };
  }

  Nota copyWith({
    String? id,
    String? titulo,
    String? corpo,
    String? categoria,
    bool? fixada,
    String? capa,
    String? icone,
    String? tema,
    DateTime? criadaEm,
    DateTime? mudouEm,
  }) => Nota(
    id: id ?? this.id,
    titulo: titulo ?? this.titulo,
    corpo: corpo ?? this.corpo,
    categoria: categoria ?? this.categoria,
    fixada: fixada ?? this.fixada,
    capa: capa ?? this.capa,
    icone: icone ?? this.icone,
    tema: tema ?? this.tema,
    criadaEm: criadaEm ?? this.criadaEm,
    mudouEm: mudouEm ?? this.mudouEm,
  );
  Nota copyWithCompanion(NotasCompanion data) {
    return Nota(
      id: data.id.present ? data.id.value : this.id,
      titulo: data.titulo.present ? data.titulo.value : this.titulo,
      corpo: data.corpo.present ? data.corpo.value : this.corpo,
      categoria: data.categoria.present ? data.categoria.value : this.categoria,
      fixada: data.fixada.present ? data.fixada.value : this.fixada,
      capa: data.capa.present ? data.capa.value : this.capa,
      icone: data.icone.present ? data.icone.value : this.icone,
      tema: data.tema.present ? data.tema.value : this.tema,
      criadaEm: data.criadaEm.present ? data.criadaEm.value : this.criadaEm,
      mudouEm: data.mudouEm.present ? data.mudouEm.value : this.mudouEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Nota(')
          ..write('id: $id, ')
          ..write('titulo: $titulo, ')
          ..write('corpo: $corpo, ')
          ..write('categoria: $categoria, ')
          ..write('fixada: $fixada, ')
          ..write('capa: $capa, ')
          ..write('icone: $icone, ')
          ..write('tema: $tema, ')
          ..write('criadaEm: $criadaEm, ')
          ..write('mudouEm: $mudouEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    titulo,
    corpo,
    categoria,
    fixada,
    capa,
    icone,
    tema,
    criadaEm,
    mudouEm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Nota &&
          other.id == this.id &&
          other.titulo == this.titulo &&
          other.corpo == this.corpo &&
          other.categoria == this.categoria &&
          other.fixada == this.fixada &&
          other.capa == this.capa &&
          other.icone == this.icone &&
          other.tema == this.tema &&
          other.criadaEm == this.criadaEm &&
          other.mudouEm == this.mudouEm);
}

class NotasCompanion extends UpdateCompanion<Nota> {
  final Value<String> id;
  final Value<String> titulo;
  final Value<String> corpo;
  final Value<String> categoria;
  final Value<bool> fixada;
  final Value<String> capa;
  final Value<String> icone;
  final Value<String> tema;
  final Value<DateTime> criadaEm;
  final Value<DateTime> mudouEm;
  final Value<int> rowid;
  const NotasCompanion({
    this.id = const Value.absent(),
    this.titulo = const Value.absent(),
    this.corpo = const Value.absent(),
    this.categoria = const Value.absent(),
    this.fixada = const Value.absent(),
    this.capa = const Value.absent(),
    this.icone = const Value.absent(),
    this.tema = const Value.absent(),
    this.criadaEm = const Value.absent(),
    this.mudouEm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotasCompanion.insert({
    required String id,
    required String titulo,
    required String corpo,
    this.categoria = const Value.absent(),
    this.fixada = const Value.absent(),
    this.capa = const Value.absent(),
    this.icone = const Value.absent(),
    this.tema = const Value.absent(),
    required DateTime criadaEm,
    required DateTime mudouEm,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       titulo = Value(titulo),
       corpo = Value(corpo),
       criadaEm = Value(criadaEm),
       mudouEm = Value(mudouEm);
  static Insertable<Nota> custom({
    Expression<String>? id,
    Expression<String>? titulo,
    Expression<String>? corpo,
    Expression<String>? categoria,
    Expression<bool>? fixada,
    Expression<String>? capa,
    Expression<String>? icone,
    Expression<String>? tema,
    Expression<DateTime>? criadaEm,
    Expression<DateTime>? mudouEm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (titulo != null) 'titulo': titulo,
      if (corpo != null) 'corpo': corpo,
      if (categoria != null) 'categoria': categoria,
      if (fixada != null) 'fixada': fixada,
      if (capa != null) 'capa': capa,
      if (icone != null) 'icone': icone,
      if (tema != null) 'tema': tema,
      if (criadaEm != null) 'criada_em': criadaEm,
      if (mudouEm != null) 'mudou_em': mudouEm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotasCompanion copyWith({
    Value<String>? id,
    Value<String>? titulo,
    Value<String>? corpo,
    Value<String>? categoria,
    Value<bool>? fixada,
    Value<String>? capa,
    Value<String>? icone,
    Value<String>? tema,
    Value<DateTime>? criadaEm,
    Value<DateTime>? mudouEm,
    Value<int>? rowid,
  }) {
    return NotasCompanion(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      corpo: corpo ?? this.corpo,
      categoria: categoria ?? this.categoria,
      fixada: fixada ?? this.fixada,
      capa: capa ?? this.capa,
      icone: icone ?? this.icone,
      tema: tema ?? this.tema,
      criadaEm: criadaEm ?? this.criadaEm,
      mudouEm: mudouEm ?? this.mudouEm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (titulo.present) {
      map['titulo'] = Variable<String>(titulo.value);
    }
    if (corpo.present) {
      map['corpo'] = Variable<String>(corpo.value);
    }
    if (categoria.present) {
      map['categoria'] = Variable<String>(categoria.value);
    }
    if (fixada.present) {
      map['fixada'] = Variable<bool>(fixada.value);
    }
    if (capa.present) {
      map['capa'] = Variable<String>(capa.value);
    }
    if (icone.present) {
      map['icone'] = Variable<String>(icone.value);
    }
    if (tema.present) {
      map['tema'] = Variable<String>(tema.value);
    }
    if (criadaEm.present) {
      map['criada_em'] = Variable<DateTime>(criadaEm.value);
    }
    if (mudouEm.present) {
      map['mudou_em'] = Variable<DateTime>(mudouEm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotasCompanion(')
          ..write('id: $id, ')
          ..write('titulo: $titulo, ')
          ..write('corpo: $corpo, ')
          ..write('categoria: $categoria, ')
          ..write('fixada: $fixada, ')
          ..write('capa: $capa, ')
          ..write('icone: $icone, ')
          ..write('tema: $tema, ')
          ..write('criadaEm: $criadaEm, ')
          ..write('mudouEm: $mudouEm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AjustesTable extends Ajustes with TableInfo<$AjustesTable, Ajuste> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AjustesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _chaveMeta = const VerificationMeta('chave');
  @override
  late final GeneratedColumn<String> chave = GeneratedColumn<String>(
    'chave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<String> valor = GeneratedColumn<String>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [chave, valor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ajustes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Ajuste> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('chave')) {
      context.handle(
        _chaveMeta,
        chave.isAcceptableOrUnknown(data['chave']!, _chaveMeta),
      );
    } else if (isInserting) {
      context.missing(_chaveMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {chave};
  @override
  Ajuste map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ajuste(
      chave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chave'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valor'],
      )!,
    );
  }

  @override
  $AjustesTable createAlias(String alias) {
    return $AjustesTable(attachedDatabase, alias);
  }
}

class Ajuste extends DataClass implements Insertable<Ajuste> {
  final String chave;
  final String valor;
  const Ajuste({required this.chave, required this.valor});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['chave'] = Variable<String>(chave);
    map['valor'] = Variable<String>(valor);
    return map;
  }

  AjustesCompanion toCompanion(bool nullToAbsent) {
    return AjustesCompanion(chave: Value(chave), valor: Value(valor));
  }

  factory Ajuste.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ajuste(
      chave: serializer.fromJson<String>(json['chave']),
      valor: serializer.fromJson<String>(json['valor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'chave': serializer.toJson<String>(chave),
      'valor': serializer.toJson<String>(valor),
    };
  }

  Ajuste copyWith({String? chave, String? valor}) =>
      Ajuste(chave: chave ?? this.chave, valor: valor ?? this.valor);
  Ajuste copyWithCompanion(AjustesCompanion data) {
    return Ajuste(
      chave: data.chave.present ? data.chave.value : this.chave,
      valor: data.valor.present ? data.valor.value : this.valor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ajuste(')
          ..write('chave: $chave, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(chave, valor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ajuste &&
          other.chave == this.chave &&
          other.valor == this.valor);
}

class AjustesCompanion extends UpdateCompanion<Ajuste> {
  final Value<String> chave;
  final Value<String> valor;
  final Value<int> rowid;
  const AjustesCompanion({
    this.chave = const Value.absent(),
    this.valor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AjustesCompanion.insert({
    required String chave,
    required String valor,
    this.rowid = const Value.absent(),
  }) : chave = Value(chave),
       valor = Value(valor);
  static Insertable<Ajuste> custom({
    Expression<String>? chave,
    Expression<String>? valor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (chave != null) 'chave': chave,
      if (valor != null) 'valor': valor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AjustesCompanion copyWith({
    Value<String>? chave,
    Value<String>? valor,
    Value<int>? rowid,
  }) {
    return AjustesCompanion(
      chave: chave ?? this.chave,
      valor: valor ?? this.valor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (chave.present) {
      map['chave'] = Variable<String>(chave.value);
    }
    if (valor.present) {
      map['valor'] = Variable<String>(valor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AjustesCompanion(')
          ..write('chave: $chave, ')
          ..write('valor: $valor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SincroniasTable extends Sincronias
    with TableInfo<$SincroniasTable, Sincronia> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SincroniasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _daquiMeta = const VerificationMeta('daqui');
  @override
  late final GeneratedColumn<String> daqui = GeneratedColumn<String>(
    'daqui',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _delaMeta = const VerificationMeta('dela');
  @override
  late final GeneratedColumn<String> dela = GeneratedColumn<String>(
    'dela',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conflitoMeta = const VerificationMeta(
    'conflito',
  );
  @override
  late final GeneratedColumn<String> conflito = GeneratedColumn<String>(
    'conflito',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [nome, daqui, dela, conflito];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sincronias';
  @override
  VerificationContext validateIntegrity(
    Insertable<Sincronia> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('daqui')) {
      context.handle(
        _daquiMeta,
        daqui.isAcceptableOrUnknown(data['daqui']!, _daquiMeta),
      );
    } else if (isInserting) {
      context.missing(_daquiMeta);
    }
    if (data.containsKey('dela')) {
      context.handle(
        _delaMeta,
        dela.isAcceptableOrUnknown(data['dela']!, _delaMeta),
      );
    } else if (isInserting) {
      context.missing(_delaMeta);
    }
    if (data.containsKey('conflito')) {
      context.handle(
        _conflitoMeta,
        conflito.isAcceptableOrUnknown(data['conflito']!, _conflitoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {nome};
  @override
  Sincronia map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sincronia(
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      daqui: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}daqui'],
      )!,
      dela: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dela'],
      )!,
      conflito: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conflito'],
      )!,
    );
  }

  @override
  $SincroniasTable createAlias(String alias) {
    return $SincroniasTable(attachedDatabase, alias);
  }
}

class Sincronia extends DataClass implements Insertable<Sincronia> {
  final String nome;

  /// Marca do conteúdo neste celular e no Drive.
  final String daqui;
  final String dela;

  /// A versão do outro aparelho, até a pessoa escolher qual fica.
  final String conflito;
  const Sincronia({
    required this.nome,
    required this.daqui,
    required this.dela,
    required this.conflito,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['nome'] = Variable<String>(nome);
    map['daqui'] = Variable<String>(daqui);
    map['dela'] = Variable<String>(dela);
    map['conflito'] = Variable<String>(conflito);
    return map;
  }

  SincroniasCompanion toCompanion(bool nullToAbsent) {
    return SincroniasCompanion(
      nome: Value(nome),
      daqui: Value(daqui),
      dela: Value(dela),
      conflito: Value(conflito),
    );
  }

  factory Sincronia.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sincronia(
      nome: serializer.fromJson<String>(json['nome']),
      daqui: serializer.fromJson<String>(json['daqui']),
      dela: serializer.fromJson<String>(json['dela']),
      conflito: serializer.fromJson<String>(json['conflito']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'nome': serializer.toJson<String>(nome),
      'daqui': serializer.toJson<String>(daqui),
      'dela': serializer.toJson<String>(dela),
      'conflito': serializer.toJson<String>(conflito),
    };
  }

  Sincronia copyWith({
    String? nome,
    String? daqui,
    String? dela,
    String? conflito,
  }) => Sincronia(
    nome: nome ?? this.nome,
    daqui: daqui ?? this.daqui,
    dela: dela ?? this.dela,
    conflito: conflito ?? this.conflito,
  );
  Sincronia copyWithCompanion(SincroniasCompanion data) {
    return Sincronia(
      nome: data.nome.present ? data.nome.value : this.nome,
      daqui: data.daqui.present ? data.daqui.value : this.daqui,
      dela: data.dela.present ? data.dela.value : this.dela,
      conflito: data.conflito.present ? data.conflito.value : this.conflito,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sincronia(')
          ..write('nome: $nome, ')
          ..write('daqui: $daqui, ')
          ..write('dela: $dela, ')
          ..write('conflito: $conflito')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(nome, daqui, dela, conflito);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sincronia &&
          other.nome == this.nome &&
          other.daqui == this.daqui &&
          other.dela == this.dela &&
          other.conflito == this.conflito);
}

class SincroniasCompanion extends UpdateCompanion<Sincronia> {
  final Value<String> nome;
  final Value<String> daqui;
  final Value<String> dela;
  final Value<String> conflito;
  final Value<int> rowid;
  const SincroniasCompanion({
    this.nome = const Value.absent(),
    this.daqui = const Value.absent(),
    this.dela = const Value.absent(),
    this.conflito = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SincroniasCompanion.insert({
    required String nome,
    required String daqui,
    required String dela,
    this.conflito = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nome = Value(nome),
       daqui = Value(daqui),
       dela = Value(dela);
  static Insertable<Sincronia> custom({
    Expression<String>? nome,
    Expression<String>? daqui,
    Expression<String>? dela,
    Expression<String>? conflito,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (nome != null) 'nome': nome,
      if (daqui != null) 'daqui': daqui,
      if (dela != null) 'dela': dela,
      if (conflito != null) 'conflito': conflito,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SincroniasCompanion copyWith({
    Value<String>? nome,
    Value<String>? daqui,
    Value<String>? dela,
    Value<String>? conflito,
    Value<int>? rowid,
  }) {
    return SincroniasCompanion(
      nome: nome ?? this.nome,
      daqui: daqui ?? this.daqui,
      dela: dela ?? this.dela,
      conflito: conflito ?? this.conflito,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (daqui.present) {
      map['daqui'] = Variable<String>(daqui.value);
    }
    if (dela.present) {
      map['dela'] = Variable<String>(dela.value);
    }
    if (conflito.present) {
      map['conflito'] = Variable<String>(conflito.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SincroniasCompanion(')
          ..write('nome: $nome, ')
          ..write('daqui: $daqui, ')
          ..write('dela: $dela, ')
          ..write('conflito: $conflito, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$Banco extends GeneratedDatabase {
  _$Banco(QueryExecutor e) : super(e);
  $BancoManager get managers => $BancoManager(this);
  late final $CategoriasTable categorias = $CategoriasTable(this);
  late final $LembretesTable lembretes = $LembretesTable(this);
  late final $FeitosTable feitos = $FeitosTable(this);
  late final $NotasTable notas = $NotasTable(this);
  late final $AjustesTable ajustes = $AjustesTable(this);
  late final $SincroniasTable sincronias = $SincroniasTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    categorias,
    lembretes,
    feitos,
    notas,
    ajustes,
    sincronias,
  ];
}

typedef $$CategoriasTableCreateCompanionBuilder =
    CategoriasCompanion Function({
      required String id,
      required String nome,
      required String icone,
      required int ordem,
      Value<int> rowid,
    });
typedef $$CategoriasTableUpdateCompanionBuilder =
    CategoriasCompanion Function({
      Value<String> id,
      Value<String> nome,
      Value<String> icone,
      Value<int> ordem,
      Value<int> rowid,
    });

class $$CategoriasTableFilterComposer
    extends Composer<_$Banco, $CategoriasTable> {
  $$CategoriasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icone => $composableBuilder(
    column: $table.icone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoriasTableOrderingComposer
    extends Composer<_$Banco, $CategoriasTable> {
  $$CategoriasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icone => $composableBuilder(
    column: $table.icone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriasTableAnnotationComposer
    extends Composer<_$Banco, $CategoriasTable> {
  $$CategoriasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get icone =>
      $composableBuilder(column: $table.icone, builder: (column) => column);

  GeneratedColumn<int> get ordem =>
      $composableBuilder(column: $table.ordem, builder: (column) => column);
}

class $$CategoriasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $CategoriasTable,
          Categoria,
          $$CategoriasTableFilterComposer,
          $$CategoriasTableOrderingComposer,
          $$CategoriasTableAnnotationComposer,
          $$CategoriasTableCreateCompanionBuilder,
          $$CategoriasTableUpdateCompanionBuilder,
          (Categoria, BaseReferences<_$Banco, $CategoriasTable, Categoria>),
          Categoria,
          PrefetchHooks Function()
        > {
  $$CategoriasTableTableManager(_$Banco db, $CategoriasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String> icone = const Value.absent(),
                Value<int> ordem = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriasCompanion(
                id: id,
                nome: nome,
                icone: icone,
                ordem: ordem,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nome,
                required String icone,
                required int ordem,
                Value<int> rowid = const Value.absent(),
              }) => CategoriasCompanion.insert(
                id: id,
                nome: nome,
                icone: icone,
                ordem: ordem,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoriasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $CategoriasTable,
      Categoria,
      $$CategoriasTableFilterComposer,
      $$CategoriasTableOrderingComposer,
      $$CategoriasTableAnnotationComposer,
      $$CategoriasTableCreateCompanionBuilder,
      $$CategoriasTableUpdateCompanionBuilder,
      (Categoria, BaseReferences<_$Banco, $CategoriasTable, Categoria>),
      Categoria,
      PrefetchHooks Function()
    >;
typedef $$LembretesTableCreateCompanionBuilder =
    LembretesCompanion Function({
      required String id,
      required String titulo,
      required String dia,
      required int hora,
      Value<int> avisar,
      Value<String> repetir,
      Value<String> local,
      Value<double?> lat,
      Value<double?> lon,
      Value<String> avisaLocal,
      Value<String> anotacao,
      Value<String> modoAviso,
      Value<String?> notaId,
      Value<String> icone,
      Value<String> fotos,
      required DateTime mudouEm,
      Value<int> rowid,
    });
typedef $$LembretesTableUpdateCompanionBuilder =
    LembretesCompanion Function({
      Value<String> id,
      Value<String> titulo,
      Value<String> dia,
      Value<int> hora,
      Value<int> avisar,
      Value<String> repetir,
      Value<String> local,
      Value<double?> lat,
      Value<double?> lon,
      Value<String> avisaLocal,
      Value<String> anotacao,
      Value<String> modoAviso,
      Value<String?> notaId,
      Value<String> icone,
      Value<String> fotos,
      Value<DateTime> mudouEm,
      Value<int> rowid,
    });

class $$LembretesTableFilterComposer
    extends Composer<_$Banco, $LembretesTable> {
  $$LembretesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dia => $composableBuilder(
    column: $table.dia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hora => $composableBuilder(
    column: $table.hora,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get avisar => $composableBuilder(
    column: $table.avisar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repetir => $composableBuilder(
    column: $table.repetir,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get local => $composableBuilder(
    column: $table.local,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avisaLocal => $composableBuilder(
    column: $table.avisaLocal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anotacao => $composableBuilder(
    column: $table.anotacao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modoAviso => $composableBuilder(
    column: $table.modoAviso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notaId => $composableBuilder(
    column: $table.notaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icone => $composableBuilder(
    column: $table.icone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fotos => $composableBuilder(
    column: $table.fotos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get mudouEm => $composableBuilder(
    column: $table.mudouEm,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LembretesTableOrderingComposer
    extends Composer<_$Banco, $LembretesTable> {
  $$LembretesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dia => $composableBuilder(
    column: $table.dia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hora => $composableBuilder(
    column: $table.hora,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get avisar => $composableBuilder(
    column: $table.avisar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repetir => $composableBuilder(
    column: $table.repetir,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get local => $composableBuilder(
    column: $table.local,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avisaLocal => $composableBuilder(
    column: $table.avisaLocal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anotacao => $composableBuilder(
    column: $table.anotacao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modoAviso => $composableBuilder(
    column: $table.modoAviso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notaId => $composableBuilder(
    column: $table.notaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icone => $composableBuilder(
    column: $table.icone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fotos => $composableBuilder(
    column: $table.fotos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get mudouEm => $composableBuilder(
    column: $table.mudouEm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LembretesTableAnnotationComposer
    extends Composer<_$Banco, $LembretesTable> {
  $$LembretesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get titulo =>
      $composableBuilder(column: $table.titulo, builder: (column) => column);

  GeneratedColumn<String> get dia =>
      $composableBuilder(column: $table.dia, builder: (column) => column);

  GeneratedColumn<int> get hora =>
      $composableBuilder(column: $table.hora, builder: (column) => column);

  GeneratedColumn<int> get avisar =>
      $composableBuilder(column: $table.avisar, builder: (column) => column);

  GeneratedColumn<String> get repetir =>
      $composableBuilder(column: $table.repetir, builder: (column) => column);

  GeneratedColumn<String> get local =>
      $composableBuilder(column: $table.local, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lon =>
      $composableBuilder(column: $table.lon, builder: (column) => column);

  GeneratedColumn<String> get avisaLocal => $composableBuilder(
    column: $table.avisaLocal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get anotacao =>
      $composableBuilder(column: $table.anotacao, builder: (column) => column);

  GeneratedColumn<String> get modoAviso =>
      $composableBuilder(column: $table.modoAviso, builder: (column) => column);

  GeneratedColumn<String> get notaId =>
      $composableBuilder(column: $table.notaId, builder: (column) => column);

  GeneratedColumn<String> get icone =>
      $composableBuilder(column: $table.icone, builder: (column) => column);

  GeneratedColumn<String> get fotos =>
      $composableBuilder(column: $table.fotos, builder: (column) => column);

  GeneratedColumn<DateTime> get mudouEm =>
      $composableBuilder(column: $table.mudouEm, builder: (column) => column);
}

class $$LembretesTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $LembretesTable,
          Lembrete,
          $$LembretesTableFilterComposer,
          $$LembretesTableOrderingComposer,
          $$LembretesTableAnnotationComposer,
          $$LembretesTableCreateCompanionBuilder,
          $$LembretesTableUpdateCompanionBuilder,
          (Lembrete, BaseReferences<_$Banco, $LembretesTable, Lembrete>),
          Lembrete,
          PrefetchHooks Function()
        > {
  $$LembretesTableTableManager(_$Banco db, $LembretesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LembretesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LembretesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LembretesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> titulo = const Value.absent(),
                Value<String> dia = const Value.absent(),
                Value<int> hora = const Value.absent(),
                Value<int> avisar = const Value.absent(),
                Value<String> repetir = const Value.absent(),
                Value<String> local = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lon = const Value.absent(),
                Value<String> avisaLocal = const Value.absent(),
                Value<String> anotacao = const Value.absent(),
                Value<String> modoAviso = const Value.absent(),
                Value<String?> notaId = const Value.absent(),
                Value<String> icone = const Value.absent(),
                Value<String> fotos = const Value.absent(),
                Value<DateTime> mudouEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LembretesCompanion(
                id: id,
                titulo: titulo,
                dia: dia,
                hora: hora,
                avisar: avisar,
                repetir: repetir,
                local: local,
                lat: lat,
                lon: lon,
                avisaLocal: avisaLocal,
                anotacao: anotacao,
                modoAviso: modoAviso,
                notaId: notaId,
                icone: icone,
                fotos: fotos,
                mudouEm: mudouEm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String titulo,
                required String dia,
                required int hora,
                Value<int> avisar = const Value.absent(),
                Value<String> repetir = const Value.absent(),
                Value<String> local = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lon = const Value.absent(),
                Value<String> avisaLocal = const Value.absent(),
                Value<String> anotacao = const Value.absent(),
                Value<String> modoAviso = const Value.absent(),
                Value<String?> notaId = const Value.absent(),
                Value<String> icone = const Value.absent(),
                Value<String> fotos = const Value.absent(),
                required DateTime mudouEm,
                Value<int> rowid = const Value.absent(),
              }) => LembretesCompanion.insert(
                id: id,
                titulo: titulo,
                dia: dia,
                hora: hora,
                avisar: avisar,
                repetir: repetir,
                local: local,
                lat: lat,
                lon: lon,
                avisaLocal: avisaLocal,
                anotacao: anotacao,
                modoAviso: modoAviso,
                notaId: notaId,
                icone: icone,
                fotos: fotos,
                mudouEm: mudouEm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LembretesTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $LembretesTable,
      Lembrete,
      $$LembretesTableFilterComposer,
      $$LembretesTableOrderingComposer,
      $$LembretesTableAnnotationComposer,
      $$LembretesTableCreateCompanionBuilder,
      $$LembretesTableUpdateCompanionBuilder,
      (Lembrete, BaseReferences<_$Banco, $LembretesTable, Lembrete>),
      Lembrete,
      PrefetchHooks Function()
    >;
typedef $$FeitosTableCreateCompanionBuilder =
    FeitosCompanion Function({
      required String lembreteId,
      required DateTime quando,
      Value<bool> pulado,
      Value<int> rowid,
    });
typedef $$FeitosTableUpdateCompanionBuilder =
    FeitosCompanion Function({
      Value<String> lembreteId,
      Value<DateTime> quando,
      Value<bool> pulado,
      Value<int> rowid,
    });

class $$FeitosTableFilterComposer extends Composer<_$Banco, $FeitosTable> {
  $$FeitosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get lembreteId => $composableBuilder(
    column: $table.lembreteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get quando => $composableBuilder(
    column: $table.quando,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pulado => $composableBuilder(
    column: $table.pulado,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FeitosTableOrderingComposer extends Composer<_$Banco, $FeitosTable> {
  $$FeitosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get lembreteId => $composableBuilder(
    column: $table.lembreteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get quando => $composableBuilder(
    column: $table.quando,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pulado => $composableBuilder(
    column: $table.pulado,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FeitosTableAnnotationComposer extends Composer<_$Banco, $FeitosTable> {
  $$FeitosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get lembreteId => $composableBuilder(
    column: $table.lembreteId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get quando =>
      $composableBuilder(column: $table.quando, builder: (column) => column);

  GeneratedColumn<bool> get pulado =>
      $composableBuilder(column: $table.pulado, builder: (column) => column);
}

class $$FeitosTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $FeitosTable,
          Feito,
          $$FeitosTableFilterComposer,
          $$FeitosTableOrderingComposer,
          $$FeitosTableAnnotationComposer,
          $$FeitosTableCreateCompanionBuilder,
          $$FeitosTableUpdateCompanionBuilder,
          (Feito, BaseReferences<_$Banco, $FeitosTable, Feito>),
          Feito,
          PrefetchHooks Function()
        > {
  $$FeitosTableTableManager(_$Banco db, $FeitosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FeitosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FeitosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FeitosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> lembreteId = const Value.absent(),
                Value<DateTime> quando = const Value.absent(),
                Value<bool> pulado = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FeitosCompanion(
                lembreteId: lembreteId,
                quando: quando,
                pulado: pulado,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String lembreteId,
                required DateTime quando,
                Value<bool> pulado = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FeitosCompanion.insert(
                lembreteId: lembreteId,
                quando: quando,
                pulado: pulado,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FeitosTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $FeitosTable,
      Feito,
      $$FeitosTableFilterComposer,
      $$FeitosTableOrderingComposer,
      $$FeitosTableAnnotationComposer,
      $$FeitosTableCreateCompanionBuilder,
      $$FeitosTableUpdateCompanionBuilder,
      (Feito, BaseReferences<_$Banco, $FeitosTable, Feito>),
      Feito,
      PrefetchHooks Function()
    >;
typedef $$NotasTableCreateCompanionBuilder =
    NotasCompanion Function({
      required String id,
      required String titulo,
      required String corpo,
      Value<String> categoria,
      Value<bool> fixada,
      Value<String> capa,
      Value<String> icone,
      Value<String> tema,
      required DateTime criadaEm,
      required DateTime mudouEm,
      Value<int> rowid,
    });
typedef $$NotasTableUpdateCompanionBuilder =
    NotasCompanion Function({
      Value<String> id,
      Value<String> titulo,
      Value<String> corpo,
      Value<String> categoria,
      Value<bool> fixada,
      Value<String> capa,
      Value<String> icone,
      Value<String> tema,
      Value<DateTime> criadaEm,
      Value<DateTime> mudouEm,
      Value<int> rowid,
    });

class $$NotasTableFilterComposer extends Composer<_$Banco, $NotasTable> {
  $$NotasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get corpo => $composableBuilder(
    column: $table.corpo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoria => $composableBuilder(
    column: $table.categoria,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fixada => $composableBuilder(
    column: $table.fixada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get capa => $composableBuilder(
    column: $table.capa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icone => $composableBuilder(
    column: $table.icone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tema => $composableBuilder(
    column: $table.tema,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get criadaEm => $composableBuilder(
    column: $table.criadaEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get mudouEm => $composableBuilder(
    column: $table.mudouEm,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotasTableOrderingComposer extends Composer<_$Banco, $NotasTable> {
  $$NotasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get corpo => $composableBuilder(
    column: $table.corpo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoria => $composableBuilder(
    column: $table.categoria,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fixada => $composableBuilder(
    column: $table.fixada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get capa => $composableBuilder(
    column: $table.capa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icone => $composableBuilder(
    column: $table.icone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tema => $composableBuilder(
    column: $table.tema,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get criadaEm => $composableBuilder(
    column: $table.criadaEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get mudouEm => $composableBuilder(
    column: $table.mudouEm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotasTableAnnotationComposer extends Composer<_$Banco, $NotasTable> {
  $$NotasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get titulo =>
      $composableBuilder(column: $table.titulo, builder: (column) => column);

  GeneratedColumn<String> get corpo =>
      $composableBuilder(column: $table.corpo, builder: (column) => column);

  GeneratedColumn<String> get categoria =>
      $composableBuilder(column: $table.categoria, builder: (column) => column);

  GeneratedColumn<bool> get fixada =>
      $composableBuilder(column: $table.fixada, builder: (column) => column);

  GeneratedColumn<String> get capa =>
      $composableBuilder(column: $table.capa, builder: (column) => column);

  GeneratedColumn<String> get icone =>
      $composableBuilder(column: $table.icone, builder: (column) => column);

  GeneratedColumn<String> get tema =>
      $composableBuilder(column: $table.tema, builder: (column) => column);

  GeneratedColumn<DateTime> get criadaEm =>
      $composableBuilder(column: $table.criadaEm, builder: (column) => column);

  GeneratedColumn<DateTime> get mudouEm =>
      $composableBuilder(column: $table.mudouEm, builder: (column) => column);
}

class $$NotasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $NotasTable,
          Nota,
          $$NotasTableFilterComposer,
          $$NotasTableOrderingComposer,
          $$NotasTableAnnotationComposer,
          $$NotasTableCreateCompanionBuilder,
          $$NotasTableUpdateCompanionBuilder,
          (Nota, BaseReferences<_$Banco, $NotasTable, Nota>),
          Nota,
          PrefetchHooks Function()
        > {
  $$NotasTableTableManager(_$Banco db, $NotasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> titulo = const Value.absent(),
                Value<String> corpo = const Value.absent(),
                Value<String> categoria = const Value.absent(),
                Value<bool> fixada = const Value.absent(),
                Value<String> capa = const Value.absent(),
                Value<String> icone = const Value.absent(),
                Value<String> tema = const Value.absent(),
                Value<DateTime> criadaEm = const Value.absent(),
                Value<DateTime> mudouEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotasCompanion(
                id: id,
                titulo: titulo,
                corpo: corpo,
                categoria: categoria,
                fixada: fixada,
                capa: capa,
                icone: icone,
                tema: tema,
                criadaEm: criadaEm,
                mudouEm: mudouEm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String titulo,
                required String corpo,
                Value<String> categoria = const Value.absent(),
                Value<bool> fixada = const Value.absent(),
                Value<String> capa = const Value.absent(),
                Value<String> icone = const Value.absent(),
                Value<String> tema = const Value.absent(),
                required DateTime criadaEm,
                required DateTime mudouEm,
                Value<int> rowid = const Value.absent(),
              }) => NotasCompanion.insert(
                id: id,
                titulo: titulo,
                corpo: corpo,
                categoria: categoria,
                fixada: fixada,
                capa: capa,
                icone: icone,
                tema: tema,
                criadaEm: criadaEm,
                mudouEm: mudouEm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $NotasTable,
      Nota,
      $$NotasTableFilterComposer,
      $$NotasTableOrderingComposer,
      $$NotasTableAnnotationComposer,
      $$NotasTableCreateCompanionBuilder,
      $$NotasTableUpdateCompanionBuilder,
      (Nota, BaseReferences<_$Banco, $NotasTable, Nota>),
      Nota,
      PrefetchHooks Function()
    >;
typedef $$AjustesTableCreateCompanionBuilder =
    AjustesCompanion Function({
      required String chave,
      required String valor,
      Value<int> rowid,
    });
typedef $$AjustesTableUpdateCompanionBuilder =
    AjustesCompanion Function({
      Value<String> chave,
      Value<String> valor,
      Value<int> rowid,
    });

class $$AjustesTableFilterComposer extends Composer<_$Banco, $AjustesTable> {
  $$AjustesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get chave => $composableBuilder(
    column: $table.chave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AjustesTableOrderingComposer extends Composer<_$Banco, $AjustesTable> {
  $$AjustesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get chave => $composableBuilder(
    column: $table.chave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AjustesTableAnnotationComposer
    extends Composer<_$Banco, $AjustesTable> {
  $$AjustesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get chave =>
      $composableBuilder(column: $table.chave, builder: (column) => column);

  GeneratedColumn<String> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);
}

class $$AjustesTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $AjustesTable,
          Ajuste,
          $$AjustesTableFilterComposer,
          $$AjustesTableOrderingComposer,
          $$AjustesTableAnnotationComposer,
          $$AjustesTableCreateCompanionBuilder,
          $$AjustesTableUpdateCompanionBuilder,
          (Ajuste, BaseReferences<_$Banco, $AjustesTable, Ajuste>),
          Ajuste,
          PrefetchHooks Function()
        > {
  $$AjustesTableTableManager(_$Banco db, $AjustesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AjustesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AjustesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AjustesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> chave = const Value.absent(),
                Value<String> valor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AjustesCompanion(chave: chave, valor: valor, rowid: rowid),
          createCompanionCallback:
              ({
                required String chave,
                required String valor,
                Value<int> rowid = const Value.absent(),
              }) => AjustesCompanion.insert(
                chave: chave,
                valor: valor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AjustesTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $AjustesTable,
      Ajuste,
      $$AjustesTableFilterComposer,
      $$AjustesTableOrderingComposer,
      $$AjustesTableAnnotationComposer,
      $$AjustesTableCreateCompanionBuilder,
      $$AjustesTableUpdateCompanionBuilder,
      (Ajuste, BaseReferences<_$Banco, $AjustesTable, Ajuste>),
      Ajuste,
      PrefetchHooks Function()
    >;
typedef $$SincroniasTableCreateCompanionBuilder =
    SincroniasCompanion Function({
      required String nome,
      required String daqui,
      required String dela,
      Value<String> conflito,
      Value<int> rowid,
    });
typedef $$SincroniasTableUpdateCompanionBuilder =
    SincroniasCompanion Function({
      Value<String> nome,
      Value<String> daqui,
      Value<String> dela,
      Value<String> conflito,
      Value<int> rowid,
    });

class $$SincroniasTableFilterComposer
    extends Composer<_$Banco, $SincroniasTable> {
  $$SincroniasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get daqui => $composableBuilder(
    column: $table.daqui,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dela => $composableBuilder(
    column: $table.dela,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conflito => $composableBuilder(
    column: $table.conflito,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SincroniasTableOrderingComposer
    extends Composer<_$Banco, $SincroniasTable> {
  $$SincroniasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get daqui => $composableBuilder(
    column: $table.daqui,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dela => $composableBuilder(
    column: $table.dela,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conflito => $composableBuilder(
    column: $table.conflito,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SincroniasTableAnnotationComposer
    extends Composer<_$Banco, $SincroniasTable> {
  $$SincroniasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get daqui =>
      $composableBuilder(column: $table.daqui, builder: (column) => column);

  GeneratedColumn<String> get dela =>
      $composableBuilder(column: $table.dela, builder: (column) => column);

  GeneratedColumn<String> get conflito =>
      $composableBuilder(column: $table.conflito, builder: (column) => column);
}

class $$SincroniasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $SincroniasTable,
          Sincronia,
          $$SincroniasTableFilterComposer,
          $$SincroniasTableOrderingComposer,
          $$SincroniasTableAnnotationComposer,
          $$SincroniasTableCreateCompanionBuilder,
          $$SincroniasTableUpdateCompanionBuilder,
          (Sincronia, BaseReferences<_$Banco, $SincroniasTable, Sincronia>),
          Sincronia,
          PrefetchHooks Function()
        > {
  $$SincroniasTableTableManager(_$Banco db, $SincroniasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SincroniasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SincroniasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SincroniasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> nome = const Value.absent(),
                Value<String> daqui = const Value.absent(),
                Value<String> dela = const Value.absent(),
                Value<String> conflito = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SincroniasCompanion(
                nome: nome,
                daqui: daqui,
                dela: dela,
                conflito: conflito,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String nome,
                required String daqui,
                required String dela,
                Value<String> conflito = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SincroniasCompanion.insert(
                nome: nome,
                daqui: daqui,
                dela: dela,
                conflito: conflito,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SincroniasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $SincroniasTable,
      Sincronia,
      $$SincroniasTableFilterComposer,
      $$SincroniasTableOrderingComposer,
      $$SincroniasTableAnnotationComposer,
      $$SincroniasTableCreateCompanionBuilder,
      $$SincroniasTableUpdateCompanionBuilder,
      (Sincronia, BaseReferences<_$Banco, $SincroniasTable, Sincronia>),
      Sincronia,
      PrefetchHooks Function()
    >;

class $BancoManager {
  final _$Banco _db;
  $BancoManager(this._db);
  $$CategoriasTableTableManager get categorias =>
      $$CategoriasTableTableManager(_db, _db.categorias);
  $$LembretesTableTableManager get lembretes =>
      $$LembretesTableTableManager(_db, _db.lembretes);
  $$FeitosTableTableManager get feitos =>
      $$FeitosTableTableManager(_db, _db.feitos);
  $$NotasTableTableManager get notas =>
      $$NotasTableTableManager(_db, _db.notas);
  $$AjustesTableTableManager get ajustes =>
      $$AjustesTableTableManager(_db, _db.ajustes);
  $$SincroniasTableTableManager get sincronias =>
      $$SincroniasTableTableManager(_db, _db.sincronias);
}
