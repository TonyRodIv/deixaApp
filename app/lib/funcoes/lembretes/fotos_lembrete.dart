import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:image_picker/image_picker.dart';

import '../../base/cantos/cantos.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/cortar.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/imagem.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/toque.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';

/// Abre a galeria do celular. Não pede permissão nenhuma.
Future<List<String>> escolheFotos() async {
  final l = await ImagePicker().pickMultiImage(
    maxWidth: 2400,
    imageQuality: 88,
  );
  return [for (final x in l) await Fotos.guarda(x.path)];
}

Future<String?> tiraFoto({bool galeria = false}) async {
  final x = await ImagePicker().pickImage(
    source: galeria ? ImageSource.gallery : ImageSource.camera,
    maxWidth: 2400,
    imageQuality: 88,
  );
  return x == null ? null : Fotos.guarda(x.path);
}

/// X de vidro no canto da foto.
class TiraFoto extends StatelessWidget {
  const TiraFoto(this.aoTocar, {super.key});
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => BotaoIcone(
    LucideIcons.x,
    rotulo: 'Remover foto',
    largura: 28,
    altura: 28,
    tamanho: 14,
    fundo: Paleta.neutral950.withValues(alpha: .4),
    cor: Paleta.neutral0,
    forma: const Quatro.todos(10),
    aoTocar: aoTocar,
  );
}

/// Foto do lembrete enquanto ele é escrito. Tocar ajusta, o X tira.
class FotoQueAjusta extends StatelessWidget {
  const FotoQueAjusta(
    this.foto, {
    super.key,
    required this.largura,
    required this.altura,
    required this.forma,
    required this.aoTrocar,
    required this.aoTirar,
  });
  final String foto;
  final double largura, altura;
  final ShapeBorder forma;
  final ValueChanged<String> aoTrocar;
  final VoidCallback aoTirar;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Toque(
        rotulo: 'Ajustar foto',
        encolhe: false,
        aoTocar: () async {
          final nova = await ajustaFoto(context, foto, Corte.livre);
          if (nova != null) aoTrocar(nova);
        },
        child: Foto(foto, largura: largura, altura: altura, forma: forma),
      ),
      Positioned(
        left: 6,
        bottom: 6,
        child: IgnorePointer(
          child: Container(
            width: 24,
            height: 24,
            decoration: ShapeDecoration(
              color: Paleta.neutral950.withValues(alpha: .4),
              shape: Cantos.todos(Raios.sm),
            ),
            child: const Icon(
              LucideIcons.crop,
              size: 14,
              color: Paleta.neutral0,
            ),
          ),
        ),
      ),
      Positioned(right: 6, top: 6, child: TiraFoto(aoTirar)),
    ],
  );
}

class FotosDoLembrete extends StatelessWidget {
  const FotosDoLembrete({
    super.key,
    required this.fotos,
    required this.aoMudar,
    required this.aoTrocar,
  });
  final void Function(String antiga, String nova) aoTrocar;
  final List<String> fotos;
  final ValueChanged<List<String>> aoMudar;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final total = fotos.length + 1;
    ShapeBorder forma(int i) => Cantos.cada(
      i == 0 ? Raios.xl : Raios.sm,
      i == 2 || (i == total - 1 && total <= 3) ? Raios.xl : Raios.sm,
      i == (total - 1) ~/ 3 * 3 ? Raios.xl : Raios.sm,
      i == total - 1 ? Raios.xl : Raios.sm,
    );
    return Secao(
      'Fotos',
      child: LayoutBuilder(
        builder: (context, k) {
          final l = (k.maxWidth - 8) / 3;
          return Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final (i, f) in fotos.indexed)
                FotoQueAjusta(
                  f,
                  largura: l,
                  altura: 104,
                  forma: forma(i),
                  aoTrocar: (n) => aoTrocar(f, n),
                  aoTirar: () => aoMudar([...fotos]..removeAt(i)),
                ),
              Toque(
                aoTocar: () async {
                  final n = await escolheFotos();
                  if (n.isNotEmpty) aoMudar([...fotos, ...n]);
                },
                rotulo: 'Adicionar foto',
                child: Container(
                  width: l,
                  height: 104,
                  decoration: ShapeDecoration(
                    color: c.surfaceContainer,
                    shape: forma(total - 1),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(LucideIcons.plus, size: 20, color: c.textPrimary),
                      const SizedBox(height: 4),
                      Text(
                        'Adicionar',
                        style: Textos.botaoRotulo.copyWith(
                          color: c.textPrimary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
