import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/frase/datas.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/imagem.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/noir.dart';
import '../../base/pecas/tela_noir.dart';
import '../../base/tema/tema.dart';
import '../../base/versao.g.dart';
import '../../dados/exemplo.dart';
import '../../dados/drive.dart';
import '../../dados/nuvem.dart';
import '../../dados/repositorio.dart';
import '../../dados/sincroniza.dart';
import '../lembretes/confirmar.dart';
import 'cartoes.dart';
import 'categorias.dart';
import 'conta.dart';
import 'editar_perfil.dart';
import 'calendario.dart';
import 'resumo.dart';
import 'sobre.dart';
import 'toque.dart';
import 'transferir.dart';

String simNao(bool v) => v ? 'sim' : 'nao';

/// Claro, escuro ou o do celular. Também aparece no primeiro uso.
class EscolheTema extends ConsumerWidget {
  const EscolheTema({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = ref.watch(ajustesProvider).value?.tema ?? 'sistema';
    return GrupoConectado<String>(
      partes: const [
        Parte('claro', texto: 'Claro', icone: LucideIcons.sun),
        Parte('escuro', texto: 'Escuro', icone: LucideIcons.moon),
        Parte('sistema', texto: 'Sistema', icone: LucideIcons.smartphone),
      ],
      ativo: (v) => v == tema,
      aoEscolher: (v) => ref.read(repoProvider).ajusta({'tema': v}),
    );
  }
}

class TelaPerfil extends StatefulWidget {
  const TelaPerfil({super.key});

  @override
  State<TelaPerfil> createState() => _TelaPerfilState();
}

class _TelaPerfilState extends State<TelaPerfil> {
  final _andar = ValueNotifier(0.0);

  @override
  void dispose() {
    _andar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TelaNoirQueSobe(
    andar: _andar,
    titulo: _BarraDoPerfil(_andar),
    topo: const Padding(
      padding: EdgeInsets.fromLTRB(24, 16, 24, 28),
      child: TopoPerfil(),
    ),
    slivers: [AjustesDoPerfil(MediaQuery.viewPaddingOf(context).bottom + 124)],
  );
}

/// Entra quando a foto e o nome somem, e fica presa no alto enquanto rola.
class _BarraDoPerfil extends StatelessWidget {
  const _BarraDoPerfil(this.andar);
  final ValueNotifier<double> andar;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: andar,
    builder: (_, filho) {
      // Só na metade de cima: antes disso, a foto ainda está à vista.
      final t = ((andar.value - .5) / .5).clamp(0.0, 1.0);
      return ExcludeSemantics(
        excluding: t < .5,
        child: ClipRect(
          child: Align(
            alignment: Alignment.bottomLeft,
            heightFactor: t,
            child: Opacity(opacity: t, child: filho),
          ),
        ),
      );
    },
    child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 2, 24, 16),
      child: Semantics(
        header: true,
        child: Text(
          'Configurações',
          style: Textos.tituloPainel.copyWith(color: context.cores.textPrimary),
        ),
      ),
    ),
  );
}

