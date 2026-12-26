// Gera as cores, os textos e os ícones duotone a partir de docs/.
//
// Rode de dentro de app/ quando o Figma mudar:
//   dart run tool/gera_base.dart
import 'dart:convert';
import 'dart:io';

const _aviso =
    '// Gerado por tool/gera_base.dart a partir de docs/. Não edite à mão.\n'
    '// dart format off\n';

/// Ícone duotone -> token que dá a cor dele em cada tema.
const _corDoIcone = {
  'manha': 'categoria/hora',
  'tarde': 'categoria/hora',
  'horainicio': 'categoria/hora',
  'horafim': 'categoria/hora',
  'diainicio': 'categoria/agenda',
  'diafim': 'categoria/agenda',
  'noite': 'categoria/projetos',
};

/// Data comemorativa tem duas cores. A dela manda na forma e esta entra só no
/// detalhe.
const _segundaCor = {
  'natal': 'categoria/saude',
  'anonovo': 'categoria/lembrete',
  'carnaval': 'categoria/lembrete',
  'pascoa': 'categoria/comida',
  'saojoao': 'categoria/saude',
  'brasil': 'categoria/lembrete',
  'coracao': 'categoria/remedio',
  'vela': 'categoria/comida',
  'pipa': 'categoria/comida',
};

/// Caminho do arquivo gerado -> conteúdo.
Map<String, String> geraBase({String docs = '../docs'}) {
  final json =
      jsonDecode(File('$docs/tokens.json').readAsStringSync())
          as Map<String, dynamic>;
  return {
    'lib/base/tema/tokens.g.dart': _tokens(json),
    'lib/base/icones/duotone.g.dart': _duotone(json, docs),
  };
}

void main() {
  geraBase().forEach((caminho, conteudo) {
    File(caminho).writeAsStringSync(conteudo);
    stdout.writeln(caminho);
  });
}

String _nome(String token) {
  const com = 'áàâãéêíóôõúçÁÉÍÓÚÂÊÔÃÕÇ',
      sem =
          'aaaaeeiooouc'
          'AEIOUAEOAOC';
  final limpo = token.split('').map((c) {
    final i = com.indexOf(c);
    return i < 0 ? c : sem[i];
  }).join();
  final partes = limpo.split(RegExp(r'[^A-Za-z0-9]+'));
  return partes.first.toLowerCase() +
      partes.skip(1).map((p) => p[0].toUpperCase() + p.substring(1)).join();
}

/// `#rrggbb` ou `#rrggbbaa` -> `Color(0xAARRGGBB)`.
String _cor(String hex) {
  final h = hex.substring(1).toUpperCase();
  final argb = h.length == 8 ? h.substring(6) + h.substring(0, 6) : 'FF$h';
  return 'Color(0x$argb)';
}

