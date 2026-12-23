import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/frase/datas.dart';
import '../../dados/repositorio.dart';

enum Aba { inicio, calendario, perfil }

/// O pedaço da agenda que a pessoa pediu tocando na contagem do cabeçalho.
enum Foco {
  nenhum('Tudo'),
  jaJa('Próxima hora'),
  hoje('Pra hoje'),
  atrasados('Atrasados');

  const Foco(this.nome);
  final String nome;
}

/// O que cada filtro mostra. Conta do mesmo jeito que o cabeçalho.
List<ItemAgenda> itensDoFoco(
  Foco foco, {
  required DateTime agora,
  required List<ItemAgenda> hoje,
  required List<ItemAgenda> atrasados,
}) {
  final faltam = hoje.where(
    (i) => !i.diaInteiro && !i.feito && !i.quando.isBefore(agora),
  );
  return switch (foco) {
    Foco.nenhum => hoje,
    Foco.hoje => faltam.toList(),
    Foco.jaJa => [
      for (final i in faltam)
        if (i.lembrete != null && i.quando.difference(agora).inMinutes < 60) i,
    ],
    Foco.atrasados => atrasados,
  };
}

class EstadoCasa {
  const EstadoCasa({
    this.aba = Aba.inicio,
    this.notas = false,
    this.expandir = 0,
    this.foco = Foco.nenhum,
    this.antesDoPerfil = Aba.inicio,
    required this.dia,
  });
  final Aba aba;
  final Foco foco;

  /// Lado das notas, no alternador.
  final bool notas;
  final DateTime dia;

  /// Muda de número quando alguém pede a tela cheia.
  final int expandir;

  /// De onde a pessoa foi pro Perfil. Tocar de novo na foto volta pra lá.
  final Aba antesDoPerfil;

  EstadoCasa com({
    Aba? aba,
    bool? notas,
    DateTime? dia,
    int? expandir,
    Aba? antesDoPerfil,
    // Ir pra qualquer outro lugar desfaz o filtro.
    Foco foco = Foco.nenhum,
  }) => EstadoCasa(
    foco: foco,
    antesDoPerfil: antesDoPerfil ?? this.antesDoPerfil,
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

  void vai(Aba a) => state = state.com(
    aba: a,
    antesDoPerfil: a == Aba.perfil && state.aba != a ? state.aba : null,
  );

  /// A foto na barra: abre o Perfil, e de dentro dele volta.
  void perfil() =>
      vai(state.aba == Aba.perfil ? state.antesDoPerfil : Aba.perfil);
  void lado({required bool notas}) => state = state.com(notas: notas);
  void dia(DateTime d) => state = state.com(dia: soDia(d));

  /// Abre a agenda de hoje só com o que a pessoa tocou.
  void foca(Foco f) => state = state.com(
    aba: Aba.inicio,
    notas: false,
    dia: soDia(DateTime.now()),
    expandir: state.expandir + 1,
    foco: f,
  );
  void filtra(Foco f) => state = state.com(foco: f);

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

/// O que está aberto no painel da direita, do mais fundo pro da frente. Vazio
/// no celular e quando a direita mostra só a lista.
class AbertosAoLado extends Notifier<List<String>> {
  @override
  List<String> build() => const [];
  void muda(List<String> l) => state = l;

  static bool eItem(String nome) =>
      nome.startsWith('nota:') || nome.startsWith('lembrete:');
}

final abertosProvider = NotifierProvider<AbertosAoLado, List<String>>(
  AbertosAoLado.new,
);

/// A nota ocupa a janela inteira. Só existe em tela grande.
class NotaCheia extends Notifier<bool> {
  @override
  bool build() => false;
  void usa(bool v) => state = v;
}

final notaCheiaProvider = NotifierProvider<NotaCheia, bool>(NotaCheia.new);

/// Notas recém-importadas: a lista fica vazia enquanto o painel fecha e depois
/// elas chegam todas, em onda.
class Chegando extends Notifier<bool> {
  @override
  bool build() => false;
  void usa(bool v) => state = v;
}

final chegandoProvider = NotifierProvider<Chegando, bool>(Chegando.new);

/// Filtro das notas: todas, fixadas ou o id de uma categoria.
class Filtro extends Notifier<String> {
  @override
  String build() => 'todas';
  void usa(String f) => state = f;
}

final filtroProvider = NotifierProvider<Filtro, String>(Filtro.new);
