// As telas do app que aparecem no site, com os dados de exemplo.
// Rode em app/: TELAS=<pasta> flutter test tool/capturas_test.dart
// Depois, em site/fonte/: python capturas.py <pasta>
import 'dart:io';
import 'dart:ui' as ui;

import 'package:deixa_app/app.dart';
import 'package:deixa_app/base/pecas/desfoque.dart';
import 'package:deixa_app/dados/banco.dart';
import 'package:deixa_app/dados/drive.dart';
import 'package:deixa_app/dados/exemplo.dart';
import 'package:deixa_app/dados/feriados.dart';
import 'package:deixa_app/dados/nuvem.dart';
import 'package:deixa_app/dados/repositorio.dart';
import 'package:deixa_app/funcoes/perfil/conta.dart';
import 'package:deixa_app/funcoes/perfil/novidades.dart';
import 'package:deixa_app/nativo/nativo.dart';
import 'package:deixa_app/base/frase/datas.dart';
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _pasta = Platform.environment['TELAS'];
final _tudo = GlobalKey();

/// O Drive das telas: recebe tudo, ou está sem internet.
class _Drive extends SemNuvem {
  const _Drive({this.semInternet = false});
  final bool semInternet;

  @override
  bool get conectada => true;

  @override
  Future<List<ArquivoNaNuvem>> lista() async => semInternet
      ? throw const FalhaNoDrive(MotivoDrive.semInternet)
      : const [];
}

