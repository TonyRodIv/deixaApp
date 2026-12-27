import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../cantos/cantos.dart';
import '../icones/icone_duotone.dart';
import '../icones/icone_vivo.dart';
import '../movimento.dart';
import '../tema/tema.dart';
import 'forma_viva.dart';
import 'texto_que_rola.dart';
import 'toque.dart';

/// Rótulo cinza de 14 com o conteúdo embaixo.
class Secao extends StatelessWidget {
  const Secao(this.titulo, {super.key, required this.child, this.vao = 8});

  final String titulo;
  final Widget child;
  final double vao;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        titulo,
        style: Textos.apoioTexto.copyWith(color: context.cores.textSecondary),
      ),
      SizedBox(height: vao),
      child,
    ],
  );
}

/// Linhas empilhadas num grupo conectado vertical.
class GrupoLinhas extends StatelessWidget {
  const GrupoLinhas(this.filhos, {super.key});

  /// Cada linha recebe o formato do lugar dela.
  final List<Widget Function(Quatro forma)> filhos;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, f) in filhos.indexed) ...[
        if (i > 0) const SizedBox(height: Espacos.grupo),
        f(Quatro.pilha(i, filhos.length)),
      ],
    ],
  );
}

class LinhaAjuste extends StatelessWidget {
  const LinhaAjuste({
    super.key,
    required this.forma,
    required this.icone,
    required this.titulo,
    this.apoio,
    this.valor,
    this.fim,
    this.aoTocar,
    this.altura = 56,
    this.cor,
    this.seta = true,
    this.desenho,
  });

  /// No lugar do [icone], quando ele não é do Lucide.
  final Widget? desenho;

  final Quatro forma;
  final IconData icone;
  final String titulo;
  final String? apoio;
  final String? valor;
  final Widget? fim;
  final VoidCallback? aoTocar;
  final double altura;
  final Color? cor;
  final bool seta;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final linha = FormaViva(
      minimo: BoxConstraints(minHeight: apoio == null ? altura : 64),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      cor: c.surfaceContainer,
      cantos: forma,
      child: Row(
        children: [
          desenho ?? Icon(icone, size: 20, color: cor ?? c.textPrimary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: Textos.itemTitulo.copyWith(
                    color: cor ?? c.textPrimary,
                  ),
                ),
                if (apoio != null)
                  Text(
                    apoio!,
                    style: Textos.apoioTexto.copyWith(color: c.textSecondary),
                  ),
              ],
            ),
          ),
          if (valor != null)
            Flexible(
              flex: 0,
              child: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 130),
                  child: Text(
                    valor!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Textos.apoioTexto.copyWith(
                      color: c.textSecondary,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ),
          if (fim != null)
            Padding(padding: const EdgeInsets.only(left: 8), child: fim)
          else if (aoTocar != null && seta)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Icon(
                LucideIcons.chevron_right,
                size: 18,
                color: c.textSecondary,
              ),
            ),
        ],
      ),
    );
    return aoTocar == null ? linha : Toque(aoTocar: aoTocar, child: linha);
  }
}

/// Interruptor 46×28.
class Interruptor extends StatelessWidget {
  const Interruptor({
    super.key,
    required this.ligado,
    required this.aoMudar,
    required this.rotulo,
  });