/// Foto, nome e editar, sobre o preto.
class TopoPerfil extends ConsumerWidget {
  const TopoPerfil({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(ajustesProvider).value ?? const Escolhas({});
    final exemplo = ref.watch(exemploProvider) != null;
    final google = !exemplo && ref.watch(nuvemProvider).conectada;
    return Row(
      children: [
        SobreNoir(
          child: Avatar(
            a.foto.isEmpty && google ? a.contaFoto : a.foto,
            tamanho: 72,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  a.nome.isNotEmpty
                      ? a.nome
                      : google && a.contaNome.isNotEmpty
                      ? a.contaNome
                      : 'Seu perfil',
                  style: Textos.tituloNota.copyWith(
                    color: Paleta.neutral0,
                    height: 1.2,
                  ),
                ),
              ),
              Text(
                exemplo
                    ? 'Dados de exemplo'
                    : google
                    ? Drive.email ?? 'Conta do Google'
                    : 'Só neste aparelho',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Textos.apoioTexto.copyWith(color: Paleta.neutral300),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        BotaoIcone(
          LucideIcons.pencil,
          rotulo: 'Editar perfil',
          fundo: Paleta.neutral800,
          cor: Paleta.neutral0,
          aoTocar: () => abreEditarPerfil(context),
        ),
      ],
    );
  }
}

/// Os ajustes, em sliver. [base] é o espaço do fim.
class AjustesDoPerfil extends ConsumerWidget {
  const AjustesDoPerfil(this.base, {super.key});
  final double base;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(ajustesProvider).value ?? const Escolhas({});
    final repo = ref.read(repoProvider);
    final exemplo = ref.watch(exemploProvider) != null;
    final categorias = ref.watch(categoriasProvider).value ?? const [];

    Future<void> avisos(bool v) async {
      if (!v) return repo.ajusta({'avisos': 'nao'});
      final ok = await ligaAvisos(ref);
      if (!ok && context.mounted) {
        Aviso.mostra(
          context,
          'Os avisos estão bloqueados. Libere nos ajustes do celular.',
        );
      }
    }

    return SliverPadding(
      // O botão do fim para acima do esfumado da barra.
      padding: EdgeInsets.fromLTRB(24, 0, 24, base),
      sliver: SliverList.list(
        children: [
          const CartoesDoPerfil(),
          Secao(
            'O app abre em',
            child: GrupoConectado<bool>(
              partes: const [
                Parte(false, texto: 'Agenda', icone: LucideIcons.list_checks),
                Parte(true, texto: 'Notas', icone: LucideIcons.file),
              ],
              ativo: (v) => v == a.abreEmNotas,
              aoEscolher: (v) =>
                  repo.ajusta({'abreEm': v ? 'notas' : 'agenda'}),
            ),
          ),
          const SizedBox(height: 16),
          const Secao('Aparência', child: EscolheTema()),
          const SizedBox(height: 16),
          Secao(
            'Avisos',
            child: GrupoLinhas([
              (f) => LinhaAjuste(
                forma: f,
                icone: LucideIcons.bell,
                titulo: 'Notificações',
                aoTocar: () => avisos(!a.avisos),
                fim: Interruptor(
                  ligado: a.avisos,
                  rotulo: 'Notificações',
                  aoMudar: avisos,
                ),
              ),
              (f) => LinhaAjuste(
                forma: f,
                icone: LucideIcons.bell_ring,
                titulo: 'Tela cheia e toque',
                valor: a.telaCheia ? nomeDoToque(a) : 'Só notificação',
                aoTocar: () => abreToque(context),
              ),
              (f) => LinhaAjuste(
                forma: f,
                icone: LucideIcons.clock,
                titulo: 'Resumo do dia',
                valor: a.resumo ? horaTexto(a.resumoHora) : 'Desligado',
                aoTocar: () => abreResumo(context),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          Secao(
            'Seus dados',
            child: GrupoLinhas([
              (f) => LinhaAjuste(
                forma: f,
                icone: LucideIcons.tag,
                titulo: 'Categorias',
                valor: '${categorias.length}',
                aoTocar: () => abreCategorias(context),
              ),
              (f) => LinhaAjuste(
                forma: f,
                icone: LucideIcons.refresh_cw,
                titulo: 'Sincronização',
                valor: switch (ref.watch(sincProvider)) {
                  EstadoSinc(fase: FaseSinc.desligada) =>
                    exemplo ? 'Pausada' : 'Desligada',
                  EstadoSinc(fase: FaseSinc.rodando) => 'Sincronizando',
                  EstadoSinc(fase: FaseSinc.falhou) => 'Não sincronizou',
                  EstadoSinc(esperaWifi: true) => 'Esperando Wi-Fi',
                  EstadoSinc(falta: true) => 'Falta enviar',
                  _ => a.sincronizou == null ? 'Ligada' : 'Tudo certo',
                },
                aoTocar: () => abreConta(context),
              ),
              (f) => LinhaAjuste(
                forma: f,
                icone: LucideIcons.calendar,
                titulo: 'Calendário',
                valor: a.calendario && a.feriados
                    ? 'Tudo ligado'
                    : a.calendario
                    ? 'Celular'
                    : a.feriados
                    ? 'Feriados'
                    : 'Desligado',
                aoTocar: () => abreCalendario(context),
              ),
              (f) => LinhaDupla(f, [
                (LucideIcons.download, 'Importar', () => abreImportar(context)),
                (LucideIcons.upload, 'Exportar', () => abreExportar(context)),
              ]),
            ]),
          ),
          const SizedBox(height: 16),
          Secao(
            'Sobre',
            child: GrupoLinhas([
              (f) => LinhaAjuste(
                forma: f,
                icone: LucideIcons.info,
                titulo: 'Sobre o Deixa',
                apoio: 'Novidades e atualizações',
                valor: versao,
                aoTocar: () => abreSobre(context),
              ),
            ]),
          ),
          const SizedBox(height: 24),
          if (exemplo)
            BotaoLargo(
              'Sair do exemplo',
              tom: TomBotao.secundario,
              aoTocar: () => trocaExemplo(context, ref),
            )
          else
            BotaoLargo(
              'Sair',
              tom: TomBotao.perigo,
              aoTocar: () => sai(context, ref),
            ),
        ],
      ),
    );
  }
}
