import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/cantos/cantos.dart';
import '../../base/frase/datas.dart';
import '../../base/frase/repeticao.dart';
import '../../base/icones/categorias_icone.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/icones/nomes.dart';
import '../../base/icones/preenchidos.dart';
import '../../base/movimento.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/imagem.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/topo_que_encolhe.dart';
import '../../base/pecas/toque.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/chamada.dart';
import '../../dados/bloco.dart';
import '../../dados/repositorio.dart';
import '../../nativo/nativo.dart';
import '../agenda/linha.dart';
import '../notas/tela_nota.dart';
import '../notas/ver_fotos.dart';
import '../perfil/toque.dart';
import 'campos.dart';
import 'curiosidade.dart';
import 'detalhado.dart';
import 'mapa.dart';
import 'rascunho.dart';
import 'remarcar.dart';
import 'texto_com_links.dart';

/// Abre o lembrete ou o compromisso do celular num painel alto.
Future<void> abreItem(BuildContext context, ItemAgenda i) => i.lembrete != null
    ? abre(
        context,
        Chegada.painelAlto,
        (_) => LembreteAberto(i.lembrete!.id, i.quando),
        nome: 'lembrete:${i.chave}',
      )
    : abre(
        context,
        Chegada.painelAlto,
        (_) => EventoAberto(i),
        nome: 'evento:${i.chave}',
      );

/// Só leitura e ações. Editar é outra tela.
class LembreteAberto extends ConsumerWidget {
  const LembreteAberto(this.id, this.quando, {super.key});
  final String id;
  final DateTime quando;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.cores;
    final l = ref
        .watch(lembretesProvider)
        .value
        ?.where((l) => l.id == id)
        .firstOrNull;
    if (l == null) return const PainelAlto(filhos: []);
    // Sem repetição, a hora pode ter mudado na edição.
    final q = l.repetir.isEmpty
        ? leDia(l.dia).add(Duration(minutes: l.hora))
        : quando;
    final item = ItemAgenda(
      lembrete: l,
      quando: q,
      feito: ref.watch(mapaFeitosProvider)[chaveFeito(l.id, q)] == false,
    );
    final agora = ref.watch(agoraProvider).value ?? DateTime.now();
    final atrasado = item.atrasado(agora);
    final nota = ref
        .watch(notasProvider)
        .value
        ?.where((n) => n.id == l.notaId)
        .firstOrNull;
    final dia = maiuscula(diaFalado(q, agora));
    final ajustes = ref.watch(ajustesProvider).value ?? const Escolhas({});
    final cheia = resolveCheia(l.modoAviso, ajustes.telaCheia);

