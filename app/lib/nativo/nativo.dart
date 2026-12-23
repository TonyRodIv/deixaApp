import '../base/icones/duotone.g.dart';
import 'dart:io';

import 'package:flutter/services.dart';

import '../base/movimento.dart';

/// Compromisso do calendário do celular. O Deixa só lê.
class EventoCelular {
  EventoCelular(Map m)
    : id = '${m['id']}',
      titulo = m['titulo'] as String,
      inicio = DateTime.fromMillisecondsSinceEpoch(m['inicio'] as int),
      fim = DateTime.fromMillisecondsSinceEpoch(m['fim'] as int),
      diaInteiro = m['diaInteiro'] as bool,
      local = m['local'] as String? ?? '',
      link = m['link'] as String? ?? '',
      pessoas = [for (final p in m['pessoas'] as List? ?? const []) '$p'],
      dono = m['dono'] as String? ?? '',
      icone = null,
      feriado = false,
      nacional = false;

  /// Data que vem do próprio app, sem passar pelo celular.
  EventoCelular.feriado({
    required this.id,
    required this.titulo,
    required DateTime dia,
    required Duotone this.icone,
    required this.nacional,
  }) : inicio = dia,
       fim = DateTime(dia.year, dia.month, dia.day + 1),
       diaInteiro = true,
       local = '',
       link = '',
       pessoas = const [],
       dono = '',
       feriado = true;

  EventoCelular._outro(EventoCelular e, this.titulo, this.icone)
    : id = e.id,
      inicio = e.inicio,
      fim = e.fim,
      diaInteiro = e.diaInteiro,
      local = e.local,
      link = e.link,
      pessoas = e.pessoas,
      dono = e.dono,
      feriado = e.feriado,
      nacional = e.nacional;

  EventoCelular com({String? titulo, Duotone? icone}) =>
      EventoCelular._outro(this, titulo ?? this.titulo, icone ?? this.icone);

  final String id;
  final String titulo;
  final DateTime inicio;
  final DateTime fim;
  final bool diaInteiro;
  final String local;
  final String link;
  final List<String> pessoas;

  /// Conta dona do calendário. Os de feriado do Google são assim:
  /// `pt.brazilian#holiday@group.v.calendar.google.com`.
  final String dono;
  final Duotone? icone;

  /// Veio da lista de datas do app.
  final bool feriado;
  final bool nacional;

  static final _deFeriado = RegExp(r'^([a-z]{2})[\w-]*\.(\w+)#holiday@');
  late final _partes = _deFeriado.firstMatch(dono);
  String get lingua => _partes?[1] ?? '';
  String get pais => _partes?[2] ?? '';
}

class Lugar {
  const Lugar(this.nome, this.endereco, this.lat, this.lon);
  final String nome;
  final String endereco;
  final double lat;
  final double lon;
}

/// [atual] é "nota:id", "lembrete:id" ou vazio no padrão. [lista] diz que o
/// widget está num tamanho que mostra o dia inteiro.
typedef PedidoDeWidget = ({String tipo, String atual, bool lista});

/// Ponte com o Android: alarmes, widgets, calendário, lugares e arquivos.
/// No iOS ainda não existe, então tudo aqui responde vazio.
abstract final class Nativo {
  static const _canal = MethodChannel('deixa/nativo');
  static final bool existe = Platform.isAndroid;

