import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../base/frase/datas.dart';
import '../base/frase/repeticao.dart';
import '../nativo/nativo.dart';
import 'banco.dart';
import 'bloco.dart';
import 'nuvem.dart';

/// O app cheio de coisas inventadas, só na memória. O banco de verdade não é
/// aberto pra escrita, os avisos e os widgets continuam com ele. Pra ligar e
/// desligar, use [ligaExemplo] e [desligaExemplo]. Nulo: dados de verdade.
class Exemplo extends Notifier<Banco?> {
  @override
  Banco? build() => null;

  /// Quando ligou. A reunião do exemplo começa logo depois.
  DateTime desde = DateTime.now();

  Future<void> liga(Map<String, String> ajustes) async {
    if (state != null) return;
    final b = Banco(NativeDatabase.memory());
    desde = DateTime.now();
    await enche(b, desde, ajustes: ajustes, foto: await _foto());
    await duasVersoes(b, desde);
    state = b;
  }

  void desliga() {
    final b = state;
    state = null;
    // Quem ainda ouvia o banco sai antes de ele fechar.
    if (b != null) Future<void>.delayed(const Duration(seconds: 2), b.close);
  }

  /// Fica na pasta temporária do celular, longe das fotos da pessoa.
  static Future<String> _foto() async {
    try {
      final f = File(
        p.join((await getTemporaryDirectory()).path, 'exemplo.webp'),
      );
      final d = await rootBundle.load('assets/fotos/gato.webp');
      await f.writeAsBytes(d.buffer.asUint8List());
      return f.path;
    } catch (_) {
      return '';
    }
  }
}

final exemploProvider = NotifierProvider<Exemplo, Banco?>(Exemplo.new);

/// Uma nota que mudou em dois aparelhos, pra ver o aviso e a escolha.
Future<void> duasVersoes(Banco b, DateTime agora) async {
  Nota nota(String titulo, List<Bloco> corpo, int horas) => Nota(
    id: 'exemploFeira',
    titulo: titulo,
    corpo: Bloco.escreve(corpo),
    categoria: 'pessoal',
    fixada: false,
    capa: '',
    icone: 'compras',
    tema: 'laranja/pontos',
    criadaEm: agora.subtract(const Duration(days: 2)),
    mudouEm: agora.subtract(Duration(hours: horas)),
  );
  final daqui = nota('Feira', [_c('Pastel'), _c('Couve'), _c('Laranja')], 5);
  final dela = nota('Feira de sábado', [
    _c('Pastel'),
    _c('Couve'),
    _c('Caldo de cana'),
    _t('Chegar antes das 9h.'),
  ], 2);
  await b.into(b.notas).insertOnConflictUpdate(daqui);
  await b
      .into(b.sincronias)
      .insertOnConflictUpdate(
        Sincronia(
          nome: Pacote.daNota(daqui.id),
          daqui: '',
          dela: '',
          conflito: utf8.decode(Pacote.nota(dela)),
        ),
      );
}

/// O calendário do celular da demonstração. O de verdade não aparece nela.
List<EventoCelular> eventosDoExemplo(DateTime agora) {
  final hoje = soDia(agora);
  EventoCelular e(
    String titulo,
    DateTime inicio,
    int minutos, {
    String link = '',
    String local = '',
    String descricao = '',
    String regra = '',
    List<String> pessoas = const [],
  }) => EventoCelular({
    'id': 'exemplo$titulo',
    'titulo': titulo,
    'inicio': inicio.millisecondsSinceEpoch,
    'fim': inicio.add(Duration(minutes: minutos)).millisecondsSinceEpoch,
    'diaInteiro': false,
    'link': link,
    'local': local,
    'descricao': descricao,
    'regra': regra,
    'pessoas': pessoas,
    'calendario': 'Trabalho',
    'dono': 'voce@exemplo.com',
    if (pessoas.isNotEmpty) ...{
      'organizador': 'ana@exemplo.com',
      'anfitriao': 'Ana Souza',
      'alertas': [10],
    },
  });
  DateTime em(int dia, int hora) =>
      maisDias(hoje, dia).add(Duration(hours: hora));
  return [
    e(
      'Alinhamento com a equipe',
      agora.add(const Duration(minutes: 12)),
      30,
      link: 'https://meet.google.com/abc-defg-hij',
      pessoas: ['Bruno Lima', 'Carla Dias'],
      descricao: 'Rever o prazo do app da padaria.',
    ),
    e(
      'Enviar o comprovante',
      em(1, 10),
      30,
      link: 'https://forms.gle/exemplo',
      regra: 'FREQ=MONTHLY',
      descricao:
          'O envio é todo mês, pelo mesmo formulário: https://forms.gle/exemplo',
    ),
    e(
      'Exposição de fotografia',
      em(2, 19),
      120,
      link: 'https://www.exemplo.com/ingresso',
      descricao: 'O ingresso está em https://www.exemplo.com/ingresso',
    ),
    e('Almoço do time', em(3, 12), 90, local: 'Restaurante da praça'),
    e('Aula de inglês', em(4, 18), 60, link: 'https://zoom.us/j/123456789'),
  ];
}

