import 'package:flutter/widgets.dart';

import '../../base/frase/leitor.dart';
import '../../base/tema/tema.dart';
import '../../dados/bloco.dart';
import 'tema_nota.dart';

/// Letra invisível no começo do bloco. Sem ela o teclado do Android não avisa
/// que a pessoa apagou com o cursor no início.
const inicioInvisivel = '\u200B';

/// Texto de um bloco com um estilo por letra.
class ControleBloco extends TextEditingController {
  ControleBloco(this.bloco)
    : _estilos = [0, ...bloco.estilos],
      super(text: '$inicioInvisivel${bloco.texto}');

  final Bloco bloco;
  List<int> _estilos;
  List<Marca> marcas = const [];

  /// Estilo do que vai ser digitado, quando não há nada selecionado.
  int? _proximo;

  /// Onde acabou o último trecho escrito ou colado. Nem todo teclado manda o
  /// cursor certo junto com o Enter.
  int fimDoNovo = 1;

  String get limpo =>
      text.startsWith(inicioInvisivel) ? text.substring(1) : text;

  /// Guarda no bloco o que está na tela.
  void grava() {
    final tem = text.startsWith(inicioInvisivel);
    bloco
      ..texto = limpo
      ..estilos = tem ? _estilos.sublist(1) : [..._estilos];
  }

  /// Troca tudo, com estilos, e põe o cursor em [cursor] do texto limpo.
  void troca(String texto, List<int> estilos, int cursor) {
    _estilos = [0, ...estilos];
    super.value = TextEditingValue(
      text: '$inicioInvisivel$texto',
      selection: TextSelection.collapsed(offset: cursor + 1),
    );
  }

  @override
  set value(TextEditingValue novo) {
    final a = text, b = novo.text;
    if (a != b) {
      var p = 0;
      while (p < a.length && p < b.length && a[p] == b[p]) {
        p++;
      }
      var s = 0;
      while (s < a.length - p &&
          s < b.length - p &&
          a[a.length - 1 - s] == b[b.length - 1 - s]) {
        s++;
      }
      fimDoNovo = b.length - s;
      var estilo =
          _proximo ?? (p > 0 && p <= _estilos.length ? _estilos[p - 1] : 0);
      // No fim do link, o que vem depois já é texto comum.
      if (p >= _estilos.length || _estilos[p] >> 4 != estilo >> 4) {
        estilo &= 15;
      }
      _estilos = [
        ..._estilos.take(p),
        for (var i = p; i < b.length - s; i++) estilo,
        ..._estilos.skip(a.length - s),
      ];
      marcas = const [];
    } else if (novo.selection != selection) {
      _proximo = null;
    }
    // O cursor nunca fica antes da letra invisível.
    if (b.startsWith(inicioInvisivel) && novo.selection.isValid) {
      final n = novo.selection;
      if (n.baseOffset == 0 || n.extentOffset == 0) {
        novo = novo.copyWith(
          selection: n.copyWith(
            baseOffset: n.baseOffset == 0 ? 1 : n.baseOffset,
            extentOffset: n.extentOffset == 0 ? 1 : n.extentOffset,
          ),
        );
      }
    }
    super.value = novo;
  }

  bool tem(int estilo) {
    final s = selection;
    if (!s.isValid) return false;
    if (s.isCollapsed) {
      final e = _proximo ?? (s.start > 0 ? _estilos[s.start - 1] : 0);
      return e & estilo != 0;
    }
    for (var i = s.start; i < s.end; i++) {
      if (_estilos[i] & estilo == 0) return false;
    }
    return true;
  }

  void alterna(int estilo) {
    final s = selection;
    if (!s.isValid) return;
    if (s.isCollapsed) {
      final e = _proximo ?? (s.start > 0 ? _estilos[s.start - 1] : 0);
      _proximo = e ^ estilo;
    } else {
      final liga = !tem(estilo);
      for (var i = s.start; i < s.end; i++) {
        _estilos[i] = liga ? _estilos[i] | estilo : _estilos[i] & ~estilo;
      }
    }
    notifyListeners();
  }

  /// Liga o trecho marcado a um endereço. Vazio tira o link.
  void poeLink(String url) {
    final s = selection;
    if (!s.isValid || s.isCollapsed) return;
    final n = url.isEmpty ? 0 : bloco.numeroDoLink(url);
    for (var i = s.start; i < s.end; i++) {
      _estilos[i] = Estilo.comLink(_estilos[i], n);
    }
    notifyListeners();
  }

  /// Link debaixo do cursor.
  String? get linkNoCursor {
    final s = selection;
    if (!s.isValid || s.start < 1 || s.start > _estilos.length) return null;
    final n = Estilo.link(_estilos[s.isCollapsed ? s.start - 1 : s.start]);
    return n == 0 || n > bloco.links.length ? null : bloco.links[n - 1];
  }

  static TextStyle? _de(int e, Color azul) {
    if (e == 0) return null;
    final link = Estilo.link(e) > 0;
    final n = e & Estilo.negrito != 0;
    return TextStyle(
      fontWeight: n ? FontWeight.w700 : null,
      fontVariations: n ? const [FontVariation('wght', 700)] : null,
      fontStyle: e & Estilo.italico != 0 ? FontStyle.italic : null,
      color: link ? azul : null,
      decoration: !link && e & (Estilo.sublinhado | Estilo.riscado) == 0
          ? null
          : TextDecoration.combine([
              if (link || e & Estilo.sublinhado != 0) TextDecoration.underline,
              if (e & Estilo.riscado != 0) TextDecoration.lineThrough,
            ]),
    );
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final c = context.cores;
    final claro = c.surfaceCard.computeLuminance() > .5;
    final azul = corNaFolha(c, claro ? Paleta.blue700 : Paleta.blue300);
    final laranja = corNaFolha(c, claro ? Paleta.orange700 : Paleta.orange300);
    Color? corEm(int i) {
      for (final m in marcas) {
        if (i >= m.inicio && i < m.fim) {
          return m.tipo == TipoMarca.hora ? laranja : azul;
        }
      }
      return null;
    }

    final filhos = <TextSpan>[];
    var ini = 0;
    for (var i = 1; i <= text.length; i++) {
      if (i < text.length &&
          _estilos[i] == _estilos[ini] &&
          corEm(i) == corEm(ini)) {
        continue;
      }
      final cor = corEm(ini);
      final e = _de(_estilos[ini], azul);
      filhos.add(
        TextSpan(
          text: text.substring(ini, i),
          style: cor == null
              ? e
              : (e ?? const TextStyle()).copyWith(color: cor),
        ),
      );
      ini = i;
    }
    return TextSpan(style: style, children: filhos);
  }
}
