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
import '../base/ritmo.dart';
import '../base/tema/tema.dart';
import '../base/versao.g.dart';
import '../nativo/nativo.dart';
import 'bloco.dart';
import 'exemplo.dart';
import 'repositorio.dart';

/// Quantos dias o celular conhece sem abrir o app. O Android guarda isto,
/// marca os próximos alarmes e desenha os widgets.
const diasNoRetrato = 60;
const _limite = 400;
const _notas = 8;

/// Com [cheia], a escolha do Perfil, o lembrete já vai com a dele resolvida.
Map<String, dynamic> itemDoRetrato(ItemAgenda i, {bool? cheia}) => {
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
    if (cheia != null) 'cheia': resolveCheia(l.modoAviso, cheia),
    if (l.lat != null) ...{
      'lat': l.lat,
      'lon': l.lon,
      'avisaLocal': l.avisaLocal,
    },
    if (l.notaId != null) 'nota': l.notaId,
  },
};

/// O lembrete escolhido num widget. Quem repete segue pra próxima vez, em vez
/// de acabar quando é concluído.
Map<String, dynamic> escolhidoDoRetrato(ItemAgenda i) => {
  ...itemDoRetrato(i),
  if (i.lembrete!.repetir.isNotEmpty) 'repete': true,
};

/// A foto que o widget mostra: a capa ou a primeira da nota.
String? fotoDoWidget(Nota n, [List<Bloco>? blocos]) => n.capa.isNotEmpty
    ? n.capa
    : Bloco.todasFotos(blocos ?? n.lidos).firstOrNull;

Map<String, dynamic> notaDoRetrato(
  Nota n, {
  required String icone,
  required String Function(String foto) caminho,
}) {
  final blocos = n.lidos;
  return {
    'id': n.id,
    'titulo': n.titulo.isEmpty ? 'Sem título' : n.titulo,
    'resumo': Bloco.resumo(blocos),
    'fixada': n.fixada,
    'icone': icone,
    'mudouEm': n.mudouEm.millisecondsSinceEpoch,
    if (fotoDoWidget(n, blocos) case final f?) ...{
      'foto': caminho(f),
      'fotos': Bloco.todasFotos(blocos).length + (n.capa.isEmpty ? 0 : 1),
    },
  };
}

/// As fixadas primeiro. A do topo é a que o widget mostra sem escolha.
List<Nota> notasNaOrdem(List<Nota> l) => [
  ...l.where((n) => n.fixada),
  ...l.where((n) => !n.fixada),
];

/// A vez de um lembrete escolhido num widget, mesmo longe dos dias do retrato.
/// Sem repetição, vale feito também: o widget mostra até o dia virar.
ItemAgenda? vezEscolhida(Lembrete l, Map<String, bool> feitos, DateTime agora) {
  if (l.repetir.isNotEmpty) {
    final q = proximaVez(l, feitos, agora);
    return q == null ? null : ItemAgenda(lembrete: l, quando: q);
  }
  final q = leDia(l.dia).add(Duration(minutes: l.hora));
  final pulado = feitos[chaveFeito(l.id, q)];
  return pulado == true
      ? null
      : ItemAgenda(lembrete: l, quando: q, feito: pulado != null);
}

/// Tudo que o lado nativo precisa saber, num JSON só.
Map<String, dynamic> montaRetrato({
  required DateTime agora,
  required Escolhas escolhas,
  required List<ItemAgenda> Function(DateTime dia) dia,
  required List<ItemAgenda> atrasados,
  required List<Nota> notas,
  required String Function(String categoria) iconeDaCategoria,
  required String Function(String foto) caminho,
  Set<String> escolhidos = const {},
  List<Lembrete> lembretes = const [],
  Map<String, bool> feitos = const {},
}) {
  Map<String, dynamic> nota(Nota n) => notaDoRetrato(
    n,
    icone: n.desenho?.name ?? iconeDaCategoria(n.categoria),
    caminho: caminho,
  );
  Map<String, dynamic> item(ItemAgenda i) =>
      itemDoRetrato(i, cheia: escolhas.telaCheia);
  final emOrdem = notasNaOrdem(notas);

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
    'notas': [for (final n in emOrdem.take(_notas)) nota(n)],
    // Só o que os widgets pediram e não está nas listas de cima.
    'escolhidos': {
      'notas': [
        for (final n in emOrdem.skip(_notas))
          if (escolhidos.contains('nota:${n.id}')) nota(n),
      ],
      'lembretes': [
        for (final l in lembretes)
          if (escolhidos.contains('lembrete:${l.id}'))
            if (vezEscolhida(l, feitos, agora) case final i?)
              escolhidoDoRetrato(i),
      ],
    },
    'totalNotas': notas.length,
  };
}

/// Manda o retrato de novo sempre que algo muda, sem repetir à toa.
final retratoProvider = Provider<void>((ref) {
  // No exemplo, avisos e widgets continuam com os dados de verdade.
  if (!Nativo.existe || ref.watch(exemploProvider) != null) return;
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
    final escolhidos = await Nativo.escolhidos();
    // São uns 90 dias de conta. Aos poucos, e com a tela parada, ela não trava
    // a animação de quem acabou de mexer.
    await quandoParar();
    final hoje = soDia(DateTime.now());
    final de = maisDias(hoje, -40), ate = maisDias(hoje, diasNoRetrato + 1);
    final perto = [
      for (final e in eventos)
        if (e.inicio.isBefore(ate) && !e.fim.isBefore(de)) e,
    ];
    final dias = <DateTime, List<ItemAgenda>>{};
    for (var d = de; d.isBefore(ate); d = maisDias(d, 1)) {
      if (!vale) return;
      dias[d] = montaDia(d, lembretes, feitos, perto);
      if (dias.length % 8 == 0) await Future<void>.delayed(Duration.zero);
    }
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
          dia: (d) => dias[d] ?? montaDia(d, lembretes, feitos, perto),
          atrasados: ref.read(atrasadosProvider),
          notas: notas,
          iconeDaCategoria: (id) =>
              categorias.where((c) => c.id == id).firstOrNull?.icone ?? 'nota',
          caminho: (f) => Fotos.arquivo(f).path,
          escolhidos: escolhidos,
          lembretes: lembretes,
          feitos: feitos,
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
  'noir': _hex(c.surfaceNoir),
  'pilula': _hex(Paleta.neutral800),
  'semFoto': _hex(Cores.noturno.surfaceContainerHigh),
  'claro': _hex(Paleta.neutral0),
  'cinza': _hex(Paleta.neutral300),
  'hora': _hex(Paleta.orange200),
  'sobreHora': _hex(Paleta.orange900),
  'feito': _hex(Paleta.green200),
  'sobreFeito': _hex(Paleta.green900),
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
