import 'datas.dart';

/// O que um trecho da frase significa. Dia é azul, hora é laranja.
enum TipoMarca { dia, hora, repeticao }

class Marca {
  const Marca(this.inicio, this.fim, this.tipo, this.comeco);
  final int inicio;
  final int fim;
  final TipoMarca tipo;

  /// Onde começa a preposição que vem antes ("às", "na"), fora da pintura.
  final int comeco;
}

/// O que o app entendeu de uma frase.
class Leitura {
  const Leitura({
    required this.marcas,
    required this.titulo,
    required this.dia,
    required this.hora,
    required this.regra,
    required this.diaTexto,
    required this.repTexto,
    required this.horaTexto,
    required this.artigo,
    required this.passou,
  });

  final List<Marca> marcas;

  /// A frase sem o dia e a hora.
  final String titulo;
  final DateTime? dia;

  /// Minutos desde a meia-noite.
  final int? hora;

  /// Regra de repetição, no formato de `Repeticao`.
  final String regra;
  final String diaTexto;
  final String repTexto;
  final String horaTexto;
  final String artigo;
  final bool passou;

  bool get vazia => marcas.isEmpty;

  /// Mesmo formato de `docs/frases_teste.txt`.
  String get resposta => passou
      ? 'PASSOU'
      : [
          repTexto.isNotEmpty ? repTexto : diaTexto,
          if (horaTexto.isNotEmpty) '$artigo $horaTexto',
        ].where((s) => s.isNotEmpty).join(' ');
}

/// Tira acento sem mudar o tamanho, pra posição bater com a frase original.
String semAcento(String s) {
  const de = 'áàâãäéèêëíìîïóòôõöúùûüçñ', para = 'aaaaaeeeeiiiiooooouuuucn';
  final b = StringBuffer();
  for (final c in s.split('')) {
    final m = c.toLowerCase();
    final i = de.indexOf(m);
    b.write(i >= 0 ? para[i] : (m.length == 1 ? m : c));
  }
  return b.toString();
}

const _numeros = {
  'um': 1, 'uma': 1, 'dois': 2, 'duas': 2, 'tres': 3, 'quatro': 4, //
  'cinco': 5, 'seis': 6, 'sete': 7, 'oito': 8, 'nove': 9, 'dez': 10,
  'onze': 11, 'doze': 12, 'quinze': 15, 'vinte': 20, 'trinta': 30,
};
const _semana =
    '(domingo|segunda|terca|quarta|quinta|sexta|sabado)(?:[- ]feira)?';
const _mes =
    '(janeiro|fevereiro|marco|abril|maio|junho|julho|agosto|setembro|outubro|novembro|dezembro|jan|fev|mar|abr|mai|jun|jul|ago|set|out|nov|dez)';
const _antes = r'(?<!\w)', _depois = r'(?!\w)';
const _porExtenso =
    'uma|duas|tres|quatro|cinco|seis|sete|oito|nove|dez|onze|doze';
final _qualquerNumero =
    '(\\d{1,3}|${(_numeros.keys.toList()..sort((a, b) => b.length - a.length)).join('|')})';

int _num(String v) => _numeros[v] ?? int.parse(v);
int _diaSemana(String v) => [
  'dom',
  'seg',
  'ter',
  'qua',
  'qui',
  'sex',
  'sab',
].indexOf(v.substring(0, 3));
int _numMes(String v) => [
  'jan', 'fev', 'mar', 'abr', 'mai', 'jun', //
  'jul', 'ago', 'set', 'out', 'nov', 'dez',
].indexOf(v.substring(0, 3));

final _cache = <String, RegExp>{};
RegExp _re(String x) => _cache[x] ??= RegExp('$_antes$x$_depois');

