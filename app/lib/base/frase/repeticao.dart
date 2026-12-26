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

  /// Pra quem abre o lembrete e quer a regra inteira.
  static String porExtenso(String regra, DateTime inicio) => switch (regra) {
    '' => 'Só uma vez',
    'mes' => 'Todo mês no dia ${inicio.day}',
    _ => nome(regra, inicio),
  };

  static const _siglas = ['SU', 'MO', 'TU', 'WE', 'TH', 'FR', 'SA'];

  static String _todo(List<int> dias) {
    final nomes = [for (final d in dias) diasInteiros[d]];
    final fim = nomes.removeLast();
    return '${dias.first == 0 || dias.first == 6 ? 'Todo' : 'Toda'} '
        '${nomes.isEmpty ? fim : '${nomes.join(', ')} e $fim'}';
  }

  /// A regra de repetição do calendário do celular, no padrão iCalendar.
  /// Vazio quando não repete ou a regra não é conhecida.
  static String doCalendario(String rrule, DateTime inicio) {
    final p = {
      for (final x in rrule.replaceFirst('RRULE:', '').split(';'))
        if (x.split('=') case [final k, final v]) k.trim(): v.trim(),
    };
    final passo = int.tryParse(p['INTERVAL'] ?? '') ?? 1;
    final por = [
      for (final x in (p['BYDAY'] ?? '').split(','))
        if (RegExp(r'^([+-]?\d*)(SU|MO|TU|WE|TH|FR|SA)$').firstMatch(x)
            case final m?)
          (int.tryParse(m[1]!) ?? 0, _siglas.indexOf(m[2]!)),
    ];
    // De segunda a domingo, que é a ordem da semana aqui.
    final dias = [for (final (_, d) in por) d]
      ..sort((a, b) => (a + 6) % 7 - (b + 6) % 7);
    final uteis = dias.length == 5 && !dias.contains(0) && !dias.contains(6);
    String? acaba() {
      final m = RegExp(r'^(\d{4})(\d\d)(\d\d)').firstMatch(p['UNTIL'] ?? '');
      if (m == null) return null;
      final d = DateTime(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
      return ', até ${diaEMes(d)} de ${d.year}';
    }

    final texto = switch (p['FREQ']) {
      'DAILY' when passo > 1 => 'A cada $passo dias',
      'DAILY' when uteis => 'De segunda a sexta',
      'DAILY' => 'Todo dia',
      'WEEKLY' when passo > 1 => 'A cada $passo semanas',
      'WEEKLY' when uteis => 'De segunda a sexta',
      'WEEKLY' when dias.length == 7 => 'Todo dia',
      'WEEKLY' => _todo(dias.isEmpty ? [diaDaSemana(inicio)] : dias),
      'MONTHLY' when passo > 1 => 'A cada $passo meses',
      'MONTHLY' when por.length == 1 && por.first.$1 != 0 => () {
        final (n, d) = por.first;
        final ele = d == 0 || d == 6;
        final qual = n < 0
            ? (ele ? 'último' : 'última')
            : '$n${ele ? 'º' : 'ª'}';
        return '${ele ? 'Todo' : 'Toda'} $qual ${diasInteiros[d]} do mês';
      }(),
      'MONTHLY' when p['BYMONTHDAY'] == '-1' => 'Todo mês no último dia',
      'MONTHLY' => 'Todo mês no dia ${p['BYMONTHDAY'] ?? inicio.day}',
      'YEARLY' when passo > 1 => 'A cada $passo anos',
      'YEARLY' => 'Todo ano',
      _ => '',
    };
    return texto.isEmpty ? '' : '$texto${acaba() ?? ''}';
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
