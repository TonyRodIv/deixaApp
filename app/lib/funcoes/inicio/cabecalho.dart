import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/frase/datas.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/icones/icone_vivo.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/imagem.dart';
import '../../base/pecas/noir.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/tema/tema.dart';
import '../../dados/chamada.dart';
import '../../dados/repositorio.dart';
import '../../dados/sincroniza.dart';
import '../../nativo/nativo.dart';
import '../lembretes/lembrete_aberto.dart';
import '../agenda/linha.dart';
import '../lembretes/remarcar.dart';
import '../notas/tela_nota.dart';
import '../perfil/conta.dart';
import 'caso.dart';
import 'estado.dart';

final casoProvider = Provider<CasoInicio>((ref) {
  final agora = ref.watch(agoraProvider).value ?? DateTime.now();
  final hoje = soDia(agora);
  final itens = ref.watch(agendaProvider(hoje));
  ItemAgenda? depois;
  if (itens.every((i) => i.feito || i.diaInteiro)) {
    for (var n = 1; n < 31 && depois == null; n++) {
      depois = ref
          .watch(agendaProvider(maisDias(hoje, n)))
          .where((i) => !i.feito && !i.feriado)
          .firstOrNull;
    }
  }
  return casoDoInicio(
    agora: agora,
    hoje: itens,
    atrasados: ref.watch(atrasadosProvider),
    proximoDeDepois: depois,
    notas: ref.watch(notasProvider).value ?? const [],
    chegou: ref.watch(ajustesProvider).value?.chegou,
    semSinc: semSincronizar(
      ref.watch(sincProvider),
      ref.watch(ajustesProvider).value ?? const Escolhas({}),
      agora,
    ),
  );
});

