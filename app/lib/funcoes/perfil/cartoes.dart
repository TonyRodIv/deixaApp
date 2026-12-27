import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/movimento.dart';
import '../../dados/sincroniza.dart';
import '../notas/versoes.dart';
import 'atualizar.dart';
import 'novidades.dart';

/// Os avisos do alto do Perfil, um por vez. Com mais de um, passam de lado com
/// o dedo, e a ponta do próximo aparece na margem. O mais importante vem antes.
class CartoesDoPerfil extends ConsumerWidget {
  const CartoesDoPerfil({super.key});

  static const _vao = 8.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartoes = [
      if (ref.watch(conflitosProvider).isNotEmpty)
        const CartaoVersoes(key: ValueKey('versoes')),
      if (ref.watch(podeAtualizarProvider))
        const CartaoAtualizar(key: ValueKey('atualizar')),
      if (ref.watch(temConviteNovidadesProvider))
        const CartaoNovidades(key: ValueKey('novidades')),
    ];
    return AnimatedSize(
      duration: Movimento.tempo(context, Tempos.troca),
      curve: Curvas.entra,
      alignment: Alignment.topCenter,
      // O próximo cartão passa da margem.
      clipBehavior: Clip.none,
      child: cartoes.isEmpty
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: LayoutBuilder(
                builder: (context, l) => OverflowBox(
                  alignment: Alignment.topLeft,
                  fit: OverflowBoxFit.deferToChild,
                  // Uma página é o cartão mais o vão.
                  minWidth: l.maxWidth + _vao,
                  maxWidth: l.maxWidth + _vao,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    physics: cartoes.length > 1
                        ? const PageScrollPhysics(
                            parent: ClampingScrollPhysics(),
                          )
                        : const NeverScrollableScrollPhysics(),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final x in cartoes)
                            Container(
                              key: x.key,
                              width: l.maxWidth + _vao,
                              padding: const EdgeInsets.only(right: _vao),
                              child: x,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
