import 'package:deixa_app/base/frase/leitor.dart';
import 'package:deixa_app/base/pecas/campo.dart';
import 'package:deixa_app/base/tema/tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // A fonte falsa dos testes tem o espaço largo demais e esconderia o defeito.
  setUpAll(
    () => (FontLoader(
      'Google Sans Flex',
    )..addFont(rootBundle.load('assets/fontes/GoogleSansFlex.ttf'))).load(),
  );

  testWidgets('a pílula não encosta na palavra do lado', (t) async {
    for (final frase in [
      'Dentista amanhã 15h',
      'amanhã 15h Dentista',
      'Ligar amanhã 9h pra Ana',
      'Pagar a conta dia 5 às 10h',
    ]) {
      final c = ControleFrase(text: frase)..marcas = leFrase(frase).marcas;
      late TextSpan s;
      await t.pumpWidget(
        Builder(
          builder: (ctx) {
            s = c.buildTextSpan(
              context: ctx,
              style: Textos.campoPrincipal,
              withComposing: false,
            );
            return const SizedBox();
          },
        ),
      );
      expect(s.toPlainText(), frase);
      final p = TextPainter(text: s, textDirection: TextDirection.ltr)
        ..layout();
      Rect caixa(int de, int ate) => p
          .getBoxesForSelection(
            TextSelection(baseOffset: de, extentOffset: ate),
          )
          .map((b) => b.toRect())
          .reduce((a, b) => a.expandToInclude(b));
      expect(c.marcas, isNotEmpty);
      for (final m in c.marcas) {
        if (m.inicio > 1) {
          final outra = c.marcas.any((o) => o.fim == m.inicio - 1);
          final fim = caixa(m.inicio - 2, m.inicio - 1).right;
          final vao = caixa(m.inicio, m.fim).left - 4 - fim - (outra ? 4 : 0);
          expect(vao, greaterThanOrEqualTo(4), reason: '$frase antes de $m');
        }
        if (m.fim + 2 <= frase.length) {
          final outra = c.marcas.any((o) => o.inicio == m.fim + 1);
          final ini = caixa(m.fim + 1, m.fim + 2).left;
          final vao = ini - caixa(m.inicio, m.fim).right - 4 - (outra ? 4 : 0);
          expect(vao, greaterThanOrEqualTo(4), reason: '$frase depois de $m');
        }
      }
      p.dispose();
      c.dispose();
    }
  });
}
