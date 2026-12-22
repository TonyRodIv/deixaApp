import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:path/path.dart' as p;

import '../base/frase/datas.dart';
import '../base/icones/icone_duotone.dart';
import '../base/tema/tema.dart';
import '../base/versao.g.dart';
import '../nativo/nativo.dart';
import 'bloco.dart';
import 'repositorio.dart';

/// Quantos dias o celular conhece sem abrir o app. O Android guarda isto,
/// marca os próximos alarmes e desenha os widgets.
const diasNoRetrato = 60;
const _limite = 400;

/// Tudo que o lado nativo precisa saber, num JSON só.
Map<String, dynamic> montaRetrato({
  required DateTime agora,
  required Escolhas escolhas,
  required List<ItemAgenda> Function(DateTime dia) dia,
  required List<ItemAgenda> atrasados,
  required List<Nota> notas,
  required String Function(String categoria) iconeDaCategoria,
  required String Function(String foto) caminho,
}) {
  Map<String, dynamic> item(ItemAgenda i) => {
    'id': i.lembrete?.id ?? i.evento!.id,
    'evento': i.evento != null,
    'titulo': i.titulo,
    'quando': i.quando.millisecondsSinceEpoch,
    'diaInteiro': i.diaInteiro,
    'feito': i.feito,
    'icone': i.desenho.name,
    'local': i.lembrete?.local ?? i.evento!.local,
    if (i.lembrete case final l?) ...{
      'avisar': l.avisar,
      if (l.lat != null) ...{'lat': l.lat, 'lon': l.lon},
      if (l.notaId != null) 'nota': l.notaId,
    },
  };

  final hoje = soDia(agora);
  // Volta até o começo do mês e da semana, pros pontos dos widgets.
  final mes = DateTime(hoje.year, hoje.month);
  final segunda = maisDias(hoje, -((diaDaSemana(hoje) + 6) % 7));
  final comeco = mes.isBefore(segunda) ? mes : segunda;
  final itens = <Map<String, dynamic>>[];
  final fim = entreDias(comeco, hoje) + diasNoRetrato;
  for (var d = 0; d < fim && itens.length < _limite; d++) {
    itens.addAll(dia(maisDias(comeco, d)).map(item));
  }
  return {
    'gerado': agora.millisecondsSinceEpoch,
    'tema': escolhas.tema,
    'nome': primeiroNome(escolhas.nome),
    'avisos': escolhas.avisos,
    'resumo': {
      'ligado': escolhas.resumo && escolhas.avisos,
      'hora': escolhas.resumoHora,
      'dias': escolhas.resumoDias.toList(),
      'lembretes': escolhas.resumoLembretes,
      'atrasados': escolhas.resumoAtrasados,
      'notas': escolhas.resumoNotas,
    },
    'itens': itens.take(_limite).toList(),
    'atrasados': [for (final i in atrasados.take(20)) item(i)],
    'notas': [
      for (final n in [
        ...notas.where((n) => n.fixada),
        ...notas.where((n) => !n.fixada),
      ].take(8))
        {
          'id': n.id,
          'titulo': n.titulo.isEmpty ? 'Sem título' : n.titulo,
          'resumo': Bloco.resumo(n.blocos),
          'fixada': n.fixada,
          'icone': n.desenho?.name ?? iconeDaCategoria(n.categoria),
          'mudouEm': n.mudouEm.millisecondsSinceEpoch,
          if ((n.capa.isNotEmpty
                  ? n.capa
                  : Bloco.todasFotos(n.blocos).firstOrNull)
              case final f?) ...{
            'foto': caminho(f),
            'fotos':
                Bloco.todasFotos(n.blocos).length + (n.capa.isEmpty ? 0 : 1),
          },
        },
    ],
    'totalNotas': notas.length,
  };
}