/// Entende dia, hora e repetição numa frase em português.
/// Portado de `landing/fonte/entende.js`. As respostas têm que ser iguais.
Leitura leFrase(String txt, [DateTime? momento]) {
  final agora = momento ?? DateTime.now();
  final hoje = soDia(agora);
  var s = semAcento(txt);
  final marcas = <Marca>[];

  RegExpMatch? pega(String fonte, [TipoMarca tipo = TipoMarca.dia]) {
    final m = _re(fonte).firstMatch(s);
    if (m == null) return null;
    final p = m.groupNames.contains('p') ? (m.namedGroup('p') ?? '').length : 0;
    marcas.add(Marca(m.start + p, m.end, tipo, m.start));
    s = s.replaceRange(m.start, m.end, '\u0001' * (m.end - m.start));
    return m;
  }

  DateTime mais(int n) => maisDias(hoje, n);
  DateTime? valida(int a, int mes, int d) {
    final x = DateTime(a, mes + 1, d);
    return x.month == mes + 1 && x.day == d ? x : null;
  }

  int ate(int d) => (d - diaDaSemana(hoje) + 7) % 7;

  DateTime? dia, exato;
  int? h;
  var mi = 0, rep = '', regra = '', per = '', aprox = '', diaFixo = -1;
  var semanaSolta = false;
  int? diaRep;
  RegExpMatch? m;
  const tr = TipoMarca.repeticao, th = TipoMarca.hora;

  // Repetição
  final semanaPlural = _semana
      .replaceFirst('domingo', 'domingos?')
      .replaceFirst('|sabado', '|sabados?')
      .replaceAllMapped(
        RegExp('(segunda|terca|quarta|quinta|sexta)'),
        (x) => '${x[1]}s?',
      );
  if (pega(
        '(?:(?:de )?segunda a sexta|(?:em |nos )?dias? (?:de semana|uteis)|todo dia util)',
        tr,
      ) !=
      null) {
    rep = 'de segunda a sexta';
    regra = 'uteis';
  } else if ((m = pega('tod[oa]s? (?:os |as )?$semanaPlural', tr)) != null) {
    diaFixo = _diaSemana(m![1]!);
    rep =
        '${diaFixo == 0 || diaFixo == 6 ? 'todo' : 'toda'} ${diasInteiros[diaFixo]}';
    regra = 'semana';
  } else if ((m = pega(
        r'(?:todos os dias|todo (?:santo )?dia|diariamente|toda (manha|tarde|noite))(?! \d)',
        tr,
      )) !=
      null) {
    rep = 'todo dia';
    regra = 'dia';
    per = m![1] ?? '';
  } else if ((m = pega(
        '(?:todo mes|mensalmente|todo dia $_qualquerNumero)',
        tr,
      )) !=
      null) {
    diaRep = m![1] == null ? null : _num(m[1]!);
    rep = diaRep == null ? 'todo mês' : 'todo dia $diaRep';
    regra = 'mes';
  } else if (pega('(?:toda semana|semanalmente)', tr) != null) {
    rep = 'toda semana';
    regra = 'semana';
  } else if (pega('(?:todo ano|anualmente)', tr) != null) {
    rep = 'todo ano';
    regra = 'ano';
  } else if ((m = pega(
        '(?:a |de )?cada $_qualquerNumero (hora|dia|semana)s?',
        tr,
      )) !=
      null) {
    final n = _num(m![1]!);
    rep = 'a cada $n ${m[2]}${n > 1 ? 's' : ''}';
    regra = 'cada:${n < 1 ? 1 : n}:${m[2]}';
  }

  // Daqui a pouco
  if (pega('(?<p>em |daqui (?:a |ha )?|dentro de |daqui)?meia hora', th) !=
      null) {
    exato = agora.add(const Duration(minutes: 30));
  } else if ((m = pega(
        '(?<p>em |daqui (?:a |ha )?|dentro de )$_qualquerNumero\\s?(minutos?|mins?|horas?|hrs?|h)(?: e (meia|\\d{1,2}))?',
        th,
      )) !=
      null) {
    final n = _num(m![2]!);
    final resto = m[4] == null
        ? 0
        : m[4] == 'meia'
        ? 30
        : int.parse(m[4]!);
    exato = agora.add(Duration(minutes: m[3]![0] == 'm' ? n : n * 60 + resto));
  }

  // Dias relativos e datas
  if ((m = pega(
        '(?<p>em |daqui (?:a |ha )?|dentro de )$_qualquerNumero (dia|semana|mes|mese)s?',
      )) !=
      null) {
    final n = _num(m![2]!);
    if (m[3]![0] == 'd') {
      dia = mais(n);
    } else if (m[3]![0] == 's') {
      dia = mais(7 * n);
    } else {
      final ultimo = DateTime(hoje.year, hoje.month + n + 1, 0).day;
      dia = DateTime(
        hoje.year,
        hoje.month + n,
        hoje.day < ultimo ? hoje.day : ultimo,
      );
    }
  } else if (pega('depois de amanha') != null) {
    dia = mais(2);
  } else if (pega('(?:amanha|amnha|amanh)') != null) {
    dia = mais(1);
  } else if (pega('(?:hoje|hj)') != null) {
    dia = hoje;
  } else if ((m = pega(
        '(?<p>n[oa] |pr[oa] |ate )?(?:dia )?(\\d{1,2}|primeiro)[o°]? de $_mes(?: de (\\d{4}))?',
      )) !=
      null) {
    final d = m![2] == 'primeiro' ? 1 : int.parse(m[2]!), k = _numMes(m[3]!);
    dia = valida(m[4] == null ? hoje.year : int.parse(m[4]!), k, d);
    if (dia != null && dia.isBefore(hoje) && m[4] == null) {
      dia = valida(hoje.year + 1, k, d);
    }
  } else if ((m = pega(
        r'(?<p>dia |em )?(\d{1,2})/(\d{1,2})(?:/(\d{4}|\d{2}))?',
      )) !=
      null) {
    final a = m![4] == null
        ? hoje.year
        : int.parse(m[4]!) + (m[4]!.length == 2 ? 2000 : 0);
    final k = int.parse(m[3]!) - 1, d = int.parse(m[2]!);
    dia = valida(a, k, d);
    if (dia != null && dia.isBefore(hoje) && m[4] == null) {
      dia = valida(a + 1, k, d);
    }
  } else if ((m = pega(
        r'(?<p>n[oa] |pr[oa] |ate )?dia (\d{1,2}|primeiro)(?: do (?:mes que vem|proximo mes))?(?!\s?h|:)',
      )) !=
      null) {
    final d = m![2] == 'primeiro' ? 1 : int.parse(m[2]!);
    for (var k = m[0]!.contains('mes') ? 1 : 0; k < 4 && dia == null; k++) {
      final x = DateTime(hoje.year, hoje.month + k, d);
      if (x.day == d && !x.isBefore(hoje)) dia = x;
    }
  } else if (diaFixo < 0 &&
      (m = pega(
            '(?<p>n[oa] |nest[ae] |ness[ae] |est[ae] |ess[ae] |pr[oa] |ate )?(?:proxim[oa] )?$_semana(?: (?:que vem|da (?:semana que vem|proxima semana|outra semana)|da semana))?',
          )) !=
          null) {
    final w = _diaSemana(m![2]!), n = ate(w);
    final seg = (8 - diaDaSemana(hoje)) % 7 == 0
        ? 7
        : (8 - diaDaSemana(hoje)) % 7;
    final longe = RegExp('proxim|que vem').hasMatch(m[0]!);
    if (RegExp('da (semana que|proxima|outra)').hasMatch(m[0]!)) {
      dia = mais(seg + (w + 6) % 7);
    } else {
      dia = mais(longe && n == 0 ? 7 : n);
      semanaSolta = n == 0 && !longe;
    }
  } else if (pega(
        '(?<p>n[oa] )?(?:semana que vem|proxima semana|outra semana)',
      ) !=
      null) {
    final n = (8 - diaDaSemana(hoje)) % 7;
    dia = mais(n == 0 ? 7 : n);
    aprox = 'semana';
  } else if (pega(
        '(?<p>n[oa] )?(?:proximo )?(?:fim de semana|fds|final de semana)(?: que vem)?',
      ) !=
      null) {
    dia = mais(ate(6));
  } else if (pega('(?<p>n[oa] )?(?:fim|final) do mes') != null) {
    dia = DateTime(hoje.year, hoje.month + 1, 0);
  } else if (pega('(?<p>n[oa] )?(?:mes que vem|proximo mes)') != null) {
    dia = DateTime(hoje.year, hoje.month + 1, 1);
  } else if (pega('(?<p>n[oa] )?(?:ano que vem|proximo ano)') != null) {
    dia = DateTime(hoje.year + 1, 1, 1);
  } else if (pega('(?<p>n[oa] )?natal') != null) {
    dia = DateTime(hoje.year, 12, 25);
    if (dia.isBefore(hoje)) dia = DateTime(hoje.year + 1, 12, 25);
  }

  // Horas
  const ph = '(?<p>(?:la )?(?:pel[ao]s|as|a|umas|ate as|das|depois das) )?';
  const pd = '(?: (?:da|de|a) (manha|tarde|noite|madrugada))?';
  int quebrado(String? v) => v == null
      ? 0
      : v == 'meia'
      ? 30
      : v == 'quinze'
      ? 15
      : int.parse(v);
  if (exato == null) {
    if ((m = pega('${ph}meio[- ]dia( e meia)?', th)) != null) {
      h = 12;
      mi = m![2] == null ? 0 : 30;
    } else if ((m = pega('${ph}meia[- ]noite( e meia)?', th)) != null) {
      h = 0;
      mi = m![2] == null ? 0 : 30;
      per = 'zero';
    } else if ((m = pega(
          '$ph([01]?\\d|2[0-4])(?::([0-5]\\d)(?:\\s?h(?:rs|oras)?)?|\\s?(?:h|hrs|hs)\\s?([0-5]\\d)?(?:\\s?min)?|\\s?horas?)(?: e (meia|quinze|\\d{2}))?$pd',
          th,
        )) !=
        null) {
      h = int.parse(m![2]!);
      mi = int.parse(m[3] ?? m[4] ?? '0');
      if (mi == 0) mi = quebrado(m[5]);
      per = m[6] ?? per;
    } else if ((m = pega('$ph(\\d{1,2})\\s?(am|pm)', th)) != null) {
      h = int.parse(m![2]!) % 12 + (m[3] == 'pm' ? 12 : 0);
      per = 'zero';
    } else if ((m = pega(
          '$ph(1[0-2]|\\d|$_porExtenso)(?: e (meia|quinze))? (?:da|de) (manha|tarde|noite|madrugada)',
          th,
        )) !=
        null) {
      h = _num(m![2]!);
      mi = quebrado(m[3]);
      per = m[4]!;
    } else if ((m = pega(
          '(?<p>(?:la )?(?:pelas|as|ate as) )(2[0-3]|1?\\d|$_porExtenso)(?: e (meia|quinze|\\d{2}))?'
          '${RegExp('[àÀ]s ').hasMatch(txt) ? '' : '(?=\\s*(?:\$|[,.;!?\u0001]|(?:d[aeo]|n[ao]|pr[ao]|para|com|em) ))'}',
          th,
        )) !=
        null) {
      h = _num(m![2]!);
      mi = quebrado(m[3]);
      if (h >= 1 && h <= 6 && per.isEmpty) per = 'tarde';
    } else if ((m = pega(r'(\d|1[0-2]) e meia', th)) != null) {
      h = int.parse(m![1]!);
      mi = 30;
      if (h <= 6 && per.isEmpty) per = 'tarde';
    }
    if ((m = pega(
          '(?<p>de |a |pela |na |no )?(fim da tarde|final da tarde|depois do almoco|hora do almoco|almoco|manhazinha|manha cedo|bem cedo|cedinho|cedo|manha|tarde|noite|madrugada)',
          th,
        )) !=
        null) {
      final k = m![2]!;
      if (h == null) {
        const certa = {
          'fim da tarde': 17, 'final da tarde': 17, 'depois do almoco': 14, //
          'hora do almoco': 12, 'almoco': 12, 'tarde': 15, 'noite': 20,
          'madrugada': 5,
        };
        if (k == 'almoco' &&
            !RegExp('(?:no|na hora do) almoco').hasMatch(m[0]!)) {
          marcas.removeLast();
        } else {
          h = certa[k] ?? (RegExp('cedo|cedinho|zinha').hasMatch(k) ? 8 : 9);
          per = 'zero';
        }
      } else if (per != 'zero') {
        per = RegExp('tarde|almoco').hasMatch(k)
            ? 'tarde'
            : k.contains('noite')
            ? 'noite'
            : 'manha';
      }
    }
    if (h == null && per.isNotEmpty && per != 'zero') {
      h = {'manha': 9, 'tarde': 15, 'noite': 20}[per] ?? 9;
      per = 'zero';
    }
    if (h == 24) h = 0;
    if (h != null && h < 12 && (per == 'tarde' || per == 'noite' && h >= 5)) {
      h += 12;
    }
    if (h == 12 && per == 'noite') h = 0;
  }

  // Junta tudo
  var passou = false;
  bool jaFoi(DateTime d) =>
      !DateTime(d.year, d.month, d.day, h!, mi).isAfter(agora);
  if (exato != null) {
    dia = soDia(exato);
    h = exato.hour;
    mi = exato.minute;
  } else if (dia == null && h != null && rep.isEmpty) {
    dia = jaFoi(hoje) ? mais(1) : hoje;
  } else if (semanaSolta && h != null && jaFoi(dia!)) {
    dia = mais(7);
  } else if (dia == hoje && h != null && rep.isEmpty && jaFoi(hoje)) {
    passou = true;
  }

  var nome = '';
  if (dia != null) {
    final n = entreDias(hoje, dia);
    nome = n == 0
        ? 'hoje'
        : n == 1
        ? 'amanhã'
        : n > 1 && n < 7 && aprox != 'semana'
        ? diasInteiros[diaDaSemana(dia)]
        : '${diasInteiros[diaDaSemana(dia)]}, ${dia.day == 1 ? '1º' : dia.day} de ${meses[dia.month - 1]}'
              '${dia.year != hoje.year && n > 300 ? ' de ${dia.year}' : ''}';
  }
  final hora = h == null
      ? ''
      : h == 12 && mi == 0
      ? 'meio-dia'
      : h == 0 && mi == 0
      ? 'meia-noite'
      : '${h}h${mi == 0 ? '' : mi.toString().padLeft(2, '0')}';

  // Repetição sem dia: começa na próxima vez que a regra vale.
  if (rep.isNotEmpty && dia == null) {
    if (diaFixo >= 0) {
      dia = mais(ate(diaFixo));
      if (dia == hoje && h != null && jaFoi(hoje)) dia = mais(7);
    } else if (diaRep != null) {
      for (var k = 0; k < 13 && dia == null; k++) {
        final x = DateTime(hoje.year, hoje.month + k, diaRep);
        if (x.day == diaRep && (k > 0 || !x.isBefore(hoje))) dia = x;
      }
    } else {
      dia = h != null && jaFoi(hoje) && !regra.endsWith('hora')
          ? mais(1)
          : hoje;
      while (regra == 'uteis' && (dia!.weekday > 5)) {
        dia = maisDias(dia, 1);
      }
    }
  }

  marcas.sort((a, b) => a.inicio - b.inicio);
  return Leitura(
    marcas: marcas,
    titulo: _titulo(txt, marcas),
    dia: dia,
    hora: h == null ? null : h * 60 + mi,
    regra: regra,
    diaTexto: rep.isNotEmpty ? '' : nome,
    repTexto: rep,
    horaTexto: hora,
    artigo: hora == 'meio-dia'
        ? 'ao'
        : hora == 'meia-noite' || h == 1
        ? 'à'
        : 'às',
    passou: passou,
  );
}

String _titulo(String txt, List<Marca> marcas) {
  final b = StringBuffer();
  var p = 0;
  for (final m in marcas) {
    if (m.inicio < p) continue;
    b.write(txt.substring(p, m.comeco < p ? p : m.comeco));
    b.write(' ');
    p = m.fim;
  }
  b.write(txt.substring(p));
  final t = b
      .toString()
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(RegExp(r'^[\s,.;-]+|[\s,;-]+$'), '')
      .replaceAll(
        RegExp(
          r'\s+(?:às|as|na|no|em|de|a|à|e|pra|para)$',
          caseSensitive: false,
        ),
        '',
      );
  return maiuscula(t.trim());
}
