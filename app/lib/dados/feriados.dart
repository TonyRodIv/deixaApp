import '../base/frase/datas.dart';
import '../base/frase/leitor.dart' show semAcento;
import '../base/icones/icone_do_texto.dart';
import '../base/icones/icone_duotone.dart';
import '../nativo/nativo.dart';

/// Uma data do Brasil que se repete todo ano.
class DataBrasileira {
  const DataBrasileira(
    this.id,
    this.nome,
    this.icone,
    this.quando,
    this.pistas, {
    this.feriado = false,
  });

  final String id;
  final String nome;
  final Duotone icone;
  final DateTime Function(int ano) quando;

  /// Como outros calendários chamam a mesma data, em qualquer língua.
  final String pistas;

  /// Feriado nacional. As outras são comemorativas ou ponto facultativo.
  final bool feriado;
}

/// Domingo de Páscoa, pelo cálculo gregoriano.
DateTime pascoa(int ano) {
  final a = ano % 19, b = ano ~/ 100, c = ano % 100;
  final d = b ~/ 4, e = b % 4, f = (b + 8) ~/ 25;
  final g = (b - f + 1) ~/ 3;
  final h = (19 * a + b - d - g + 15) % 30;
  final i = c ~/ 4, k = c % 4;
  final l = (32 + 2 * e + 2 * i - h - k) % 7;
  final m = (a + 11 * h + 22 * l) ~/ 451;
  final n = h + l - 7 * m + 114;
  return DateTime(ano, n ~/ 31, n % 31 + 1);
}

DateTime _segundoDomingo(int ano, int mes) {
  final um = DateTime(ano, mes);
  return maisDias(um, (7 - diaDaSemana(um)) % 7 + 7);
}

final datasBrasileiras = <DataBrasileira>[
  DataBrasileira(
    'anonovo',
    'Ano-novo',
    Duotone.anonovo,
    (a) => DateTime(a),
    r'^ano novo|confraternizacao universal|^new year s day|^ano nuevo',
    feriado: true,
  ),
  DataBrasileira(
    'segundadecarnaval',
    'Segunda de Carnaval',
    Duotone.carnaval,
    (a) => maisDias(pascoa(a), -48),
    'carnaval|carnival',
  ),
  DataBrasileira(
    'carnaval',
    'Carnaval',
    Duotone.carnaval,
    (a) => maisDias(pascoa(a), -47),
    'carnaval|carnival|mardi gras',
  ),
  DataBrasileira(
    'cinzas',
    'Quarta-feira de Cinzas',
    Duotone.fe,
    (a) => maisDias(pascoa(a), -46),
    'cinzas|carnival end|ash wednesday|ceniza',
  ),
  DataBrasileira(
    'mulher',
    'Dia da Mulher',
    Duotone.coracao,
    (a) => DateTime(a, 3, 8),
    'dia (internacional )?da mulher|women s day|dia de la mujer',
  ),
  DataBrasileira(
    'paixao',
    'Sexta-feira Santa',
    Duotone.fe,
    (a) => maisDias(pascoa(a), -2),
    'sexta feira santa|paixao de cristo|good friday|viernes santo',
    feriado: true,
  ),
  DataBrasileira(
    'pascoa',
    'Páscoa',
    Duotone.pascoa,
    pascoa,
    'pascoa|easter|pascua',
  ),
  DataBrasileira(
    'tiradentes',
    'Tiradentes',
    Duotone.brasil,
    (a) => DateTime(a, 4, 21),
    'tiradentes',
    feriado: true,
  ),
  DataBrasileira(
    'trabalho',
    'Dia do Trabalho',
    Duotone.projetos,
    (a) => DateTime(a, 5),
    'dia do trabalh|labou?r day|may day|dia del trabaj',
    feriado: true,
  ),
  DataBrasileira(
    'maes',
    'Dia das Mães',
    Duotone.coracao,
    (a) => _segundoDomingo(a, 5),
    'dia das maes|mother s day|dia de la madre',
  ),
  DataBrasileira(
    'corpuschristi',
    'Corpus Christi',
    Duotone.fe,
    (a) => maisDias(pascoa(a), 60),
    'corpus christi|corpo de deus',
  ),
  DataBrasileira(
    'namorados',
    'Dia dos Namorados',
    Duotone.coracao,
    (a) => DateTime(a, 6, 12),
    'dia dos namorados|valentine',
  ),
  DataBrasileira(
    'saojoao',
    'São João',
    Duotone.saojoao,
    (a) => DateTime(a, 6, 24),
    'sao joao|saint john|st john',
  ),
  DataBrasileira(
    'pais',
    'Dia dos Pais',
    Duotone.coracao,
    (a) => _segundoDomingo(a, 8),
    'dia dos pais|father s day|dia del padre',
  ),
  DataBrasileira(
    'independencia',
    'Independência do Brasil',
    Duotone.brasil,
    (a) => DateTime(a, 9, 7),
    '^independencia|dia da independencia|independence day',
    feriado: true,
  ),
  DataBrasileira(
    'aparecida',
    'Nossa Senhora Aparecida',
    Duotone.fe,
    (a) => DateTime(a, 10, 12),
    'aparecida',
    feriado: true,
  ),
  DataBrasileira(
    'criancas',
    'Dia das Crianças',
    Duotone.pipa,
    (a) => DateTime(a, 10, 12),
    'dia das criancas|children s day',
  ),
  DataBrasileira(
    'professor',
    'Dia do Professor',
    Duotone.estudo,
    (a) => DateTime(a, 10, 15),
    'dia d[oa]s? professor|teacher s day',
  ),
  DataBrasileira(
    'finados',
    'Finados',
    Duotone.vela,
    (a) => DateTime(a, 11, 2),
    'finados|all souls|difuntos',
    feriado: true,
  ),
  DataBrasileira(
    'republica',
    'Proclamação da República',
    Duotone.brasil,
    (a) => DateTime(a, 11, 15),
    'proclamacao da republica|republic (proclamation )?day',
    feriado: true,
  ),
  DataBrasileira(
    'conscienciaNegra',
    'Dia da Consciência Negra',
    Duotone.brasil,
    (a) => DateTime(a, 11, 20),
    'consciencia negra|black (awareness|consciousness)',
    feriado: true,
  ),
  DataBrasileira(
    'vesperadenatal',
    'Véspera de Natal',
    Duotone.natal,
    (a) => DateTime(a, 12, 24),
    'vespera de natal|christmas eve|nochebuena',
  ),
  DataBrasileira(
    'natal',
    'Natal',
    Duotone.natal,
    (a) => DateTime(a, 12, 25),
    r'^natal|dia de natal|^christmas( day)?$|navidad',
    feriado: true,
  ),
  DataBrasileira(
    'vesperadeanonovo',
    'Véspera de Ano-novo',
    Duotone.anonovo,
    (a) => DateTime(a, 12, 31),
    'vespera de ano novo|new year s eve|nochevieja|reveillon',
  ),
];

