import 'package:flutter/widgets.dart';

import '../../base/icones/icone_duotone.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/toque.dart';
import '../../base/janela.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/bloco.dart';
import 'tela_nota.dart';

/// Nota que já vem com as seções prontas.
class Modelo {
  const Modelo(this.nome, this.apoio, this.icone, this.categoria, this.secoes);
  final String nome;
  final String apoio;
  final Duotone icone;
  final String categoria;
  final List<Trecho> secoes;

  bool get temItens => secoes.any((s) => s.itens.isNotEmpty);

  List<Bloco> blocos() => [
    for (final s in secoes) ...[
      Bloco(TipoBloco.subtitulo, texto: s.titulo),
      if (s.itens.isEmpty) Bloco(s.tipo),
      for (final i in s.itens) Bloco(s.tipo, texto: i),
    ],
  ];
}

/// Um subtítulo do modelo e o que vem embaixo dele. Sem itens, uma linha vazia.
class Trecho {
  const Trecho(this.titulo, this.tipo, [this.itens = const []]);
  final String titulo;
  final TipoBloco tipo;
  final List<String> itens;
}

const modelos = [
  Modelo('Lista de compras', 'Já com o básico', Duotone.compras, 'pessoal', [
    Trecho('Hortifrúti', TipoBloco.check, ['Banana', 'Tomate', 'Alface']),
    Trecho('Mercearia', TipoBloco.check, ['Arroz', 'Feijão', 'Café']),
    Trecho('Geladeira', TipoBloco.check, ['Leite', 'Ovos', 'Queijo']),
    Trecho('Limpeza', TipoBloco.check, ['Detergente', 'Sabão em pó']),
  ]),
  Modelo('Mala de viagem', 'O que levar', Duotone.viagem, 'pessoal', [
    Trecho('Documentos', TipoBloco.check, [
      'Identidade',
      'Passagens',
      'Reserva',
    ]),
    Trecho('Roupas', TipoBloco.check),
    Trecho('Higiene', TipoBloco.check, ['Escova de dentes', 'Protetor solar']),
    Trecho('Eletrônicos', TipoBloco.check, ['Carregador', 'Fone']),
  ]),
  Modelo('Receita', 'Ingredientes e preparo', Duotone.comida, 'pessoal', [
    Trecho('Ingredientes', TipoBloco.check),
    Trecho('Modo de preparo', TipoBloco.lista),
    Trecho('Rendimento', TipoBloco.texto),
  ]),
  Modelo(
    'Rotina da semana',
    'De segunda a domingo',
    Duotone.repetir,
    'agenda',
    [
      Trecho('Segunda', TipoBloco.check),
      Trecho('Terça', TipoBloco.check),
      Trecho('Quarta', TipoBloco.check),
      Trecho('Quinta', TipoBloco.check),
      Trecho('Sexta', TipoBloco.check),
      Trecho('Sábado', TipoBloco.check),
      Trecho('Domingo', TipoBloco.check),
    ],
  ),
  Modelo('Ideia', 'Anote antes de esquecer', Duotone.ideias, 'ideias', [
    Trecho('Em uma frase', TipoBloco.texto),
    Trecho('Por que agora', TipoBloco.texto),
    Trecho('Próximo passo', TipoBloco.check),
  ]),
  Modelo('Projeto', 'Briefing e entregas', Duotone.projetos, 'projetos', [
    Trecho('Objetivo', TipoBloco.texto),
    Trecho('Entregas', TipoBloco.check),
    Trecho('Fora do escopo', TipoBloco.texto),
  ]),
  Modelo('Reunião', 'Pauta e próximos passos', Duotone.reuniao, 'agenda', [
    Trecho('Quem e quando', TipoBloco.texto),
    Trecho('Pauta', TipoBloco.lista),
    Trecho('Decisão', TipoBloco.citacao),
    Trecho('Quem faz o quê', TipoBloco.check),
  ]),
  Modelo('Feedback', 'O que mudar e por quê', Duotone.feedback, 'feedback', [
    Trecho('Funciona bem', TipoBloco.lista),
    Trecho('Pode melhorar', TipoBloco.lista),
    Trecho('Sugestão', TipoBloco.citacao),
    Trecho('Combinado', TipoBloco.check),
  ]),
  Modelo('Leitura', 'Trechos e resumo', Duotone.leitura, 'leitura', [
    Trecho('Onde parei', TipoBloco.texto),
    Trecho('Trecho que marcou', TipoBloco.citacao),
    Trecho('O que aprendi', TipoBloco.texto),
  ]),
  Modelo(
    'Referência',
    'Links e inspiração',
    Duotone.referencias,
    'referencias',
    [
      Trecho('De onde veio', TipoBloco.texto),
      Trecho('Por que salvei', TipoBloco.texto),
      Trecho('Onde usar', TipoBloco.lista),
      Trecho('Pra fazer', TipoBloco.check),
    ],
  ),
];

Future<void> abreModelos(BuildContext context) =>
    abre(context, Chegada.painelBaixo, (_) => const _Modelos());

class _Modelos extends StatelessWidget {
  const _Modelos();

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    void nova([Modelo? m]) {
      final nav = Navigator.of(context);
      if (telaGrande(context)) {
        // A folha sai e a nota abre no painel da direita.
        nav.pop();
        criaNota(nav.overlay!.context, modelo: m);
        return;
      }
      nav.pushReplacement(
        RotaDeixa<void>(Chegada.lado, (_) => TelaNota(modelo: m)),
      );
    }

    Widget quadro({double? altura, required Widget child}) => FormaViva(
      altura: altura,
      padding: const EdgeInsets.all(14),
      cor: c.surfaceCard,
      cantos: const Quatro.todos(Raios.xl),
      borda: BorderSide(color: c.borderSubtle),
      child: child,
    );
    return PainelBaixo(
      rola: true,

      child: SingleChildScrollView(
        child: Column(
          children: [
            const CabecalhoPainel('Nova nota'),
            const SizedBox(height: 16),
            Toque(
              aoTocar: nova,
              rotulo: 'Em branco, página limpa pra escrever',
              child: quadro(
                child: Row(
                  children: [
                    const IconeDuotone(Duotone.nota),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Em branco',
                            style: Textos.itemTitulo.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                          Text(
                            'Página limpa pra escrever',
                            style: Textos.apoioTexto.copyWith(
                              color: c.textSecondary,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Secao(
              'Começar com um modelo',
              child: Column(
                spacing: 12,
                children: [
                  for (var i = 0; i < modelos.length; i += 2)
                    Row(
                      spacing: 12,
                      children: [
                        for (final m in modelos.skip(i).take(2))
                          Expanded(
                            child: Toque(
                              aoTocar: () => nova(m),
                              rotulo: '${m.nome}, ${m.apoio}',
                              child: quadro(
                                altura:
                                    62 +
                                    MediaQuery.textScalerOf(context).scale(50),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    IconeDuotone(m.icone),
                                    const Spacer(),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        m.nome,
                                        style: Textos.itemTitulo.copyWith(
                                          color: c.textPrimary,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      m.apoio,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Textos.apoioTexto.copyWith(
                                        color: c.textSecondary,
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
