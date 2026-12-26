import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../base/frase/datas.dart';
import '../base/frase/repeticao.dart';
import 'banco.dart' show lembreteDeAntes;
import 'bloco.dart';
import 'markdown.dart';
import 'repositorio.dart';

enum Formato { pdf, markdown, texto }

/// Arquivo pronto pra guardar: nome, tipo e conteúdo.
typedef Pacote = ({String nome, String tipo, Uint8List bytes});

/// Monta o arquivo de exportar. Em Markdown vai junto a cópia do Deixa, que
/// dá pra trazer de volta.
Future<Pacote> exporta({
  required Formato formato,
  required List<Nota> notas,
  required List<Lembrete> lembretes,
  required bool fotos,
}) async {
  final dia = chaveDia(DateTime.now());
  switch (formato) {
    case Formato.pdf:
      return (
        nome: 'Deixa $dia.pdf',
        tipo: 'application/pdf',
        bytes: await _pdf(notas, lembretes, fotos),
      );
    case Formato.texto:
      final t = [
        for (final n in notas) Markdown.simples(n.titulo, n.blocos),
        if (lembretes.isNotEmpty) _lista(lembretes),
      ].join('\n\n———\n\n');
      return (
        nome: 'Deixa $dia.txt',
        tipo: 'text/plain',
        bytes: utf8.encode(t),
      );
    case Formato.markdown:
      final z = Archive();
      void poe(String nome, List<int> b) => z.add(ArchiveFile.bytes(nome, b));
      final nomes = <String>{};
      for (final n in notas) {
        var nome = n.titulo.isEmpty ? 'Sem título' : n.titulo;
        nome = nome.replaceAll(RegExp(r'[\\/:*?"<>|\n]'), ' ').trim();
        if (nome.length > 60) nome = nome.substring(0, 60).trim();
        var livre = nome;
        for (var i = 2; !nomes.add(livre.toLowerCase()); i++) {
          livre = '$nome $i';
        }
        poe('$livre.md', utf8.encode(Markdown.escreve(n.titulo, n.blocos)));
      }
      if (lembretes.isNotEmpty) {
        poe('Lembretes.md', utf8.encode(_lista(lembretes, md: true)));
      }
      poe(
        'deixa.json',
        utf8.encode(
          jsonEncode({
            'versao': 1,
            'notas': [for (final n in notas) n.toJson()],
            'lembretes': [for (final l in lembretes) l.toJson()],
          }),
        ),
      );
      if (fotos) {
        final usadas = {
          for (final n in notas) ...[
            if (n.capa.isNotEmpty) n.capa,
            ...Bloco.todasFotos(n.blocos),
          ],
          for (final l in lembretes)
            if (l.fotos.isNotEmpty) ...l.fotos.split('\n'),
        };
        for (final f in usadas) {
          final a = Fotos.arquivo(f);
          if (await a.exists()) poe('fotos/$f', await a.readAsBytes());
        }
      }
      return (
        nome: 'Deixa $dia.zip',
        tipo: 'application/zip',
        bytes: ZipEncoder().encodeBytes(z),
      );
  }
}

String _lista(List<Lembrete> l, {bool md = false}) => [
  md ? '# Lembretes\n' : 'Lembretes\n',
  for (final x in l)
    '${md ? '- ' : ''}${x.titulo}: ${_quando(x)}'
        '${x.local.isEmpty ? '' : ', ${x.local}'}'
        // Com o recuo, a linha continua sendo do mesmo item.
        '${x.anotacao.isEmpty ? '' : '\n  ${x.anotacao.replaceAll('\n', '\n  ')}'}',
].join('\n');

String _quando(Lembrete x) {
  final d = leDia(x.dia);
  return '${x.repetir.isEmpty ? '${diaEMes(d)} de ${d.year}' : Repeticao.nome(x.repetir, d)}'
      '${Repeticao.porHora(x.repetir) ? '' : ' ${crase(x.hora ~/ 60)} ${horaTexto(x.hora)}'}';
}