String _tokens(Map<String, dynamic> json) {
  final temas = json['temas'] as Map<String, dynamic>;
  final paleta = json['paleta'] as Map<String, dynamic>;
  final numeros = json['numeros'] as Map<String, dynamic>;
  final claro = temas['claro'] as Map<String, dynamic>;
  final noturno = temas['noturno'] as Map<String, dynamic>;
  if (claro.keys.toSet().difference(noturno.keys.toSet()).isNotEmpty ||
      noturno.length != claro.length) {
    throw StateError('Claro e noturno precisam ter os mesmos tokens.');
  }
  final cores = {for (final k in claro.keys) k: _nome(k)};

  String valor(String v) => v.startsWith('{')
      ? 'Paleta.${_nome(v.substring(1, v.length - 1))}'
      : _cor(v);
  String tema(String nome, Map<String, dynamic> t) {
    double op(String k) =>
        ((numeros['icone/$k'] as Map<String, dynamic>)[nome] as num) / 100;
    return '  static const $nome = Cores(\n'
        '${cores.entries.map((e) => '    ${e.value}: ${valor(t[e.key] as String)},\n').join()}'
        '    opacidadeBase: ${op('opacidade-base')},\n'
        '    opacidadeApoio: ${op('opacidade-apoio')},\n'
        '  );\n';
  }

  final b = StringBuffer(_aviso)
    ..writeln("import 'dart:ui' show lerpDouble;\n")
    ..writeln("import 'package:flutter/material.dart';\n")
    ..writeln(
      '/// Cores cruas. Nas telas, prefira [Cores], que muda com o tema.',
    )
    ..writeln('abstract final class Paleta {');
  paleta.forEach(
    (k, v) => b.writeln('  static const ${_nome(k)} = ${_cor(v as String)};'),
  );
  b
    ..writeln('}\n')
    ..writeln('abstract final class Raios {');
  numeros.forEach((k, v) {
    if (!k.startsWith('radius/')) return;
    // "2xl" não pode começar nome em Dart.
    final n = k.substring(7).replaceFirst('2xl', 'xxl');
    b.writeln('  static const double $n = $v;');
  });
  b
    ..writeln('}\n')
    ..writeln('/// Cores do tema em uso: `context.cores`.')
    ..writeln('@immutable')
    ..writeln('class Cores extends ThemeExtension<Cores> {')
    ..writeln('  const Cores({');
  for (final n in cores.values) {
    b.writeln('    required this.$n,');
  }
  b
    ..writeln('    required this.opacidadeBase,')
    ..writeln('    required this.opacidadeApoio,')
    ..writeln('  });\n');
  cores.forEach((token, n) => b.writeln('  /// $token\n  final Color $n;'));
  b
    ..writeln('  /// Camada de base do ícone duotone.')
    ..writeln('  final double opacidadeBase;')
    ..writeln('  /// Camada de apoio do ícone duotone.')
    ..writeln('  final double opacidadeApoio;\n')
    ..writeln(tema('claro', claro))
    ..writeln(tema('noturno', noturno))
    ..writeln('  @override')
    ..writeln('  Cores copyWith({');
  for (final n in cores.values) {
    b.writeln('    Color? $n,');
  }
  b
    ..writeln('    double? opacidadeBase,')
    ..writeln('    double? opacidadeApoio,')
    ..writeln('  }) => Cores(');
  for (final n in [...cores.values, 'opacidadeBase', 'opacidadeApoio']) {
    b.writeln('    $n: $n ?? this.$n,');
  }
  b
    ..writeln('  );\n')
    ..writeln('  @override')
    ..writeln(
      '  Cores lerp(Cores? other, double t) => other == null ? this : Cores(',
    );
  for (final n in cores.values) {
    b.writeln('    $n: Color.lerp($n, other.$n, t)!,');
  }
  for (final n in ['opacidadeBase', 'opacidadeApoio']) {
    b.writeln('    $n: lerpDouble($n, other.$n, t)!,');
  }
  b
    ..writeln('  );')
    ..writeln('}\n')
    ..writeln('/// Estilos de texto do Figma. A cor vem de quem usa.')
    ..writeln('abstract final class Textos {');
  const pesos = {'Regular': 400, 'Medium': 500, 'SemiBold': 600, 'Bold': 700};
  for (final t in (json['texto'] as List).cast<Map<String, dynamic>>()) {
    final peso = pesos[t['peso']]!;
    final tamanho = t['tamanho'] as num;
    final espaco = tamanho * (t['espaco_letra_pct'] as num) / 100;
    b.writeln(
      '  /// ${t['nome']}\n'
      '  static const ${_nome(t['nome'] as String)} = TextStyle('
      "fontFamily: '${t['fonte']}', fontSize: $tamanho, "
      'height: ${(t['linha_pct'] as num) / 100}, letterSpacing: $espaco, '
      "fontWeight: FontWeight.w$peso, fontVariations: [FontVariation('wght', $peso)], "
      'leadingDistribution: TextLeadingDistribution.even);',
    );
  }
  b.writeln('}');
  return b.toString();
}

