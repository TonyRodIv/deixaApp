import 'package:deixa_app/base/frase/datas.dart';
import 'package:deixa_app/base/icones/icone_duotone.dart';
import 'package:deixa_app/base/icones/icone_vivo.dart';
import 'package:deixa_app/base/tema/tema.dart';
import 'package:deixa_app/dados/repositorio.dart';
import 'package:deixa_app/funcoes/inicio/cabecalho.dart';
import 'package:deixa_app/funcoes/inicio/caso.dart';
import 'package:deixa_app/nativo/nativo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

ItemAgenda item(String titulo) {
  final q = DateTime(2026, 12, 22, 15);
  return ItemAgenda(
    quando: q,
    evento: EventoCelular({
      'id': 1,
      'titulo': titulo,
      'inicio': q.millisecondsSinceEpoch,
      'fim': q.millisecondsSinceEpoch,
      'diaInteiro': false,
    }),
  );
}

void main() {
  const nome = 'Levar o notebook na assistência técnica do centro';

  Future<void> mostra(WidgetTester t, TipoCaso tipo, int total) async {
    t.view
      ..physicalSize = const Size(384, 800)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          agoraProvider.overrideWith(
            (ref) => Stream.value(DateTime(2026, 12, 22, 12)),
          ),
          ajustesProvider.overrideWith(
            (ref) => Stream.value(
              const Escolhas({'nome': 'Antony Rodrigues da Silva'}),
            ),
          ),
          casoProvider.overrideWithValue(
            CasoInicio(tipo, item: item(nome), total: total),
          ),
        ],
        child: MaterialApp(
          theme: temaClaro,
          home: const Padding(
            padding: EdgeInsets.all(20),
            child: CabecalhoFrase(),
          ),
        ),
      ),
    );
    await t.pump(const Duration(seconds: 1));
    expect(t.takeException(), isNull);
  }

  test('só o primeiro nome', () {
    expect(primeiroNome('Antony Rodrigues'), 'Antony');
    expect(primeiroNome('  Ana   Souza '), 'Ana');
    expect(primeiroNome(''), '');
  });

  for (final tipo in [TipoCaso.resumo, TipoCaso.atrasado]) {
    testWidgets('${tipo.name}: um fala o nome, vários contam', (t) async {
      await mostra(t, tipo, 1);
      expect(find.text(nome), findsOneWidget);
      expect(find.text('Antony'), findsOneWidget);
      // O da pessoa sem foto, o dele e o da hora.
      expect(find.byType(IconeDuotone), findsOneWidget);
      expect(find.byType(IconeQueAcorda), findsNWidgets(2));
      // Nome comprido corta, não encolhe a frase.
      expect(t.getSize(find.text(nome)).width, lessThan(240));
      await mostra(t, tipo, 3);
      expect(find.text(nome), findsNothing);
      expect(
        find.text(tipo == TipoCaso.atrasado ? '3 atrasados' : '3 lembretes'),
        findsOneWidget,
      );
    });
  }
}
