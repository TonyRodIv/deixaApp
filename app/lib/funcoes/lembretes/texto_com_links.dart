import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../../base/tema/tema.dart';
import '../../nativo/nativo.dart';

final _link = RegExp(
  r'(?:https?://|www\.)[^\s<>"]+|[\w.+-]+@[\w-]+(?:\.[\w-]+)+',
  caseSensitive: false,
);

/// O texto partido em pedaços. O segundo valor é o destino, nulo no que não é
/// link. O ponto do fim da frase não faz parte do endereço.
List<(String, String?)> partesComLinks(String t) {
  final l = <(String, String?)>[];
  var de = 0;
  for (final m in _link.allMatches(t)) {
    final u = m[0]!.replaceFirst(RegExp(r'[.,;:!?)\]]+$'), '');
    if (u.isEmpty) continue;
    if (m.start > de) l.add((t.substring(de, m.start), null));
    l.add((
      u,
      u.contains('://')
          ? u
          : u.toLowerCase().startsWith('www.')
          ? 'https://$u'
          : 'mailto:$u',
    ));
    de = m.start + u.length;
  }
  if (de < t.length) l.add((t.substring(de), null));
  return l;
}

/// O texto inteiro, com os endereços abrindo no toque.
class TextoComLinks extends StatefulWidget {
  const TextoComLinks(this.texto, {super.key});
  final String texto;

  @override
  State<TextoComLinks> createState() => _TextoComLinksState();
}

class _TextoComLinksState extends State<TextoComLinks> {
  late List<(String, TapGestureRecognizer?)> _partes = _monta();

  List<(String, TapGestureRecognizer?)> _monta() => [
    for (final (t, link) in partesComLinks(widget.texto))
      (
        t,
        link == null
            ? null
            : (TapGestureRecognizer()..onTap = () => Nativo.abreLink(link)),
      ),
  ];

  void _solta() {
    for (final (_, g) in _partes) {
      g?.dispose();
    }
  }

  @override
  void didUpdateWidget(TextoComLinks o) {
    super.didUpdateWidget(o);
    if (o.texto == widget.texto) return;
    _solta();
    _partes = _monta();
  }

  @override
  void dispose() {
    _solta();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final claro = c.surfaceCard.computeLuminance() > .5;
    final azul = claro ? Paleta.blue700 : Paleta.blue400;
    return Text.rich(
      TextSpan(
        children: [
          for (final (t, g) in _partes)
            TextSpan(
              text: t,
              recognizer: g,
              style: g == null
                  ? null
                  : TextStyle(
                      color: azul,
                      decoration: TextDecoration.underline,
                      decorationColor: azul,
                    ),
            ),
        ],
      ),
      style: Textos.corpoNota.copyWith(color: c.textPrimary, fontSize: 16),
    );
  }
}
