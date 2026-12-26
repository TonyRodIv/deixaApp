// Cuida do número da versão. As regras estão em docs/versoes.md.
//
//   dart run tool/versao.dart           mostra a versão atual
//   dart run tool/versao.dart teste     próxima versão de teste
//   dart run tool/versao.dart publica   próxima versão estável
//   dart run tool/versao.dart meio      pula pro próximo do meio, em entrega muito grande
//   dart run tool/versao.dart grande    abre os testes da próxima versão grande
//
// O pubspec é a única fonte. O teste mora dentro do número de build, porque
// o pub só aceita três partes no nome.
import 'dart:io';

/// Número de teste que marca a versão estável: ela fica acima dos testes dela.
const _estavel = 9999;
const _primeiroTeste = 10;
const _maiorDaDireita = 10;

class Versao {
  const Versao(this.grande, this.meio, this.direita, [this.teste]);

  final int grande, meio, direita;

  /// `null` na estável.
  final int? teste;

  factory Versao.doBuild(int n) {
    final teste = n % 10000;
    return Versao(
      n ~/ 100000000,
      n ~/ 1000000 % 100,
      n ~/ 10000 % 100,
      teste == _estavel ? null : teste,
    );
  }

  /// Sempre cresce, que é o que o Android exige pra atualizar.
  int get build =>
      grande * 100000000 +
      meio * 1000000 +
      direita * 10000 +
      (teste ?? _estavel);

  String get base => '$grande.$meio.$direita';
  String get nome => teste == null ? base : '$base.${'$teste'.padLeft(4, '0')}';

  Versao get _seguinte => direita < _maiorDaDireita
      ? Versao(grande, meio, direita + 1)
      : Versao(grande, meio + 1, 0);

  Versao proximoTeste() {
    if (teste case final t?) return Versao(grande, meio, direita, t + 1);
    final s = _seguinte;
    return Versao(s.grande, s.meio, s.direita, _primeiroTeste);
  }

  Versao publica() => teste == null ? _seguinte : Versao(grande, meio, direita);

  Versao proximaDoMeio() => Versao(grande, meio + 1, 0);

  Versao proximaGrande() => Versao(grande + 1, 0, 0, _primeiroTeste);
}

void main(List<String> args) {
  final pubspec = File('pubspec.yaml');
  final linha = RegExp(r'^version: .*\+(\d+)$', multiLine: true);
  final texto = pubspec.readAsStringSync();
  final atual = Versao.doBuild(int.parse(linha.firstMatch(texto)![1]!));

  final nova = switch (args.firstOrNull) {
    null => atual,
    'teste' => atual.proximoTeste(),
    'publica' => atual.publica(),
    'meio' => atual.proximaDoMeio(),
    'grande' => atual.proximaGrande(),
    final outro => throw ArgumentError('Não conheço "$outro".'),
  };

  pubspec.writeAsStringSync(
    texto.replaceFirst(linha, 'version: ${nova.base}+${nova.build}'),
  );
  File('lib/base/versao.g.dart').writeAsStringSync(
    '// Gerado por tool/versao.dart. Não edite à mão.\n'
    "const versao = '${nova.nome}';\n",
  );
  stdout.writeln(nova.nome);
}