  final bool ligado;
  final ValueChanged<bool> aoMudar;
  final String rotulo;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final t = Movimento.tempo(context, Tempos.concluir);
    return Semantics(
      toggled: ligado,
      label: rotulo,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          Vibra.selecao();
          aoMudar(!ligado);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: AnimatedContainer(
            duration: t,
            width: 46,
            height: 28,
            decoration: ShapeDecoration(
              color: ligado
                  ? c.accentPrimary
                  : c.accentPrimary.withValues(alpha: 0),
              shape: StadiumBorder(
                side: BorderSide(
                  width: 1.5,
                  color: ligado ? c.accentPrimary : c.textSecondary,
                ),
              ),
            ),
            child: AnimatedAlign(
              duration: t,
              curve: Curvas.entra,
              alignment: ligado ? Alignment.centerRight : Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: ligado ? 3 : 7),
                child: AnimatedContainer(
                  duration: t,
                  width: ligado ? 22 : 16,
                  height: ligado ? 22 : 16,
                  decoration: ShapeDecoration(
                    color: ligado ? c.accentOnPrimary : c.textSecondary,
                    shape: const CircleBorder(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bolinha de escolha única, 24.
class Bolinha extends StatelessWidget {
  const Bolinha(this.marcada, {super.key, this.tamanho = 24});
  final bool marcada;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return AnimatedContainer(
      duration: Movimento.tempo(context, Tempos.reconhecer),
      width: tamanho,
      height: tamanho,
      decoration: ShapeDecoration(
        color: marcada ? c.accentPrimary : c.accentPrimary.withValues(alpha: 0),
        shape: CircleBorder(
          side: BorderSide(
            width: 1.5,
            color: marcada ? c.accentPrimary : c.textSecondary,
          ),
        ),
      ),
      child: marcada
          ? Icon(
              LucideIcons.check,
              size: tamanho * .6,
              color: c.accentOnPrimary,
            )
          : null,
    );
  }
}

/// Divisória tracejada das listas.
class Tracejado extends StatelessWidget {
  const Tracejado({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(double.infinity, 1),
    painter: _Traco(context.cores.borderSubtle),
  );
}

class _Traco extends CustomPainter {
  _Traco(this.cor);
  final Color cor;

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = cor
      ..strokeWidth = 1;
    for (double x = 0; x < s.width; x += 6) {
      canvas.drawLine(Offset(x, .5), Offset(x + 3, .5), p);
    }
  }

  @override
  bool shouldRepaint(_Traco o) => o.cor != cor;
}

/// Ícone duotone num quadro de 46 sem fundo, só com borda.
class QuadroIcone extends StatelessWidget {
  const QuadroIcone(this.icone, {super.key, this.imagem});
  final Duotone icone;

  /// O ícone de outro app, no lugar do nosso.
  final ImageProvider? imagem;

  @override
  Widget build(BuildContext context) => Container(
    width: 46,
    height: 46,
    alignment: Alignment.center,
    decoration: ShapeDecoration(
      shape: Cantos.todos(
        Raios.lg,
        borda: BorderSide(color: context.cores.borderSubtle),
      ),
    ),
    child: switch (imagem) {
      null => IconeDuotone(icone),
      final i => Image(
        image: i,
        width: 28,
        height: 28,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        excludeFromSemantics: true,
      ),
    },
  );
}

/// Quadro com título e apoio: vantagens, dados do lembrete e vínculos.
class LinhaDado extends StatelessWidget {
  const LinhaDado({
    super.key,
    required this.icone,
    required this.titulo,
    required this.apoio,
    this.fim,
    this.imagem,
    this.aoTocar,
    this.grande = false,
    this.riscado = false,
  });

  final Duotone icone;
  final String titulo;
  final String apoio;
  final Widget? fim;
  final ImageProvider? imagem;
  final VoidCallback? aoTocar;
  final bool grande;
  final bool riscado;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final coluna =
        context.dependOnInheritedWidgetOfExactType<_EmColuna>() != null;
    Widget texto(String t, TextStyle e) => coluna
        ? TextoQueRola(t, estilo: e)
        : Text(t, maxLines: 2, overflow: TextOverflow.ellipsis, style: e);
    final linha = RolamJuntos(
      child: Row(
        children: [
          QuadroIcone(icone, imagem: imagem),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                texto(
                  titulo,
                  Textos.itemTitulo.copyWith(
                    color: c.textPrimary,
                    fontSize: grande ? 18 : null,
                    height: 1.25,
                  ),
                ),
                texto(
                  apoio,
                  Textos.apoioTexto.copyWith(
                    color: c.textSecondary,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          if (fim != null) ...[const SizedBox(width: 8), fim!],
        ],
      ),
    );
    return aoTocar == null
        ? linha
        : Toque(aoTocar: aoTocar, encolhe: false, child: linha);
  }
}

class _EmColuna extends InheritedWidget {
  const _EmColuna({required super.child});

  @override
  bool updateShouldNotify(_EmColuna _) => false;
}

/// Dados curtos em duas colunas, sempre lado a lado. O que não cabe na coluna
/// rola devagar. Quando sobra um, ele ocupa a linha inteira.
class GradeDados extends StatelessWidget {
  const GradeDados(this.dados, {super.key});
  final List<Widget> dados;

  @override
  Widget build(BuildContext context) => _EmColuna(
    child: Column(
      spacing: 16,
      children: [
        for (var i = 0; i < dados.length; i += 2)
          Row(
            spacing: 12,
            children: [
              Expanded(child: dados[i]),
              if (i + 1 < dados.length) Expanded(child: dados[i + 1]),
            ],
          ),
      ],
    ),
  );
}

/// Texto da pessoa, com fundo próprio pra se separar dos dados.
class QuadroDeTexto extends StatelessWidget {
  const QuadroDeTexto(this.titulo, {super.key, required this.child});
  final String titulo;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
    decoration: ShapeDecoration(
      color: context.cores.surfaceContainer,
      shape: Cantos.todos(Raios.lg),
    ),
    child: Secao(titulo, vao: 6, child: child),
  );
}

/// Desenho grande, título e texto no centro. Dia livre, nenhuma nota.
class EstadoVazio extends StatelessWidget {
  const EstadoVazio({
    super.key,
    required this.icone,
    required this.titulo,
    required this.texto,
    this.fim,
  });

  final Duotone icone;
  final String titulo;
  final String texto;
  final Widget? fim;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconeVivo(
            icone,
            tamanho: 60,
            espera: const Duration(milliseconds: 150),
          ),
          const SizedBox(height: 12),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: Textos.tituloPainel.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(
              texto,
              textAlign: TextAlign.center,
              style: Textos.apoioTexto.copyWith(
                color: c.textSecondary,
                fontSize: 16,
                height: 1.3,
              ),
            ),
          ),
          if (fim != null) ...[const SizedBox(height: 20), fim!],
        ],
      ),
    );
  }
}

