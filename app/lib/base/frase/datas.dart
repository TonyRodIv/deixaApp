/// Datas e horas escritas do jeito do app: 09:00, 19 dez, Sáb.
library;

const diasInteiros = [
  'domingo', 'segunda', 'terça', 'quarta', 'quinta', 'sexta', 'sábado', //
];
const diasCurtos = ['dom', 'seg', 'ter', 'qua', 'qui', 'sex', 'sáb'];
const meses = [
  'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', //
  'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro',
];

String maiuscula(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// "ana souza" vira "Ana Souza". Quem já tem maiúscula fica como escreveu, e
/// e-mail não muda.
String nomeProprio(String s) {
  final t = s.trim();
  if (t.contains('@')) return t;
  if (t != t.toLowerCase()) return maiuscula(t);
  const ligacao = {'de', 'da', 'do', 'das', 'dos', 'e'};
  return [
    for (final (i, p) in t.split(RegExp(r'\s+')).indexed)
      i > 0 && ligacao.contains(p) ? p : maiuscula(p),
  ].join(' ');
}

/// Só o primeiro nome cabe na pílula: "Antony Rodrigues" vira "Antony".
String primeiroNome(String s) => s.trim().split(RegExp(r'\s+')).first;

DateTime soDia(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime maisDias(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);
int entreDias(DateTime de, DateTime ate) => DateTime.utc(
  ate.year,
  ate.month,
  ate.day,
).difference(DateTime.utc(de.year, de.month, de.day)).inDays;

/// Domingo é 0, como no calendário do app.
int diaDaSemana(DateTime d) => d.weekday % 7;

String chaveDia(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${_2(d.month)}-${_2(d.day)}';
DateTime leDia(String s) => DateTime.parse(s);

String _2(int n) => n.toString().padLeft(2, '0');

String horaTexto(int minutos) =>
    '${_2(minutos ~/ 60 % 24)}:${_2(minutos % 60)}';
String horaDe(DateTime d) => '${_2(d.hour)}:${_2(d.minute)}';

String diaCurto(DateTime d) => maiuscula(diasCurtos[diaDaSemana(d)]);
String diaEMes(DateTime d) =>
    '${d.day == 1 ? '1º' : d.day} de ${meses[d.month - 1]}';
String diaEMesCurto(DateTime d) =>
    '${d.day} ${meses[d.month - 1].substring(0, 3)}';

/// Hoje, amanhã, sexta, sexta 1º de janeiro.
String diaFalado(DateTime d, DateTime agora) {
  final n = entreDias(agora, d);
  if (n == 0) return 'hoje';
  if (n == 1) return 'amanhã';
  if (n == -1) return 'ontem';
  if (n > 1 && n < 7) return diasInteiros[diaDaSemana(d)];
  final ano = d.year == agora.year ? '' : ' de ${d.year}';
  return '${d.day == 1 ? '1º' : d.day} de ${meses[d.month - 1]}$ano';
}

/// Título da agenda recolhida: "Agenda de hoje", "Agenda de sexta". Longe
/// disso o nome do dia não ajuda, e fica só a data: "30 de janeiro de 26".
String agendaDe(DateTime d, DateTime agora) {
  final n = entreDias(agora, d);
  if (n >= -1 && n < 7) return 'Agenda de ${diaFalado(d, agora)}';
  return '${d.day == 1 ? '1º' : d.day} de ${meses[d.month - 1]} '
      'de ${_2(d.year % 100)}';
}

/// Hoje · 16:40, Ontem · 19:05, 17 dez · 09:15.
String quandoMexeu(DateTime d, DateTime agora) {
  final n = entreDias(d, agora);
  final dia = n == 0
      ? 'Hoje'
      : n == 1
      ? 'Ontem'
      : diaEMesCurto(d);
  return '$dia · ${horaDe(d)}';
}

/// 1 h 30 min, 45 min, 3 dias.
String duracao(Duration d) {
  final m = (d.inSeconds / 60).ceil();
  if (m >= 48 * 60) return '${m ~/ 1440} dias';
  if (m < 60) return '$m min';
  final r = m % 60;
  return r == 0 ? '${m ~/ 60} h' : '${m ~/ 60} h $r min';
}

/// "Faltam 45 min", "Falta 1 h 30 min". Quem manda é o primeiro número.
String quantoFalta(Duration d) {
  final t = duracao(d);
  return '${t.startsWith('1 ') ? 'Falta' : 'Faltam'} $t';
}

/// "às 09:00", mas "à 01:00".
String crase(int hora) => hora == 1 ? 'à' : 'às';

String saudacao(DateTime d) => d.hour >= 5 && d.hour < 12
    ? 'Bom dia'
    : d.hour >= 12 && d.hour < 18
    ? 'Boa tarde'
    : 'Boa noite';

/// 9h, 9h30. Só nos botões e nas frases curtas.
String horaCurta(int m) =>
    m % 60 == 0 ? '${m ~/ 60}h' : '${m ~/ 60}h${_2(m % 60)}';
