import 'package:deixa_app/base/pecas/pontos_de_pagina.dart';
import 'package:deixa_app/base/tema/tema.dart';
import 'package:deixa_app/dados/banco.dart';
import 'package:deixa_app/dados/repositorio.dart';
import 'package:deixa_app/funcoes/perfil/atualizar.dart';
import 'package:deixa_app/funcoes/perfil/cartoes.dart';
import 'package:deixa_app/funcoes/perfil/novidades.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> monta(WidgetTester t, {required bool dois}) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(384, 832);
    addTearDown(t.view.reset);
    final b = Banco(NativeDatabase.memory());
    addTearDown(() => t.runAsync(b.close));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          bancoProvider.overrideWithValue(b),
          podeAtualizarProvider.overrideWithValue(dois),
          temConviteNovidadesProvider.overrideWithValue(true),
        ],
        child: MaterialApp(
          theme: temaClaro,
          home: const Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: CartoesDoPerfil(),
            ),
          ),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 600));
  }

  testWidgets('dois avisos: um por vez, o mais importante primeiro', (t) async {
    await monta(t, dois: true);
    expect(t.takeException(), isNull);
    double x(Type c) => t.getTopLeft(find.byType(c)).dx;
    expect(x(CartaoAtualizar), 24);
    expect(x(CartaoNovidades), greaterThan(336));
    PontosDePagina pontos() => t.widget(find.byType(PontosDePagina));
    expect((pontos().total, pontos().pagina), (2, 0));
    await t.drag(find.byType(CartaoAtualizar), const Offset(-220, 0));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(x(CartaoNovidades), moreOrLessEquals(24, epsilon: 1));
    expect(pontos().pagina, moreOrLessEquals(1, epsilon: .01));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });

  testWidgets('um aviso só não rola', (t) async {
    await monta(t, dois: false);
    expect(find.byType(CartaoAtualizar), findsNothing);
    expect(find.byType(PontosDePagina), findsNothing);
    await t.drag(find.byType(CartaoNovidades), const Offset(-220, 0));
    await t.pump(const Duration(seconds: 1));
    expect(t.getTopLeft(find.byType(CartaoNovidades)).dx, 24);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });
}