/// As datas do ano, prontas pra entrar na agenda.
List<EventoCelular> feriadosDoAno(int ano) => [
  for (final f in datasBrasileiras)
    EventoCelular.feriado(
      id: 'feriado:${f.id}',
      titulo: f.nome,
      dia: f.quando(ano),
      icone: f.icone,
      nacional: f.feriado,
    ),
];

String _limpo(String s) => semAcento(s)
    .replaceAll(RegExp(r'\(.*?\)'), ' ')
    .replaceAll(RegExp('[^a-z0-9]+'), ' ')
    .trim();

final _pistas = {for (final f in datasBrasileiras) f.id: RegExp(f.pistas)};

/// Que data brasileira este compromisso é, em qualquer língua. Vale o nome e
/// o dia juntos: o Dia das Mães de outro país não conta.
DataBrasileira? _qual(EventoCelular e) {
  if (!e.diaInteiro) return null;
  final nome = _limpo(e.titulo), dia = soDia(e.inicio);
  for (final f in datasBrasileiras) {
    if (f.quando(dia.year) == dia && _pistas[f.id]!.hasMatch(nome)) return f;
  }
  return null;
}

/// Tira do calendário do celular o que vem repetido:
///
/// - mesmo nome, no mesmo começo e fim, vindo de contas diferentes;
/// - o mesmo feriado em outra língua. Fica o português, se tiver;
/// - com [doApp], os feriados que o app já mostra com o ícone dele.
List<EventoCelular> semRepetidos(
  List<EventoCelular> eventos, {
  required bool doApp,
}) {
  // Nos calendários de feriado do Google, a mesma data de um país vem uma vez
  // por língua assinada.
  final linguas = <String, Set<String>>{};
  String casa(EventoCelular e) => '${e.pais} ${chaveDia(e.inicio)}';
  for (final e in eventos) {
    if (e.pais.isNotEmpty) (linguas[casa(e)] ??= {}).add(e.lingua);
  }
  final diasDoApp = <DateTime>{
    if (doApp)
      for (final a in {for (final e in eventos) e.inicio.year})
        for (final f in datasBrasileiras) f.quando(a),
  };

  final ficam = <String, EventoCelular>{};
  for (final e in eventos) {
    final data = _qual(e);
    if (doApp &&
        (data != null ||
            e.pais == 'brazilian' && diasDoApp.contains(soDia(e.inicio)))) {
      continue;
    }
    if (linguas[casa(e)] case final l? when e.pais.isNotEmpty) {
      final fica = l.contains('pt') ? 'pt' : l.first;
      if (e.lingua != fica) continue;
    }
    final chave = data != null
        ? '${data.id} ${chaveDia(e.inicio)}'
        : '${_limpo(e.titulo)} ${e.inicio.millisecondsSinceEpoch} '
              '${e.fim.millisecondsSinceEpoch}';
    final outro = ficam[chave];
    if (outro == null || _vale(e, data) > _vale(outro, data)) ficam[chave] = e;
  }
  return [
    for (final e in ficam.values)
      // Compromisso sem pista fica com o ícone do calendário.
      switch (iconePeloTexto(e.titulo)) {
        Duotone.geral when e.pais.isEmpty => e,
        final icone => e.com(icone),
      },
  ];
}

/// Entre dois iguais, fica o que tem mais o que mostrar.
int _vale(EventoCelular e, DataBrasileira? data) =>
    (e.link.isNotEmpty ? 4 : 0) +
    (e.pessoas.isNotEmpty ? 2 : 0) +
    (e.local.isNotEmpty ? 1 : 0) +
    (data != null &&
            _limpo(e.titulo).contains(_limpo(data.nome).split(' ').last)
        ? 1
        : 0);
