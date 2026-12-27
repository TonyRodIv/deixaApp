import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/movimento.dart';
import '../../base/pecas/pontos_de_pagina.dart';
import '../../dados/sincroniza.dart';
import '../notas/versoes.dart';
import 'atualizar.dart';
import 'novidades.dart';

/// Os avisos do alto do Perfil, um por vez. Com mais de um, passam de lado com
/// o dedo: a ponta do próximo aparece na margem, e os pontos dizem quantos são.
/// O mais importante vem antes.
class CartoesDoPerfil extends ConsumerStatefulWidget {
  const CartoesDoPerfil({super.key});

  @override
  ConsumerState<CartoesDoPerfil> createState() => _CartoesDoPerfilState();
}

class _CartoesDoPerfilState extends ConsumerState<CartoesDoPerfil> {
  static const _vao = 8.0;
  final _rola = ScrollController();

  @override
  void dispose() {
    _rola.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                builder: (context, l) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OverflowBox(
                      alignment: Alignment.topLeft,
                      fit: OverflowBoxFit.deferToChild,
                      // Uma página é o cartão mais o vão.
                      minWidth: l.maxWidth + _vao,
                      maxWidth: l.maxWidth + _vao,
                      child: SingleChildScrollView(
                        controller: _rola,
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
                    if (cartoes.length > 1)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: ListenableBuilder(
                          listenable: _rola,
                          builder: (_, _) => PontosDePagina(
                            total: cartoes.length,
                            pagina: _rola.hasClients
                                ? (_rola.offset / (l.maxWidth + _vao)).clamp(
                                    0.0,
                                    cartoes.length - 1.0,
                                  )
                                : 0,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}
