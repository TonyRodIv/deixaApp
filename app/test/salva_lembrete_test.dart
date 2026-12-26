import 'package:deixa_app/dados/banco.dart';
import 'package:deixa_app/dados/repositorio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('nota e endereço retirados não voltam', () async {
    final b = Banco(NativeDatabase.memory());
    addTearDown(b.close);
    final repo = Repositorio(b);
    await b
        .into(b.lembretes)
        .insert(
          LembretesCompanion.insert(
            id: 'l1',
            titulo: 'Passar no mercado',
            dia: '2026-12-26',
            hora: 1140,
            local: const Value('Mercado'),
            lat: const Value(-9.66),
            lon: const Value(-35.73),
            notaId: const Value('n1'),
            mudouEm: DateTime(2026, 12, 26),
          ),
        );
    final l = (await repo.lembrete('l1'))!;
    expect((l.notaId, l.lat), ('n1', -9.66));

    await repo.salvaLembrete(
      l.copyWith(
        local: '',
        lat: const Value(null),
        lon: const Value(null),
        notaId: const Value(null),
      ),
    );
    final depois = (await repo.lembrete('l1'))!;
    expect((depois.notaId, depois.lat, depois.lon), (null, null, null));
  });
}