Future<Uint8List> _pdf(
  List<Nota> notas,
  List<Lembrete> lembretes,
  bool fotos,
) async {
  final fonte = pw.Font.ttf(
    await rootBundle.load('assets/fontes/GoogleSansFlex.ttf'),
  );
  final mono = pw.Font.ttf(
    await rootBundle.load('assets/fontes/GoogleSansCode.ttf'),
  );
  final doc = pw.Document(title: 'Deixa');
  final tema = pw.ThemeData.withFont(base: fonte, bold: fonte, italic: fonte);
  const cinza = PdfColor.fromInt(0xFF666666);

  pw.TextStyle estilo(int e) => pw.TextStyle(
    renderingMode: e & Estilo.negrito != 0
        ? PdfTextRenderingMode.fillAndStroke
        : null,
    color: Estilo.link(e) > 0 ? PdfColors.blue700 : null,
    decoration: pw.TextDecoration.combine([
      if (e & Estilo.sublinhado != 0 || Estilo.link(e) > 0)
        pw.TextDecoration.underline,
      if (e & Estilo.riscado != 0) pw.TextDecoration.lineThrough,
    ]),
  );
  pw.Widget rico(Bloco b, [pw.TextStyle? base]) {
    final f = <pw.TextSpan>[];
    for (var i = 0; i < b.texto.length;) {
      var j = i;
      while (j < b.texto.length && b.estilos[j] == b.estilos[i]) {
        j++;
      }
      f.add(
        pw.TextSpan(text: b.texto.substring(i, j), style: estilo(b.estilos[i])),
      );
      i = j;
    }
    return pw.RichText(
      text: pw.TextSpan(
        style: base ?? const pw.TextStyle(fontSize: 11.5, lineSpacing: 3),
        children: f,
      ),
    );
  }

  Future<List<pw.Widget>> fotosDe(List<String> l, String legenda) async => [
    for (final f in l)
      if (await Fotos.arquivo(f).exists())
        if (await _imagem(f) case final i?)
          pw.Container(
            margin: const pw.EdgeInsets.symmetric(vertical: 8),
            constraints: const pw.BoxConstraints(maxHeight: 340),
            child: pw.Image(i),
          ),
    if (legenda.isNotEmpty)
      pw.Text(legenda, style: const pw.TextStyle(fontSize: 9, color: cinza)),
  ];
  pw.Widget item(pw.Widget marca, pw.Widget filho) => pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.SizedBox(width: 18, child: marca),
      pw.Expanded(child: filho),
    ],
  );

  Future<List<pw.Widget>> corpo(Nota n) async {
    final r = <pw.Widget>[
      if (fotos && n.capa.isNotEmpty) ...await fotosDe([n.capa], ''),
      pw.Text(
        n.titulo.isEmpty ? 'Sem título' : n.titulo,
        style: const pw.TextStyle(
          fontSize: 24,
          renderingMode: PdfTextRenderingMode.fillAndStroke,
        ),
      ),
      pw.Text(
        '${diaEMes(n.mudouEm)} de ${n.mudouEm.year}',
        style: const pw.TextStyle(fontSize: 9, color: cinza),
      ),
      pw.SizedBox(height: 12),
    ];
    for (final b in n.blocos) {
      if (b.temTexto && b.texto.trim().isEmpty) continue;
      final w = switch (b.tipo) {
        TipoBloco.titulo => rico(b, const pw.TextStyle(fontSize: 17)),
        TipoBloco.subtitulo => rico(
          b,
          const pw.TextStyle(fontSize: 12.5, color: cinza),
        ),
        TipoBloco.lista => item(
          pw.Container(
            width: 4,
            height: 4,
            margin: const pw.EdgeInsets.only(left: 4, top: 5),
            decoration: const pw.BoxDecoration(
              color: PdfColors.black,
              shape: pw.BoxShape.circle,
            ),
          ),
          rico(b),
        ),
        TipoBloco.check => item(
          pw.Container(
            width: 10,
            height: 10,
            margin: const pw.EdgeInsets.only(top: 2),
            alignment: pw.Alignment.center,
            decoration: pw.BoxDecoration(
              color: b.feito ? PdfColors.black : null,
              border: pw.Border.all(width: .8),
              borderRadius: pw.BorderRadius.circular(3),
            ),
          ),
          rico(b),
        ),
        TipoBloco.citacao => pw.Container(
          padding: const pw.EdgeInsets.only(left: 12),
          decoration: const pw.BoxDecoration(
            border: pw.Border(
              left: pw.BorderSide(width: 3, color: PdfColors.orange),
            ),
          ),
          child: rico(b),
        ),
        TipoBloco.codigo => pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(10),
          color: PdfColors.grey200,
          child: pw.Text(
            b.texto,
            style: pw.TextStyle(font: mono, fontSize: 10),
          ),
        ),
        TipoBloco.divisor => pw.Divider(color: PdfColors.grey400),
        TipoBloco.texto => rico(b),
        TipoBloco.fotos => null,
      };
      if (w != null) {
        r
          ..add(w)
          ..add(pw.SizedBox(height: 6));
      } else if (fotos) {
        r.addAll(await fotosDe(b.fotos, b.legenda));
      }
    }
    return r;
  }

  void folha(List<pw.Widget> w) => doc.addPage(
    pw.MultiPage(
      theme: tema,
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(48),
      maxPages: 200,
      build: (_) => w,
    ),
  );
  for (final n in notas) {
    folha(await corpo(n));
  }
  if (lembretes.isNotEmpty) {
    folha([
      pw.Text('Lembretes', style: const pw.TextStyle(fontSize: 24)),
      pw.SizedBox(height: 12),
      for (final l in lembretes)
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 10),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(l.titulo, style: const pw.TextStyle(fontSize: 12.5)),
              pw.Text(
                _quando(l),
                style: const pw.TextStyle(fontSize: 10, color: cinza),
              ),
              if (l.anotacao.isNotEmpty)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 3),
                  child: pw.Text(
                    l.anotacao,
                    style: const pw.TextStyle(fontSize: 10.5),
                  ),
                ),
            ],
          ),
        ),
    ]);
  }
  return doc.save();
}

