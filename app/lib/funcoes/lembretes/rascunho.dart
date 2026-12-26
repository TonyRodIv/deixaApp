import '../../base/frase/datas.dart';
import '../../base/frase/leitor.dart';
import '../../base/frase/repeticao.dart';
import '../../base/icones/icone_do_texto.dart';
import '../../base/icones/icone_duotone.dart';
import '../../dados/repositorio.dart';

/// Lembrete sendo escrito. O que a pessoa escolheu na mão vale mais do que a
/// frase, e o que falta ganha um valor que aparece antes de salvar.
class Rascunho {
  Rascunho({this.original, String frase = '', DateTime? dia, this.notaId})
    : _diaEscolhido = dia {
    final l = original;
    if (l != null) {
      titulo = l.titulo;
      _dia = leDia(l.dia);
      _hora = l.hora;
      avisar = l.avisar;
      _repetir = l.repetir;
      local = l.local;
      icone = l.icone;
      lat = l.lat;
      lon = l.lon;
      avisaLocal = l.avisaLocal;
      anotacao = l.anotacao;
      modoAviso = l.modoAviso;
      notaId = l.notaId;
      fotos = l.fotos.isEmpty ? [] : l.fotos.split('\n');
    } else {
      le(frase);
    }
  }

  final Lembrete? original;

  /// Dia que estava aberto na agenda quando tocou no +.
  final DateTime? _diaEscolhido;

  String frase = '';
  String titulo = '';

  /// Minutos do aviso antes. Zero não tem. Na hora, avisa sempre.
  int avisar = 10;
  String local = '';

  /// Vazio segue o texto.
  String icone = '';
  double? lat;
  double? lon;

  /// `chegar`, `sair` ou `nao`.
  String avisaLocal = 'chegar';

  /// Detalhe escrito no próprio lembrete.
  String anotacao = '';

  /// `cheia` ou `aviso`. Vazio segue o Perfil.
  String modoAviso = '';
  bool abreCheia(Escolhas? a) => resolveCheia(modoAviso, a?.telaCheia ?? false);
  String? notaId;
  List<String> fotos = [];

  /// Fotos que viraram outra no Ajustar. Saem do celular depois de salvar.
  final trocadas = <String>[];

  void trocaFoto(String antiga, String nova) {
    fotos = [for (final f in fotos) f == antiga ? nova : f];
    trocadas.add(antiga);
  }

  Leitura leitura = leFrase('');

  DateTime? _dia;
  int? _hora;
  String? _repetir;

  void le(String texto) {
    frase = texto;
    leitura = leFrase(texto);
    titulo = leitura.titulo;
  }

  bool get temDia => _dia != null || leitura.dia != null;
  bool get temHora => _hora != null || leitura.hora != null;
  bool get podeSalvar => titulo.trim().isNotEmpty;

  /// Só o dia, sem hora: 9h, visível e fácil de trocar na confirmação.
  int get hora => _hora ?? leitura.hora ?? 540;

  DateTime get dia {
    if (_dia != null) return _dia!;
    if (leitura.dia != null) {
      return leitura.passou ? maisDias(leitura.dia!, 1) : leitura.dia!;
    }
    final hoje = soDia(DateTime.now());
    final base = _diaEscolhido != null && !_diaEscolhido.isBefore(hoje)
        ? _diaEscolhido
        : hoje;
    final q = DateTime(base.year, base.month, base.day, hora ~/ 60, hora % 60);
    return q.isBefore(DateTime.now()) ? maisDias(base, 1) : base;
  }

  String get repetir => _repetir ?? leitura.regra;

  set dia(DateTime d) => _dia = soDia(d);
  set hora(int h) => _hora = h;
  set repetir(String r) => _repetir = r;

  DateTime get quando =>
      DateTime(dia.year, dia.month, dia.day, hora ~/ 60, hora % 60);
  bool get jaPassou => repetir.isEmpty && quando.isBefore(DateTime.now());

  String get diaNome => maiuscula(diaFalado(dia, DateTime.now()));
  String get repetirNome =>
      repetir.isEmpty ? 'Não repete' : Repeticao.nome(repetir, dia);
  String get resumo =>
      '${repetir.isEmpty ? diaNome : repetirNome}'
      '${Repeticao.porHora(repetir) ? '' : ' ${crase(hora ~/ 60)} ${horaTexto(hora)}'}'
      '${local.isEmpty ? '' : ' · $local'}';

  /// Escolhido na mão ou pelo texto.
  Duotone get desenho =>
      Duotone.values.asNameMap()[icone] ?? iconePeloTexto(titulo);

  Lembrete fecha() => Lembrete(
    id: original?.id ?? novoId(),
    titulo: titulo.trim(),
    dia: chaveDia(dia),
    hora: hora,
    avisar: avisar,
    repetir: repetir,
    local: local,
    lat: lat,
    lon: lon,
    avisaLocal: avisaLocal,
    anotacao: anotacao.trim(),
    modoAviso: modoAviso,
    notaId: notaId,
    icone: icone,
    fotos: fotos.join('\n'),
    mudouEm: DateTime.now(),
  );
}

/// Os que aparecem prontos. O resto é Personalizado.
const avisosProntos = {0: 'Não', 10: '10 min', 60: '1 hora', 1440: '1 dia'};

/// O número e quantos minutos vale cada um: 1, 60 ou 1440.
(int, int) partesDoAviso(int m) => m >= 1440 && m % 1440 == 0
    ? (m ~/ 1440, 1440)
    : m >= 60 && m % 60 == 0
    ? (m ~/ 60, 60)
    : (m, 1);

const avisosDoLocal = {
  'chegar': 'Avisa quando você chegar',
  'sair': 'Avisa quando você sair',
  'nao': 'Sem aviso neste lugar',
};

String avisoNome(int m) {
  if (m <= 0) return 'Na hora';
  final (n, u) = partesDoAviso(m);
  return switch (u) {
    1440 => '$n ${n == 1 ? 'dia' : 'dias'} antes',
    60 => '$n ${n == 1 ? 'hora' : 'horas'} antes',
    _ => '$n min antes',
  };
}
