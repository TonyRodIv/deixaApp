import 'icone_duotone.dart';

/// Os assuntos em que os ícones se dividem. Ajudam a achar um na grade e dizem
/// do que é o lembrete ou o compromisso. Todo duotone tem um, e só um.
enum CategoriaDeIcone {
  trabalho('Trabalho e estudos', 'Trabalho', Duotone.projetos, [
    Duotone.projetos,
    Duotone.reuniao,
    Duotone.computador,
    Duotone.estudo,
    Duotone.leitura,
    Duotone.documento,
    Duotone.ideias,
    Duotone.referencias,
    Duotone.feedback,
    Duotone.checklist,
  ]),
  casa('Casa e rotina', 'Casa', Duotone.casa, [
    Duotone.casa,
    Duotone.limpeza,
    Duotone.roupa,
    Duotone.lixo,
    Duotone.planta,
    Duotone.pet,
    Duotone.conserto,
    Duotone.chave,
    Duotone.banho,
    Duotone.manha,
    Duotone.tarde,
    Duotone.noite,
  ]),
  saude('Saúde e bem-estar', 'Saúde', Duotone.saude, [
    Duotone.saude,
    Duotone.remedio,
    Duotone.treino,
    Duotone.agua,
    Duotone.sono,
    Duotone.cabelo,
    Duotone.fe,
    Duotone.bebe,
  ]),
  compras('Compras e contas', 'Compras', Duotone.compras, [
    Duotone.compras,
    Duotone.dinheiro,
    Duotone.encomenda,
    Duotone.energia,
    Duotone.internet,
  ]),
  alimentacao('Alimentação', 'Comida', Duotone.comida, [
    Duotone.comida,
    Duotone.cafe,
    Duotone.bar,
  ]),
  pessoas('Pessoas e conversas', 'Pessoas', Duotone.pessoal, [
    Duotone.pessoal,
    Duotone.telefone,
    Duotone.email,
    Duotone.coracao,
  ]),
  transporte('Transporte e viagem', 'Viagem', Duotone.viagem, [
    Duotone.viagem,
    Duotone.carro,
    Duotone.onibus,
    Duotone.bicicleta,
    Duotone.praia,
    Duotone.local,
  ]),
  lazer('Lazer', 'Lazer', Duotone.jogo, [
    Duotone.jogo,
    Duotone.filme,
    Duotone.musica,
    Duotone.bola,
    Duotone.foto,
    Duotone.pipa,
  ]),
  datas('Datas e festas', 'Datas', Duotone.aniversario, [
    Duotone.aniversario,
    Duotone.presente,
    Duotone.natal,
    Duotone.anonovo,
    Duotone.carnaval,
    Duotone.pascoa,
    Duotone.saojoao,
    Duotone.brasil,
    Duotone.vela,
  ]),
  geral('Geral', 'Geral', Duotone.geral, [
    Duotone.geral,
    Duotone.lembrete,
    Duotone.alarme,
    Duotone.aviso,
    Duotone.agenda,
    Duotone.hora,
    Duotone.horainicio,
    Duotone.horafim,
    Duotone.diainicio,
    Duotone.diafim,
    Duotone.repetir,
    Duotone.nota,
    Duotone.feito,
    Duotone.nuvem,
    Duotone.chuva,
  ]);

  const CategoriaDeIcone(this.nome, this.curto, this.icone, this.icones);
  final String nome;

  /// No atalho em cima da grade.
  final String curto;

  /// Representa o grupo inteiro.
  final Duotone icone;
  final List<Duotone> icones;

  static final _de = {
    for (final g in values)
      for (final i in g.icones) i: g,
  };

  static CategoriaDeIcone de(Duotone i) => _de[i] ?? geral;
}
