import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../base/frase/datas.dart';
import 'banco.dart';
import 'bloco.dart';

/// O app cheio de coisas inventadas, só na memória. O banco de verdade não é
/// aberto pra escrita, os avisos e os widgets continuam com ele, e fechar o
/// app já traz tudo de volta. Nulo: dados de verdade.
class Exemplo extends Notifier<Banco?> {
  @override
  Banco? build() => null;

  Future<void> liga(Map<String, String> ajustes) async {
    if (state != null) return;
    final b = Banco(NativeDatabase.memory());
    await enche(b, DateTime.now(), ajustes: ajustes, foto: await _foto());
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
      final d = await rootBundle.load('assets/fotos/gatos.webp');
      await f.writeAsBytes(d.buffer.asUint8List());
      return f.path;
    } catch (_) {
      return '';
    }
  }
}

final exemploProvider = NotifierProvider<Exemplo, Banco?>(Exemplo.new);

Bloco _t(String x) => Bloco(TipoBloco.texto, texto: x);
Bloco _h(String x) => Bloco(TipoBloco.titulo, texto: x);
Bloco _l(String x) => Bloco(TipoBloco.lista, texto: x);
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
          tema: '',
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
          notaId: l.nota == null ? null : 'exemplo${l.nota}',
          icone: '',
          fotos: '',
          mudouEm: agora,
        ),
    ]);
    // Uma semana de remédio tomado, e o de hoje também.
    x.insertAll(b.feitos, [
      for (var d = 0; d < 8; d++)
        Feito(
          lembreteId: 'exemplo0',
          quando: maisDias(hoje, -d).add(const Duration(hours: 8)),
          pulado: false,
        ),
    ]);
  });
}
