import 'package:deixa_app/base/tema/tema.dart';
import 'package:deixa_app/dados/banco.dart';
import 'package:deixa_app/dados/drive.dart';
import 'package:deixa_app/dados/nuvem.dart';
import 'package:deixa_app/dados/repositorio.dart';
import 'package:deixa_app/funcoes/perfil/conta.dart';
import 'package:deixa_app/funcoes/perfil/transferir.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

/// Uma nuvem que lembra se foi apagada, ou que falha.
class _Falsa extends SemNuvem {
  _Falsa({this.falha = false});
  final bool falha;
  bool apagou = false;

  @override
  bool get conectada => Drive.conectado;

  @override
  Future<void> apagaTudo() async {
    if (falha) throw const FalhaNoDrive(MotivoDrive.semInternet);
    apagou = true;
  }
}

void main() {
  setUpAll(() async {
    await (FontLoader(
      'Google Sans Flex',
    )..addFont(rootBundle.load('assets/fontes/GoogleSansFlex.ttf'))).load();
  });

  late Banco b;

  Future<void> anda(WidgetTester t) async {
    for (var i = 0; i < 8; i++) {
      await t.runAsync(() => Future<void>.delayed(Duration.zero));
      await t.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> monta(
    WidgetTester t,
    Future<void> Function(BuildContext) abre, {
    List<Override> troca = const [],
    ThemeData? tema,
    double escala = 1,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(384, 832);
    t.platformDispatcher.textScaleFactorTestValue = escala;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    b = Banco(NativeDatabase.memory());
    await t.runAsync(() async {
      await Repositorio(b).ajusta({contaGuardada: 'ana@gmail.com'});
      await Repositorio(b).salvaNota(
        Nota(
          id: 'n',
          titulo: 'Feira',
          corpo: '[]',
          categoria: 'ideias',
          fixada: false,
          capa: '',
          icone: '',
          tema: '',
          criadaEm: DateTime(2026),
          mudouEm: DateTime(2026),
        ),
      );
    });
    Drive.volta('ana@gmail.com');
    late BuildContext c;
    await t.pumpWidget(
      ProviderScope(
        overrides: [bancoRealProvider.overrideWithValue(b), ...troca],
        child: MaterialApp(
          theme: tema ?? temaClaro,
          builder: (_, f) =>
              Material(type: MaterialType.transparency, child: f),
          home: Builder(
            builder: (x) {
              c = x;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    abre(c);
    await anda(t);
  }

  Future<void> toca(WidgetTester t, String texto) async {
    // No meio da tela: na borda, o rodapé fica por cima.
    await Scrollable.ensureVisible(
      t.element(find.text(texto).last),
      alignment: .4,
    );
    await anda(t);
    await t.tap(find.text(texto).last);
    await anda(t);
  }

  Future<void> fecha(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 2));
    await t.runAsync(b.close);
  }

  Future<int> notas(WidgetTester t) async =>
      (await t.runAsync(() => b.select(b.notas).get()))!.length;

  for (final (nome, tema, escala) in [
    ('claro', temaClaro, 1.0),
    ('noturno', temaNoturno, 1.0),
    ('letra grande', temaClaro, 1.6),
  ]) {
    testWidgets('conta conectada cabe na tela: $nome', (t) async {
      await monta(t, abreConta, tema: tema, escala: escala);
      expect(find.text('ana@gmail.com'), findsOneWidget);
      expect(find.text('Trocar de conta'), findsOneWidget);
      expect(find.text('Continuar com o Google'), findsNothing);
      expect(t.takeException(), isNull);
      await fecha(t);
    });
  }

  testWidgets('desconectar deixa as notas', (t) async {
    await monta(t, abreConta);
    await toca(t, 'Desconectar do Drive');
    expect(Drive.conectado, isFalse);
    expect(find.text('Continuar com o Google'), findsOneWidget);
    expect(await notas(t), 1);
    await fecha(t);
  });

  testWidgets('apagar do Drive deixa o celular e tira a conta', (t) async {
    final nuvem = _Falsa();
    await monta(
      t,
      abreConta,
      troca: [nuvemProvider.overrideWith((_) => nuvem)],
    );
    await toca(t, 'Apagar do Drive');
    expect(nuvem.apagou, isFalse);
    await toca(t, 'Apagar do Drive');
    expect(nuvem.apagou, isTrue);
    expect(Drive.conectado, isFalse);
    expect(await notas(t), 1);
    await fecha(t);
  });

  testWidgets('apagar os dois leva tudo', (t) async {
    final nuvem = _Falsa();
    await monta(
      t,
      abreConta,
      troca: [nuvemProvider.overrideWith((_) => nuvem)],
    );
    await toca(t, 'Apagar do Drive e do celular');
    await toca(t, 'Apagar tudo');
    expect(nuvem.apagou, isTrue);
    expect(Drive.conectado, isFalse);
    expect(await notas(t), 0);
    await fecha(t);
  });

  testWidgets('Drive falhou: o celular fica como estava', (t) async {
    await monta(
      t,
      abreConta,
      troca: [nuvemProvider.overrideWith((_) => _Falsa(falha: true))],
    );
    await toca(t, 'Apagar do Drive e do celular');
    await toca(t, 'Apagar tudo');
    expect(Drive.conectado, isTrue);
    expect(await notas(t), 1);
    await fecha(t);
  });

  testWidgets('importar avisa quando vai substituir', (t) async {
    await monta(t, abreImportar);
    expect(find.text('Nada do que você já tem é apagado'), findsOneWidget);
    await toca(t, 'Substituir');
    expect(find.text('O que você já tem é apagado'), findsOneWidget);
    expect(t.takeException(), isNull);
    await fecha(t);
  });
}
