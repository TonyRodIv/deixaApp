import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/icones/icone_duotone.dart';
import '../../base/icones/icone_vivo.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/transicoes.dart';
import '../../dados/atualiza.dart';

/// A linha do Sobre: procura, baixa e instala, uma coisa de cada vez.
class LinhaAtualizar extends ConsumerWidget {
  const LinhaAtualizar(this.forma, {super.key});
  final Quatro forma;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(atualizaProvider);
    final faz = ref.read(atualizaProvider.notifier);
    final v = a.qual?.versao;
    final (titulo, apoio, valor, aoTocar) = switch (a.fase) {
      Fase.parada => ('Verificar atualizações', null, null, faz.procura),
      Fase.procurando => ('Procurando versão nova', null, null, null),
      Fase.emDia => (
        'Verificar atualizações',
        'Você já tem a versão mais nova',
        null,
        faz.procura,
      ),
      Fase.falhou => ('Verificar atualizações', a.erro, null, faz.procura),
      Fase.tem => (
        'Baixar a versão $v',
        a.erro ?? a.qual!.peso,
        null,
        () => faz.baixa(),
      ),
      Fase.baixando => (
        'Baixando a versão $v',
        null,
        '${(a.quanto * 100).round()}%',
        null,
      ),
      Fase.pronta => (
        'Atualizar pra $v',
        a.erro ?? 'O app fecha pra instalar. Depois é só abrir de novo.',
        null,
        faz.instala,
      ),
      Fase.instalando => ('Instalando a versão $v', null, null, null),
    };
    return LinhaAjuste(
      forma: forma,
      icone: a.fase == Fase.tem ? LucideIcons.download : LucideIcons.refresh_cw,
      titulo: titulo,
      apoio: apoio,
      valor: valor,
      seta: aoTocar != null,
      aoTocar: aoTocar,
    );
  }
}

/// No alto do Perfil, só quando a versão nova já está baixada.
class ConviteAtualizar extends ConsumerWidget {
  const ConviteAtualizar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(atualizaProvider);
    final instala = a.fase == Fase.instalando;
    return Aparece(
      se: a.fase == Fase.pronta || instala,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Bloquinho(
          icone: const IconeVivo(Duotone.presente, tamanho: 36),
          titulo: instala
              ? 'Instalando a versão ${a.qual?.versao}'
              : 'Atualizar pra ${a.qual?.versao}',
          apoio: a.erro ?? 'O app fecha pra instalar. Depois é só abrir.',
          aoTocar: instala ? null : ref.read(atualizaProvider.notifier).instala,
        ),
      ),
    );
  }
}
