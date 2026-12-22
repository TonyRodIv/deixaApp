import 'package:flutter/widgets.dart';

import '../icones/icone_duotone.dart';
import '../movimento.dart';
import '../tema/tema.dart';
import 'campo.dart';
import 'forma_viva.dart';
import 'toque.dart';

enum TomBotao { primario, secundario, perigo, claroNoNoir, escuroNoNoir }

(Color, Color) coresDoTom(TomBotao t, Cores c) => switch (t) {
  TomBotao.primario => (c.accentPrimary, c.accentOnPrimary),
  TomBotao.secundario => (c.surfaceContainer, c.textPrimary),
  TomBotao.perigo => (c.feedbackDangerContainer, c.feedbackOnDanger),
  TomBotao.claroNoNoir => (Cores.noturno.accentPrimary, Paleta.neutral900),
  TomBotao.escuroNoNoir => (Cores.noturno.surfaceContainer, Paleta.neutral0),
};

/// Botão/Largo, 56 de altura.
class BotaoLargo extends StatelessWidget {
  const BotaoLargo(
    this.texto, {
    super.key,
    required this.aoTocar,
    this.tom = TomBotao.primario,
  });

  final String texto;
  final VoidCallback? aoTocar;
  final TomBotao tom;

  @override
  Widget build(BuildContext context) {
    final (fundo, frente) = coresDoTom(tom, context.cores);
    return Toque(
      aoTocar: aoTocar,
      child: AnimatedOpacity(
        opacity: aoTocar == null ? .4 : 1,
        duration: Tempos.reconhecer,
        child: FormaViva(
          minimo: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          alinha: Alignment.center,
          cor: fundo,
          cantos: const Quatro.todos(Raios.xxl),
          child: Text(
            texto,
            textAlign: TextAlign.center,
            style: Textos.itemTitulo.copyWith(color: frente, fontSize: 17),
          ),
        ),
      ),
    );
  }
}

/// Quadrado de 46, canto 18. Voltar, fechar, editar.
class BotaoIcone extends StatelessWidget {
  const BotaoIcone(
    this.icone, {
    super.key,
    required this.rotulo,
    required this.aoTocar,
    this.fundo,
    this.cor,
    this.forma,
    this.largura = 46,
    this.altura = 46,
    this.tamanho = 20,
  });

  final IconData icone;
  final String rotulo;
  final VoidCallback? aoTocar;
  final Color? fundo;
  final Color? cor;
  final Quatro? forma;
  final double largura;
  final double altura;
  final double tamanho;

  @override
  Widget build(BuildContext context) => Toque(
    aoTocar: aoTocar,
    rotulo: rotulo,
    child: FormaViva(
      largura: largura,
      altura: altura,
      cor: fundo ?? context.cores.surfaceContainer,
      cantos: forma ?? const Quatro.todos(Raios.lg),
      child: Icon(
        icone,
        size: tamanho,
        color: (cor ?? context.cores.textPrimary).withValues(
          alpha: aoTocar == null ? .35 : null,
        ),
      ),
    ),
  );
}

/// Pílula com ícone Lucide e texto: Repetir, Ver rota, Criar nota.
class Pilula extends StatelessWidget {
  const Pilula({
    super.key,
    this.icone,
    this.duotone,
    this.texto,
    required this.aoTocar,
    this.tom = TomBotao.secundario,
    this.altura = 46,
    this.rotulo,
    this.raio = Raios.xl,
    this.fonte = 15,
  });

  final IconData? icone;

  /// Sobre noir, a pílula usa duotone na cor do texto.
  final Duotone? duotone;
  final String? texto;
  final String? rotulo;
  final VoidCallback? aoTocar;
  final TomBotao tom;
  final double altura;
  final double raio;
  final double fonte;

