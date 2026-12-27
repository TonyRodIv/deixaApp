import '../../base/frase/datas.dart';
import '../../base/icones/icone_duotone.dart';
import '../../dados/chamada.dart';
import '../../nativo/nativo.dart';
import '../../dados/repositorio.dart';

enum TipoCaso {
  livre,
  tudoFeito,
  urgentes,
  fimDoDia,
  local,
  chegou,
  reuniao,
  acao,
  atrasado,
  agora,
  nota,
  semSincronizar,
  resumo,
}

/// O que o cabeçalho do Início mostra agora. Só o primeiro que vale.
class CasoInicio {
  const CasoInicio(
    this.tipo, {
    this.item,
    this.total = 0,
    this.feitos = 0,
    this.nota,
    this.desde,
    this.semAcesso = false,
  });
  final TipoCaso tipo;
  final ItemAgenda? item;
  final int total;
  final int feitos;

  /// A que ficou pela metade, ou a que está ligada ao lembrete do local.
  final Nota? nota;

  /// A última sincronização. Nulo é nunca.
  final DateTime? desde;
  final bool semAcesso;

  /// Pra um app não existe rota, e a pessoa pode nem ter ele no celular.
  bool get temBotao =>
      tipo != TipoCaso.resumo &&
      !(tipo == TipoCaso.local && appDoLembrete(item!.lembrete!) != null);
}

/// Tem mais alguém ou uma sala pra entrar. Link de formulário não é reunião.
bool _reuniao(EventoCelular e) =>
    e.pessoas.isNotEmpty ||
    e.link.isNotEmpty && tipoDoLink(e.link) == TipoDeLink.reuniao;

CasoInicio casoDoInicio({
  required DateTime agora,
  required List<ItemAgenda> hoje,
  required List<ItemAgenda> atrasados,
  ItemAgenda? proximoDeDepois,
  List<Nota> notas = const [],

  /// Chave do lembrete em cujo local a pessoa chegou, e quando.
  (String, DateTime)? chegou,
  ({DateTime? desde, bool semAcesso})? semSinc,
}) {
  final comHora = hoje.where((i) => !i.diaInteiro);
  CasoInicio acontecendo(ItemAgenda i) => CasoInicio(TipoCaso.agora, item: i);

  // 1. Reunião começando em até 15 min
  for (final i in comHora) {
    final falta = i.quando.difference(agora).inSeconds / 60;
    if (i.evento != null && _reuniao(i.evento!) && falta <= 15 && falta > 0) {
      return CasoInicio(TipoCaso.reuniao, item: i);
    }
  }
  // Reunião no meio. Bloco de mais de 4 horas não conta: tomaria o dia.
  final correndo = comHora.where((i) {
    final e = i.evento;
    return e != null &&
        !i.quando.isAfter(agora) &&
        e.fim.isAfter(agora) &&
        e.fim.difference(e.inicio).inHours <= 4;
  }).toList();
  for (final i in correndo) {
    if (_reuniao(i.evento!)) {
      return acontecendo(i);
    }
  }

  // Chegou no lugar faz pouco
  if (chegou != null && agora.difference(chegou.$2).inMinutes < 120) {
    for (final i in comHora) {
      final l = i.lembrete;
      if (l != null && !i.feito && chaveFeito(l.id, i.quando) == chegou.$1) {
        return CasoInicio(
          TipoCaso.chegou,
          item: i,
          nota: notas.where((n) => n.id == l.notaId).firstOrNull,
        );
      }
    }
  }
  final faltam = comHora
      .where((i) => !i.feito && !i.quando.isBefore(agora))
      .toList();

  // 2. O próximo é num local, e está perto da hora
  if (faltam.firstOrNull case final i?
      when i.lembrete != null &&
          i.lembrete!.local.isNotEmpty &&
          i.quando.difference(agora).inMinutes <= 120) {
    return CasoInicio(TipoCaso.local, item: i);
  }

  // 12 horas sem conseguir sincronizar. Só o que é pra já passa na frente.
  if (semSinc != null) {
    return CasoInicio(
      TipoCaso.semSincronizar,
      desde: semSinc.desde,
      semAcesso: semSinc.semAcesso,
    );
  }

  // 3. Prazo ou ação pendente
  if (atrasados.isNotEmpty) {
    return CasoInicio(
      TipoCaso.atrasado,
      item: atrasados.first,
      total: atrasados.length,
    );
  }
  final jaJa = faltam
      .where(
        (i) => i.lembrete != null && i.quando.difference(agora).inMinutes < 60,
      )
      .toList();
  if (jaJa.length > 1) {
    return CasoInicio(TipoCaso.urgentes, item: jaJa.first, total: jaJa.length);
  }

  if (correndo.isNotEmpty) return acontecendo(correndo.first);

  // E-mail pra mandar, com a hora chegando
  if (faltam.firstOrNull case final i?
      when i.lembrete?.desenho == Duotone.email &&
          i.quando.difference(agora).inMinutes <= 120) {
    return CasoInicio(TipoCaso.acao, item: i);
  }

  // 4. Resumo do dia
  final feitos = hoje.where((i) => i.feito).length;
  if (faltam.length == 1 && feitos > 0 && agora.hour >= 17) {
    return CasoInicio(TipoCaso.fimDoDia, item: faltam.first);
  }
  if (faltam.isEmpty && feitos == 0) {
    // Dia livre: oferece a nota em que a pessoa mexeu de ontem pra cá.
    final n = notas.fold<Nota?>(
      null,
      (a, b) => a == null || b.mudouEm.isAfter(a.mudouEm) ? b : a,
    );
    if (n != null &&
        n.titulo.isNotEmpty &&
        entreDias(n.mudouEm, agora) <= 1 &&
        agora.difference(n.mudouEm).inMinutes >= 30) {
      return CasoInicio(TipoCaso.nota, nota: n);
    }
  }
  if (faltam.isEmpty) {
    return feitos > 0
        ? CasoInicio(TipoCaso.tudoFeito, item: proximoDeDepois, feitos: feitos)
        : CasoInicio(TipoCaso.livre, item: proximoDeDepois);
  }
  return CasoInicio(
    TipoCaso.resumo,
    item: faltam.first,
    total: faltam.length,
    feitos: feitos,
  );
}

/// "Amanhã", "Segunda", "28 dez".
String diaDoProximo(DateTime d, DateTime agora) {
  final n = entreDias(agora, d);
  return n < 7 ? maiuscula(diaFalado(d, agora)) : diaEMesCurto(d);
}
