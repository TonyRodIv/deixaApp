import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/cantos/cantos.dart';
import '../../base/frase/datas.dart';
import '../../base/frase/repeticao.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/icones/preenchidos.dart';
import '../../base/movimento.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/imagem.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/toque.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/bloco.dart';
import '../../dados/repositorio.dart';
import '../../nativo/nativo.dart';
import '../agenda/linha.dart';
import '../notas/tela_nota.dart';
import '../notas/ver_fotos.dart';
import 'detalhado.dart';
import 'mapa.dart';
import 'rascunho.dart';
import 'remarcar.dart';

/// Abre o lembrete num painel alto, ou o compromisso num painel curto.
Future<void> abreItem(BuildContext context, ItemAgenda i) => i.lembrete != null
    ? abre(
        context,
        Chegada.painelAlto,
        (_) => LembreteAberto(i.lembrete!.id, i.quando),
        nome: 'lembrete:${i.chave}',
      )
    : abre(context, Chegada.painelBaixo, (_) => _EventoAberto(i));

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

    return PainelAlto(
      topo: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.feito
                      ? 'Concluído'
                      : atrasado
                      ? 'Atrasado há ${duracao(agora.difference(q))}'
                      : dia,
                  style: Textos.apoioTexto.copyWith(
                    fontSize: 15,
                    color: atrasado ? c.feedbackOnDanger : c.textSecondary,
                    fontWeight: atrasado ? FontWeight.w600 : null,
                    fontVariations: atrasado
                        ? const [FontVariation('wght', 600)]
                        : null,
                  ),
                ),
                Text(
                  l.titulo,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Textos.destaquePilula.copyWith(color: c.textPrimary),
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
        DadosLadoALado(
          LinhaDado(
            icone: Duotone.hora,
            titulo: horaDe(q),
            apoio: diaEMes(q),
            grande: true,
          ),
          LinhaDado(
            icone: Duotone.lembrete,
            titulo: avisoNome(l.avisar),
            apoio:
                '${l.avisar > 0 ? 'E na hora · ' : ''}'
                '${l.repetir.isEmpty ? 'Não repete' : Repeticao.nome(l.repetir, leDia(l.dia))}',
            grande: true,
          ),
        ),
        const SizedBox(height: 20),
        if (item.fotos.isNotEmpty) ...[
          AnimatedOpacity(
            duration: Movimento.tempo(context, Tempos.concluir),
            opacity: item.feito ? .4 : 1,
            child: _FotosAbertas(item.fotos),
          ),
          const SizedBox(height: 20),
        ],
        if (l.local.isNotEmpty) ...[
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
        if (nota != null) ...[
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

class _EventoAberto extends StatelessWidget {
  const _EventoAberto(this.item);
  final ItemAgenda item;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final e = item.evento!;
    return PainelBaixo(
      rola: true,

      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              !e.feriado
                  ? 'Do calendário do celular'
                  : e.nacional
                  ? 'Feriado nacional'
                  : 'Data comemorativa',
              style: Textos.apoioTexto.copyWith(color: c.textSecondary),
            ),
            Text(
              e.titulo,
              style: Textos.destaquePilula.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: 20),
            LinhaDado(
              icone: e.diaInteiro ? e.icone ?? Duotone.hora : Duotone.hora,
              titulo: e.feriado
                  ? maiuscula(diasInteiros[diaDaSemana(e.inicio)])
                  : e.diaInteiro
                  ? 'O dia todo'
                  : '${horaDe(e.inicio)} às ${horaDe(e.fim)}',
              apoio: diaEMes(e.inicio),
              grande: true,
            ),
            if (e.pessoas.isNotEmpty) ...[
              const SizedBox(height: 12),
              LinhaDado(
                icone: Duotone.pessoal,
                titulo: e.pessoas.length == 1
                    ? '1 pessoa'
                    : '${e.pessoas.length} pessoas',
                apoio: e.pessoas.join(', '),
              ),
            ],
            if (e.local.isNotEmpty) ...[
              const SizedBox(height: 12),
              LinhaDado(
                icone: Duotone.local,
                titulo: e.local,
                apoio: 'Ver rota',
                aoTocar: () => Nativo.abreRota(e.local, null, null),
              ),
            ],
            const SizedBox(height: 20),
            if (e.link.isNotEmpty) ...[
              BotaoLargo(
                'Entrar agora',
                aoTocar: () => Nativo.abreLink(e.link),
              ),
              const SizedBox(height: 8),
            ],
            BotaoLargo(
              'Fechar',
              tom: TomBotao.secundario,
              aoTocar: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