/// O PDF só aceita JPEG e PNG. Foto em outro formato fica de fora.
Future<pw.ImageProvider?> _imagem(String f) async {
  final b = await Fotos.arquivo(f).readAsBytes();
  final jpg = b.length > 3 && b[0] == 0xFF && b[1] == 0xD8;
  final png = b.length > 3 && b[0] == 0x89 && b[1] == 0x50;
  return jpg || png ? pw.MemoryImage(b) : null;
}

/// O que veio num arquivo, antes de guardar.
class Trazido {
  final notas = <Nota>[];
  final lembretes = <Lembrete>[];
  final _fotos = <String, List<int>>{};

  bool get vazio => notas.isEmpty && lembretes.isEmpty;
}

/// Lê o que a pessoa escolheu. Quem decide é o conteúdo: cópia do Deixa,
/// arquivo do Google Takeout ou texto.
Trazido leArquivos(List<(String, Uint8List)> arquivos) {
  final t = Trazido();
  for (final (nome, bytes) in arquivos) {
    if (p.extension(nome).toLowerCase() == '.zip') {
      final z = ZipDecoder().decodeBytes(bytes);
      final dentro = [
        for (final f in z.files)
          if (f.isFile) (f.name, f.readBytes() ?? Uint8List(0)),
      ];
      final copia = dentro.where((f) => p.basename(f.$1) == 'deixa.json');
      if (copia.isNotEmpty) {
        _copia(t, copia.first.$2);
        for (final (n, b) in dentro) {
          if (p.extension(n) != '.md') t._fotos[p.basename(n)] = b;
        }
      } else {
        for (final (n, b) in dentro) {
          _um(t, n, b);
        }
      }
    } else {
      _um(t, nome, bytes);
    }
  }
  return t;
}

void _copia(Trazido t, Uint8List bytes) {
  final j = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
  t.notas.addAll([
    for (final n in j['notas'] as List)
      // Cópia antiga não tem o que nasceu depois dela.
      Nota.fromJson({'icone': '', 'tema': '', ...n as Map<String, dynamic>}),
  ]);
  t.lembretes.addAll([
    for (final l in j['lembretes'] as List)
      Lembrete.fromJson({...lembreteDeAntes, ...l as Map<String, dynamic>}),
  ]);
}

void _um(Trazido t, String nome, Uint8List bytes) {
  final agora = DateTime.now();
  switch (p.extension(nome).toLowerCase()) {
    case '.md' || '.markdown' || '.txt':
      final (titulo, blocos) = Markdown.le(
        utf8.decode(bytes, allowMalformed: true),
      );
      if (titulo.isEmpty && blocos.isEmpty) return;
      t.notas.add(
        _nota(
          titulo.isEmpty ? p.basenameWithoutExtension(nome) : titulo,
          blocos,
          agora,
        ),
      );
    case '.json':
      final Object? j;
      try {
        j = jsonDecode(utf8.decode(bytes));
      } on FormatException {
        return;
      }
      if (j is! Map<String, dynamic>) return;
      if (j['notas'] is List) return _copia(t, bytes);
      if (!j.containsKey('textContent') &&
          !j.containsKey('listContent') &&
          !j.containsKey('attachments')) {
        return;
      }
      if (j['isTrashed'] == true) return;
      final us = j['userEditedTimestampUsec'];
      t.notas.add(
        _nota(
          j['title'] as String? ?? '',
          [
            for (final l in (j['textContent'] as String? ?? '').split('\n'))
              if (l.trim().isNotEmpty) Bloco(TipoBloco.texto, texto: l),
            for (final i in j['listContent'] as List? ?? const [])
              Bloco(
                TipoBloco.check,
                texto: i['text'] as String? ?? '',
                feito: i['isChecked'] == true,
              ),
            if (j['attachments'] case final List a when a.isNotEmpty)
              Bloco(
                TipoBloco.fotos,
                fotos: [for (final f in a) p.basename('${f['filePath']}')],
              ),
          ],
          us is int ? DateTime.fromMicrosecondsSinceEpoch(us) : agora,
          fixada: j['isPinned'] == true,
        ),
      );
    case '.jpg' || '.jpeg' || '.png' || '.webp' || '.gif':
      t._fotos[p.basename(nome)] = bytes;
  }
}

