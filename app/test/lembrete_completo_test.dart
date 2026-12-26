import 'package:deixa_app/base/frase/repeticao.dart';
import 'package:deixa_app/base/icones/categorias_icone.dart';
import 'package:deixa_app/base/icones/icone_duotone.dart';
import 'package:deixa_app/base/tema/tema.dart';
import 'package:deixa_app/dados/bloco.dart';
import 'package:deixa_app/dados/mapa.dart';
import 'package:deixa_app/dados/repositorio.dart';
import 'package:deixa_app/funcoes/lembretes/campos.dart';
import 'package:deixa_app/funcoes/lembretes/texto_com_links.dart';
import 'package:deixa_app/nativo/nativo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('todo ícone mora em uma categoria, e só em uma', () {
    final todos = [for (final c in CategoriaDeIcone.values) ...c.icones];
    expect(todos.toSet(), Duotone.values.toSet());
    expect(todos.length, Duotone.values.length);
    for (final i in Duotone.values) {
      expect(CategoriaDeIcone.de(i).icones, contains(i));
    }
  });

  test('o lembrete escolhe, e sem escolha vale o Perfil', () {
    expect(resolveCheia('', true), isTrue);
    expect(resolveCheia('', false), isFalse);
    expect(resolveCheia('cheia', false), isTrue);
    expect(resolveCheia('aviso', true), isFalse);
  });

  test('o convite perde o HTML e mantém linhas e links', () {
    expect(
      textoDoConvite(
        '<p>Pauta &amp; prazos</p><ul><li>Um</li><li>Dois</li></ul>'
        '<a href="https://meet.google.com/abc">Entrar</a>',
      ),
      'Pauta & prazos\n\n• Um\n• Dois\nEntrar: https://meet.google.com/abc'
          .replaceFirst('\n\n•', '\n\n•'),
    );
    expect(
      textoDoConvite(
        'Oi<br>tudo bem?\n________________\nTeams<https://t.co/x>',
      ),
      isNot(contains('____')),
    );
    expect(textoDoConvite('Linha 1\nLinha 2'), 'Linha 1\nLinha 2');
    expect(textoDoConvite('a < b e c > d'), 'a < b e c > d');
    expect(textoDoConvite(''), '');
  });

  test('o ponto do fim da frase não entra no link', () {
    expect(partesComLinks('Veja www.deixa.app. Ou ana@x.com'), [
      ('Veja ', null),
      ('www.deixa.app', 'https://www.deixa.app'),
      ('. Ou ', null),
      ('ana@x.com', 'mailto:ana@x.com'),
    ]);
    expect(partesComLinks('sem link'), [('sem link', null)]);
  });

  test('a repetição do calendário vira português', () {
    final d = DateTime(2026, 12, 23);
    expect(Repeticao.doCalendario('', d), '');
    expect(Repeticao.doCalendario('FREQ=DAILY', d), 'Todo dia');
    expect(Repeticao.doCalendario('FREQ=YEARLY', d), isNotEmpty);
    expect(
      Repeticao.doCalendario('FREQ=WEEKLY;BYDAY=MO,WE', d).toLowerCase(),
      allOf(contains('seg'), contains('qua')),
    );
  });

  test('ir ao mapa e voltar dá no mesmo lugar', () {
    for (final (a, o) in [(-9.6658, -35.7353), (-23.55, -46.63), (51.5, 0.1)]) {
      final (x, y) = Mapas.ponto(a, o);
      final (lat, lon) = Mapas.lugar(x, y);
      expect(lat, closeTo(a, 1e-6));
      expect(lon, closeTo(o, 1e-6));
    }
  });

  test('a nota simples guarda uma linha por bloco', () {
    final n = notaSimples('  Mercado ', 'Pão\nLeite');
    expect(n.titulo, 'Mercado');
    expect(Bloco.le(n.corpo).map((b) => b.texto), ['Pão', 'Leite']);
  });

  testWidgets('o texto diz o que a escolha faz', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: temaClaro,
        home: Scaffold(body: EscolheModo(false, aoEscolher: (_) {})),
      ),
    );
    expect(find.text('Notificação'), findsOneWidget);
    expect(find.text('Um aviso comum, com o som do celular.'), findsOneWidget);
  });
}
