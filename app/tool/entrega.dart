// Entrega a versão atual: gera o APK, assina com a chave definitiva e publica
// no GitHub, de onde o app se atualiza. Rode dentro de app/, com o commit já
// feito e a tag da versão nele.
//
//   dart run tool/entrega.dart         só gera e assina
//   dart run tool/entrega.dart sobe    gera, assina, envia a tag e publica
//
// A chave fica fora do projeto e nunca sobe. As regras: docs/versoes.md.
import 'dart:convert';
import 'dart:io';

const _saida = 'build/app/outputs/flutter-apk/app-release.apk';

Future<void> main(List<String> args) async {
  final sobe = args.contains('sobe');
  final versao = RegExp(
    "versao = '(.+)'",
  ).firstMatch(File('lib/base/versao.g.dart').readAsStringSync())![1]!;
  final tag = 'v$versao';
  final apk = File('build/deixa-$versao.apk');

  if (sobe) {
    if ((await _le('git', ['status', '--porcelain', '-uno'])).isNotEmpty) {
      _para('Tem mudança sem commit.');
    }
    if (!(await _le('git', [
      'tag',
      '--points-at',
      'HEAD',
    ])).split('\n').map((t) => t.trim()).contains(tag)) {
      _para('Falta a tag $tag neste commit.');
    }
  }

  if (!args.contains('pronto')) {
    await _faz('flutter', [
      'build', 'apk', '--release', '--target-platform', 'android-arm64',
      '--build-name=$versao', //
    ]);
  }
  await _assina(apk);
  stdout.writeln(apk.path);
  if (!sobe) return;

  await _faz('git', ['push', 'origin', 'HEAD', tag]);
  final nota = File('build/novidades.md')
    ..writeAsStringSync(_novidades(versao));
  // Nome que nunca muda: é o link do botão Baixar do site.
  final fixo = await apk.copy('build/deixa.apk');
  await _faz('gh', [
    'release',
    'create',
    tag,
    apk.path,
    fixo.path,
    ?_foto(),
    '--verify-tag',
    '--title',
    'Deixa $versao', '--notes-file', nota.path,
    // Beta não chega em quem usa a estável.
    if (versao.split('.').length > 3) '--prerelease',
  ]);
}

/// A linhagem prova pro Android que a chave nova veio da antiga: quem tinha o
/// app assinado com a de debug atualiza por cima, sem perder nada.
Future<void> _assina(File apk) async {
  final p = {
    for (final l in File('android/key.properties').readAsLinesSync())
      if (l.contains('='))
        l.substring(0, l.indexOf('=')): l.substring(l.indexOf('=') + 1),
  };
  final pasta = File(p['storeFile']!).parent.path;
  final sdk =
      Platform.environment['ANDROID_HOME'] ??
      '${Platform.environment['LOCALAPPDATA']}/Android/Sdk';
  final jar = Directory('$sdk/build-tools')
      .listSync()
      .map((d) => File('${d.path}/lib/apksigner.jar'))
      .lastWhere((f) => f.existsSync());
  await _faz(
    'java',
    [
      '-jar', jar.path, 'sign',
      '--ks', '$pasta/antiga.keystore', '--ks-pass', 'pass:android',
      '--ks-key-alias', 'androiddebugkey',
      '--next-signer', '--ks', p['storeFile']!, '--ks-pass', 'env:DEIXA',
      '--ks-key-alias', p['keyAlias']!,
      '--lineage', '$pasta/linhagem.bin', '--rotation-min-sdk-version', '28',
      '--out', apk.path, _saida, //
    ],
    {'DEIXA': p['storePassword']!},
  );
  await _faz('java', ['-jar', jar.path, 'verify', apk.path]);
}

/// Os títulos e textos das Novidades da versão, sem escrever de novo.
String _novidades(String versao) {
  final t = File('lib/funcoes/perfil/novidades.dart').readAsStringSync();
  final i = t.indexOf("'$versao',");
  if (i < 0) return '';
  final f = t.indexOf('\n  ),\n', i);
  final item = RegExp(r"Novidade\(\s*((?:'[^']*'\s*)+),\s*((?:'[^']*'\s*)+),");
  String junta(String s) =>
      RegExp("'([^']*)'").allMatches(s).map((m) => m[1]).join();
  return [
    for (final m in item.allMatches(t.substring(i, f)))
      '- **${junta(m[1]!)}**: ${junta(m[2]!)}',
    ?_destaque(t),
  ].join('\n');
}

/// Vai escondido no texto da publicação. O app antigo mostra enquanto instala.
/// Sem nada que mereça, ele mostra uma dica.
String? _destaque(String t) {
  final m = RegExp(
    r"const Destaque\? destaque = Destaque\(\s*'([^']*)',\s*'([^']*)',\s*'([^']*)'",
  ).firstMatch(t);
  if (m == null) return null;
  final d = jsonEncode({'titulo': m[1], 'texto': m[2], 'icone': m[3]});
  return '\n<!-- destaque: $d -->';
}

/// A foto do destaque, se esta versão tiver uma.
String? _foto() {
  final t = File('lib/funcoes/perfil/novidades.dart').readAsStringSync();
  if (_destaque(t) == null) return null;
  for (final f in ['tool/destaque.webp', 'tool/destaque.png']) {
    if (File(f).existsSync()) return f;
  }
  return null;
}

Future<String> _le(String c, List<String> a) async =>
    '${(await Process.run(c, a, runInShell: true)).stdout}'.trim();

Future<void> _faz(
  String c,
  List<String> a, [
  Map<String, String> ambiente = const {},
]) async {
  final p = await Process.start(
    c,
    a,
    runInShell: true,
    environment: ambiente,
    mode: ProcessStartMode.inheritStdio,
  );
  if (await p.exitCode != 0) _para('Parou em: $c ${a.first}');
}

Never _para(String porque) {
  stderr.writeln(porque);
  exit(1);
}
