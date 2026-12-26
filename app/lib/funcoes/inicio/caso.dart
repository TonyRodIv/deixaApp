import '../../base/frase/datas.dart';
import '../../dados/chamada.dart';
import '../../dados/repositorio.dart';

enum TipoCaso { livre, tudoFeito, urgentes, local, reuniao, atrasado, resumo }

/// O que o cabeçalho do Início mostra agora. Só o primeiro que vale.
class CasoInicio {
  const CasoInicio(this.tipo, {this.item, this.total = 0, this.feitos = 0});
  final TipoCaso tipo;
  final ItemAgenda? item;
  final int total;
  final int feitos;

  /// Pra um app não existe rota, e a pessoa pode nem ter ele no celular.
  bool get temBotao =>
      tipo != TipoCaso.resumo &&
      !(tipo == TipoCaso.local && appDoLembrete(item!.lembrete!) != null);
}

CasoInicio casoDoInicio({
  required DateTime agora,
  required List<ItemAgenda> hoje,
  required List<ItemAgenda> atrasados,
  ItemAgenda? proximoDeDepois,
}) {
  final comHora = hoje.where((i) => !i.diaInteiro);

  // 1. Reunião começando em até 15 min
  for (final i in comHora) {
    final falta = i.quando.difference(agora).inSeconds / 60;
    if (i.evento != null &&
        (i.evento!.pessoas.isNotEmpty || i.evento!.link.isNotEmpty) &&
        falta <= 15 &&
        falta > -5) {
      return CasoInicio(TipoCaso.reuniao, item: i);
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

  // 4. Resumo do dia
  final feitos = hoje.where((i) => i.feito).length;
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