    return PainelAlto(
      topoEncolhe: true,
      topo: _Topo(
        item.feito
            ? 'Concluído'
            : atrasado
            ? 'Atrasado há ${duracao(agora.difference(q))}'
            : dia,
        l.titulo,
        alerta: atrasado,
      ),
      rodape: Container(
        height: 62,
        padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
        decoration: ShapeDecoration(
          color: c.surfaceContainer,
          shape: Cantos.todos(Raios.xxl),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                item.feito
                    ? '$dia, ${horaDe(q)}'
                    : atrasado
                    ? 'Era ${dia.toLowerCase()}, ${horaDe(q)}'
                    : quantoFalta(q.difference(agora)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Textos.itemTitulo.copyWith(color: c.textPrimary),
              ),
            ),
            if (!item.feito)
              Pilula(
                icone: LucideIcons.clock,
                texto: atrasado ? 'Remarcar' : 'Adiar',
                tom: TomBotao.primario,
                raio: 20,
                fonte: 16,
                aoTocar: () => abreRemarcar(context, item),
              ),
          ],
        ),
      ),
      filhos: [
        const SizedBox(height: 4),
        _Acoes(
          feito: item.feito,
          aoConcluir: () async {
            final tinha = item.feito;
            await alternaFeito(context, ref, item);
            if (!tinha && context.mounted) Navigator.pop(context);
          },
          aoEditar: () => abreEditar(context, l),
          aoExcluir: () => _exclui(context, ref, item),
        ),
        const SizedBox(height: 20),
        const Tracejado(),
        const SizedBox(height: 20),
        // O essencial em cima: quando é e como avisa.
        GradeDados([
          LinhaDado(icone: Duotone.hora, titulo: horaDe(q), apoio: 'Horário'),
          LinhaDado(
            icone: Duotone.agenda,
            titulo: _dataCurta(q, agora),
            apoio: entreDias(agora, q).abs() <= 1
                ? maiuscula(diaFalado(q, agora))
                : 'Data',
          ),
          LinhaDado(
            icone: cheia ? Duotone.alarme : Duotone.lembrete,
            titulo: nomeDoModo(cheia),
            apoio: cheia ? 'Toque ${nomeDoToque(ajustes)}' : 'No alto da tela',
          ),
          LinhaDado(
            icone: Duotone.aviso,
            titulo: l.avisar > 0 ? avisoNome(l.avisar) : 'Na hora marcada',
            apoio: l.avisar > 0 ? 'E também na hora' : 'Sem aviso antes',
          ),
        ]),
        const SizedBox(height: 20),
        if (l.anotacao.isNotEmpty) ...[
          QuadroDeTexto('Anotação', child: TextoComLinks(l.anotacao)),
          const SizedBox(height: 20),
        ],
        if (item.fotos.isNotEmpty) ...[
          AnimatedOpacity(
            duration: Movimento.tempo(context, Tempos.concluir),
            opacity: item.feito ? .4 : 1,
            child: _FotosAbertas(item.fotos),
          ),
          const SizedBox(height: 20),
        ],
        if (l.local.isNotEmpty && appDoLembrete(l) == null) ...[
          const Tracejado(),
          const SizedBox(height: 20),
          Secao(
            'Local',
            vao: 14,
            child: Column(
              children: [
                if ((l.lat, l.lon) case (final lat?, final lon?)) ...[
                  MapaDoLocal(nome: l.local, lat: lat, lon: lon),
                  const SizedBox(height: 14),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.local,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Textos.itemTitulo.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                          if (l.lat != null)
                            Text(
                              avisosDoLocal[l.avisaLocal]!,
                              style: Textos.apoioTexto.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Pilula(
                      icone: LucideIcons.navigation,
                      texto: 'Ver rota',
                      aoTocar: () => Nativo.abreRota(l.local, l.lat, l.lon),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
        const Tracejado(),
        const SizedBox(height: 20),
        GradeDados([
          LinhaDado(
            icone: Duotone.repetir,
            titulo: Repeticao.porExtenso(l.repetir, leDia(l.dia)),
            apoio: 'Repetição',
          ),
          _categoria(l.desenho),
          if (appDoLembrete(l) case final app?) _LinhaDoApp(app, 'Online'),
        ]),
        if (nota != null) ...[
          const SizedBox(height: 20),
          const Tracejado(),
          const SizedBox(height: 20),
          Secao(
            'Nota conectada',
            vao: 14,
            child: LinhaDado(
              icone: iconeDaNota(ref, nota),
              titulo: nota.titulo.isEmpty ? 'Sem título' : nota.titulo,
              apoio: switch (Bloco.resumo(nota.lidos)) {
                '' => 'Nota vazia',
                final r => r,
              },
              fim: Icon(
                LucideIcons.chevron_right,
                size: 18,
                color: c.textSecondary,
              ),
              aoTocar: () => abreNota(context, nota.id),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _exclui(
    BuildContext context,
    WidgetRef ref,
    ItemAgenda item,
  ) async {
    final repo = ref.read(repoProvider);
    final l = item.lembrete!;
    var soEsta = false;
    if (l.repetir.isNotEmpty) {
      final r = await abre<String>(
        context,
        Chegada.painelBaixo,
        (c) => PainelBaixo(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Esse lembrete se repete',
                style: Textos.tituloPainel.copyWith(color: c.cores.textPrimary),
              ),
              const SizedBox(height: 20),
              BotaoLargo(
                'Excluir só esta vez',
                tom: TomBotao.secundario,
                aoTocar: () => Navigator.pop(c, 'esta'),
              ),
              const SizedBox(height: 8),
              BotaoLargo(
                'Excluir todas as vezes',
                tom: TomBotao.perigo,
                aoTocar: () => Navigator.pop(c, 'todas'),
              ),
            ],
          ),
        ),
      );
      if (r == null || !context.mounted) return;
      soEsta = r == 'esta';
    }
    Vibra.aviso();
    final fora = Navigator.of(context).overlay!.context;
    Navigator.pop(context);
    if (soEsta) {
      await repo.conclui(l, item.quando, pulado: true);
    } else {
      await repo.excluiLembrete(l.id);
    }
    if (!fora.mounted) return;
    Aviso.mostra(
      fora,
      soEsta ? 'Excluído só desta vez' : 'Lembrete excluído',
      botao: 'Desfazer',
      aoTocar: () =>
          soEsta ? repo.desfaz(l, item.quando) : repo.salvaLembrete(l),
    );
  }
}

/// Concluir, Editar e Excluir, os únicos com ícone preenchido.
class _Acoes extends StatelessWidget {
  const _Acoes({
    required this.feito,
    required this.aoConcluir,
    required this.aoEditar,
    required this.aoExcluir,
  });
  final bool feito;
  final VoidCallback aoConcluir;
  final VoidCallback aoEditar;
  final VoidCallback aoExcluir;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    Widget acao(
      Preenchido icone,
      String nome,
      TomBotao tom,
      int lugar,
      VoidCallback aoTocar,
    ) {
      final (fundo, frente) = coresDoTom(tom, c);
      return Expanded(
        child: Toque(
          aoTocar: aoTocar,
          rotulo: nome,
          child: FormaViva(
            altura: 85,
            cor: fundo,
            cantos: Quatro.grupo(lugar, 3),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconePreenchido(icone, cor: frente, furo: fundo),
                const SizedBox(height: 8),
                Text(nome, style: Textos.botaoRotulo.copyWith(color: frente)),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        acao(
          Preenchido.concluir,
          feito ? 'Reabrir' : 'Concluir',
          TomBotao.primario,
          0,
          aoConcluir,
        ),
        const SizedBox(width: 2),
        acao(Preenchido.editar, 'Editar', TomBotao.secundario, 1, aoEditar),
        const SizedBox(width: 2),
        acao(Preenchido.excluir, 'Excluir', TomBotao.perigo, 2, aoExcluir),
      ],
    );
  }
}

class _FotosAbertas extends StatelessWidget {
  const _FotosAbertas(this.fotos);
  final List<String> fotos;

  @override
  Widget build(BuildContext context) => Toque(
    aoTocar: () => abreFotos(context, fotos),
    rotulo: 'Ver ${fotos.length == 1 ? 'a foto' : 'as ${fotos.length} fotos'}',
    encolhe: false,
    child: Stack(
      children: [
        Foto(fotos.first, altura: 158),
        Positioned(
          right: 10,
          top: 10,
          child: Container(
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              color: Paleta.neutral950.withValues(alpha: .4),
              shape: Cantos.todos(14),
            ),
            child: fotos.length == 1
                ? const Icon(
                    LucideIcons.maximize_2,
                    size: 16,
                    color: Paleta.neutral0,
                  )
                : Text(
                    '+${fotos.length - 1}',
                    style: Textos.botaoRotulo.copyWith(color: Paleta.neutral0),
                  ),
          ),
        ),
      ],
    ),
  );
}

/// O que é e o nome, grande, com o X do lado.
class _Topo extends StatelessWidget {
  const _Topo(this.sobre, this.titulo, {this.alerta = false});
  final String sobre;
  final String titulo;
  final bool alerta;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sobre,
                style: Textos.apoioTexto.copyWith(
                  fontSize: 15,
                  color: alerta ? c.feedbackOnDanger : c.textSecondary,
                  fontWeight: alerta ? FontWeight.w600 : null,
                  fontVariations: alerta
                      ? const [FontVariation('wght', 600)]
                      : null,
                ),
              ),
              TituloQueEncolhe(
                titulo,
                resto: 46 - MediaQuery.textScalerOf(context).scale(15) * 1.4,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        BotaoIcone(
          LucideIcons.x,
          rotulo: 'Fechar',
          aoTocar: () => Navigator.maybePop(context),
        ),
      ],
    );
  }
}

LinhaDado _categoria(Duotone i) => LinhaDado(
  icone: i,
  titulo: CategoriaDeIcone.de(i).nome,
  apoio: nomeDoIcone(i) == CategoriaDeIcone.de(i).nome
      ? 'Categoria'
      : 'Categoria · ${nomeDoIcone(i)}',
);

/// "Sábado, 26 de dezembro". O ano só aparece quando é outro.
String _dataInteira(DateTime d, DateTime agora) =>
    '${maiuscula(diasInteiros[diaDaSemana(d)])}, ${_data(d, agora)}';

/// "Sáb, 26 dez". Em outro ano, "04/01/2027". As duas cabem na coluna.
String _dataCurta(DateTime d, DateTime agora) => d.year == agora.year
    ? '${diaCurto(d)}, ${diaEMesCurto(d)}'
    : '${'${d.day}'.padLeft(2, '0')}/${'${d.month}'.padLeft(2, '0')}/${d.year}';

String _data(DateTime d, DateTime agora) =>
    '${diaEMes(d)}${d.year == agora.year ? '' : ' de ${d.year}'}';

final _iconeDoApp = FutureProvider.family<Uint8List?, String>(
  (_, pacotes) async =>
      pacotes.isEmpty ? null : Nativo.iconeDoApp(pacotes.split(' ')),
);

/// O app por onde a reunião acontece, com o ícone dele se estiver no celular.
/// Sem botão: a pessoa pode não ter o app.
class _LinhaDoApp extends ConsumerWidget {
  const _LinhaDoApp(this.app, this.apoio, {this.icone});
  final Duotone? icone;
  final AppDaChamada app;
  final String apoio;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = ref.watch(_iconeDoApp(app.pacotes.join(' '))).value;
    return LinhaDado(
      icone: icone ?? iconeDoLocal(app),
      imagem: b == null ? null : MemoryImage(b),
      titulo: app.nome,
      apoio: apoio,
    );
  }
}

/// Compromisso do calendário do celular, feriado ou data comemorativa. O
/// original não muda: daqui saem só uma nota ou um lembrete do Deixa.
class EventoAberto extends ConsumerWidget {
  const EventoAberto(this.item, {super.key});
  final ItemAgenda item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = item.evento!;
    final agora = ref.watch(agoraProvider).value ?? DateTime.now();
    // O dia inteiro acaba à meia-noite do dia seguinte.
    final fim = e.diaInteiro && e.fim.isAfter(e.inicio)
        ? e.fim.subtract(const Duration(minutes: 1))
        : e.fim;
    final dias = entreDias(e.inicio, fim);
    final repete = Repeticao.doCalendario(e.regra, e.inicio);
    final alertas = {
      for (final a in e.alertas)
        if (a >= 0) a,
    }.toList()..sort();
    // Calendário assinado tem um código no lugar do e-mail.
    String email(String x) =>
        x.contains('@') && !x.endsWith('calendar.google.com') ? x : '';
    final criou = email(e.organizador), conta = email(e.dono);
    final meu = criou.isNotEmpty && criou == conta;
    // Quem criou só pra si não precisa se ver como anfitrião.
    final temAnfitriao =
        !e.feriado &&
        (criou.isNotEmpty || e.anfitriao.isNotEmpty) &&
        (!meu || e.pessoas.isNotEmpty);
    final app = appDaChamada(e.link, e.local);
    final tipo = e.link.isEmpty ? null : tipoDoLink(e.link);
    final lugar = e.link.isEmpty && app != null
        ? ''
        : appEscrito(e.local) != null
        ? ''
        : e.local;
    final outroCalendario = e.calendario.isNotEmpty && e.calendario != e.dono;
    final detalhes = <Widget>[
      if (alertas.isNotEmpty)
        LinhaDado(
          icone: Duotone.lembrete,
          titulo: alertas.map(avisoNome).join(', '),
          apoio: 'Aviso do app de calendário',
        ),
      if (repete.isNotEmpty)
        LinhaDado(icone: Duotone.repetir, titulo: repete, apoio: 'Repetição'),
      if (outroCalendario)
        LinhaDado(
          icone: Duotone.agenda,
          titulo: e.calendario,
          apoio: 'Calendário',
        ),
      if (app != null)
        _LinhaDoApp(
          app,
          tipo?.apoio ?? TipoDeLink.reuniao.apoio,
          icone: tipo == TipoDeLink.formulario ? Duotone.documento : null,
        ),
    ];
    return PainelAlto(
      topoEncolhe: true,
      topo: _Topo(
        !e.feriado
            ? 'Do calendário do celular'
            : e.nacional
            ? 'Feriado nacional'
            : 'Data comemorativa',
        e.titulo,
      ),
      rodape: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (tipo != null) ...[
            BotaoLargo(tipo.acao, aoTocar: () => Nativo.abreLink(e.link)),
            const SizedBox(height: 8),
          ],
          LinhaDupla(const Quatro.todos(Raios.lg), [
            (LucideIcons.bell_plus, 'Lembrete', () => _lembrete(context, e)),
            (LucideIcons.file_plus, 'Nota', () => _nota(context, ref, agora)),
          ]),
        ],
      ),
      filhos: [
        const SizedBox(height: 4),
        GradeDados(_quando(e, fim, dias, agora)),
        // Só um lugar de verdade sobe: pra ele a pessoa precisa sair a tempo.
        if (lugar.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Tracejado(),
          const SizedBox(height: 20),
          LinhaDado(
            icone: Duotone.local,
            titulo: lugar,
            apoio: 'Local',
            fim: Pilula(
              icone: LucideIcons.navigation,
              texto: 'Ver rota',
              aoTocar: () => Nativo.abreRota(lugar, null, null),
            ),
          ),
        ],
        if (temAnfitriao || e.pessoas.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Tracejado(),
          const SizedBox(height: 20),
          if (temAnfitriao)
            LinhaDado(
              icone: Duotone.pessoal,
              titulo: meu
                  ? 'Você'
                  : e.anfitriao.isEmpty
                  ? criou
                  : nomeProprio(e.anfitriao),
              apoio: meu || criou.isEmpty || e.anfitriao.isEmpty
                  ? 'Anfitrião'
                  : 'Anfitrião · $criou',
            ),
          if (temAnfitriao && e.pessoas.isNotEmpty) const SizedBox(height: 16),
          if (e.pessoas.isNotEmpty)
            _Pessoas([for (final p in e.pessoas) nomeProprio(p)]),
        ],
        if (e.descricao.isNotEmpty) ...[
          const SizedBox(height: 20),
          QuadroDeTexto('Descrição', child: TextoComLinks(e.descricao)),
        ],
        if (detalhes.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Tracejado(),
          const SizedBox(height: 20),
          GradeDados(detalhes),
        ],
        if (conta.isNotEmpty) ...[
          SizedBox(height: detalhes.isEmpty ? 20 : 16),
          LinhaDado(icone: Duotone.email, titulo: conta, apoio: 'Sua conta'),
        ],
        if (e.feriado && CardCuriosidade.tem(_feriado(e))) ...[
          const SizedBox(height: 20),
          CardCuriosidade(_feriado(e), e.icone ?? Duotone.agenda),
        ],
        const SizedBox(height: 8),
      ],
    );
  }

  /// O id do feriado dentro do id do evento.
  static String _feriado(EventoCelular e) => e.id.split(':').last;

  static String _horario(EventoCelular e) => e.diaInteiro
      ? 'O dia todo'
      : e.fim.isAfter(e.inicio)
      ? '${horaDe(e.inicio)} às ${horaDe(e.fim)}'
      : horaDe(e.inicio);

  /// Começo e fim lado a lado. No mesmo dia manda a hora; em dias diferentes,
  /// a data.
  static List<LinhaDado> _quando(
    EventoCelular e,
    DateTime fim,
    int dias,
    DateTime agora,
  ) {
    LinhaDado dado(Duotone i, String titulo, String apoio) =>
        LinhaDado(icone: i, titulo: titulo, apoio: apoio, grande: true);
    if (dias > 0) {
      String hora(DateTime d) => e.diaInteiro ? '' : ' · ${horaDe(d)}';
      return [
        dado(
          Duotone.diainicio,
          _dataCurta(e.inicio, agora),
          'Início${hora(e.inicio)}',
        ),
        dado(Duotone.diafim, _dataCurta(fim, agora), 'Término${hora(fim)}'),
      ];
    }
    final data = _dataCurta(e.inicio, agora);
    final falado = maiuscula(diaFalado(e.inicio, agora));
    if (e.diaInteiro || !e.fim.isAfter(e.inicio)) {
      return [
        dado(
          Duotone.agenda,
          data,
          entreDias(agora, e.inicio).abs() <= 1 ? falado : 'Data',
        ),
        dado(
          Duotone.hora,
          e.diaInteiro ? 'O dia todo' : horaDe(e.inicio),
          'Horário',
        ),
      ];
    }
    return [
      dado(Duotone.horainicio, horaDe(e.inicio), 'Início · $data'),
      dado(
        Duotone.horafim,
        horaDe(e.fim),
        'Término · ${_duracao(e.fim.difference(e.inicio))}',
      ),
    ];
  }

  static String _duracao(Duration d) {
    final h = d.inHours, m = d.inMinutes % 60;
    return [if (h > 0) '$h h', if (m > 0) '$m min'].join(' ');
  }

  /// Já vem com o nome, o dia, a hora, o local e o link da reunião.
  void _lembrete(BuildContext context, EventoCelular e) {
    final r = Rascunho(frase: e.titulo)
      ..titulo = e.titulo
      ..frase = e.titulo
      ..dia = e.inicio
      ..repetir = ''
      ..local = e.local
      ..anotacao = e.link
      ..icone = e.icone?.name ?? '';
    if (!e.diaInteiro) {
      r.hora = e.inicio.hour * 60 + e.inicio.minute;
    } else {
      r.hora = 540;
    }
    abre(context, Chegada.painelAlto, (_) => TelaDetalhado(r));
  }

  Future<void> _nota(
    BuildContext context,
    WidgetRef ref,
    DateTime agora,
  ) async {
    final e = item.evento!;
    final n = notaSimples(
      e.titulo,
      [
        '${_dataInteira(e.inicio, agora)}, ${_horario(e).toLowerCase()}',
        if (e.local.isNotEmpty) e.local,
        if (e.link.isNotEmpty) e.link,
      ].join('\n'),
      icone: item.desenho.name,
    );
    await ref.read(repoProvider).salvaNota(n);
    if (context.mounted) await abreNota(context, n.id);
  }
}

