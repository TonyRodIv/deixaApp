import 'package:deixa_app/base/pecas/escolhas.dart';
import 'package:deixa_app/base/tema/tema.dart';
import 'package:deixa_app/dados/banco.dart';
import 'package:deixa_app/dados/retrato.dart';
import 'package:deixa_app/dados/repositorio.dart';
import 'package:deixa_app/funcoes/lembretes/campos.dart';
import 'package:deixa_app/funcoes/lembretes/rascunho.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

Future<void> _mostra(WidgetTester t, Widget w) => t.pumpWidget(
  MaterialApp(
    theme: temaClaro,
    home: Material(
      child: Center(child: SizedBox(width: 380, child: w)),
    ),
  ),
);

void main() {
  test('quem vem da versão 2 continua avisando na chegada', () async {
    final cru = sqlite3.openInMemory();
    final novo = Banco(
      NativeDatabase.opened(cru, closeUnderlyingOnClose: false),
    );
    await novo
        .into(novo.lembretes)
        .insert(
          LembretesCompanion.insert(
            id: 'a',
            titulo: 'Mercado',
            dia: '2026-12-22',
            hora: 540,
            lat: const Value(-23.5),
            lon: const Value(-46.6),
            mudouEm: DateTime(2026),
          ),
        );
    await novo.close();
    // Volta o banco pro jeito que a 2.0.4 deixa.
    cru
      ..execute('ALTER TABLE lembretes DROP COLUMN avisa_local')
      ..execute('ALTER TABLE lembretes DROP COLUMN anotacao')
      ..execute('ALTER TABLE lembretes DROP COLUMN modo_aviso')
      ..execute('PRAGMA user_version = 2');
    final b = Banco(NativeDatabase.opened(cru));
    addTearDown(b.close);
    final l = (await b.select(b.lembretes).get()).single;
    expect((l.titulo, l.avisaLocal), ('Mercado', 'chegar'));
    final r = Rascunho(original: l)..avisaLocal = 'sair';
    expect(r.fecha().avisaLocal, 'sair');
    expect(
      itemDoRetrato(
        ItemAgenda(lembrete: r.fecha(), quando: DateTime(2026, 12, 22, 9)),
      )['avisaLocal'],
      'sair',
    );
    // Cópia feita antes da 2.0.5 não tem o campo.
    final velho = l.toJson()..remove('avisaLocal');
    expect(
      Lembrete.fromJson({'avisaLocal': 'chegar', ...velho}).avisaLocal,
      'chegar',
    );
  });

  testWidgets('chegar, sair ou não avisar', (t) async {
    var v = 'chegar';
    await _mostra(t, EscolheAvisoDoLocal(v, aoEscolher: (x) => v = x));
    await t.tap(find.text('Ao sair'));
    expect(v, 'sair');
    await t.tap(find.text('Não avisar'));
    expect(v, 'nao');
    await t.pumpAndSettle();
  });

  testWidgets('dá pra digitar a hora, e as setas continuam', (t) async {
    var h = 540;
    await _mostra(
      t,
      StatefulBuilder(
        builder: (_, muda) =>
            EscolheHora(hora: h, aoMudar: (n) => muda(() => h = n)),
      ),
    );
    final campos = find.byType(EditableText);
    String texto(int i) => t.widget<EditableText>(campos.at(i)).controller.text;
    await t.tap(campos.at(0));
    await t.pumpAndSettle();
    t.testTextInput.enterText('1');
    await t.pump();
    t.testTextInput.enterText('18');
    await t.pumpAndSettle();
    // Completou a hora: o teclado já está nos minutos.
    expect(t.widget<EditableText>(campos.at(1)).focusNode.hasFocus, isTrue);
    t.testTextInput.enterText('37');
    await t.pumpAndSettle();
    expect(h, 18 * 60 + 37);
    expect((texto(0), texto(1)), ('18', '37'));
    expect(t.widget<EditableText>(campos.at(1)).focusNode.hasFocus, isFalse);
    // Hora que não existe não entra.
    await t.tap(campos.at(0));
    await t.pumpAndSettle();
    t.testTextInput.enterText('25');
    await t.pumpAndSettle();
    expect(h, 18 * 60 + 37);
    await t.tap(find.bySemanticsLabel('5 minutos depois'));
    await t.pumpAndSettle();
    expect(h, 18 * 60 + 40);
    expect(texto(1), '40');
  });

  test('o nome do aviso antes', () {
    expect(avisoNome(0), 'Na hora');
    expect(avisoNome(10), '10 min antes');
    expect(avisoNome(90), '90 min antes');
    expect(avisoNome(60), '1 hora antes');
    expect(avisoNome(180), '3 horas antes');
    expect(avisoNome(1440), '1 dia antes');
    expect(avisoNome(2880), '2 dias antes');
  });

  testWidgets('aviso antes: pronto, nenhum ou personalizado', (t) async {
    var v = 10;
    await _mostra(
      t,
      StatefulBuilder(
        builder: (_, muda) =>
            EscolheAvisoAntes(v, aoEscolher: (n) => muda(() => v = n)),
      ),
    );
    expect(find.text('Na hora'), findsNothing);
    await t.tap(find.text('Não'));
    await t.pumpAndSettle();
    expect(v, 0);
    await t.tap(find.text('Personalizado'));
    await t.pumpAndSettle();
    expect(v, 30);
    await t.enterText(find.byType(EditableText), '2');
    await t.tap(find.text('Horas'));
    await t.pumpAndSettle();
    expect(v, 120);
    await t.enterText(find.byType(EditableText), '45');
    await t.tap(find.text('Dias'));
    await t.pumpAndSettle();
    expect(v, 30 * 1440);
    await t.tap(find.text('1 hora'));
    await t.pumpAndSettle();
    expect(v, 60);
    expect(find.byType(EditableText), findsNothing);
  });
}
