import 'package:deixa_app/base/frase/datas.dart';
import 'package:deixa_app/base/icones/icone_do_texto.dart';
import 'package:deixa_app/base/icones/icone_duotone.dart';
import 'package:deixa_app/base/icones/icone_vivo.dart';
import 'package:deixa_app/base/tema/tema.dart';
import 'package:deixa_app/dados/feriados.dart';
import 'package:deixa_app/dados/repositorio.dart';
import 'package:deixa_app/nativo/nativo.dart';
import 'package:flutter_test/flutter_test.dart';

const pt = 'pt.brazilian#holiday@group.v.calendar.google.com';
const ptBr = 'pt-br.brazilian#holiday@group.v.calendar.google.com';
const en = 'en.brazilian#holiday@group.v.calendar.google.com';

var _n = 0;
EventoCelular ev(
  String titulo,
  DateTime q, {
  String dono = '',
  bool dia = true,
  String? link,
}) => EventoCelular({
  'id': _n++,
  'titulo': titulo,
  'inicio': q.millisecondsSinceEpoch,
  'fim': (dia ? maisDias(q, 1) : q.add(const Duration(hours: 1)))
      .millisecondsSinceEpoch,
  'diaInteiro': dia,
  'dono': dono,
  'link': link,
});

List<String> nomes(List<EventoCelular> l) => [for (final e in l) e.titulo];

