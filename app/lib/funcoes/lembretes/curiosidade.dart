import 'package:flutter/material.dart' show Theme;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/cantos/cantos.dart';
import '../../base/icones/icone_vivo.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/movimento.dart';
import '../../base/tema/tema.dart';
import '../../dados/curiosidades.dart';
import '../../dados/repositorio.dart';
import '../notas/tema_nota.dart';

/// Um fato sobre a data, com cara de nota. Muda uma vez por dia, e só depois
/// que a pessoa viu: quem não abriu encontra o mesmo.
class CardCuriosidade extends ConsumerStatefulWidget {
  const CardCuriosidade(this.data, this.icone, {super.key});

  /// O id em `datasBrasileiras`.
  final String data;
  final Duotone icone;

  static bool tem(String data) => curiosidades.containsKey(data);

  @override
  ConsumerState<CardCuriosidade> createState() => _CardCuriosidadeState();
}

class _CardCuriosidadeState extends ConsumerState<CardCuriosidade> {
  late final String _texto;

  @override
  void initState() {
    super.initState();
    final todas = curiosidades[widget.data]!;
    final chave = 'curiosidade.${widget.data}';
    final visto = ref.read(ajustesProvider).value?.vistoDaCuriosidade(chave);
    final (qual, guarda) = curiosidadeDoDia(
      visto,
      DateTime.now(),
      todas.length,
    );
    _texto = todas[qual];
    if (guarda != visto) ref.read(repoProvider).ajusta({chave: guarda});
  }

  /// A cor da folha combina com o desenho da data.
  static CorDaNota _cor(Duotone i) => switch (i) {
    Duotone.brasil || Duotone.projetos => CorDaNota.verde,
    Duotone.natal || Duotone.coracao => CorDaNota.vermelho,
    Duotone.carnaval || Duotone.fe => CorDaNota.roxo,
    Duotone.saojoao || Duotone.vela => CorDaNota.laranja,
    Duotone.pipa || Duotone.estudo => CorDaNota.azul,
    Duotone.pascoa => CorDaNota.menta,
    _ => CorDaNota.amarelo,
  };

  @override
  Widget build(BuildContext context) {
    final tema = TemaDaNota(cor: _cor(widget.icone));
    final c = tema.cores(context.cores);
    final claro = c.surfaceCard.computeLuminance() > .5;
    return Theme(
      data: tema.tema(context),
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: ShapeDecoration(
          color: c.surfaceCard,
          shape: Cantos.todos(Raios.xxl),
        ),
        child: CustomPaint(
          painter: PintaPapel(
            FundoDaNota.pontos,
            c.textPrimary.withValues(
              alpha: FundoDaNota.pontos.forca(claro: claro),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Espera o painel chegar, senão o gesto passa sem ninguém ver.
                IconeVivo(widget.icone, tamanho: 72, espera: Tempos.tela),
                const SizedBox(height: 20),
                Text(
                  'Você sabia?',
                  style: Textos.apoioTexto.copyWith(
                    color: c.textPrimary.withValues(alpha: .75),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _texto,
                  style: Textos.campoPrincipal.copyWith(
                    color: c.textPrimary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
