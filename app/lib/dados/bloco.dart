import 'dart:convert';

enum TipoBloco {
  texto,
  titulo,
  subtitulo,
  lista,
  check,
  citacao,
  codigo,
  fotos,
  divisor,
}

/// Estilos de texto, somados num número só.
abstract final class Estilo {
  static const negrito = 1, italico = 2, sublinhado = 4, riscado = 8;

  /// Os bits de cima guardam qual link da lista do bloco, a partir de 1.
  static int link(int e) => e >> 4;
  static int comLink(int e, int qual) => (e & 15) | (qual << 4);
}

/// Um pedaço da nota. A nota é uma lista deles.
class Bloco {
  Bloco(
    this.tipo, {
    this.texto = '',
    List<int>? estilos,
    this.feito = false,
    List<String>? fotos,
    List<String>? links,
    this.legenda = '',
    this.tamanho = 'normal',
  }) : estilos = estilos ?? List.filled(texto.length, 0, growable: true),
       fotos = fotos ?? [],
       links = links ?? [];

  factory Bloco.deJson(Map<String, dynamic> j) {
    final texto = j['x'] as String? ?? '';
    final estilos = List.filled(texto.length, 0, growable: true);
    for (final e in (j['e'] as List? ?? const [])) {
      final [de as int, ate as int, qual as int] = e as List;
      for (var i = de; i < ate && i < estilos.length; i++) {
        estilos[i] = qual;
      }
    }
    return Bloco(
      TipoBloco.values.asNameMap()[j['t']] ?? TipoBloco.texto,
      texto: texto,
      estilos: estilos,
      feito: j['f'] == true,
      fotos: [for (final f in j['fotos'] as List? ?? const []) '$f'],
      links: [for (final l in j['l'] as List? ?? const []) '$l'],
      legenda: j['leg'] as String? ?? '',
      tamanho: j['tam'] as String? ?? 'normal',
    );
  }

  TipoBloco tipo;
  String texto;
  List<int> estilos;
  bool feito;
  List<String> fotos;
  List<String> links;
  String legenda;

  /// pequena, normal ou borda
  String tamanho;

  bool get temTexto => tipo != TipoBloco.fotos && tipo != TipoBloco.divisor;

  /// Número do link na lista. Cria se ainda não existe.
  int numeroDoLink(String url) {
    final i = links.indexOf(url);
    if (i >= 0) return i + 1;
    links.add(url);
    return links.length;
  }

  Map<String, dynamic> paraJson() {
    final e = <List<int>>[];
    for (var i = 0; i < estilos.length; i++) {
      if (estilos[i] == 0) continue;
      if (e.isNotEmpty && e.last[1] == i && e.last[2] == estilos[i]) {
        e.last[1] = i + 1;
      } else {
        e.add([i, i + 1, estilos[i]]);
      }
    }
    return {
      't': tipo.name,
      if (texto.isNotEmpty) 'x': texto,
      if (e.isNotEmpty) 'e': e,
      if (feito) 'f': true,
      if (links.isNotEmpty) 'l': links,
      if (fotos.isNotEmpty) 'fotos': fotos,
      if (legenda.isNotEmpty) 'leg': legenda,
      if (tamanho != 'normal') 'tam': tamanho,
    };
  }

  static List<Bloco> le(String corpo) {
    try {
      return [
        for (final j in jsonDecode(corpo) as List)
          Bloco.deJson(j as Map<String, dynamic>),
      ];
    } on FormatException {
      return [Bloco(TipoBloco.texto, texto: corpo)];
    }
  }

  static String escreve(List<Bloco> b) =>
      jsonEncode([for (final x in b) x.paraJson()]);

  /// Primeiras linhas, pro card.
  static String resumo(List<Bloco> b, {String separador = ' '}) => b
      .where(
        (x) =>
            x.temTexto &&
            x.texto.trim().isNotEmpty &&
            x.tipo != TipoBloco.subtitulo,
      )
      .take(4)
      .map((x) => x.texto.trim())
      .join(separador);

  static List<String> todasFotos(List<Bloco> b) => [
    for (final x in b) ...x.fotos,
  ];
}