/// Manda o retrato de novo sempre que algo muda, sem repetir à toa.
final retratoProvider = Provider<void>((ref) {
  if (!Nativo.existe) return;
  final escolhas = ref.watch(ajustesProvider).value;
  final notas = ref.watch(notasProvider).value;
  final lembretes = ref.watch(lembretesProvider).value;
  final categorias = ref.watch(categoriasProvider).value;
  final feitos = ref.watch(mapaFeitosProvider);
  final eventos = ref.watch(eventosProvider).value ?? const [];
  if (escolhas == null ||
      notas == null ||
      lembretes == null ||
      categorias == null) {
    return;
  }
  var vale = true;
  final espera = Timer(const Duration(milliseconds: 400), () async {
    final pasta = await _desenhos();
    if (!vale) return;
    await Nativo.agenda(
      jsonEncode({
        'pasta': pasta,
        'foto': escolhas.foto.isEmpty ? '' : Fotos.arquivo(escolhas.foto).path,
        'cores': {
          'claro': _cores(Cores.claro),
          'noturno': _cores(Cores.noturno),
        },
        'coresIcone': {
          for (final i in Duotone.values)
            i.name: [_hex(i.cor(Cores.claro)), _hex(i.cor(Cores.noturno))],
        },
        ...montaRetrato(
          agora: DateTime.now(),
          escolhas: escolhas,
          dia: (d) => montaDia(d, lembretes, feitos, eventos),
          atrasados: ref.read(atrasadosProvider),
          notas: notas,
          iconeDaCategoria: (id) =>
              categorias.where((c) => c.id == id).firstOrNull?.icone ?? 'nota',
          caminho: (f) => Fotos.arquivo(f).path,
        ),
      }),
    );
  });
  ref.onDispose(() {
    vale = false;
    espera.cancel();
  });
});

String _hex(ui.Color c) => '#${c.toARGB32().toRadixString(16).padLeft(8, '0')}';

/// Os tokens que os widgets usam. O lado nativo não tem cor própria.
Map<String, String> _cores(Cores c) => {
  'card': _hex(c.surfaceCard),
  'container': _hex(c.surfaceContainer),
  'texto': _hex(c.textPrimary),
  'apoio': _hex(c.textSecondary),
  'acento': _hex(c.accentPrimary),
  'sobreAcento': _hex(c.accentOnPrimary),
  'linha': _hex(c.borderSubtle),
  'noir': _hex(Paleta.neutral950),
  'pilula': _hex(Paleta.neutral800),
  'semFoto': _hex(Cores.noturno.surfaceContainerHigh),
  'claro': _hex(Paleta.neutral0),
  'cinza': _hex(Paleta.neutral300),
  'hora': _hex(Paleta.orange200),
  'sobreHora': _hex(Paleta.orange900),
};

/// Widget não desenha SVG: guarda os ícones prontos em PNG, uma vez por
/// versão. Devolve a pasta onde eles ficam.
Future<String> _desenhos() => _pronto ??= () async {
  final pasta = Fotos.arquivo('').parent.path;
  final d = await Directory(p.join(pasta, 'icones')).create();
  final marca = File(p.join(d.path, 'versao'));
  final feito = '$versao ${Duotone.values.length}';
  if (await marca.exists() && await marca.readAsString() == feito) return pasta;
  for (final i in Duotone.values) {
    for (final (t, c) in [('c', Cores.claro), ('n', Cores.noturno)]) {
      await _pinta(
        IconeDuotone.pinta(i, c),
        File(p.join(d.path, '${i.name}_$t.png')),
        144,
      );
    }
  }
  await _pinta(
    await rootBundle.loadString('assets/padroes/estrelas.svg'),
    File(p.join(d.path, 'estrelas.png')),
    1344,
  );
  await marca.writeAsString(feito);
  return pasta;
}();
Future<String>? _pronto;

Future<void> _pinta(String svg, File arquivo, int largura) async {
  final v = await vg.loadPicture(SvgStringLoader(svg), null);
  final k = largura / v.size.width;
  final g = ui.PictureRecorder();
  ui.Canvas(g)
    ..scale(k)
    ..drawPicture(v.picture);
  final desenho = g.endRecording();
  final i = await desenho.toImage(largura, (v.size.height * k).round());
  final b = await i.toByteData(format: ui.ImageByteFormat.png);
  await arquivo.writeAsBytes(b!.buffer.asUint8List());
  i.dispose();
  desenho.dispose();
  v.picture.dispose();
}
