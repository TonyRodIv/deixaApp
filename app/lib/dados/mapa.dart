import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// O que o app desenha de um pedaço de mapa. A ordem é a de pintar.
enum Traco { verde, agua, rio, trilho, viela, rua, avenida, rodovia }

/// Uma linha ou área, em pixels, com o lugar da pessoa no zero.
typedef Linha = (Traco, Float32List);

class NomeDeRua {
  const NomeDeRua(this.texto, this.x, this.y, this.angulo, this.cabe);
  final String texto;
  final double x, y, angulo;

  /// Largura do pedaço reto onde o nome vai.
  final double cabe;
}

typedef Vizinhanca = ({List<Linha> linhas, List<NomeDeRua> nomes});

/// As ruas em volta de um lugar. Os dados são do OpenStreetMap, servidos pelo
/// OpenFreeMap, sem chave e sem cadastro. O pedido leva só o quadrado do mapa,
/// de uns 2 km de lado: o endereço exato não sai do celular.
abstract final class Mapas {
  static const _zoom = 14;

  /// Lado de um quadrado na tela. Dá mais ou menos 1,6 m por pixel.
  static const lado = 1400.0;

  /// O que cabe no maior mapa do app, a partir do meio.
  static const meiaLargura = 400.0, meiaAltura = 120.0;

  static const _validade = Duration(days: 90);
  static const _espera = Duration(seconds: 12);
  static final _abertos = <String, Future<Vizinhanca?>>{};
  static Future<String>? _endereco;

  /// Troca a internet nos testes.
  @visibleForTesting
  static set falso(Future<Uint8List> Function(int x, int y)? f) {
    _abertos.clear();
    _soltos.clear();
    _falso = f;
  }

  static Future<Uint8List> Function(int x, int y)? _falso;

  /// O lugar no mapa inteiro, contado em quadrados.
  static (double, double) ponto(double lat, double lon) {
    final n = pow(2, _zoom).toDouble();
    final r = lat.clamp(-85.0, 85.0) * pi / 180;
    return ((lon + 180) / 360 * n, (1 - log(tan(r) + 1 / cos(r)) / pi) / 2 * n);
  }

  /// O caminho de volta de [ponto].
  static (double, double) lugar(double x, double y) {
    final n = pow(2, _zoom).toDouble();
    final t = pi * (1 - 2 * y / n);
    return (atan((exp(t) - exp(-t)) / 2) * 180 / pi, x / n * 360 - 180);
  }

  /// Quantos quadrados tem de um lado ao outro do mundo.
  static const quantos = 1 << _zoom;

  static final _soltos = <(int, int), Future<Vizinhanca?>>{};

  /// Um quadrado inteiro, com o zero no meio dele. Pro mapa que anda.
  static Future<Vizinhanca?> quadrado(int x, int y) {
    final k = (x, y);
    if (_soltos[k] case final f?) return f;
    if (_soltos.length > 24) _soltos.remove(_soltos.keys.first);
    final f = _soltos[k] = () async {
      try {
        final b = await _quadrado(x % quantos, y);
        return await compute(_inteiro, b);
      } catch (_) {
        return null;
      }
    }();
    unawaited(
      f.then((v) {
        if (v == null) _soltos.remove(k);
      }),
    );
    return f;
  }

  static Vizinhanca _inteiro(Uint8List b) => junta(
    [(b, -lado / 2, -lado / 2)],
    limite: (lado / 2, lado / 2),
    nomeAte: (lado / 2 - 12, lado / 2 - 12),
  );

  /// `null` quando não deu pra buscar. Aí a próxima vez tenta de novo.
  static Future<Vizinhanca?> em(double lat, double lon) {
    final k = '$lat,$lon';
    if (_abertos[k] case final f?) return f;
    if (_abertos.length > 6) _abertos.remove(_abertos.keys.first);
    final f = _abertos[k] = _le(lat, lon);
    unawaited(
      f.then((v) {
        if (v == null) _abertos.remove(k);
      }),
    );
    return f;
  }