Bloco _t(String x) => _rico(TipoBloco.texto, x);
Bloco _h(String x) => Bloco(TipoBloco.titulo, texto: x);
Bloco _s(String x) => Bloco(TipoBloco.subtitulo, texto: x);
Bloco _l(String x) => _rico(TipoBloco.lista, x);

/// O trecho entre ** fica em negrito.
Bloco _rico(TipoBloco tipo, String x) {
  final texto = StringBuffer();
  final estilos = <int>[];
  for (final (i, p) in x.split('**').indexed) {
    texto.write(p);
    estilos.addAll(List.filled(p.length, i.isOdd ? Estilo.negrito : 0));
  }
  return Bloco(tipo, texto: texto.toString(), estilos: estilos);
}

Bloco _c(String x, [bool feito = false]) =>
    Bloco(TipoBloco.check, texto: x, feito: feito);

/// As datas são contadas a partir de [agora], pra nunca parecer velho.
Future<void> enche(
  Banco b,
  DateTime agora, {
  Map<String, String> ajustes = const {},
  String foto = '',
}) async {
  final hoje = soDia(agora);
  final semCapa = foto.isEmpty;
  final notas =
      <
        (
          String,
          String,
          List<Bloco>, {
          String tema,
          String icone,
          bool fixa,
          bool capa,
        })
      >[
        (
          'Mercado da semana',
          'pessoal',
          [
            _h('Hortifrúti'),
            _c('Banana', true),
            _c('Tomate', true),
            _c('Alface'),
            _h('Mercearia'),
            _c('Café'),
            _c('Arroz'),
            _c('Azeite'),
          ],
          tema: 'verde/linhas',
          icone: 'compras',
          fixa: true,
          capa: false,
        ),
        (
          'Gatinhos da vizinha',
          'pessoal',
          [
            _t('Ela viaja na sexta e pediu pra eu cuidar dos dois.'),
            _c('Ração de manhã e à noite'),
            _c('Trocar a água'),
            _c('Limpar a caixa de areia'),
          ],
          tema: 'verde/pontos',
          icone: '',
          fixa: true,
          capa: !semCapa,
        ),
        (
          'App da padaria',
          'projetos',
          [
            _h('Objetivo'),
            _t('A pessoa encomenda o bolo sem precisar ligar.'),
            _h('Entregas'),
            _c('Tela do pedido', true),
            _c('Escolher a data de retirada'),
            _c('Aviso de pedido pronto'),
          ],
          tema: 'azul/pontos',
          icone: '',
          fixa: false,
          capa: false,
        ),
        (
          'Nomes pro cachorro',
          'ideias',
          [_l('Paçoca'), _l('Pipoca'), _l('Farofa'), _l('Tapioca')],
          tema: 'amarelo/quadriculado',
          icone: 'pet',
          fixa: false,
          capa: false,
        ),
        (
          'Reunião com a Marina',
          'agenda',
          [
            _h('Pauta'),
            _l('Prazo da entrega'),
            _l('Quem revisa os textos'),
            _h('Decisão'),
            Bloco(
              TipoBloco.citacao,
              texto: 'Entregamos na outra quinta, com os textos revisados.',
            ),
          ],
          tema: '',
          icone: 'reuniao',
          fixa: false,
          capa: false,
        ),
        (
          'Bolo de cenoura da vó',
          'pessoal',
          [
            _h('Ingredientes'),
            _l('3 cenouras médias'),
            _l('4 ovos'),
            _l('1 xícara de óleo'),
            _l('2 xícaras de açúcar'),
            _h('Preparo'),
            _t('Bater tudo no liquidificador e assar por 40 minutos.'),
          ],
          tema: 'laranja/liso',
          icone: 'comida',
          fixa: false,
          capa: false,
        ),
        (
          'Livros pra ler',
          'leitura',
          [
            _c('Torto Arado', true),
            _c('Tudo é Rio'),
            _c('Dom Casmurro, de novo'),
          ],
          tema: '',
          icone: '',
          fixa: false,
          capa: false,
        ),
        (
          'Retorno sobre o site',
          'feedback',
          [
            _h('Funciona bem'),
            _l('Abre rápido no celular'),
            _h('Pode melhorar'),
            _l('O botão de contato some no fim da página'),
          ],
          tema: '',
          icone: '',
          fixa: false,
          capa: false,
        ),
        (
          'Praia em janeiro',
          'pessoal',
          [
            _t('Quatro dias, saindo cedo pra fugir do trânsito.'),
            _c('Reservar a pousada', true),
            _c('Protetor solar'),
            _c('Baixar músicas pra estrada'),
          ],
          tema: 'azul/linhas',
          icone: 'praia',
          fixa: false,
          capa: false,
        ),
        (
          'Senha do Wi-Fi da firma',
          'referencias',
          [_t('Pedir na recepção. Muda toda segunda.')],
          tema: '',
          icone: '',
          fixa: false,
          capa: false,
        ),
        (
          'Orçamento de janeiro',
          'pessoal',
          [
            _h('Já saiu'),
            _c('Aluguel: R\$ 1.450', true),
            _c('Internet: R\$ 99', true),
            _h('Falta pagar'),
            _c('Luz'),
            _c('Cartão, até dia 10'),
            Bloco(TipoBloco.divisor),
            _t('Sobrando, **guardar R\$ 300** pra viagem.'),
          ],
          tema: 'menta/linhas',
          icone: 'dinheiro',
          fixa: false,
          capa: false,
        ),
        (
          'Treino da semana',
          'pessoal',
          [
            _h('Segunda e quinta'),
            _l('Esteira, 20 minutos'),
            _l('Agachamento, 3 de 12'),
            _l('Remada, 3 de 12'),
            _h('Terça e sexta'),
            _l('Supino, 3 de 10'),
            _l('Abdominal, 3 de 20'),
          ],
          tema: 'vermelho/quadriculado',
          icone: 'treino',
          fixa: false,
          capa: false,
        ),
        (
          'Presentes de aniversário',
          'ideias',
          [
            _c('Bia: caneca de cerâmica'),
            _c('Mãe: vaso de planta', true),
            _c('Léo: ingresso pro show'),
          ],
          tema: 'roxo/pontos',
          icone: 'presente',
          fixa: false,
          capa: false,
        ),
        (
          'Comandos do Git',
          'referencias',
          [
            _s('Voltar o último commit'),
            Bloco(TipoBloco.codigo, texto: 'git reset --soft HEAD~1'),
            _s('Guardar sem salvar'),
            Bloco(TipoBloco.codigo, texto: 'git stash\ngit stash pop'),
            _t('O **soft** mantém o que você mudou.'),
          ],
          tema: '',
          icone: 'computador',
          fixa: false,
          capa: false,
        ),
        (
          'Frases do livro',
          'leitura',
          [
            Bloco(TipoBloco.citacao, texto: 'A gente só cuida do que conhece.'),
            _t('Anotar a página da próxima vez.'),
          ],
          tema: 'amarelo/liso',
          icone: '',
          fixa: false,
          capa: false,
        ),
        (
          'Pesquisa com clientes',
          'feedback',
          [
            _t('Conversei com cinco pessoas na loja.'),
            _h('O que mais ouvi'),
            _l('Querem ver o preço **antes** de escolher'),
            _l('A fila de sábado passa de 20 minutos'),
            _h('Próximo passo'),
            _c('Testar o preço na primeira tela'),
          ],
          tema: 'laranja/linhas',
          icone: '',
          fixa: false,
          capa: false,
        ),
        (
          'Consulta com a doutora Lúcia',
          'agenda',
          [
            _h('Perguntar'),
            _l('Posso trocar o horário do remédio?'),
            _l('Quando repetir o exame'),
            _h('Levar'),
            _c('Exame de sangue', true),
            _c('Carteirinha do plano'),
          ],
          tema: 'azul/liso',
          icone: 'saude',
          fixa: false,
          capa: false,
        ),
        (
          'Mudança',
          'projetos',
          [
            _h('Antes'),
            _c('Medir a sala', true),
            _c('Pedir caixas no mercado', true),
            _c('Três orçamentos de caminhão'),
            _h('No dia'),
            _c('Desligar a geladeira cedo'),
            _c('Separar as chaves'),
          ],
          tema: 'verde/pontos',
          icone: 'casa',
          fixa: false,
          capa: false,
        ),
        (
          'Filmes pra ver',
          'ideias',
          [
            _c('Bacurau', true),
            _c('O Auto da Compadecida, de novo'),
            _c('Central do Brasil'),
          ],
          tema: '',
          icone: 'filme',
          fixa: false,
          capa: false,
        ),
        (
          'Foto pra parede',
          'pessoal',
          [
            _t('Imprimir em tamanho A3, com borda branca.'),
            if (!semCapa)
              Bloco(
                TipoBloco.fotos,
                fotos: [foto],
                legenda: 'A da praia à noite',
              ),
            _c('Orçar a moldura'),
          ],
          tema: 'roxo/liso',
          icone: 'foto',
          fixa: false,
          capa: false,
        ),
      ];
  final lembretes =
      <(String, int, int, {String repetir, String local, int? nota})>[
        ('Tomar remédio', -20, 480, repetir: 'dia', local: '', nota: null),
        (
          'Regar as plantas',
          -14,
          510,
          repetir: 'semana',
          local: '',
          nota: null,
        ),
        ('Academia', -10, 1110, repetir: 'uteis', local: '', nota: null),
        ('Pagar o aluguel', -30, 600, repetir: 'mes', local: '', nota: null),
        ('Ligar pra Ana', 0, 570, repetir: '', local: '', nota: null),
        ('Reunião com a Marina', 0, 900, repetir: '', local: '', nota: 4),
        (
          'Passar no mercado',
          0,
          1140,
          repetir: '',
          local: 'Mercado do bairro',
          nota: 0,
        ),
        ('Buscar encomenda', -1, 1020, repetir: '', local: '', nota: null),
        ('Dentista', 1, 840, repetir: '', local: 'Clínica Sorriso', nota: null),
        ('Lavar o carro', 2, 600, repetir: '', local: '', nota: null),
        ('Aniversário da Bia', 3, 1200, repetir: 'ano', local: '', nota: null),
        ('Cinema com o Léo', 4, 1170, repetir: '', local: '', nota: null),
        ('Entregar o app da padaria', 6, 1080, repetir: '', local: '', nota: 2),
        ('Viagem pra praia', 12, 360, repetir: '', local: '', nota: 8),
        ('Renovar a CNH', 20, 540, repetir: '', local: '', nota: null),
        (
          'Meditar 10 minutos',
          -20,
          1290,
          repetir: 'cada:2:dia',
          local: '',
          nota: null,
        ),
        ('Tirar o lixo', -12, 1200, repetir: 'semana', local: '', nota: null),
        (
          'Trocar a areia dos gatos',
          -9,
          1140,
          repetir: 'cada:3:dia',
          local: '',
          nota: 1,
        ),
        ('Entregar o relatório', -2, 1020, repetir: '', local: '', nota: null),
        (
          'Cortar o cabelo',
          -3,
          930,
          repetir: '',
          local: 'Barbearia do Zé',
          nota: null,
        ),
        ('Almoço com a mãe', -4, 750, repetir: '', local: '', nota: null),
        (
          'Buscar a Bia na escola',
          0,
          1050,
          repetir: '',
          local: 'Colégio Santa Clara',
          nota: null,
        ),
        (
          'Consulta com a doutora Lúcia',
          1,
          1020,
          repetir: '',
          local: 'Hospital São Lucas',
          nota: 16,
        ),
        ('Pagar a conta de luz', 2, 540, repetir: '', local: '', nota: 10),
        (
          'Comprar o presente da Bia',
          2,
          1080,
          repetir: '',
          local: '',
          nota: 12,
        ),
        (
          'Mandar o orçamento da mudança',
          5,
          660,
          repetir: '',
          local: '',
          nota: 17,
        ),
        (
          'Feira do bairro',
          7,
          480,
          repetir: '',
          local: 'Praça da Matriz',
          nota: null,
        ),
        ('Backup do computador', 8, 1260, repetir: '', local: '', nota: null),
        ('Reunião de condomínio', 9, 1170, repetir: '', local: '', nota: null),
        (
          'Vacina dos gatos',
          14,
          900,
          repetir: '',
          local: 'Clínica Bicho Bom',
          nota: null,
        ),
        (
          'Show com o Léo',
          16,
          1290,
          repetir: '',
          local: 'Arena da cidade',
          nota: null,
        ),
        ('Revisão do carro', 25, 510, repetir: '', local: '', nota: null),
      ];
  await b.batch((x) {
    x.insertAllOnConflictUpdate(b.ajustes, [
      for (final e in {
        ...ajustes,
        'comecou': 'sim',
        // O resumo e os avisos de verdade seguem no banco de verdade.
        if ((ajustes['nome'] ?? '').isEmpty) 'nome': 'Você',
      }.entries)
        Ajuste(chave: e.key, valor: e.value),
    ]);
    x.insertAll(b.notas, [
      for (final (i, n) in notas.indexed)
        Nota(
          id: 'exemplo$i',
          titulo: n.$1,
          corpo: Bloco.escreve(n.$3),
          categoria: n.$2,
          fixada: n.fixa,
          capa: n.capa ? foto : '',
          icone: n.icone,
          tema: n.tema,
          criadaEm: agora.subtract(Duration(days: i + 1)),
          mudouEm: agora.subtract(Duration(hours: i * 7 + 1)),
        ),
    ]);
    x.insertAll(b.lembretes, [
      for (final (i, l) in lembretes.indexed)
        Lembrete(
          id: 'exemplo$i',
          titulo: l.$1,
          dia: chaveDia(maisDias(hoje, l.$2)),
          hora: l.$3,
          avisar: 10,
          repetir: l.repetir,
          local: l.local,
          // Um ponto de verdade, pra o mapa ter o que mostrar.
          lat: l.local == 'Mercado do bairro' ? -23.5614 : null,
          lon: l.local == 'Mercado do bairro' ? -46.6559 : null,
          avisaLocal: 'chegar',
          anotacao: _anotacoes[l.$1] ?? '',
          modoAviso: l.$1 == 'Reunião com a Marina' ? 'cheia' : '',
          notaId: l.nota == null ? null : 'exemplo${l.nota}',
          icone: '',
          fotos: '',
          mudouEm: agora,
        ),
    ]);
    // Quase tudo que já passou foi feito. Sobra a encomenda atrasada, e o
    // remédio de hoje já foi tomado.
    x.insertAll(b.feitos, [
      for (final (i, l) in lembretes.indexed)
        for (var d = l.$2; d <= 0; d++)
          for (final h in Repeticao.noDia(
            l.repetir,
            maisDias(hoje, l.$2),
            l.$3,
            maisDias(hoje, d),
          ))
            if (l.$1 != 'Buscar encomenda' &&
                (d < 0 || i == 0 || d * 1440 + h < agora.hour * 60 - 60))
              Feito(
                lembreteId: 'exemplo$i',
                quando: maisDias(hoje, d).add(Duration(minutes: h)),
                pulado: false,
              ),
    ]);
  });
}

const _anotacoes = {
  'Reunião com a Marina': 'Levar as duas opções de cor e o orçamento.',
  'Dentista': 'Chegar 10 minutos antes e levar a carteirinha.',
  'Buscar encomenda': 'Está no nome da Bia. Levar um documento com foto.',
};
