import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/cantos/cantos.dart';
import '../../base/movimento.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/campo.dart';
import '../../base/pecas/cortar.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/imagem.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/toque.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/exemplo.dart';
import '../../dados/nuvem.dart';
import '../../dados/repositorio.dart';
import '../../dados/sincroniza.dart';
import '../lembretes/fotos_lembrete.dart';

Future<void> abreEditarPerfil(BuildContext context) =>
    abre(context, Chegada.painelAlto, (_) => const _EditarPerfil());

class _EditarPerfil extends ConsumerStatefulWidget {
  const _EditarPerfil();

  @override
  ConsumerState<_EditarPerfil> createState() => _EditarPerfilState();
}

class _EditarPerfilState extends ConsumerState<_EditarPerfil> {
  late final _a = ref.read(ajustesProvider).value;
  late final _nome = TextEditingController(text: _a?.nome);
  late String _foto = _a?.foto ?? '';

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  /// A conta entrou, mas a foto dela não chegou: tenta de novo.
  @override
  void initState() {
    super.initState();
    final a = _a, nuvem = ref.read(nuvemProvider);
    if (a == null ||
        a.contaFoto.isNotEmpty ||
        !nuvem.conectada ||
        ref.read(exemploProvider) != null) {
      return;
    }
    final repo = ref.read(repoProvider);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => guardaDono(repo, nuvem, a),
    );
  }

  Future<void> _salva() async {
    await ref.read(repoProvider).ajusta({
      'nome': _nome.text.trim(),
      'foto': _foto,
    });
    if (!mounted) return;
    Navigator.pop(context);
    Aviso.mostra(context, 'Perfil salvo');
  }

  @override
  Widget build(BuildContext context) {
    final google =
        ref.watch(exemploProvider) == null && ref.watch(nuvemProvider).conectada
        ? ref.watch(ajustesProvider).value?.contaFoto ?? ''
        : '';
    return PainelAlto(
      titulo: 'Editar perfil',
      rodape: BotaoLargo('Salvar', aoTocar: _salva),
      filhos: [
        const SizedBox(height: 8),
        AvatarQueTroca(_foto.isEmpty ? google : _foto, tamanho: 112),
        const SizedBox(height: 20),
        Secao(
          'Foto',
          child: EscolheFoto(
            foto: _foto,
            daConta: google,
            aoMudar: (f) => setState(() => _foto = f),
          ),
        ),
        const SizedBox(height: 16),
        Secao(
          'Como o app te chama',
          child: CampoNome(controle: _nome, aoEnviar: _salva),
        ),
      ],
    );
  }
}

class AvatarQueTroca extends StatelessWidget {
  const AvatarQueTroca(this.foto, {super.key, required this.tamanho});
  final String foto;
  final double tamanho;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: tamanho,
    child: TrocaNoLugar(
      alinha: Alignment.center,
      child: Center(
        key: ValueKey(foto),
        child: Avatar(foto, tamanho: tamanho),
      ),
    ),
  );
}

class CampoNome extends StatelessWidget {
  const CampoNome({
    super.key,
    required this.controle,
    this.aoMudar,
    this.aoEnviar,
  });
  final TextEditingController controle;
  final ValueChanged<String>? aoMudar;
  final VoidCallback? aoEnviar;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: ShapeDecoration(
        color: c.surfaceContainer,
        shape: Cantos.todos(Raios.lg),
      ),
      child: Entrada(
        controle: controle,
        dica: 'Seu nome',
        estilo: Textos.itemTitulo.copyWith(color: c.textPrimary),
        maiusculas: TextCapitalization.words,
        corrige: false,
        autofill: const [AutofillHints.givenName],
        formatos: [
          LengthLimitingTextInputFormatter(50),
          FilteringTextInputFormatter.deny(RegExp(r'\d')),
          FilteringTextInputFormatter.deny(
            RegExp(r'\s{2,}'),
            replacementString: ' ',
          ),
        ],
        acao: TextInputAction.done,
        aoMudar: aoMudar,
        aoEnviar: (_) => aoEnviar?.call(),
      ),
    );
  }
}

/// A foto da conta do Google, da galeria ou da câmera.
class EscolheFoto extends StatelessWidget {
  const EscolheFoto({
    super.key,
    required this.foto,
    required this.aoMudar,
    this.daConta = '',
  });

  /// Vazia vale a [daConta], quando tem.
  final String foto;
  final String daConta;
  final ValueChanged<String> aoMudar;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    Future<void> pega(bool galeria) async {
      final f = await tiraFoto(galeria: galeria);
      if (f == null || !context.mounted) return;
      final cortada = await ajustaFoto(context, f, Corte.perfil);
      // A inteira era só o rascunho do corte.
      await Fotos.apaga(f);
      if (cortada != null) aoMudar(cortada);
    }

    final conta = daConta.isNotEmpty;
    // Com a conta, sair da própria foto é voltar pra dela.
    final tem = foto.isNotEmpty && !conta;
    final cima = conta ? Raios.sm : Raios.lg;
    final baixo = tem ? Raios.sm : Raios.lg;
    return Column(
      children: [
        if (conta)
          Padding(
            padding: const EdgeInsets.only(bottom: Espacos.grupo),
            child: Semantics(
              selected: foto.isEmpty,
              child: Toque(
                aoTocar: () => aoMudar(''),
                rotulo: 'Foto da conta do Google',
                child: FormaViva(
                  altura: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  cor: foto.isEmpty ? c.accentPrimary : c.surfaceContainer,
                  cantos: const Quatro(Raios.lg, Raios.lg, Raios.sm, Raios.sm),
                  child: Row(
                    spacing: 12,
                    children: [
                      Avatar(daConta, tamanho: 28),
                      Expanded(
                        child: Text(
                          'Foto da conta do Google',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Textos.itemTitulo.copyWith(
                            color: foto.isEmpty
                                ? c.accentOnPrimary
                                : c.textPrimary,
                          ),
                        ),
                      ),
                      if (foto.isEmpty)
                        Icon(
                          LucideIcons.check,
                          size: 20,
                          color: c.accentOnPrimary,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        LinhaDupla(Quatro(cima, cima, baixo, baixo), [
          (LucideIcons.image, 'Galeria', () => pega(true)),
          (LucideIcons.camera, 'Câmera', () => pega(false)),
        ]),
        AnimatedSize(
          duration: Movimento.tempo(context, Tempos.troca),
          curve: Curvas.entra,
          alignment: Alignment.topCenter,
          child: !tem
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: Espacos.grupo),
                  child: Toque(
                    aoTocar: () => aoMudar(''),
                    rotulo: 'Remover foto',
                    child: FormaViva(
                      altura: 56,
                      cor: c.surfaceContainer,
                      cantos: const Quatro(
                        Raios.sm,
                        Raios.sm,
                        Raios.lg,
                        Raios.lg,
                      ),
                      child: Center(
                        child: Text(
                          'Remover foto',
                          style: Textos.itemTitulo.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
