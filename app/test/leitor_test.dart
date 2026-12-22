import 'dart:io';

import 'package:deixa_app/base/frase/leitor.dart';
import 'package:deixa_app/base/frase/repeticao.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final agora = DateTime(2026, 12, 22, 14);
  final linhas = File(
    '../docs/frases_teste.txt',
  ).readAsLinesSync().where((l) => l.contains('|') && !l.startsWith('#'));

  test('são 47 frases', () => expect(linhas.length, 47));
  for (final l in linhas) {
    final [frase, certa] = l.split('|');
    test(frase, () => expect(leFrase(frase, agora).resposta, certa));
  }

  test('título sai sem o dia e a hora', () {
    const casos = {
      'Ligar pra Ana amanhã 9h': 'Ligar pra Ana',
      'ligar para toninho proxima semana as 20h': 'Ligar para toninho',
      'tomar remédio todo dia às 8 da manhã': 'Tomar remédio',
      'médico as 10h45 quarta-feira': 'Médico',
      'Reunião com a Ana na sexta às 15h no escritório':
          'Reunião com a Ana no escritório',
    };
    casos.forEach((f, t) => expect(leFrase(f, agora).titulo, t));
  });

  test('repetição começa no dia certo', () {
    DateTime? d(String f) => leFrase(f, agora).dia;
    expect(d('academia toda segunda 7h'), DateTime(2026, 12, 28));
    expect(d('pagar aluguel todo dia 10'), DateTime(2027, 1, 10));
    expect(d('tomar remédio todo dia às 8h'), DateTime(2026, 12, 23));
    expect(d('tomar remédio todo dia às 20h'), DateTime(2026, 12, 22));
  });

  test('repetição cai nos dias certos', () {
    final ini = DateTime(2026, 1, 31);
    expect(Repeticao.noDia('mes', ini, 540, DateTime(2026, 2, 28)), [540]);
    expect(Repeticao.noDia('mes', ini, 540, DateTime(2026, 3, 30)), isEmpty);
    expect(Repeticao.noDia('', ini, 540, DateTime(2026, 2, 1)), isEmpty);
    final h = Repeticao.noDia('cada:2:hora', ini, 600, DateTime(2026, 2, 1));
    expect(h.first, 480);
    expect(h.last, 1320);
    expect(Repeticao.noDia('cada:2:hora', ini, 600, ini).first, 600);
  });
}
