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
import '../../base/pecas/toque.dart';
import '../../base/tema/tema.dart';
import '../../base/versao.g.dart';
import '../../dados/exemplo.dart';
import '../../dados/repositorio.dart';
import '../lembretes/confirmar.dart';
import 'categorias.dart';
import 'conta.dart';
import 'editar_perfil.dart';
import 'calendario.dart';
import 'novidades.dart';
import 'resumo.dart';
import 'sobre.dart';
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

class TelaPerfil extends ConsumerWidget {
  const TelaPerfil({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(ajustesProvider).value ?? const Escolhas({});
    final repo = ref.read(repoProvider);
    final exemplo = ref.watch(exemploProvider) != null;
    final categorias = ref.watch(categoriasProvider).value ?? const [];
    final base = MediaQuery.viewPaddingOf(context).bottom;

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

    return TelaNoirQueSobe(
      topo: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
        child: Row(
          children: [
            SobreNoir(child: Avatar(a.foto, tamanho: 72)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      a.nome.isEmpty ? 'Seu perfil' : a.nome,
                      style: Textos.tituloNota.copyWith(
                        color: Paleta.neutral0,
                        height: 1.2,
                      ),
                    ),
                  ),
                  Text(
                    exemplo ? 'Dados de exemplo' : 'Só neste aparelho',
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
        ),
      ),
      slivers: [
        SliverPadding(
          // Acaba logo acima da barra. Se tudo cabe, nada rola.
          padding: EdgeInsets.fromLTRB(24, 0, 24, base + 64),
          sliver: SliverList.list(
            children: [
              const ConviteNovidades(),
              Secao(
                'O app abre em',
                child: GrupoConectado<bool>(
                  partes: const [
                    Parte(
                      false,
                      texto: 'Agenda',
                      icone: LucideIcons.list_checks,
                    ),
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
                    valor: 'Desligada',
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
                    (
                      LucideIcons.download,
                      'Importar',
                      () => abreImportar(context),
                    ),
                    (
                      LucideIcons.upload,
                      'Exportar',
                      () => abreExportar(context),
                    ),
                  ]),
                ]),
              ),
              const SizedBox(height: 8),
              // Com a letra grande, um fica embaixo do outro.
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  _Rodape(
                    'Deixa · versão $versao',
                    rotulo: 'Sobre o Deixa',
                    aoTocar: () => abreSobre(context),
                  ),
                  if (exemplo)
                    _Rodape(
                      'Sair do exemplo',
                      forte: true,
                      aoTocar: () => trocaExemplo(context, ref),
                    )
                  else
                    _Rodape(
                      'Apagar dados',
                      forte: true,
                      aoTocar: () => apagaDados(context, ref),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Texto pequeno do fim do Perfil, com área de toque de botão.
class _Rodape extends StatelessWidget {
  const _Rodape(
    this.texto, {
    required this.aoTocar,
    this.rotulo,
    this.forte = false,
  });
  final String texto;
  final String? rotulo;
  final bool forte;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Toque(
    aoTocar: aoTocar,
    rotulo: rotulo ?? texto,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        texto,
        style: Textos.apoioTexto.copyWith(
          color: forte
              ? context.cores.textPrimary
              : context.cores.textSecondary,
        ),
      ),
    ),
  );
}