class Opcao<T> {
  const Opcao(this.valor, this.texto, {this.apoio, this.icone, this.duotone});
  final T valor;
  final String texto;
  final String? apoio;
  final IconData? icone;

  /// Na lista solta, antes do texto.
  final Duotone? duotone;
}

/// Lista de escolha única com bolinha. Solta dentro de um campo, ou em grupo
/// quando as opções têm ícone.
class ListaOpcoes<T> extends StatelessWidget {
  const ListaOpcoes({
    super.key,
    required this.opcoes,
    required this.atual,
    required this.aoEscolher,
    this.grupo = false,
  });
  final List<Opcao<T>> opcoes;
  final T atual;
  final ValueChanged<T> aoEscolher;
  final bool grupo;

  @override
  Widget build(BuildContext context) {
    void escolhe(T v) {
      aoEscolher(v);
    }

    if (grupo) {
      return GrupoLinhas([
        for (final o in opcoes)
          (f) => LinhaAjuste(
            forma: f,
            icone: o.icone!,
            titulo: o.texto,
            apoio: o.apoio,
            fim: Bolinha(o.valor == atual),
            aoTocar: () => escolhe(o.valor),
          ),
      ]);
    }
    // Quem não tem ícone deixa o lugar vazio, e os textos ficam alinhados.
    final temIcone = opcoes.any((o) => o.duotone != null);
    return Column(
      children: [
        for (final o in opcoes)
          Toque(
            aoTocar: () => escolhe(o.valor),
            escolhido: o.valor == atual,
            rotulo: o.texto,
            encolhe: false,
            child: SizedBox(
              height: 48,
              child: Row(
                children: [
                  const SizedBox(width: 4),
                  if (temIcone) ...[
                    SizedBox.square(
                      dimension: 26,
                      child: o.duotone == null
                          ? null
                          : IconeDuotone(o.duotone!, tamanho: 26),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(
                      o.texto,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Textos.itemTitulo.copyWith(
                        color: context.cores.textPrimary,
                      ),
                    ),
                  ),
                  Bolinha(o.valor == atual),
                  const SizedBox(width: 6),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Ícone à esquerda e dois textos num bloco cheio. Aviso dentro da nota,
/// prévia de notificação e convite.
class Bloquinho extends StatelessWidget {
  const Bloquinho({
    super.key,
    required this.icone,
    required this.titulo,
    required this.apoio,
    this.sobre,
    this.fim,
    this.aoTocar,
    this.fundo,
    this.frente,
    this.cinza,
  });
  final Widget? icone;
  final String titulo;
  final String apoio;

  /// Linha pequena em cima do título.
  final String? sobre;
  final Widget? fim;
  final VoidCallback? aoTocar;
  final Color? fundo;
  final Color? frente;
  final Color? cinza;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final apagado = Textos.apoioTexto.copyWith(
      color: cinza ?? c.textSecondary,
      height: 1.35,
    );
    final b = Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      decoration: ShapeDecoration(
        color: fundo ?? c.surfaceContainer,
        shape: Cantos.todos(Raios.lg),
      ),
      child: Row(
        children: [
          if (icone != null) ...[icone!, const SizedBox(width: 14)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (sobre != null) Text(sobre!, style: apagado),
                Text(
                  titulo,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Textos.itemTitulo.copyWith(
                    color: frente ?? c.textPrimary,
                  ),
                ),
                Text(
                  apoio,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: apagado,
                ),
              ],
            ),
          ),
          ?fim,
        ],
      ),
    );
    return aoTocar == null ? b : Toque(aoTocar: aoTocar, child: b);
  }
}

/// Uma linha do grupo dividida em dois botões: Importar e Exportar, Galeria
/// e Câmera.
class LinhaDupla extends StatelessWidget {
  const LinhaDupla(this.forma, this.lados, {super.key, this.fundo});
  final Quatro forma;

  /// Dentro de outro bloco, um tom acima dele.
  final Color? fundo;
  final List<(IconData, String, VoidCallback)> lados;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Row(
      spacing: Espacos.grupo,
      children: [
        for (final (i, (icone, nome, aoTocar)) in lados.indexed)
          Expanded(
            child: Toque(
              aoTocar: aoTocar,
              rotulo: nome,
              child: FormaViva(
                altura: 56,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                cor: fundo ?? c.surfaceContainer,
                cantos: Quatro(
                  i == 0 ? forma.ce : Raios.sm,
                  i == 0 ? Raios.sm : forma.cd,
                  i == 0 ? forma.be : Raios.sm,
                  i == 0 ? Raios.sm : forma.bd,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icone, size: 20, color: c.textPrimary),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        nome,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Textos.itemTitulo.copyWith(color: c.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