  static Future<Vizinhanca?> _le(double lat, double lon) async {
    try {
      final (x, y) = ponto(lat, lon);
      const dx = meiaLargura / lado, dy = meiaAltura / lado;
      final n = 1 << _zoom;
      final quais = [
        for (var j = (y - dy).floor(); j <= (y + dy).floor(); j++)
          for (var i = (x - dx).floor(); i <= (x + dx).floor(); i++)
            if (j >= 0 && j < n) (i, j),
      ];
      final bytes = await Future.wait([
        for (final (i, j) in quais) _quadrado(i % n, j),
      ]);
      return await compute(_perto, [
        for (final (k, (i, j)) in quais.indexed)
          (bytes[k], (i - x) * lado, (j - y) * lado),
      ]);
    } catch (_) {
      return null;
    }
  }

  static Vizinhanca _perto(List<(Uint8List, double, double)> l) => junta(l);

  static Future<Uint8List> _quadrado(int x, int y) async {
    if (_falso case final f?) return f(x, y);
    final pasta = p.join((await getApplicationCacheDirectory()).path, 'mapa');
    final f = File(p.join(pasta, '${_zoom}_${x}_$y.pbf'));
    final tem = await f.exists();
    if (tem && DateTime.now().difference(await f.lastModified()) < _validade) {
      return f.readAsBytes();
    }
    try {
      final b = await _baixa(
        (await (_endereco ??= _acha()))
            .replaceFirst('{z}', '$_zoom')
            .replaceFirst('{x}', '$x')
            .replaceFirst('{y}', '$y'),
      );
      await Directory(pasta).create(recursive: true);
      // Só ganha o nome certo quando chega inteiro.
      final meio = File('${f.path}.parte');
      await meio.writeAsBytes(b);
      await meio.rename(f.path);
      return b;
    } catch (_) {
      _endereco = null;
      // Rua velha é melhor que nenhuma.
      if (tem) return f.readAsBytes();
      rethrow;
    }
  }

  /// O endereço dos quadrados muda a cada atualização do mapa.
  static Future<String> _acha() async {
    final b = await _baixa('https://tiles.openfreemap.org/planet');
    final j = jsonDecode(utf8.decode(b)) as Map<String, dynamic>;
    return (j['tiles'] as List).first as String;
  }

  static Future<Uint8List> _baixa(String url) async {
    final http = HttpClient()
      ..connectionTimeout = _espera
      ..userAgent = 'Deixa';
    try {
      final r = await (await http.getUrl(
        Uri.parse(url),
      )).close().timeout(_espera);
      if (r.statusCode != 200) throw HttpException('${r.statusCode}');
      final b = BytesBuilder(copy: false);
      await for (final c in r.timeout(_espera)) {
        b.add(c);
      }
      return b.takeBytes();
    } finally {
      http.close(force: true);
    }
  }
}

/// Lê os quadrados e deixa só o que aparece. Roda fora da tela.
///
/// [limite] é o que aparece a partir do meio, e [nomeAte], até onde um nome de
/// rua pode ir.
Vizinhanca junta(
  List<(Uint8List, double, double)> quadrados, {
  (double, double) limite = (Mapas.meiaLargura, Mapas.meiaAltura),
  (double, double) nomeAte = (180, 56),
}) {
  final linhas = <Linha>[];
  final nomes = <String, NomeDeRua>{};
  for (final (b, x, y) in quadrados) {
    _Quadrado(x, y, linhas, nomes, limite, nomeAte).le(b);
  }
  linhas.sort((a, b) => a.$1.index - b.$1.index);
  return (
    linhas: linhas,
    nomes: nomes.values.toList()..sort((a, b) => b.cabe.compareTo(a.cabe)),
  );
}

