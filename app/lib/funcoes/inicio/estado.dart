import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/frase/datas.dart';
import '../../dados/repositorio.dart';

enum Aba { inicio, calendario, perfil }

class EstadoCasa {
  const EstadoCasa({
    this.aba = Aba.inicio,
    this.notas = false,
    this.expandir = 0,
    required this.dia,
  });
  final Aba aba;

  /// Lado das notas, no alternador.
  final bool notas;
  final DateTime dia;

  /// Muda de número quando alguém pede a tela cheia.
  final int expandir;

  EstadoCasa com({Aba? aba, bool? notas, DateTime? dia, int? expandir}) =>
      EstadoCasa(
        aba: aba ?? this.aba,
        notas: notas ?? this.notas,
        dia: dia ?? this.dia,
        expandir: expandir ?? this.expandir,
      );
}

class Casa extends Notifier<EstadoCasa> {
  @override
  EstadoCasa build() => EstadoCasa(
    dia: soDia(DateTime.now()),
    notas: ref.read(ajustesProvider).value?.abreEmNotas ?? false,
  );

  void vai(Aba a) => state = state.com(aba: a);
  void lado({required bool notas}) => state = state.com(notas: notas);
  void dia(DateTime d) => state = state.com(dia: soDia(d));

  /// Abre a agenda em tela cheia num dia.
  void agenda([DateTime? d]) => state = state.com(
    aba: Aba.inicio,
    notas: false,
    dia: d == null ? null : soDia(d),
    expandir: state.expandir + 1,
  );
  void notas() => state = state.com(
    aba: Aba.inicio,
    notas: true,
    expandir: state.expandir + 1,
  );
}

final casaProvider = NotifierProvider<Casa, EstadoCasa>(Casa.new);

/// Filtro das notas: todas, fixadas ou o id de uma categoria.
class Filtro extends Notifier<String> {
  @override
  String build() => 'todas';
  void usa(String f) => state = f;
}

final filtroProvider = NotifierProvider<Filtro, String>(Filtro.new);
