import 'package:deixa_app/dados/curiosidades.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a curiosidade muda uma vez por dia, e só depois de vista', () {
    final (a, g1) = curiosidadeDoDia(null, DateTime(2026, 12, 25, 9), 3);
    expect(a, 0);
    // No mesmo dia continua a mesma.
    final (b, g2) = curiosidadeDoDia(g1, DateTime(2026, 12, 25, 22), 3);
    expect((b, g2), (0, g1));
    // Ficou dias sem abrir: anda uma só.
    final (c, g3) = curiosidadeDoDia(g2, DateTime(2026, 12, 30), 3);
    expect(c, 1);
    final (d, g4) = curiosidadeDoDia(g3, DateTime(2026, 12, 31), 3);
    expect(d, 2);
    // Acabou: volta pra primeira.
    expect(curiosidadeDoDia(g4, DateTime(2027), 3).$1, 0);
    // O que não dá pra ler começa do zero.
    expect(curiosidadeDoDia('x', DateTime(2027), 3).$1, 0);
  });
}
