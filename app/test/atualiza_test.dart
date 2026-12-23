import 'package:deixa_app/dados/atualiza.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('compara versões, com a beta abaixo da estável dela', () {
    expect(maisNova('2.0.1', '2.0.0'), isTrue);
    expect(maisNova('2.1.1', '2.0.10'), isTrue);
    expect(maisNova('2.0.1', '2.0.1.0010'), isTrue);
    expect(maisNova('2.0.1', '2.0.1'), isFalse);
    expect(maisNova('2.0.0', '2.0.1.0010'), isFalse);
    expect(maisNova('1.10.1', '2.0.0'), isFalse);
  });

  test('lê a publicação e recusa a que não dá pra conferir', () {
    Map<String, dynamic> pub(String? digest) => {
      'tag_name': 'v2.0.1',
      'assets': [
        {'name': 'notas.txt', 'digest': 'sha256:00'},
        {
          'name': 'deixa-2.0.1.apk',
          'size': 25713264,
          'digest': digest,
          'browser_download_url': 'https://github.com/x/deixa-2.0.1.apk',
        },
      ],
    };
    final l = Lancamento.doGitHub(pub('sha256:abc'))!;
    expect((l.versao, l.sha, l.peso), ('2.0.1', 'abc', '26 MB'));
    expect(l.destaque, isNull);
    final d = Lancamento.doGitHub({
      ...pub('sha256:abc'),
      'body':
          '- **A**: b\n\n<!-- destaque: {"titulo":"Toque","texto":"Novo","icone":"hora"} -->',
    })!.destaque!;
    expect(
      (d.titulo, d.texto, d.icone, d.foto),
      ('Toque', 'Novo', 'hora', null),
    );
    // Escrito errado não atrapalha a atualização.
    expect(
      Lancamento.doGitHub({
        ...pub('sha256:abc'),
        'body': '<!-- destaque: {"titulo":1} -->',
      })!.destaque,
      isNull,
    );
    expect(Lancamento.doGitHub(pub(null)), isNull);
    expect(Lancamento.doGitHub({'tag_name': 'v1.0.0'}), isNull);
  });
}
