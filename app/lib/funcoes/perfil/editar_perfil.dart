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
import '../../dados/repositorio.dart';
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
  Widget build(BuildContext context) => PainelAlto(
    titulo: 'Editar perfil',
    rodape: BotaoLargo('Salvar', aoTocar: _salva),
    filhos: [
      const SizedBox(height: 8),
      AvatarQueTroca(_foto, tamanho: 112),
      const SizedBox(height: 20),
      Secao(
        'Foto',
        child: EscolheFoto(
          foto: _foto,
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

/// Uma foto da galeria ou da câmera. A foto da conta do Google entra aqui
/// quando der pra conectar.
class EscolheFoto extends StatelessWidget {
  const EscolheFoto({super.key, required this.foto, required this.aoMudar});
  final String foto;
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

    final tem = foto.isNotEmpty;
    final baixo = tem ? Raios.sm : Raios.lg;
    return Column(
      children: [
        LinhaDupla(Quatro(Raios.lg, Raios.lg, baixo, baixo), [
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