  @override
  Widget build(BuildContext context) {
    final (fundo, frente) = coresDoTom(tom, context.cores);
    return Toque(
      aoTocar: aoTocar,
      rotulo: rotulo ?? texto,
      child: FormaViva(
        minimo: BoxConstraints(minHeight: altura, minWidth: altura),
        padding: EdgeInsets.symmetric(horizontal: texto == null ? 12 : 14),
        cor: fundo,
        cantos: Quatro.todos(raio),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (duotone != null)
              IconeDuotone(duotone!, tamanho: 22, cor: frente)
            else if (icone != null)
              Icon(icone, size: 20, color: frente),
            if (texto != null)
              Flexible(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: icone == null && duotone == null ? 0 : 8,
                  ),
                  child: Text(
                    texto!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Textos.botaoRotulo.copyWith(
                      color: frente,
                      fontSize: fonte,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class Parte<T> {
  const Parte(
    this.valor, {
    this.texto,
    this.icone,
    this.rotulo,
    this.desenho,
    this.largura,
  });

  /// Sem dizer, divide o que sobra com as outras.
  final double? largura;
  final T valor;
  final String? texto;
  final IconData? icone;
  final String? rotulo;

  /// Ícone que não existe no pacote do Lucide.
  final Widget Function(Color cor)? desenho;
}

/// Grupo conectado: vão de 2, pontas em 18, meio em 8. O ativo fica com os
/// quatro cantos em 18.
class GrupoConectado<T> extends StatelessWidget {
  const GrupoConectado({
    super.key,
    required this.partes,
    required this.ativo,
    required this.aoEscolher,
    this.altura = 48,
    this.fundo,
    this.fonte = 15,
    this.empilhado = false,
  });

  final List<Parte<T>> partes;

  /// Um valor ou vários, nos dias da semana.
  final bool Function(T) ativo;
  final ValueChanged<T> aoEscolher;
  final double altura;
  final Color? fundo;
  final double fonte;

  /// Ícone em cima e nome pequeno embaixo.
  final bool empilhado;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Row(
      children: [
        for (final (i, p) in partes.indexed) ...[
          if (i > 0) const SizedBox(width: Espacos.grupo),
          if (p.largura case final l?)
            SizedBox(width: l, child: _botao(context, c, i, p))
          else
            Expanded(child: _botao(context, c, i, p)),
        ],
      ],
    );
  }

  Widget _botao(BuildContext context, Cores c, int i, Parte<T> p) {
    final a = ativo(p.valor);
    final cor = a ? c.accentOnPrimary : c.textPrimary;
    return Toque(
      aoTocar: () => aoEscolher(p.valor),
      rotulo: p.rotulo ?? p.texto,
      escolhido: a,
      child: FormaViva(
        altura: altura,
        alinha: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        cor: a ? c.accentPrimary : fundo ?? c.surfaceContainer,
        cantos: Quatro.grupo(i, partes.length, ativo: a),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: empilhado
              ? Column(
                  children: [
                    Icon(p.icone, size: 20, color: cor),
                    const SizedBox(height: 6),
                    Text(
                      p.texto!,
                      style: Textos.apoioMinimo.copyWith(color: cor),
                    ),
                  ],
                )
              : Row(
                  children: [
                    ?p.desenho?.call(cor),
                    if (p.icone != null)
                      Icon(
                        p.icone,
                        size: p.texto == null ? 20 : 18,
                        color: cor,
                      ),
                    if (p.icone != null && p.texto != null)
                      const SizedBox(width: 8),
                    if (p.texto != null)
                      Text(
                        p.texto!,
                        style: Textos.botaoRotulo.copyWith(
                          color: cor,
                          fontSize: fonte,
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Escolha pequena numa fila: filtro das notas e versão nas Novidades. 34 de
/// altura, 48 de toque.
class Etiqueta extends StatelessWidget {
  const Etiqueta(
    this.nome, {
    super.key,
    required this.ativo,
    required this.aoTocar,
  });
  final String nome;
  final bool ativo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Toque(
      aoTocar: aoTocar,
      rotulo: nome,
      escolhido: ativo,
      child: Center(
        child: FormaViva(
          altura: 34,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alinha: Alignment.center,
          cor: ativo ? c.accentPrimary : c.fundoSuave,
          cantos: Quatro.todos(ativo ? 12 : 17),
          child: Text(
            nome,
            style: Textos.apoioTexto.copyWith(
              fontSize: 15,
              color: ativo ? c.accentOnPrimary : c.textSecondary,
              fontWeight: FontWeight.w600,
              fontVariations: const [FontVariation('wght', 600)],
            ),
          ),
        ),
      ),
    );
  }
}