Future<void> _anda(WidgetTester t, [int vezes = 6]) async {
  for (var i = 0; i < vezes; i++) {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await t.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  setUpAll(() async {
    await Desfoque.prepara();
    for (final (nome, arquivo) in [
      ('Google Sans Flex', 'assets/fontes/GoogleSansFlex.ttf'),
      ('Google Sans Code', 'assets/fontes/GoogleSansCode.ttf'),
      (
        'packages/flutter_lucide/lucide',
        'packages/flutter_lucide/lib/fonts/lucide.ttf',
      ),
    ]) {
      await (FontLoader(nome)..addFont(rootBundle.load(arquivo))).load();
    }
  });

  for (final escuro in [false, true]) {
    final fim = escuro ? '-escuro' : '';

    Future<void> foto(WidgetTester t, String nome) => t.runAsync(() async {
      final r =
          _tudo.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final i = await r.toImage(pixelRatio: 2);
      final d = await i.toByteData(format: ui.ImageByteFormat.png);
      await File('$_pasta/$nome$fim.png').writeAsBytes(d!.buffer.asUint8List());
    });

    Future<void> monta(
      WidgetTester t,
      Size s,
      double cima,
      double base, {
      _Drive? drive,
      int horas = 14,
      bool doCelular = false,
    }) async {
      final nome = escuro ? 'Alice' : 'Gabriel';
      final rosto = File(
        '../site/fonte/perfil/${escuro ? 'escuro' : 'claro'}.webp',
      ).absolute.path;
      addTearDown(Drive.sai);
      if (drive != null) Drive.volta('${nome.toLowerCase()}@exemplo.com');
      t.view
        ..devicePixelRatio = 1
        ..physicalSize = s
        ..viewPadding = FakeViewPadding(top: cima, bottom: base)
        ..padding = FakeViewPadding(top: cima, bottom: base);
      addTearDown(t.view.reset);
      final b = Banco(NativeDatabase.memory());
      addTearDown(() => t.runAsync(b.close));
      await t.runAsync(() async {
        await enche(
          b,
          DateTime.now(),
          ajustes: {
            'tema': escuro ? 'escuro' : 'claro',
            'nome': nome,
            if (drive != null) ...{
              'foto': rosto,
              contaNome: nome,
              contaFoto: rosto,
              'sincronizou':
                  '${DateTime.now().subtract(Duration(hours: horas)).millisecondsSinceEpoch}',
            },
            'novidades': novidades.first.$1,
          },
          foto: File('../site/fonte/fotos/gato.webp').absolute.path,
        );
        // A nota "Foto pra parede" fala da praia, então leva a foto dela.
        await b.customStatement(
          "UPDATE notas SET corpo = replace(corpo, 'gato.webp', 'praia.webp')",
        );
        // Só no site: a nota dos gatinhos na cor da foto.
        for (final (id, tema) in [
          ('exemplo1', 'verde/pontos'),
          ('exemplo2', 'roxo/quadriculado'),
        ]) {
          await b.customStatement('UPDATE notas SET tema = ? WHERE id = ?', [
            tema,
            id,
          ]);
        }
        // O cartão do site fala da nota ligada: sem mapa, ela cabe na foto.
        // O horário fica à frente de agora, pra não sair como atrasado.
        final hora = (DateTime.now().hour + 2).clamp(19, 23) * 60;
        await b.customStatement(
          'UPDATE lembretes SET hora = ?, lat = NULL, lon = NULL '
          "WHERE titulo = 'Passar no mercado'",
          [hora],
        );
      });
      await t.pumpWidget(
        RepaintBoundary(
          key: _tudo,
          child: ProviderScope(
            overrides: [
              bancoProvider.overrideWithValue(b),
              // Compromissos do calendário do celular, no meio dos lembretes.
              if (doCelular)
                eventosProvider.overrideWith((ref) {
                  final h = soDia(DateTime.now());
                  EventoCelular e(String t, int dia, int hora, int min) {
                    final i = h.add(Duration(days: dia, minutes: hora));
                    return EventoCelular({
                      'id': '$t$dia',
                      'titulo': t,
                      'inicio': i.millisecondsSinceEpoch,
                      'fim': i
                          .add(Duration(minutes: min))
                          .millisecondsSinceEpoch,
                      'diaInteiro': false,
                    });
                  }

                  return [
                    ...feriadosDoAno(h.year),
                    ...feriadosDoAno(h.year + 1),
                    e('Consulta no dentista', 0, 690, 60),
                    e('Café com o Rafa', 0, 960, 60),
                    e('Reunião da escola', 2, 600, 60),
                    e('Aula de inglês', 3, 1080, 60),
                  ];
                }),
              if (drive != null) ...[
                bancoRealProvider.overrideWithValue(b),
                nuvemProvider.overrideWithValue(drive),
                espacoProvider.overrideWith(
                  (ref) =>
                      (usado: 6657199309, total: 15 << 30, deixa: 48 << 20),
                ),
              ],
            ],
            child: const DeixaApp(),
          ),
        ),
      );
      await _anda(t, 9);
    }

    Future<void> fecha(WidgetTester t) async {
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(minutes: 2));
    }

    Future<void> toca(WidgetTester t, Finder f) async {
      await t.tap(f);
      await _anda(t);
    }

    Future<void> volta(WidgetTester t) async {
      await t.binding.handlePopRoute();
      await _anda(t);
    }

    testWidgets('celular$fim', (t) async {
      await monta(t, const Size(440, 956), 54, 24);
      await toca(t, find.bySemanticsLabel('Notas').last);
      await t.drag(find.text('Notas recentes'), const Offset(0, -500));
      await _anda(t);
      await foto(t, 'notas');
      await toca(t, find.text('Mercado da semana').last);
      await foto(t, 'mercado');
      await volta(t);
      await toca(t, find.text('Gatinhos da vizinha').last);
      await _anda(t, 9);
      await foto(t, 'gatinhos');
      await volta(t);
      await toca(t, find.text('App da padaria').last);
      await foto(t, 'padaria');
      await fecha(t);
    });

    testWidgets('calendário$fim', (t) async {
      await monta(t, const Size(440, 956), 54, 24, doCelular: true);
      await toca(t, find.bySemanticsLabel('Calendário').last);
      await foto(t, 'mes');
      await toca(t, find.text('25').hitTestable().last);
      await foto(t, 'natal');
      await toca(t, find.text('Natal').hitTestable().last);
      await _anda(t, 9);
      await foto(t, 'feriado');
      await volta(t);
      await toca(t, find.text('${DateTime.now().day}').hitTestable().last);
      await t.drag(
        find.text('Tomar remédio').hitTestable().last,
        const Offset(0, -300),
      );
      await _anda(t);
      await toca(t, find.text('Passar no mercado').last);
      await foto(t, 'lembrete');
      await fecha(t);
    });

    testWidgets('sincronização$fim', (t) async {
      await monta(
        t,
        const Size(440, 956),
        54,
        24,
        drive: const _Drive(),
        horas: 0,
      );
      abreConta(t.element(find.byType(Navigator).last));
      await _anda(t, 9);
      await foto(t, 'sincronizacao');
      await fecha(t);
    });

    testWidgets('sem internet$fim', (t) async {
      await monta(
        t,
        const Size(440, 956),
        54,
        24,
        drive: const _Drive(semInternet: true),
      );
      await _anda(t, 12);
      await foto(t, 'seminternet');
      await fecha(t);
    });

    testWidgets('tablet$fim', (t) async {
      await monta(t, const Size(1194, 834), 24, 16);
      await toca(t, find.bySemanticsLabel('Notas').last);
      await toca(t, find.text('Mercado da semana').last);
      await _anda(t, 9);
      await foto(t, 'tablet');
      await fecha(t);
    });
  }
}