/// Quantas e quem. Muita gente fica recolhida até tocar.
class _Pessoas extends StatefulWidget {
  const _Pessoas(this.nomes);
  final List<String> nomes;

  @override
  State<_Pessoas> createState() => _PessoasState();
}

class _PessoasState extends State<_Pessoas> {
  static const _poucas = 6;
  bool _todas = false;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final n = widget.nomes.length;
    final sobra = n - _poucas;
    final nomes = _todas || sobra <= 0
        ? widget.nomes.join(', ')
        : '${widget.nomes.take(_poucas).join(', ')} e mais $sobra';
    final linha = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const QuadroIcone(Duotone.reuniao),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                n == 1 ? '1 convidado' : '$n convidados',
                style: Textos.itemTitulo.copyWith(
                  color: c.textPrimary,
                  height: 1.25,
                ),
              ),
              Text(
                nomes,
                style: Textos.apoioTexto.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
        if (sobra > 0) ...[
          const SizedBox(width: 8),
          AnimatedRotation(
            turns: _todas ? .5 : 0,
            duration: Movimento.tempo(context, Tempos.concluir),
            child: Icon(
              LucideIcons.chevron_down,
              size: 18,
              color: c.textSecondary,
            ),
          ),
        ],
      ],
    );
    return sobra <= 0
        ? linha
        : Toque(
            aoTocar: () => setState(() => _todas = !_todas),
            rotulo: _todas
                ? 'Mostrar menos convidados'
                : 'Ver os $n convidados',
            encolhe: false,
            child: linha,
          );
  }
}
