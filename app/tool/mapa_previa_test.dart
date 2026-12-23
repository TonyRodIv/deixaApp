// O mapa das Novidades, fotografado do app com as ruas de verdade.
// Rode em app/: MAPAS=<pasta com 6068_9295.pbf> TELAS=<pasta> flutter test
// tool/mapa_previa_test.dart. Depois passe os dois PNG pra webp em assets/fotos.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:deixa_app/base/tema/tema.dart';
import 'package:deixa_app/dados/mapa.dart';
import 'package:deixa_app/funcoes/lembretes/mapa.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final env = Platform.environment;
  for (final escuro in [false, true]) {
    testWidgets('mapa escuro: $escuro', (t) async {
      await (FontLoader(
        'Google Sans Flex',
      )..addFont(rootBundle.load('assets/fontes/GoogleSansFlex.ttf'))).load();
      Mapas.falso = (x, y) async {
        final f = File('${env['MAPAS']}/${x}_$y.pbf');
        return f.existsSync() ? f.readAsBytesSync() : Uint8List(0);
      };
      t.view
        ..devicePixelRatio = 3
        ..physicalSize = const Size(1200, 900);
      addTearDown(t.view.reset);
      final chave = GlobalKey();
      await t.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: escuro ? temaNoturno : temaClaro,
          home: Material(
            child: Center(
              child: SizedBox(
                width: 320,
                child: RepaintBoundary(
                  key: chave,
                  child: const MapaDoLocal(
                    nome: 'Mercado',
                    lat: -23.5614,
                    lon: -46.6559,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      for (var i = 0; i < 12; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)),
        );
        await t.pump(const Duration(milliseconds: 200));
      }
      await t.runAsync(() async {
        final r =
            chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final i = await r.toImage(pixelRatio: 3);
        final d = await i.toByteData(format: ui.ImageByteFormat.png);
        await File(
          '${env['TELAS']}/mapa${escuro ? '-escuro' : ''}.png',
        ).writeAsBytes(d!.buffer.asUint8List());
      });
    });
  }
}
