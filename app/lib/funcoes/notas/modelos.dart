import 'package:flutter/widgets.dart';

import '../../base/icones/icone_duotone.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/pecas/toque.dart';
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
  final List<(String, TipoBloco)> secoes;

  List<Bloco> blocos() => [
    for (final (titulo, tipo) in secoes) ...[
      Bloco(TipoBloco.subtitulo, texto: titulo),
      Bloco(tipo),
    ],
  ];
}

const modelos = [
  Modelo('Ideia', 'Anote antes que fuja', Duotone.ideias, 'ideias', [
    ('Em uma frase', TipoBloco.texto),
    ('Por que agora', TipoBloco.texto),
    ('Próximo passo', TipoBloco.check),
  ]),
  Modelo('Projeto', 'Briefing e entregas', Duotone.projetos, 'projetos', [
    ('Objetivo', TipoBloco.texto),
    ('Entregas', TipoBloco.check),
    ('Fora do escopo', TipoBloco.texto),
  ]),
  Modelo('Reunião', 'Pauta e próximos passos', Duotone.agenda, 'agenda', [
    ('Quem e quando', TipoBloco.texto),
    ('Pauta', TipoBloco.lista),
    ('Decisão', TipoBloco.citacao),
    ('Quem faz o quê', TipoBloco.check),
  ]),
  Modelo('Feedback', 'O que mudar e por quê', Duotone.feedback, 'feedback', [
    ('Funciona bem', TipoBloco.lista),
    ('Pode melhorar', TipoBloco.lista),
    ('Sugestão', TipoBloco.citacao),
    ('Combinado', TipoBloco.check),
  ]),
  Modelo('Leitura', 'Trechos e resumo', Duotone.leitura, 'leitura', [
    ('Onde parei', TipoBloco.texto),
    ('Trecho que marcou', TipoBloco.citacao),
    ('O que levo daqui', TipoBloco.texto),
  ]),
  Modelo(
    'Referência',
    'Links e inspiração',
    Duotone.referencias,
    'referencias',
    [
      ('De onde veio', TipoBloco.texto),
      ('Por que salvei', TipoBloco.texto),
      ('Onde usar', TipoBloco.lista),
      ('Pra fazer', TipoBloco.check),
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
    void nova([Modelo? m]) => Navigator.of(context).pushReplacement(
      RotaDeixa<void>(Chegada.lado, (_) => TelaNota(modelo: m)),
    );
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
