import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../base/versao.g.dart';
import '../nativo/nativo.dart';

/// A novidade que vale mostrar enquanto a versão instala. Quem está aberto é o
/// app antigo, então ela vem escrita na publicação.
class Destaque {
  const Destaque(this.titulo, this.texto, this.icone, [this.foto]);
  final String titulo, texto;

  /// Nome do duotone. Fica no lugar da foto quando ela não vem.
  final String icone;
  final String? foto;

  static final _nota = RegExp(r'<!-- destaque: (\{.*\}) -->');

  static Destaque? doGitHub(Map<String, dynamic> m) {
    try {
      final x = _nota.firstMatch('${m['body']}')?[1];
      if (x == null) return null;
      final d = jsonDecode(x) as Map<String, dynamic>;
      return Destaque(
        d['titulo'] as String,
        d['texto'] as String,
        '${d['icone']}',
        [
          for (final a in m['assets'] as List? ?? const [])
            if ('${a['name']}'.startsWith('destaque.'))
              '${a['browser_download_url']}',
        ].firstOrNull,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Uma versão publicada no GitHub.
class Lancamento {
  const Lancamento(
    this.versao,
    this.url,
    this.tamanho,
    this.sha, [
    this.destaque,
  ]);
  final String versao, url, sha;
  final int tamanho;
  final Destaque? destaque;

  /// Nulo quando não tem APK ou o GitHub não disse o resumo dele: sem o resumo
  /// não dá pra conferir o arquivo.
  static Lancamento? doGitHub(Map<String, dynamic> m) {
    for (final a in m['assets'] as List? ?? const []) {
      final sha = '${a['digest'] ?? ''}';
      if ('${a['name']}'.endsWith('.apk') && sha.startsWith('sha256:')) {
        return Lancamento(
          '${m['tag_name']}'.replaceFirst('v', ''),
          a['browser_download_url'] as String,
          a['size'] as int,
          sha.substring(7),
          Destaque.doGitHub(m),
        );
      }
    }
    return null;
  }

  String get peso => '${(tamanho / 1000000).round()} MB';
}

/// A estável fica acima das betas dela: 2.0.1.0010 < 2.0.1 < 2.0.2.
bool maisNova(String a, String b) {
  List<int> partes(String v) {
    final l = [for (final x in v.split('.')) int.tryParse(x) ?? 0];
    while (l.length < 3) {
      l.add(0);
    }
    return l.length == 3 ? [...l, 9999] : l;
  }

  final x = partes(a), y = partes(b);
  for (var i = 0; i < 4; i++) {
    if (x[i] != y[i]) return x[i] > y[i];
  }
  return false;
}

enum Fase {
  parada,
  procurando,
  emDia,
  tem,
  baixando,
  pronta,
  instalando,
  falhou,
}

@immutable
class Atualizacao {
  const Atualizacao(this.fase, {this.qual, this.quanto = 0, this.erro});
  final Fase fase;
  final Lancamento? qual;

  /// De 0 a 1, baixando.
  final double quanto;
  final String? erro;
}

final atualizaProvider = NotifierProvider<Atualizador, Atualizacao>(
  Atualizador.new,
);

/// Procura versão nova no GitHub e baixa sozinho no Wi-Fi. Instalar é sempre
/// com o toque da pessoa. Na versão da loja nada disto existe.
class Atualizador extends Notifier<Atualizacao> {
  static const _daLoja = bool.fromEnvironment('LOJA');
  static const _onde =
      'https://api.github.com/repos/TonyRodIv/deixaApp/releases/latest';
  static const _espera = Duration(seconds: 15);
  static bool get existe => Nativo.existe && !_daLoja;

  DateTime? _ultima;

  @override
  Atualizacao build() {
    Nativo.aoInstalar = (como) => state = Atualizacao(
      Fase.pronta,
      qual: state.qual,
      erro: como == 'falhou' ? 'Não deu pra instalar. Tente de novo.' : null,
    );
    return const Atualizacao(Fase.parada);
  }

  /// Ao abrir o app e ao voltar pra ele, no máximo a cada 6 horas. Calado: sem
  /// internet, ninguém fica sabendo.
  Future<void> sozinho() async {
    if (!existe || _ocupado || state.fase == Fase.pronta) return;
    // Ficou pra baixar depois e agora tem Wi-Fi.
    if (state.fase == Fase.tem && await Nativo.semLimite()) {
      return baixa(calado: true);
    }
    final u = _ultima;
    if (u != null && DateTime.now().difference(u).inHours < 6) return;
    await _procura(calado: true);
    if (state.fase == Fase.tem && await Nativo.semLimite()) {
      await baixa(calado: true);
    }
  }

  bool get _ocupado => switch (state.fase) {
    Fase.procurando || Fase.baixando || Fase.instalando => true,
    _ => false,
  };

  Future<void> procura() async {
    if (_ocupado) return;
    await _procura();
    if (state.fase == Fase.tem && await Nativo.semLimite()) await baixa();
  }

  Future<void> _procura({bool calado = false}) async {
    final antes = state;
    if (!calado) state = const Atualizacao(Fase.procurando);
    final http = HttpClient()
      ..connectionTimeout = _espera
      ..userAgent = 'Deixa';
    try {
      final q = await http.getUrl(Uri.parse(_onde)).timeout(_espera);
      q.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
      final r = await q.close().timeout(_espera);
      // 404 é não ter nenhuma versão publicada ainda.
      if (r.statusCode != 200 && r.statusCode != 404) {
        throw HttpException('${r.statusCode}');
      }
      final texto = await utf8.decodeStream(r).timeout(_espera);
      final l = r.statusCode == 404
          ? null
          : Lancamento.doGitHub(jsonDecode(texto) as Map<String, dynamic>);
      _ultima = DateTime.now();
      if (l == null || !maisNova(l.versao, versao)) {
        state = const Atualizacao(Fase.emDia);
        unawaited(_limpa());
        return;
      }
      final f = await _arquivo(l);
      state = Atualizacao(
        await f.exists() && await f.length() == l.tamanho
            ? Fase.pronta
            : Fase.tem,
        qual: l,
      );
    } catch (_) {
      state = calado
          ? antes
          : const Atualizacao(
              Fase.falhou,
              erro:
                  'Não deu pra verificar. Confira a internet e tente de novo.',
            );
    } finally {
      http.close(force: true);
    }
  }

  Future<void> baixa({bool calado = false}) async {
    final l = state.qual;
    if (l == null || _ocupado) return;
    state = Atualizacao(Fase.baixando, qual: l);
    final http = HttpClient()
      ..connectionTimeout = _espera
      ..userAgent = 'Deixa';
    try {
      await _limpa();
      final f = await _arquivo(l);
      await f.parent.create(recursive: true);
      // Só ganha o nome certo quando chega inteiro.
      final meio = File('${f.path}.parte');
      final r = await (await http.getUrl(Uri.parse(l.url))).close();
      if (r.statusCode != 200) throw HttpException('${r.statusCode}');
      final sai = meio.openWrite();
      var n = 0, visto = 0;
      try {
        await sai.addStream(
          r.timeout(const Duration(seconds: 30)).map((b) {
            n += b.length;
            final cem = n * 100 ~/ l.tamanho;
            if (cem > visto) {
              visto = cem;
              state = Atualizacao(Fase.baixando, qual: l, quanto: cem / 100);
            }
            return b;
          }),
        );
      } finally {
        await sai.close();
      }
      if (n != l.tamanho) throw const HttpException('incompleto');
      await meio.rename(f.path);
      state = Atualizacao(Fase.pronta, qual: l);
    } catch (_) {
      state = Atualizacao(
        Fase.tem,
        qual: l,
        erro: calado ? null : 'O download parou. Tente de novo.',
      );
    } finally {
      http.close(force: true);
    }
  }

  Future<void> instala() async {
    final l = state.qual;
    if (l == null || state.fase != Fase.pronta) return;
    if (!await Nativo.pede('instalar')) {
      state = Atualizacao(
        Fase.pronta,
        qual: l,
        erro:
            'Pra atualizar, deixe o Deixa instalar apps nos ajustes do '
            'celular.',
      );
      return;
    }
    state = Atualizacao(Fase.instalando, qual: l);
    if (!await Nativo.instala((await _arquivo(l)).path, l.sha)) {
      // O arquivo veio com defeito: baixa outro.
      await _limpa();
      state = Atualizacao(
        Fase.tem,
        qual: l,
        erro: 'O arquivo veio com defeito. Baixe de novo.',
      );
    }
  }

  static Future<Directory> _pasta() async =>
      Directory(p.join((await getTemporaryDirectory()).path, 'atualiza'));

  static Future<File> _arquivo(Lancamento l) async =>
      File(p.join((await _pasta()).path, 'deixa-${l.versao}.apk'));

  static Future<void> _limpa() async {
    final d = await _pasta();
    if (await d.exists()) await d.delete(recursive: true);
  }
}
