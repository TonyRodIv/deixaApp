import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:deixa_app/base/tema/tema.dart';
import 'package:deixa_app/dados/mapa.dart';
import 'package:deixa_app/funcoes/lembretes/mapa.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

List<int> _n(int v) => v < 128 ? [v] : [v & 127 | 128, ..._n(v >> 7)];
List<int> _z(int v) => _n(v < 0 ? -2 * v - 1 : 2 * v);
List<int> _p(int campo, List<int> b) => [campo << 3 | 2, ..._n(b.length), ...b];

/// Uma coisa do mapa: uma linha ou área com um só rótulo.
List<int> _coisa(int forma, List<(int, int)> pontos) {
  final d = <int>[9, ..._z(pontos[0].$1), ..._z(pontos[0].$2)];
  d.addAll(_n((pontos.length - 1) << 3 | 2));
  for (var i = 1; i < pontos.length; i++) {
    d
      ..addAll(_z(pontos[i].$1 - pontos[i - 1].$1))
      ..addAll(_z(pontos[i].$2 - pontos[i - 1].$2));
  }
  if (forma == 3) d.add(15);
  return [
    ..._p(2, [0, 0]),
    24,
    forma,
    ..._p(4, d),
  ];
}

List<int> _camada(String nome, String chave, String valor, List<int> coisa) =>
    _p(3, [
      ..._p(1, utf8.encode(nome)),
      ..._p(2, coisa),
      ..._p(3, utf8.encode(chave)),
      ..._p(4, _p(1, utf8.encode(valor))),
      40, ..._n(4096), //
    ]);

/// Uma avenida deitada no meio, com nome, água embaixo e um prédio.
final _quadrado = Uint8List.fromList([
  ..._camada('building', 'class', 'x', _coisa(3, [(0, 0), (9, 0), (9, 9)])),
  ..._camada(
    'transportation',
    'class',
    'primary',
    _coisa(2, [(0, 2048), (4096, 2048)]),
  ),
  ..._camada(
    'transportation_name',
    'name',
    'Avenida São João',
    _coisa(2, [(4096, 2100), (0, 2100)]),
  ),
  ..._camada(
    'water',
    'class',
    'lake',
    _coisa(3, [(0, 2200), (4096, 2200), (4096, 4096)]),
  ),
]);

void main() {
  tearDown(() => Mapas.falso = null);

  test('lê as ruas, a água e o nome, e ignora o resto', () {
    final v = junta([(_quadrado, -700.0, -700.0)]);
    expect([for (final l in v.linhas) l.$1], [Traco.agua, Traco.avenida]);
    expect(v.linhas.last.$2, [-700, 0, 700, 0]);
    final n = v.nomes.single;
    expect(n.texto, 'Avenida São João');
    // A rua vem da direita pra esquerda, e o nome continua em pé.
    expect(n.angulo.abs(), lessThan(.01));
    expect(n.x, closeTo(0, 1));
  });

  test('longe do lugar não entra', () {
    expect(junta([(_quadrado, 2000.0, 2000.0)]).linhas, isEmpty);
  });

  test('pede só os quadrados em volta', () async {
    final pedidos = <(int, int)>[];
    Mapas.falso = (x, y) async {
      pedidos.add((x, y));
      return _quadrado;
    };
    expect(await Mapas.em(-23.5614, -46.6559), isNotNull);
    expect(pedidos, contains((6068, 9295)));
    expect(pedidos.length, lessThanOrEqualTo(4));
    final antes = pedidos.length;
    await Mapas.em(-23.5614, -46.6559);
    expect(pedidos.length, antes);
  });

  testWidgets('sem internet avisa, e tenta de novo depois', (t) async {
    var rede = false;
    Mapas.falso = (_, _) async =>
        rede ? _quadrado : throw const SocketException('sem rede');
    Future<void> abre() async {
      await t.pumpWidget(
        MaterialApp(
          theme: temaClaro,
          home: const Center(
            child: MapaDoLocal(nome: 'Mercado', lat: -23.5, lon: -46.6),
          ),
        ),
      );
      for (var i = 0; i < 10; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 200));
      }
    }

    await abre();
    expect(find.text('O mapa aparece quando tiver internet.'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    rede = true;
    await abre();
    expect(find.textContaining('OpenStreetMap'), findsOneWidget);
    expect(find.bySemanticsLabel('Mapa de Mercado. Abrir a rota'), findsOne);
    expect(t.takeException(), isNull);
  });
}