Nota _nota(String titulo, List<Bloco> b, DateTime d, {bool fixada = false}) =>
    Nota(
      id: novoId(),
      titulo: titulo,
      corpo: Bloco.escreve(b),
      categoria: 'ideias',
      fixada: fixada,
      capa: '',
      icone: '',
      tema: '',
      criadaEm: d,
      mudouEm: d,
    );

/// Tira o que já existe e põe o que veio, só do tipo que veio: arquivo sem
/// lembrete não mexe nos lembretes. Ou entra tudo, ou nada muda.
Future<(int, int)> substituiPeloTrazido(
  Repositorio repo,
  Trazido t, {
  required bool fotos,
}) async {
  final b = repo.b;
  final antigas = <String>{};
  final chegou = await b.transaction(() async {
    if (t.notas.isNotEmpty) {
      final ids = {for (final n in t.notas) n.id};
      for (final n in await b.select(b.notas).get()) {
        antigas.addAll([n.capa, ...Bloco.todasFotos(n.blocos)]);
        // Solta o lembrete que apontava pra ela. A de mesmo id é trocada.
        if (!ids.contains(n.id)) await repo.excluiNota(n.id);
      }
    }
    if (t.lembretes.isNotEmpty) {
      for (final l in await b.select(b.lembretes).get()) {
        antigas.addAll(l.fotos.split('\n'));
      }
      await b.delete(b.feitos).go();
      await b.delete(b.lembretes).go();
    }
    return guardaTrazido(
      repo,
      t,
      fotos: fotos,
      minhas: const [],
      meus: const [],
    );
  });
  for (final f in antigas) {
    await repo.apagaFotoSemUso(f);
  }
  return chegou;
}

/// Junta com o que já existe. Nada é trocado nem apagado: se o id já está em
/// uso com outro conteúdo, entra como nota nova.
Future<(int, int)> guardaTrazido(
  Repositorio repo,
  Trazido t, {
  required bool fotos,
  required List<Nota> minhas,
  required List<Lembrete> meus,
}) async {
  final nomes = <String, String>{};
  Future<String?> foto(String f) async {
    if (nomes.containsKey(f)) return nomes[f];
    var b = t._fotos[f];
    // O Takeout às vezes guarda .jpeg e escreve .jpg.
    b ??= t._fotos.entries
        .where(
          (e) =>
              p.basenameWithoutExtension(e.key) ==
              p.basenameWithoutExtension(f),
        )
        .firstOrNull
        ?.value;
    if (!fotos || b == null) return null;
    return nomes[f] = await Fotos.guardaBytes(b, p.extension(f).toLowerCase());
  }

  final novos = <String, String>{};
  final daqui = {for (final n in minhas) n.id: n};
  final lembretesDaqui = {for (final l in meus) l.id: l};
  var notas = 0, lembretes = 0;
  for (final n in t.notas) {
    final igual = daqui[n.id];
    if (igual != null && igual.corpo == n.corpo && igual.titulo == n.titulo) {
      continue;
    }
    final blocos = n.blocos;
    for (final b in blocos) {
      b.fotos = [
        for (final f in b.fotos)
          if (await foto(f) case final x?) x,
      ];
    }
    blocos.removeWhere((b) => b.tipo == TipoBloco.fotos && b.fotos.isEmpty);
    final id = igual == null ? n.id : novos[n.id] = novoId();
    await repo.salvaNota(
      n.copyWith(
        id: id,
        corpo: Bloco.escreve(blocos),
        capa: n.capa.isEmpty ? '' : await foto(n.capa) ?? '',
      ),
    );
    notas++;
  }
  for (final l in t.lembretes) {
    if (lembretesDaqui.containsKey(l.id)) continue;
    await repo.salvaLembrete(
      l.copyWith(
        notaId: Value(novos[l.notaId] ?? l.notaId),
        fotos: [
          if (l.fotos.isNotEmpty)
            for (final f in l.fotos.split('\n'))
              if (await foto(f) case final x?) x,
        ].join('\n'),
      ),
    );
    lembretes++;
  }
  return (notas, lembretes);
}