void main() {
  test('lê do calendário só os meses próximos', () {
    final cedo = janelaDoCalendario(DateTime(2026, 12, 22));
    expect(cedo.de, DateTime(2026, 11));
    expect(cedo.ate, DateTime(2027, 3));
    expect(janelaDoCalendario(DateTime(2026, 12, 25)).de, DateTime(2026, 12));
    expect(janelaDoCalendario(DateTime(2027, 1, 3)).de, DateTime(2026, 12));
  });

  test('evento do celular ganha ícone pelo nome', () {
    final l = semRepetidos([
      ev('Dentista', DateTime(2026, 12, 23, 9), dia: false),
      ev('Xpto', DateTime(2026, 12, 23, 10), dia: false),
    ], doApp: true);
    expect(l.first.icone, iconePeloTexto('Dentista'));
    expect(l.first.icone, isNot(Duotone.geral));
    expect(l.last.icone, isNull);
  });

  test('título da agenda', () {
    final hoje = DateTime(2026, 12, 22, 9);
    String t(DateTime d) => agendaDe(d, hoje);
    expect(t(DateTime(2026, 12, 22)), 'Agenda de hoje');
    expect(t(DateTime(2026, 12, 21)), 'Agenda de ontem');
    expect(t(DateTime(2026, 12, 25)), 'Agenda de sexta');
    expect(t(DateTime(2027)), '1º de janeiro de 27');
    expect(t(DateTime(2026, 1, 30)), '30 de janeiro de 26');
  });

  test('datas móveis', () {
    expect(pascoa(2026), DateTime(2026, 4, 5));
    expect(pascoa(2027), DateTime(2027, 3, 28));
    final d = {for (final f in datasBrasileiras) f.id: f.quando(2026)};
    expect(d['carnaval'], DateTime(2026, 2, 17));
    expect(d['cinzas'], DateTime(2026, 2, 18));
    expect(d['paixao'], DateTime(2026, 4, 3));
    expect(d['corpuschristi'], DateTime(2026, 6, 4));
    expect(d['maes'], DateTime(2026, 5, 10));
    expect(d['pais'], DateTime(2026, 8, 9));
  });

  // Como os calendários do Google escrevem, em 2026.
  final google = {
    (1, 1): ('Ano Novo', "New Year's Day"),
    (2, 13): ('Sexta-Feira de Carnaval', 'Carnival Friday'),
    (2, 16): ('Carnaval (Segunda-feira)', 'Carnival Monday'),
    (2, 17): ('Carnaval (Terça-feira)', 'Carnival Tuesday'),
    (2, 18): ('Cinzas (até 14 horas)', 'Carnival end (until 2pm)'),
    (4, 3): ('Paixão de Cristo', 'Good Friday'),
    (4, 5): ('Domingo de Páscoa', 'Easter Sunday'),
    (4, 21): ('Tiradentes', 'Tiradentes Day'),
    (5, 1): ('Dia do Trabalho', 'Labor Day'),
    (5, 10): ('Dia das Mães', "Mother's Day"),
    (6, 4): ('Corpo de Deus', 'Corpus Christi'),
    (6, 12): ('Dia dos Namorados', "Brazilian Valentine's Day"),
    (8, 9): ('Dia dos Pais', "Father's Day"),
    (9, 7): ('Independência', 'Independence Day'),
    (10, 12): (
      'Nossa Senhora de Aparecida',
      "Our Lady of Aparecida / Children's Day",
    ),
    (10, 15): ('Dia do Professor', "Teacher's Day"),
    (11, 2): ('Finados', "All Souls' Day"),
    (11, 15): ('Proclamação da República', 'Republic Proclamation Day'),
    (11, 20): ('Dia da Consciência Negra', 'Black Awareness Day'),
    (12, 24): (
      'Véspera de Natal (após às 13 horas)',
      'Christmas Eve (from 1pm)',
    ),
    (12, 25): ('Natal', 'Christmas Day'),
    (12, 31): (
      'Véspera de Ano Novo (após às 13 horas)',
      "New Year's Eve (from 1pm)",
    ),
  };
  List<EventoCelular> tudo({bool comDono = true}) => [
    for (final MapEntry(key: (m, d), value: (p, i)) in google.entries) ...[
      ev(i, DateTime(2026, m, d), dono: comDono ? en : ''),
      ev(p, DateTime(2026, m, d), dono: comDono ? pt : ''),
      ev(p, DateTime(2026, m, d), dono: comDono ? ptBr : ''),
    ],
  ];

  test('sem os feriados do app, fica um de cada, em português', () {
    expect(nomes(semRepetidos(tudo(), doApp: false)), [
      for (final (p, _) in google.values) p,
    ]);
  });

  test('com os feriados do app, os do celular saem', () {
    final l = semRepetidos(tudo(), doApp: true);
    expect(nomes(l), ['Sexta-Feira de Carnaval']);
    expect(l.single.icone, Duotone.carnaval);
  });

  test('reconhece pelo nome quando a conta não diz que é feriado', () {
    expect(nomes(semRepetidos(tudo(comDono: false), doApp: true)), [
      'Carnival Friday',
      'Sexta-Feira de Carnaval',
    ]);
  });

  test('repetido é nome e data iguais', () {
    final q = DateTime(2026, 12, 23, 15);
    final l = semRepetidos([
      ev('Dentista', q, dia: false),
      ev('dentista ', q, dia: false, link: 'https://meet.google.com/a'),
      ev('Dentista', q.add(const Duration(days: 7)), dia: false),
      ev('Mercado', q, dia: false),
    ], doApp: true);
    expect(nomes(l), ['Dentista', 'Dentista', 'Mercado']);
    expect(l.first.link, isNotEmpty);
  });

  test('o mesmo aniversário em dois calendários vira um', () {
    var d = 0;
    String um(String contatos, String agenda, {bool dia = true}) {
      final q = DateTime(2027, 3, ++d, dia ? 0 : 10);
      final l = semRepetidos([
        ev(contatos, soDia(q), dono: 'local.samsungbirthday'),
        ev(agenda, q, dono: 'eu@exemplo.com', dia: dia),
      ], doApp: true);
      return l.map((e) => e.titulo).join(' + ');
    }

    expect(
      um('Aniversário de Bella', 'aniversário da Bella'),
      'Aniversário de Bella',
    );
    expect(
      um('Aniversário de Luiza 𖹭', 'Aniversário de Ana Luiza'),
      'Aniversário de Ana Luiza',
    );
    expect(
      um('Aniversário de Mia Clara', 'Aniversário da Mia'),
      'Aniversário de Mia Clara',
    );
    expect(
      um('Aniversário de Julinha ⋆', 'Aniversário da Júlia'),
      'Aniversário da Júlia',
    );
    expect(
      um('Aniversário de Naluz', 'aniversário da Luz'),
      'Aniversário de Naluz',
    );
    expect(
      um('Aniversário de Mãe ❤️', 'Aniversário da minha mãe'),
      'Aniversário da minha mãe',
    );
    expect(
      um('Aniversário de Vovó ❤️', 'aniversário da minha avó ', dia: false),
      'Aniversário da minha avó',
    );
    expect(um('Meu aniversário', 'Parabéns!'), 'Meu aniversário');
    // Pessoas diferentes, ou outra coisa no mesmo dia, ficam.
    expect(
      um('Aniversário de Arthur', 'Aniversário da julianna'),
      'Aniversário de Arthur + Aniversário da Julianna',
    );
    expect(
      um('Aniversário de Bia', 'Festa de aniversário da Bia', dia: false),
      'Aniversário de Bia + Festa de aniversário da Bia',
    );
    final q = DateTime(2027, 4);
    expect(
      semRepetidos([
        ev('Aniversário de João', q, dono: 'eu@exemplo.com'),
        ev('Aniversário de João Gabriel', q, dono: 'eu@exemplo.com'),
      ], doApp: true),
      hasLength(2),
    );
  });

  test('não mexe no que só parece feriado', () {
    final l = [
      ev('Natal com a família', DateTime(2026, 12, 25, 12), dia: false),
      ev('Viagem pra Natal', DateTime(2026, 7, 10)),
      ev(
        'Independence Day',
        DateTime(2026, 7, 4),
        dono: 'en.usa#holiday@group.v.calendar.google.com',
      ),
    ];
    expect(semRepetidos(l, doApp: true), hasLength(3));
  });

  test('todo ícone tem desenho que a animação entende e gesto válido', () {
    for (final i in Duotone.values) {
      final camadas = CamadaDoIcone.de(i);
      expect(camadas, isNotEmpty, reason: i.name);
      expect(camadas.any((c) => c.segunda), i.cor2 != null, reason: i.name);
      for (final p in gestoDe(i)) {
        expect(
          p.camadas.every((n) => n < camadas.length),
          isTrue,
          reason: i.name,
        );
      }
      expect(IconeDuotone.pinta(i, Cores.claro), isNot(contains('{')));
    }
  });

  test('ícone pelo texto', () {
    expect(iconePeloTexto('Montar a árvore de Natal'), Duotone.natal);
    expect(iconePeloTexto('Comprar presente de natal'), Duotone.presente);
    expect(iconePeloTexto('Festa junina da escola'), Duotone.saojoao);
    expect(iconePeloTexto('Festa da Ana'), Duotone.aniversario);
    expect(iconePeloTexto('Roupa branca pro réveillon'), isNot(Duotone.geral));
    expect(iconePeloTexto('Trocar as velas do carro'), Duotone.carro);
  });
}