String _duotone(Map<String, dynamic> json, String docs) {
  final claro = (json['temas'] as Map)['claro'] as Map<String, dynamic>;
  final paleta = json['paleta'] as Map<String, dynamic>;
  final numeros = json['numeros'] as Map<String, dynamic>;
  final base = (numeros['icone/opacidade-base'] as Map)['claro'] as num;
  final apoio = (numeros['icone/opacidade-apoio'] as Map)['claro'] as num;
  final arquivos =
      Directory('$docs/icones')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.svg'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  final itens = <String>[];
  for (final f in arquivos) {
    final nome = f.uri.pathSegments.last.replaceAll('.svg', '');
    final token = _corDoIcone[nome] ?? 'categoria/$nome';
    String hexDe(String token) {
      final ref = claro[token] as String?;
      if (ref == null) throw StateError('Sem cor pro ícone $nome.');
      return ref.startsWith('{')
          ? paleta[ref.substring(1, ref.length - 1)] as String
          : ref;
    }

    final hex = hexDe(token);
    final segunda = _segundaCor[nome];
    final hex2 = segunda == null ? null : hexDe(segunda);

    var svg = f.readAsStringSync().replaceAll(RegExp(r'\s*\r?\n\s*'), '');
    final cores = RegExp(
      r'#[0-9a-fA-F]{6}',
    ).allMatches(svg).map((m) => m[0]!.toLowerCase()).toSet();
    final esperadas = {hex, ?hex2};
    if (cores.length != esperadas.length || !cores.containsAll(esperadas)) {
      throw StateError('$nome está em $cores e os tokens dizem $esperadas.');
    }
    svg = svg.replaceAll(RegExp(hex, caseSensitive: false), '{cor}');
    if (hex2 != null) {
      svg = svg.replaceAll(RegExp(hex2, caseSensitive: false), '{cor2}');
    }
    // O sino tem opacidade própria, igual nos dois temas.
    if (nome != 'lembrete') {
      svg = svg
          .replaceAll('opacity="${base / 100}"', 'opacity="{base}"')
          .replaceAll('opacity="${apoio / 100}"', 'opacity="{apoio}"');
      if (RegExp(r'opacity="[^{]').hasMatch(svg)) {
        throw StateError('$nome usa uma opacidade fora dos tokens.');
      }
    }
    itens.add(
      "  $nome(_cor${_nome('x/$nome').substring(1)}, '$svg'${segunda == null ? '' : ', _cor2${_nome('x/$nome').substring(1)}'})",
    );
  }
  final funcoes = arquivos.map((f) {
    final nome = f.uri.pathSegments.last.replaceAll('.svg', '');
    final token = _nome(_corDoIcone[nome] ?? 'categoria/$nome');
    final fim = '${_nome('x/$nome').substring(1)}(Cores c) => c.';
    final segunda = _segundaCor[nome];
    return 'Color _cor$fim$token;'
        '${segunda == null ? '' : '\nColor _cor2$fim${_nome(segunda)};'}';
  });
  return '$_aviso'
      "import 'package:flutter/painting.dart';\n\n"
      "import '../tema/tokens.g.dart';\n\n"
      '/// Ícones de duas camadas do Figma. Desenhe com `IconeDuotone`.\n'
      'enum Duotone {\n${itens.join(',\n')};\n\n'
      '  const Duotone(this.cor, this.svg, [this.cor2]);\n'
      '  final Color Function(Cores) cor;\n'
      '  /// A cor do detalhe, nas datas comemorativas.\n'
      '  final Color Function(Cores)? cor2;\n'
      '  /// SVG com {cor}, {cor2}, {base} e {apoio} no lugar dos valores do tema.\n'
      '  final String svg;\n'
      '}\n\n'
      '${funcoes.join('\n')}\n';
}
