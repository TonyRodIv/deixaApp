import 'package:flutter_test/flutter_test.dart';

import 'package:deixa_app/base/versao.g.dart';
import 'package:deixa_app/funcoes/perfil/novidades.dart';

import '../tool/versao.dart';

void main() {
  test('as Novidades começam pela versão de agora', () {
    expect(versao, startsWith(novidades.first.$1));
    expect(novidades.first.$2.where((n) => n.ir != null), isNotEmpty);
    expect(novidades.length, lessThanOrEqualTo(3));
  });

  test('o da direita vai até 10 e aí o do meio sobe', () {
    var v = const Versao(1, 0, 0);
    final nomes = [for (var i = 0; i < 12; i++) (v = v.publica()).nome];
    expect(nomes.first, '1.0.1');
    expect(nomes[9], '1.0.10');
    expect(nomes[10], '1.1.1');
    expect(nomes[11], '1.1.2');
  });

  test('teste começa em 0010 e leva o número da estável que vai virar', () {
    var v = const Versao(1, 0, 0).proximoTeste();
    expect(v.nome, '1.0.1.0010');
    v = v.proximoTeste();
    expect(v.nome, '1.0.1.0011');
    expect(v.publica().nome, '1.0.1');
    expect(const Versao(1, 0, 10).proximoTeste().nome, '1.1.1.0010');
  });

  test('a grande recomeça do zero', () {
    final v = const Versao(1, 3, 7).proximaGrande();
    expect(v.nome, '2.0.0.0010');
    expect(v.publica().nome, '2.0.0');
  });

  test('o build sempre cresce e volta pra mesma versão', () {
    var v = const Versao(1, 0, 0, 10);
    for (var i = 0; i < 400; i++) {
      final n = switch (i % 7) {
        3 || 5 => v.publica(),
        6 when i % 91 == 6 => v.proximaGrande(),
        _ => v.proximoTeste(),
      };
      expect(n.build, greaterThan(v.build));
      expect(Versao.doBuild(n.build).nome, n.nome);
      v = n;
    }
  });

  test('pular pro meio volta a direita pro 1 e continua subindo', () {
    const de = Versao(1, 0, 4);
    expect(de.proximaDoMeio().nome, '1.1.1');
    expect(de.proximaDoMeio().build, greaterThan(de.build));
  });
}
