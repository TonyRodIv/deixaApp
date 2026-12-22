import 'dart:convert';

import 'package:deixa_app/app.dart';
import 'package:deixa_app/base/frase/datas.dart';
import 'package:deixa_app/base/pecas/linhas.dart';
import 'package:deixa_app/dados/banco.dart' show Banco, NotasCompanion;
import 'package:deixa_app/dados/bloco.dart';
import 'package:deixa_app/dados/repositorio.dart';
import 'package:deixa_app/dados/retrato.dart';
import 'package:deixa_app/funcoes/lembretes/escolhe_icone.dart';
import 'package:deixa_app/funcoes/widgets/escolha.dart';
import 'package:deixa_app/nativo/nativo.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Lembrete lembrete(
  String id,
  DateTime quando, {
  String titulo = 'Ligar pra Ana',
  String repetir = '',
}) => Lembrete(
  id: id,
  titulo: titulo,
  dia: chaveDia(quando),
  hora: quando.hour * 60 + quando.minute,
  avisar: 10,
  repetir: repetir,
  local: '',
  icone: '',
  fotos: '',
  mudouEm: DateTime(2026, 12),
);

/// Pelo banco, pra nota ter o valor padrão de toda coluna.
Future<void> poeNota(Banco b, String id, DateTime q, {String capa = ''}) => b
    .into(b.notas)
    .insert(
      NotasCompanion.insert(
        id: id,
        titulo: 'Nota $id',
        corpo: Bloco.escreve([Bloco(TipoBloco.texto, texto: 'corpo de $id')]),
        capa: Value(capa),
        criadaEm: q,
        mudouEm: q,
      ),
    );

