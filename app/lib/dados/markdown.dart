import 'bloco.dart';

/// Nota em Markdown, pra levar pra outro app e trazer de volta.
abstract final class Markdown {
  static String escreve(String titulo, List<Bloco> blocos) {
    final b = StringBuffer();
    if (titulo.isNotEmpty) b.writeln('# $titulo\n');
    TipoBloco? antes;
    for (final x in blocos) {
      final lista = x.tipo == TipoBloco.lista || x.tipo == TipoBloco.check;
      if (antes != null && !(lista && antes == x.tipo)) b.writeln();
      antes = x.tipo;
      final t = _linha(x);
      b.writeln(switch (x.tipo) {
        TipoBloco.titulo => '## $t',
        TipoBloco.subtitulo => '### $t',
        TipoBloco.lista => '- $t',
        TipoBloco.check => '- [${x.feito ? 'x' : ' '}] $t',
        TipoBloco.citacao => t.split('\n').map((l) => '> $l').join('\n'),
        TipoBloco.codigo => '```\n${x.texto}\n```',
        TipoBloco.divisor => '---',
        TipoBloco.fotos => [
          for (final f in x.fotos) '![${x.legenda}](fotos/$f)',
        ].join('\n'),
        TipoBloco.texto => t,
      });
    }
    return b.toString();
  }

  /// Só as letras, sem nenhuma marca.
  static String simples(String titulo, List<Bloco> blocos) => [
    if (titulo.isNotEmpty) '$titulo\n',
    for (final x in blocos)
      switch (x.tipo) {
        TipoBloco.lista => '• ${x.texto}',
        TipoBloco.check => '[${x.feito ? 'x' : ' '}] ${x.texto}',
        TipoBloco.divisor => '',
        TipoBloco.fotos => x.legenda,
        _ => x.texto,
      },
  ].join('\n');

  static String _linha(Bloco x) {
    final b = StringBuffer();
    var i = 0;
    while (i < x.texto.length) {
      var f = i;
      while (f < x.texto.length && x.estilos[f] == x.estilos[i]) {
        f++;
      }
      final e = x.estilos[i];
      final t = x.texto.substring(i, f);
      i = f;
      final miolo = t.trim();
      if (e == 0 || miolo.isEmpty) {
        b.write(t);
        continue;
      }
      // O espaço fica fora da marca, senão os outros apps não entendem.
      var s = miolo;
      if (e & Estilo.sublinhado != 0) s = '<u>$s</u>';
      if (e & Estilo.riscado != 0) s = '~~$s~~';
      if (e & Estilo.italico != 0) s = '*$s*';
      if (e & Estilo.negrito != 0) s = '**$s**';
      final n = Estilo.link(e);
      if (n > 0 && n <= x.links.length) s = '[$s](${x.links[n - 1]})';
      final c = t.indexOf(miolo);
      b.write(t.substring(0, c) + s + t.substring(c + miolo.length));
    }
    return b.toString();
  }

  static (String, List<Bloco>) le(String md) {
    var titulo = '';
    final r = <Bloco>[];
    final linhas = md.replaceAll('\r\n', '\n').split('\n');
    for (var i = 0; i < linhas.length; i++) {
      final l = linhas[i].trimRight();
      if (l.isEmpty) continue;
      if (l.startsWith('```')) {
        final c = <String>[];
        while (++i < linhas.length && !linhas[i].startsWith('```')) {
          c.add(linhas[i]);
        }
        r.add(Bloco(TipoBloco.codigo, texto: c.join('\n')));
        continue;
      }
      if (titulo.isEmpty && r.isEmpty && l.startsWith('# ')) {
        titulo = l.substring(2).trim();
        continue;
      }
      if (RegExp(r'^(-{3,}|\*{3,}|_{3,})$').hasMatch(l)) {
        r.add(Bloco(TipoBloco.divisor));
        continue;
      }
      final foto = RegExp(r'^!\[(.*?)\]\((.+?)\)$').firstMatch(l);
      if (foto != null) {
        final nome = Uri.decodeFull(foto[2]!).split('/').last;
        if (r.lastOrNull?.tipo == TipoBloco.fotos && linhas[i - 1].isNotEmpty) {
          r.last.fotos.add(nome);
        } else {
          r.add(Bloco(TipoBloco.fotos, fotos: [nome], legenda: foto[1]!));
        }
        continue;
      }
      final (tipo, resto, feito) = switch (l) {
        _ when RegExp(r'^\s*[-*+] \[[ xX]\] ?').firstMatch(l) != null => (
          TipoBloco.check,
          l.replaceFirst(RegExp(r'^\s*[-*+] \[[ xX]\] ?'), ''),
          RegExp(r'^\s*[-*+] \[[xX]\]').hasMatch(l),
        ),
        _ when RegExp(r'^\s*([-*+•]|\d+[.)]) ').hasMatch(l) => (
          TipoBloco.lista,
          l.replaceFirst(RegExp(r'^\s*([-*+•]|\d+[.)]) '), ''),
          false,
        ),
        _ when l.startsWith('>') => (
          TipoBloco.citacao,
          l.replaceFirst(RegExp(r'^>\s?'), ''),
          false,
        ),
        _ when RegExp(r'^#{1,2} ').hasMatch(l) => (
          TipoBloco.titulo,
          l.replaceFirst(RegExp(r'^#+ '), ''),
          false,
        ),
        _ when RegExp(r'^#{3,6} ').hasMatch(l) => (
          TipoBloco.subtitulo,
          l.replaceFirst(RegExp(r'^#+ '), ''),
          false,
        ),
        _ => (TipoBloco.texto, l, false),
      };
      final b = Bloco(tipo, feito: feito);
      _estilos(resto, 0, b);
      final u = r.lastOrNull;
      if (tipo == TipoBloco.citacao &&
          u?.tipo == tipo &&
          linhas[i - 1].startsWith('>')) {
        u!
          ..texto = '${u.texto}\n${b.texto}'
          ..estilos = [...u.estilos, 0, ...b.estilos];
      } else {
        r.add(b);
      }
    }
    return (titulo, r);
  }

  static final _marcas = RegExp(
    r'\[([^\]]+)\]\(([^)\s]+)\)|\*\*(.+?)\*\*|__(.+?)__|~~(.+?)~~|<u>(.+?)</u>|(?<![*\w])\*([^*\s][^*]*?)\*(?!\w)|(?<![_\w])_([^_\s][^_]*?)_(?!\w)',
  );

  static void _estilos(String t, int e, Bloco b) {
    void poe(String s) {
      b
        ..texto += s
        ..estilos.addAll(List.filled(s.length, e));
    }

    var p = 0;
    for (final m in _marcas.allMatches(t)) {
      poe(t.substring(p, m.start));
      p = m.end;
      if (m[1] != null) {
        _estilos(m[1]!, Estilo.comLink(e, b.numeroDoLink(m[2]!)), b);
      } else {
        final (s, mais) = [
          (m[3] ?? m[4], Estilo.negrito),
          (m[5], Estilo.riscado),
          (m[6], Estilo.sublinhado),
          (m[7] ?? m[8], Estilo.italico),
        ].firstWhere((x) => x.$1 != null);
        _estilos(s!, e | mais, b);
      }
    }
    poe(t.substring(p));
  }
}
