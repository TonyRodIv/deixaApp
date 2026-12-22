import 'dart:convert';

import 'package:deixa_app/dados/banco.dart';
import 'package:deixa_app/dados/nuvem.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a nota vai e volta da nuvem igual', () {
    final n = Nota(
      id: 'a',
      titulo: 'Feira: maçã e pão',
      corpo: '[]',
      categoria: 'pessoal',
      fixada: true,
      capa: 'x.jpg',
      icone: '',
      tema: 'verde/linhas',
      criadaEm: DateTime(2026, 12, 1),
      mudouEm: DateTime(2026, 12, 22, 9, 30),
    );
    expect(Pacote.abreNota(Pacote.nota(n)), n);
    expect(Pacote.daNota('a'), 'notas/a.json');
  });

  test('pacote de uma versão mais nova não é aberto', () {
    expect(
      () => Pacote.abreNota(utf8.encode('{"versao":2,"dados":{}}')),
      throwsFormatException,
    );
  });
}