  static Future<T?> _chama<T>(String metodo, [Object? args]) async {
    if (!existe) return null;
    try {
      return await _canal.invokeMethod<T>(metodo, args);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Toque em aviso ou widget com o app aberto.
  static void ouve(void Function(String destino) aoAbrir) =>
      _canal.setMethodCallHandler((c) async {
        if (c.method == 'abrir') aoAbrir(c.arguments as String);
        if (c.method == 'pendentes') aoAbrir('pendentes');
        if (c.method == 'instalacao') aoInstalar?.call(c.arguments as String);
        if (c.method == 'economia') {
          Movimento.economia = c.arguments as bool;
        }
      });

  /// "desistiu" ou "falhou". Dando certo, o app já fechou.
  static void Function(String como)? aoInstalar;

  /// Wi-Fi ou outra rede sem cobrança por uso.
  static Future<bool> semLimite() async =>
      await _chama<bool>('semLimite') ?? false;

  static Future<bool> instala(String caminho, String sha) async =>
      await _chama<bool>('instala', {'caminho': caminho, 'sha': sha}) ?? false;

  static Future<String?> destinoInicial() => _chama('destino');

  /// Manda o retrato da agenda: agenda os alarmes e redesenha os widgets.
  static Future<void> agenda(String json) => _chama('agenda', json);

  /// O que foi concluído ou adiado fora do app.
  static Future<String> pendentes() async =>
      await _chama<String>('pendentes') ?? '[]';

  static Future<void> paraDeTocar(String id) => _chama('para', id);

  /// Para o som e deixa o aviso na lista.
  static Future<void> cala(String id) => _chama('cala', id);

  /// Como o lembrete em tela cheia toca.
  static Future<void> toque({
    required bool cheia,
    required String som,
    required bool vibra,
  }) => _chama('toque', {'cheia': cheia, 'som': som, 'vibra': vibra});

  /// Toca uma vez, pra pessoa conhecer. Nulo para.
  static Future<void> previaDoToque(String? som) => _chama('ouve', som);

  /// Os sons do celular. Nulo se a pessoa desistiu.
  static Future<({String som, String nome})?> escolheSom(String atual) async {
    final m = await _chama<Map>('escolheSom', atual);
    return m == null
        ? null
        : (som: m['som'] as String, nome: m['nome'] as String);
  }

  static Future<bool> tem(String permissao) async =>
      await _chama<bool>('tem', permissao) ?? false;

  /// avisos, calendario, local, chegada, exato, telaCheia, instalar
  static Future<bool> pede(String permissao) async =>
      await _chama<bool>('pede', permissao) ?? false;

  static Future<List<EventoCelular>> eventos(DateTime de, DateTime ate) async {
    final l = await _chama<List>('eventos', {
      'de': de.millisecondsSinceEpoch,
      'ate': ate.millisecondsSinceEpoch,
    });
    return [for (final e in l ?? const []) EventoCelular(e as Map)];
  }

  static Future<List<Lugar>> lugares(String texto) async {
    final l = await _chama<List>('lugares', texto);
    return [
      for (final e in l ?? const [])
        Lugar(e['nome'], e['endereco'], e['lat'], e['lon']),
    ];
  }

  static Future<bool> abreRota(String nome, double? lat, double? lon) async =>
      await _chama<bool>('rota', {'nome': nome, 'lat': lat, 'lon': lon}) ??
      false;

  static Future<bool> abreLink(String link) async =>
      await _chama<bool>('link', link) ?? false;

  /// A pessoa escolhe onde guardar. Devolve falso se desistiu.
  static Future<bool> guarda(String nome, String tipo, Uint8List bytes) async =>
      await _chama<bool>('guarda', {
        'nome': nome,
        'tipo': tipo,
        'bytes': bytes,
      }) ??
      false;

  static Future<List<(String, Uint8List)>> escolheArquivos(
    List<String> tipos,
  ) async {
    final l = await _chama<List>('escolhe', tipos);
    return [
      for (final e in l ?? const [])
        (e['nome'] as String, e['bytes'] as Uint8List),
    ];
  }

  /// Pede pro celular pôr um widget na tela inicial. Falso se ele não deixa.
  static Future<bool> fixaWidget(String tipo) async =>
      await _chama<bool>('fixaWidget', tipo) ?? false;

  /// "nota:id" e "lembrete:id" que a pessoa escolheu nos widgets.
  static Future<Set<String>> escolhidos() async => {
    for (final e in await _chama<List>('escolhidos') ?? const []) '$e',
  };

  /// O widget que o celular pediu pra configurar. Nulo se não é do Deixa.
  static Future<PedidoDeWidget?> widget() async {
    final m = await _chama<Map>('widget');
    return m == null
        ? null
        : (
            tipo: m['tipo'] as String,
            atual: m['atual'] as String,
            lista: m['lista'] as bool,
          );
  }

  /// Guarda a escolha, redesenha o widget e fecha a tela. [dados] é o item no
  /// formato do retrato. Os dois vazios voltam pro padrão.
  static Future<void> escolheWidget(String escolha, String? dados) =>
      _chama('escolheWidget', {'escolha': escolha, 'dados': dados});

  static Future<bool> poucaBateria() async =>
      await _chama<bool>('economia') ?? false;
}