/// Sáb, com a hora do dia em desenho e a data à direita.
class CabecalhoData extends ConsumerWidget {
  const CabecalhoData({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(agoraProvider).value ?? DateTime.now();
    final icone = a.hour >= 5 && a.hour < 12
        ? Duotone.manha
        : a.hour >= 12 && a.hour < 18
        ? Duotone.tarde
        : Duotone.noite;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          diaCurto(a),
          style: Textos.displayDia.copyWith(color: Paleta.neutral0),
        ),
        const SizedBox(width: 12),
        IconeQueAcorda(icone, key: ValueKey(icone)),
        const SizedBox(width: 12),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  diaEMes(a),
                  style: Textos.itemTitulo.copyWith(
                    color: Paleta.neutral300,
                    height: 1.25,
                  ),
                ),
                Text(
                  '${a.year}',
                  style: Textos.itemTitulo.copyWith(
                    color: Paleta.neutral300,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A frase muda conforme o momento.
class CabecalhoFrase extends ConsumerWidget {
  const CabecalhoFrase({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agora = ref.watch(agoraProvider).value ?? DateTime.now();
    final a = ref.watch(ajustesProvider).value;
    final caso = ref.watch(casoProvider);
    final casa = ref.read(casaProvider.notifier);
    final i = caso.item;
    final nome = primeiroNome(a?.nome ?? '');

    Widget verde(String t) => PilulaNoir(
      t,
      icone: Duotone.feito,
      fundo: Paleta.green200,
      frente: Paleta.green900,
    );
    Widget azul(String t, DateTime d) => PilulaNoir(
      t,
      icone: Duotone.agenda,
      fundo: Paleta.blue200,
      frente: Paleta.blue900,
      aoTocar: () => casa.agenda(d),
    );
    // Um só: o nome e o ícone dele. A contagem fica pra quando são vários.
    Widget soUm(ItemAgenda i) => PilulaNoir(
      i.titulo,
      icone: i.desenho,
      aoTocar: () => abreItem(context, i),
    );
    Widget hora(DateTime d) => PilulaHora(
      horaDe(d),
      aoTocar: i == null ? null : () => abreItem(context, i),
    );

    PilulaNoir laranja(String t) => PilulaNoir(
      t,
      icone: Duotone.hora,
      fundo: Paleta.orange200,
      frente: Paleta.orange900,
    );
    final sincroniza =
        caso.tipo == TipoCaso.semSincronizar &&
        ref.watch(sincProvider).fase == FaseSinc.rodando;

    final (segunda, terceira, texto, icone, aoTocar) = switch (caso.tipo) {
      TipoCaso.livre => (
        [const TextoFrase('Seu dia está'), verde('Livre')],
        i == null
            ? <Widget>[]
            : [
                const TextoFrase('O próximo é'),
                azul(diaDoProximo(i.quando, agora), i.quando),
              ],
        'Ver a semana',
        LucideIcons.calendar,
        () => casa.agenda(),
      ),
      TipoCaso.tudoFeito => (
        [const TextoFrase('Você concluiu'), verde('${caso.feitos} hoje')],
        i == null
            ? <Widget>[]
            : [
                const TextoFrase('O próximo é'),
                azul(diaDoProximo(i.quando, agora), i.quando),
              ],
        'Ver amanhã',
        LucideIcons.calendar,
        () => casa.agenda(maisDias(soDia(agora), 1)),
      ),
      TipoCaso.urgentes => (
        [
          const TextoFrase('Daqui a pouco'),
          PilulaNoir(
            '${caso.total} lembretes',
            icone: Duotone.aviso,
            fundo: Paleta.red200,
            frente: Paleta.red900,
            aoTocar: () => casa.foca(Foco.jaJa),
          ),
        ],
        [TextoFrase('O próximo é ${crase(i!.quando.hour)}'), hora(i.quando)],
        'Ver lembrete',
        LucideIcons.play,
        () => abreItem(context, i),
      ),
      TipoCaso.local => (
        [
          TextoFrase(
            appDoLembrete(i!.lembrete!) == null ? 'Próximo em' : 'Próximo no',
          ),
          switch (appDoLembrete(i.lembrete!)) {
            null => PilulaNoir(
              i.lembrete!.local,
              icone: Duotone.local,
              fundo: Paleta.teal200,
              frente: Paleta.teal900,
              aoTocar: () => _noMapa(context, i.lembrete!),
            ),
            final app => PilulaNoir(
              app.nome,
              icone: iconeDoLocal(app),
              aoTocar: () => abreItem(context, i),
            ),
          },
        ],
        [TextoFrase('É ${crase(i.quando.hour)}'), hora(i.quando)],
        'Ver rota',
        LucideIcons.navigation,
        () => Nativo.abreRota(
          i.lembrete!.local,
          i.lembrete!.lat,
          i.lembrete!.lon,
        ),
      ),
      TipoCaso.reuniao => (
        [
          TextoFrase(i!.evento!.pessoas.isEmpty ? 'Hoje tem' : 'Reunião'),
          PilulaNoir(_comQuem(i), icone: Duotone.reuniao, limite: 24),
        ],
        [
          TextoFrase(i.quando.isAfter(agora) ? 'Começa em' : 'Começou'),
          PilulaHora(
            i.quando.isAfter(agora)
                ? duracao(i.quando.difference(agora))
                : 'Agora',
          ),
        ],
        _acaoDoLink(i.evento!.link) ?? 'Ver reunião',
        i.evento!.link.isEmpty
            ? LucideIcons.video
            : _iconeDoLink(i.evento!.link),
        () => i.evento!.link.isEmpty
            ? abreItem(context, i)
            : Nativo.abreLink(i.evento!.link),
      ),
      TipoCaso.atrasado => (
        [
          TextoFrase(caso.total == 1 ? 'Faltou' : 'Você tem'),
          caso.total == 1
              ? soUm(i!)
              : PilulaNoir(
                  '${caso.total} atrasados',
                  icone: Duotone.lembrete,
                  fundo: Paleta.red200,
                  frente: Paleta.red900,
                  aoTocar: () => casa.foca(Foco.atrasados),
                ),
        ],
        [
          TextoFrase(
            '${caso.total == 1 ? 'Era' : 'O primeiro era'} '
            '${entreDias(i!.quando, agora) == 0 ? '' : '${diaDoProximo(i.quando, agora).toLowerCase()}, '}'
            '${crase(i.quando.hour)}',
          ),
          // Sem a contagem em vermelho, quem avisa do atraso é a hora.
          caso.total == 1
              ? PilulaNoir(
                  horaDe(i.quando),
                  icone: Duotone.hora,
                  fundo: Paleta.red200,
                  frente: Paleta.red900,
                  aoTocar: () => abreItem(context, i),
                )
              : hora(i.quando),
        ],
        caso.total == 1 ? 'Remarcar' : 'Remarcar o primeiro',
        LucideIcons.calendar,
        () => abreRemarcar(context, i),
      ),
      TipoCaso.agora => (
        [const TextoFrase('Agora é'), soUm(i!)],
        [
          TextoFrase('Termina ${crase(i.evento!.fim.hour)}'),
          hora(i.evento!.fim),
        ],
        _acaoDoLink(i.evento!.link) ?? 'Ver compromisso',
        i.evento!.link.isEmpty
            ? LucideIcons.calendar
            : _iconeDoLink(i.evento!.link),
        () => i.evento!.link.isEmpty
            ? abreItem(context, i)
            : Nativo.abreLink(i.evento!.link),
      ),
      TipoCaso.fimDoDia => (
        [const TextoFrase('Falta só'), soUm(i!)],
        [TextoFrase('É ${crase(i.quando.hour)}'), hora(i.quando)],
        'Ver lembrete',
        LucideIcons.arrow_right,
        () => abreItem(context, i),
      ),
      TipoCaso.acao => (
        [const TextoFrase('Falta'), soUm(i!)],
        [const TextoFrase('Prazo até'), hora(i.quando)],
        'Abrir e-mail',
        LucideIcons.mail,
        () => Nativo.abreLink('mailto:'),
      ),
      TipoCaso.chegou => (
        [
          const TextoFrase('Chegou em'),
          PilulaNoir(
            i!.lembrete!.local,
            icone: Duotone.local,
            fundo: Paleta.teal200,
            frente: Paleta.teal900,
          ),
        ],
        [const TextoFrase('Pra fazer'), soUm(i)],
        caso.nota == null ? 'Ver lembrete' : 'Abrir nota',
        caso.nota == null ? LucideIcons.arrow_right : LucideIcons.file,
        () => caso.nota == null
            ? abreItem(context, i)
            : abreNota(context, caso.nota!.id),
      ),
      TipoCaso.nota => (
        [
          const TextoFrase('Parou em'),
          PilulaNoir(
            caso.nota!.titulo,
            icone: iconeDaNota(ref, caso.nota!),
            aoTocar: () => abreNota(context, caso.nota!.id),
          ),
        ],
        [
          const TextoFrase('Mexeu nela'),
          PilulaNoir(
            entreDias(caso.nota!.mudouEm, agora) == 0 ? 'Hoje' : 'Ontem',
            icone: Duotone.hora,
          ),
        ],
        'Continuar nota',
        LucideIcons.arrow_right,
        () => abreNota(context, caso.nota!.id),
      ),
      TipoCaso.semSincronizar => (
        [
          TextoFrase(caso.desde == null ? 'Falta guardar' : 'Sem sincronizar'),
          caso.desde == null
              ? const PilulaNoir('No Drive', icone: Duotone.nuvem)
              : laranja(
                  'Há ${duracao(_redondo(agora.difference(caso.desde!)))}',
                ),
        ],
        [const TextoFrase('Tudo salvo'), verde('No celular')],
        sincroniza
            ? 'Tentando...'
            : caso.semAcesso
            ? 'Entrar de novo'
            : ref.watch(sincProvider).esperaWifi
            ? 'Sincronizar agora'
            : 'Tentar de novo',
        caso.semAcesso ? LucideIcons.log_in : LucideIcons.refresh_cw,
        sincroniza
            ? () {}
            : () => caso.semAcesso
                  ? entraComGoogle(context)
                  : sincronizaAgora(context),
      ),
      TipoCaso.resumo => (
        [
          TextoFrase(caso.total == 1 ? 'Hoje tem' : 'Hoje são'),
          // Um só fala o nome. Mais de um, conta quantos são.
          caso.total == 1
              ? soUm(i!)
              : PilulaNoir(
                  '${caso.total} lembretes',
                  icone: Duotone.lembrete,
                  aoTocar: () => casa.foca(Foco.hoje),
                ),
        ],
        [
          TextoFrase(
            '${caso.total == 1 ? 'É' : 'O próximo é'} ${crase(i!.quando.hour)}',
          ),
          hora(i.quando),
        ],
        '',
        LucideIcons.plus,
        () {},
      ),
    };

    // Mudou o assunto, a linha inteira troca. Mudou só o número ou o nome, a
    // própria pílula troca o texto.
    final assunto = (caso.tipo, caso.total == 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NaOnda(
          2,
          child: LinhaFrase([
            TextoFrase(nome.isEmpty ? saudacao(agora) : '${saudacao(agora)},'),
            if (nome.isNotEmpty)
              PilulaNoir(
                nome,
                foto: Avatar(a?.foto ?? '', tamanho: 40),
                aoTocar: () => casa.vai(Aba.perfil),
              ),
          ]),
        ),
        const SizedBox(height: 6),
        NaOnda(
          4,
          child: TrocaLinha(chave: assunto, child: LinhaFrase(segunda)),
        ),
        const SizedBox(height: 6),
        NaOnda(
          6,
          child: TrocaLinha(
            chave: (assunto, terceira.isEmpty),
            ordem: 1,
            child: LinhaFrase(terceira),
          ),
        ),
        NaOnda(
          7,
          child: Aparece(
            se: caso.temBotao,
            vao: 22,
            child: TrocaLinha(
              chave: texto,
              ordem: 2,
              child: Pilula(
                icone: icone,
                texto: texto,
                aoTocar: aoTocar,
                altura: 52,
                raio: Raios.xxl,
                fonte: 17,
                tom: TomBotao.claroNoNoir,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Em horas até um dia, depois em dias.
  static Duration _redondo(Duration d) =>
      d.inHours < 24 ? Duration(hours: d.inHours) : Duration(days: d.inDays);

  /// Sai do Deixa, então pergunta antes.
  static Future<void> _noMapa(BuildContext context, Lembrete l) async {
    final sim = await confirma(
      context,
      topo: const IconeVivo(Duotone.local, tamanho: 56),
      titulo: 'Abrir no mapa?',
      texto: 'O app de mapas do seu celular abre com a rota até ${l.local}.',
      sim: 'Abrir mapa',
      perigo: false,
    );
    if (sim) await Nativo.abreRota(l.local, l.lat, l.lon);
  }

  static String? _acaoDoLink(String link) =>
      link.isEmpty ? null : tipoDoLink(link).acao;

  static IconData _iconeDoLink(String link) => switch (tipoDoLink(link)) {
    TipoDeLink.reuniao => LucideIcons.video,
    TipoDeLink.formulario => LucideIcons.clipboard_list,
    TipoDeLink.link => LucideIcons.external_link,
  };

  static String _comQuem(ItemAgenda i) {
    final p = i.evento!.pessoas;
    if (p.isEmpty) return i.titulo;
    final um = curto(p.first.split(' ').first, 9);
    return p.length == 1 ? 'com $um' : 'com $um e mais ${p.length - 1}';
  }

  /// Altura que a frase ocupa, pra saber onde o painel começa.
  static double altura(BuildContext c, bool botao) =>
      3 * 48 * escalaDaFrase(c) + 12 + (botao ? 74 : 0);
}