/// O mínimo do formato Mapbox Vector Tile, que é protobuf.
class _Quadrado {
  _Quadrado(this.x, this.y, this.linhas, this.nomes, this.limite, this.nomeAte);
  final (double, double) limite, nomeAte;
  final double x, y;
  final List<Linha> linhas;
  final Map<String, NomeDeRua> nomes;

  static const _camadas = {
    'park',
    'landcover',
    'landuse',
    'water',
    'waterway',
    'transportation',
    'transportation_name',
  };

  void le(Uint8List b) {
    final l = _Leitor(b, 0, b.length);
    while (l.tem) {
      final (campo, tipo) = l.chave();
      if (campo == 3 && tipo == 2) {
        _camada(l.pedaco());
      } else {
        l.pula(tipo);
      }
    }
  }

  void _camada(_Leitor l) {
    var nome = '';
    var escala = 4096;
    final chaves = <String>[], valores = <String>[];
    final coisas = <_Leitor>[];
    while (l.tem) {
      final (campo, tipo) = l.chave();
      switch (campo) {
        case 1:
          nome = l.pedaco().texto();
          if (!_camadas.contains(nome)) return;
        case 2:
          coisas.add(l.pedaco());
        case 3:
          chaves.add(l.pedaco().texto());
        case 4:
          final v = l.pedaco();
          var t = '';
          while (v.tem) {
            final (c, tp) = v.chave();
            c == 1 && tp == 2 ? t = v.pedaco().texto() : v.pula(tp);
          }
          valores.add(t);
        case 5:
          escala = l.numero();
        default:
          l.pula(tipo);
      }
    }
    for (final c in coisas) {
      _coisa(nome, c, chaves, valores, Mapas.lado / escala);
    }
  }

  void _coisa(
    String camada,
    _Leitor l,
    List<String> chaves,
    List<String> valores,
    double e,
  ) {
    var forma = 0;
    _Leitor? desenho;
    final tem = <String, String>{};
    while (l.tem) {
      final (campo, tipo) = l.chave();
      switch (campo) {
        case 2:
          final t = l.pedaco();
          while (t.tem) {
            tem[chaves[t.numero()]] = valores[t.numero()];
          }
        case 3:
          forma = l.numero();
        case 4:
          desenho = l.pedaco();
        default:
          l.pula(tipo);
      }
    }
    if (desenho == null) return;
    if (camada == 'transportation_name') {
      final nome = tem['name'] ?? '';
      if (forma == 2 && nome.isNotEmpty) {
        for (final f in _formas(desenho, e, 2)) {
          _nome(nome, f);
        }
      }
      return;
    }
    final t = _traco(camada, tem);
    // Área só em verde e água; rua desenhada como área é praça ou calçadão.
    if (t == null || forma != (t.index <= Traco.agua.index ? 3 : 2)) return;
    for (final f in _formas(desenho, e, forma)) {
      if (_aparece(f)) linhas.add((t, f));
    }
  }

  static Traco? _traco(String camada, Map<String, String> tem) {
    final c = tem['class'];
    if (tem['brunnel'] == 'tunnel') return null;
    return switch (camada) {
      'park' => Traco.verde,
      'landcover' => switch (c) {
        'grass' || 'wood' || 'wetland' => Traco.verde,
        _ => null,
      },
      'landuse' => switch (c) {
        'cemetery' || 'pitch' || 'playground' => Traco.verde,
        _ => null,
      },
      'water' => Traco.agua,
      'waterway' => Traco.rio,
      _ => switch (c) {
        'motorway' || 'trunk' => Traco.rodovia,
        'primary' || 'secondary' => Traco.avenida,
        'tertiary' || 'minor' => Traco.rua,
        'service' || 'path' || 'track' || 'pedestrian' => Traco.viela,
        'rail' || 'transit' => Traco.trilho,
        _ => null,
      },
    };
  }