void main() {
  final agora = DateTime(2026, 12, 19, 12);

  Map<String, dynamic> monta({
    List<Nota> notas = const [],
    List<Lembrete> lembretes = const [],
    Map<String, bool> feitos = const {},
    Set<String> escolhidos = const {},
  }) => montaRetrato(
    agora: agora,
    escolhas: const Escolhas({}),
    dia: (d) => montaDia(d, lembretes, feitos, const []),
    atrasados: const [],
    notas: notas,
    iconeDaCategoria: (_) => 'nota',
    caminho: (f) => '/fotos/$f',
    escolhidos: escolhidos,
    lembretes: lembretes,
    feitos: feitos,
  );

  group('retrato', () {
    late List<Nota> notas;
    setUp(() async {
      final b = Banco(NativeDatabase.memory());
      for (var i = 0; i < 12; i++) {
        await poeNota(
          b,
          '$i',
          agora.subtract(Duration(hours: i)),
          capa: i == 10 ? 'a.jpg' : '',
        );
      }
      notas = await b.select(b.notas).get();
      await b.close();
    });

    List ids(Map<String, dynamic> r, String lista) => [
      for (final x in r['escolhidos'][lista] as List) x['id'],
    ];

    test('sem escolha não leva nada a mais', () {
      final r = monta(
        notas: notas,
        lembretes: [lembrete('a', DateTime(2027, 6, 1, 9))],
      );
      expect(r['notas'], hasLength(8));
      expect(r['escolhidos'], {'notas': isEmpty, 'lembretes': isEmpty});
    });

    test('leva só a nota escolhida que está fora das oito', () {
      final r = monta(notas: notas, escolhidos: {'nota:2', 'nota:10'});
      expect(ids(r, 'notas'), ['10']);
      expect(r['escolhidos']['notas'].single['foto'], '/fotos/a.jpg');
      expect(r['notas'], hasLength(8));
    });

    test('nota ou lembrete excluído some, e o widget volta ao padrão', () {
      final r = monta(
        notas: notas.where((n) => n.id != '10').toList(),
        escolhidos: {'nota:10', 'lembrete:x'},
      );
      expect(r['escolhidos'], {'notas': isEmpty, 'lembretes': isEmpty});
    });

    test('lembrete escolhido vai mesmo longe, e feito', () {
      final longe = DateTime(2027, 6, 1, 9);
      final l = lembrete('a', longe);
      Map vez(Map<String, bool> feitos) =>
          (monta(
                    lembretes: [l],
                    feitos: feitos,
                    escolhidos: {'lembrete:a'},
                  )['escolhidos']['lembretes']
                  as List)
              .single;
      expect(vez({})['quando'], longe.millisecondsSinceEpoch);
      expect(vez({})['feito'], isFalse);
      expect(vez({}).containsKey('repete'), isFalse);
      expect(vez({chaveFeito('a', longe): false})['feito'], isTrue);
    });

    test('quem repete segue pra próxima vez', () {
      final l = lembrete('a', DateTime(2026, 12, 1, 9), repetir: 'dia');
      final i = vezEscolhida(l, {
        chaveFeito('a', DateTime(2026, 12, 20, 9)): false,
      }, agora)!;
      expect(i.quando, DateTime(2026, 12, 21, 9));
      expect(escolhidoDoRetrato(i)['repete'], isTrue);
    });
  });

  group('tela', () {
    setUpAll(() async {
      await (FontLoader(
        'Google Sans Flex',
      )..addFont(rootBundle.load('assets/fontes/GoogleSansFlex.ttf'))).load();
    });

    for (final (nome, tamanho, escala, tema) in [
      ('comum', const Size(384, 832), 1.0, 'claro'),
      ('comum no escuro', const Size(384, 832), 1.0, 'escuro'),
      ('pequeno', const Size(320, 568), 1.0, 'claro'),
      ('pequeno com letra grande', const Size(320, 640), 1.5, 'escuro'),
      ('com letra enorme', const Size(384, 832), 2.0, 'claro'),
    ]) {
      late List<(String, String?)> respostas;
      late int desistiu;

      Future<void> anda(WidgetTester t) async {
        for (var i = 0; i < 6; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 15)),
          );
          await t.pump(const Duration(milliseconds: 300));
        }
      }

      Future<void> abre(
        WidgetTester t,
        PedidoDeWidget? pedido, {
        bool vazio = false,
      }) async {
        respostas = [];
        desistiu = 0;
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = tamanho;
        t.platformDispatcher.textScaleFactorTestValue = escala;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearAllTestValues);
        final b = Banco(NativeDatabase.memory());
        addTearDown(() => t.runAsync(b.close));
        final hoje = DateTime.now();
        await t.runAsync(() async {
          final repo = Repositorio(b);
          await repo.ajusta({'comecou': 'sim', 'tema': tema});
          if (vazio) return;
          for (var i = 0; i < 12; i++) {
            await poeNota(
              b,
              '$i',
              hoje.subtract(Duration(days: i)),
              capa: i == 3 ? 'nao_existe.jpg' : '',
            );
          }
          final amanha = maisDias(hoje, 1);
          await repo.salvaLembrete(
            lembrete('a', amanha, titulo: 'Ligar pra Ana sobre a planilha'),
          );
          await repo.salvaLembrete(
            lembrete(
              'b',
              hoje.subtract(const Duration(days: 40)),
              titulo: 'Pagar a conta',
            ),
          );
          final feito = lembrete('c', maisDias(hoje, 2), titulo: 'Já foi');
          await repo.salvaLembrete(feito);
          await repo.conclui(
            feito,
            leDia(feito.dia).add(Duration(minutes: feito.hora)),
          );
        });
        await t.pumpWidget(
          ProviderScope(
            overrides: [bancoProvider.overrideWithValue(b)],
            child: DeixaApp(
              primeira: EscolhaDoWidget(
                pede: () async => pedido,
                responde: (e, d) async => respostas.add((e, d)),
                desiste: () async => desistiu++,
              ),
            ),
          ),
        );
        await anda(t);
      }

      Future<void> fecha(WidgetTester t) async {
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(minutes: 2));
      }

      bool padrao(WidgetTester t) =>
          t.widget<LinhaDoPadrao>(find.byType(LinhaDoPadrao)).ativo;

      testWidgets('acha a nota e responde: celular $nome', (t) async {
        await abre(t, (tipo: 'NOTAS', atual: '', lista: false));
        expect(find.text('A nota do topo'), findsOneWidget);
        expect(padrao(t), isTrue);
        await t.enterText(find.byType(EditableText), 'corpo de 11');
        await anda(t);
        expect(find.byType(LinhaDado), findsOneWidget);
        await t.tap(find.text('Nota 11'));
        await anda(t);
        final (escolha, dados) = respostas.single;
        expect(escolha, 'nota:11');
        expect(jsonDecode(dados!), containsPair('resumo', 'corpo de 11'));
        expect(desistiu, 0);
        await fecha(t);
      });

      testWidgets('marca a atual e volta ao padrão: celular $nome', (t) async {
        await abre(t, (tipo: 'NOTAS', atual: 'nota:9', lista: false));
        expect(padrao(t), isFalse);
        // A atual vem antes das outras.
        final primeira = t.widget<LinhaDado>(find.byType(LinhaDado).first);
        expect(primeira.titulo, 'Nota 9');
        expect((primeira.fim! as Bolinha).marcada, isTrue);
        await t.tap(find.text('A nota do topo'));
        await anda(t);
        expect(respostas, [('', null)]);
        await fecha(t);
      });

      testWidgets('nota excluída marca o padrão: celular $nome', (t) async {
        await abre(t, (tipo: 'NOTAS', atual: 'nota:sumiu', lista: false));
        expect(padrao(t), isTrue);
        await fecha(t);
      });

      testWidgets('foto só mostra quem tem foto: celular $nome', (t) async {
        await abre(t, (tipo: 'FOTO', atual: '', lista: false));
        expect(find.byType(LinhaDado), findsOneWidget);
        expect(find.text('Nota 3'), findsOneWidget);
        await fecha(t);
      });

      testWidgets('lembretes em aberto, atrasado no fim: $nome', (t) async {
        await abre(t, (tipo: 'AGENDA', atual: '', lista: true));
        expect(find.text('O próximo'), findsOneWidget);
        expect(find.textContaining('lista de hoje'), findsOneWidget);
        await t.scrollUntilVisible(
          find.text('Pagar a conta'),
          80,
          scrollable: find
              .descendant(
                of: find.byType(ListView),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(find.textContaining('Atrasado'), findsOneWidget);
        expect(find.text('Já foi'), findsNothing);
        await t.tap(find.text('Pagar a conta'));
        await anda(t);
        expect(respostas.single.$1, 'lembrete:b');
        await fecha(t);
      });

      testWidgets('sair não escolhe nada: celular $nome', (t) async {
        await abre(t, (tipo: 'AGENDA', atual: 'lembrete:c', lista: false));
        // O escolhido aparece mesmo já feito.
        expect(find.textContaining('Feito'), findsOneWidget);
        await t.binding.handlePopRoute();
        await anda(t);
        expect(respostas, isEmpty);
        expect(desistiu, 1);
        await fecha(t);
      });

      testWidgets('sem nada pra escolher: celular $nome', (t) async {
        for (final tipo in ['NOTAS', 'FOTO', 'AGENDA']) {
          await abre(t, (tipo: tipo, atual: '', lista: false), vazio: true);
          expect(find.byType(EstadoVazio), findsOneWidget);
          await fecha(t);
        }
        await abre(t, null);
        expect(desistiu, 1);
        await fecha(t);
      });
    }
  });
}
