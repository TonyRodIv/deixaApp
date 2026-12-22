import 'datas.dart';

/// Regras guardadas no banco: '' (não repete), dia, uteis, semana, mes, ano
/// ou cada:2:hora.
abstract final class Repeticao {
  static const opcoes = {
    '': 'Nunca',
    'dia': 'Todo dia',
    'uteis': 'De segunda a sexta',
    'semana': 'Toda semana',
    'mes': 'Todo mês',
    'ano': 'Todo ano',
  };

  /// Quem repete por hora só vale nesta janela, pra não tocar de madrugada.
  static const _deHora = 8 * 60, _ateHora = 22 * 60;

  static (int, String)? _cada(String regra) {
    if (!regra.startsWith('cada:')) return null;
    final p = regra.split(':');
    return (int.parse(p[1]), p[2]);
  }

  /// Já diz a janela no nome, então não leva a hora do lembrete.
  static bool porHora(String regra) => _cada(regra)?.$2 == 'hora';

  static String nome(String regra, DateTime inicio) {
    final c = _cada(regra);
    if (c != null) {
      final (n, u) = c;
      return 'A cada $n $u${n > 1 ? 's' : ''}'
          '${u == 'hora' ? ', das 08:00 às 22:00' : ''}';
    }
    final d = diaDaSemana(inicio);
    return switch (regra) {
      'semana' => '${d == 0 || d == 6 ? 'Todo' : 'Toda'} ${diasInteiros[d]}',
      'mes' => 'Todo dia ${inicio.day}',
      'ano' => 'Todo ${diaEMes(inicio)}',
      _ => opcoes[regra] ?? 'Nunca',
    };
  }

  /// Horários, em minutos, em que o lembrete cai neste dia.
  static List<int> noDia(
    String regra,
    DateTime inicio,
    int hora,
    DateTime dia,
  ) {
    final n = entreDias(inicio, dia);
    if (n < 0) return const [];
    if (n == 0 && _cada(regra)?.$2 != 'hora') return [hora];
    final c = _cada(regra);
    if (c != null) {
      final (passo, unidade) = c;
      if (unidade == 'dia') return n % passo == 0 ? [hora] : const [];
      if (unidade == 'semana') return n % (passo * 7) == 0 ? [hora] : const [];
      final horas = <int>[];
      for (var t = hora % (passo * 60); t < 1440; t += passo * 60) {
        if (t >= _deHora && t <= _ateHora && (n > 0 || t >= hora)) horas.add(t);
      }
      return horas;
    }
    // Dia 31 num mês de 30 cai no último dia.
    bool mesmoDia() {
      final ultimo = DateTime(dia.year, dia.month + 1, 0).day;
      return dia.day == (inicio.day > ultimo ? ultimo : inicio.day);
    }

    final vale = switch (regra) {
      'dia' => true,
      'uteis' => dia.weekday <= 5,
      'semana' => n % 7 == 0,
      'mes' => mesmoDia(),
      'ano' => dia.month == inicio.month && mesmoDia(),
      _ => false,
    };
    return vale ? [hora] : const [];
  }
}