  Iterable<Float32List> _formas(_Leitor l, double e, int forma) sync* {
    var px = 0, py = 0;
    var pontos = <double>[];
    while (l.tem) {
      final n = l.numero();
      final qual = n & 7, vezes = n >> 3;
      if (qual == 7) continue;
      for (var i = 0; i < vezes; i++) {
        if (qual == 1 && pontos.isNotEmpty) {
          yield Float32List.fromList(pontos);
          pontos = [];
        }
        px += l.sinal();
        py += l.sinal();
        pontos
          ..add(x + px * e)
          ..add(y + py * e);
      }
    }
    if (pontos.length >= 4) yield Float32List.fromList(pontos);
  }

  bool _aparece(Float32List f) {
    var x0 = double.infinity, y0 = x0, x1 = -x0, y1 = -x0;
    for (var i = 0; i < f.length; i += 2) {
      x0 = min(x0, f[i]);
      x1 = max(x1, f[i]);
      y0 = min(y0, f[i + 1]);
      y1 = max(y1, f[i + 1]);
    }
    return x1 > -limite.$1 - 12 &&
        x0 < limite.$1 + 12 &&
        y1 > -limite.$2 - 12 &&
        y0 < limite.$2 + 12;
  }

  /// Guarda o maior pedaço quase reto da rua que está à vista.
  void _nome(String nome, Float32List f) {
    var de = 0;
    while (de + 3 < f.length) {
      var ate = de + 2;
      final a0 = atan2(f[ate + 1] - f[de + 1], f[ate] - f[de]);
      while (ate + 3 < f.length) {
        final a = atan2(f[ate + 3] - f[ate + 1], f[ate + 2] - f[ate]);
        if (cos(a - a0) < .985) break;
        ate += 2;
      }
      _guarda(nome, f[de], f[de + 1], f[ate], f[ate + 1]);
      de = ate;
    }
  }

  void _guarda(String nome, double ax, double ay, double bx, double by) {
    // Corta no que aparece, pra o nome não cair fora do mapa.
    var t0 = 0.0, t1 = 1.0;
    final dx = bx - ax, dy = by - ay;
    for (final (d, q) in [
      (-dx, ax + nomeAte.$1),
      (dx, nomeAte.$1 - ax),
      (-dy, ay + nomeAte.$2),
      (dy, nomeAte.$2 - ay),
    ]) {
      if (d == 0) {
        if (q < 0) return;
      } else if (d < 0) {
        t0 = max(t0, q / d);
      } else {
        t1 = min(t1, q / d);
      }
    }
    if (t0 >= t1) return;
    final cabe = (t1 - t0) * sqrt(dx * dx + dy * dy);
    if (cabe < 40 || cabe <= (nomes[nome]?.cabe ?? 0)) return;
    var a = atan2(dy, dx);
    // Nunca de cabeça pra baixo.
    if (a > pi / 2) a -= pi;
    if (a <= -pi / 2) a += pi;
    final m = (t0 + t1) / 2;
    nomes[nome] = NomeDeRua(nome, ax + dx * m, ay + dy * m, a, cabe);
  }
}

class _Leitor {
  _Leitor(this.b, this.i, this.fim);
  final Uint8List b;
  int i;
  final int fim;

  bool get tem => i < fim;

  int numero() {
    var n = 0, s = 0;
    while (true) {
      final v = b[i++];
      n |= (v & 127) << s;
      if (v < 128) return n;
      s += 7;
    }
  }

  int sinal() {
    final n = numero();
    return (n >> 1) ^ -(n & 1);
  }

  (int, int) chave() {
    final n = numero();
    return (n >> 3, n & 7);
  }

  _Leitor pedaco() {
    final n = numero();
    if (n < 0 || i + n > fim) throw const FormatException('mapa');
    final l = _Leitor(b, i, i + n);
    i += n;
    return l;
  }

  String texto() => utf8.decode(b.sublist(i, fim), allowMalformed: true);

  void pula(int tipo) => switch (tipo) {
    0 => numero(),
    1 => i += 8,
    2 => pedaco(),
    5 => i += 4,
    _ => throw const FormatException('mapa'),
  };
}
