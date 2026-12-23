import 'package:flutter/material.dart' show Theme;
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../base/cantos/cantos.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/pecas/escolhas.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/noir.dart';
import '../../base/pecas/painel.dart';
import '../../base/tema/tema.dart';
import '../inicio/barra.dart';
import '../lembretes/campos.dart';
import '../lembretes/tocando.dart';
import '../notas/tema_nota.dart';

void _nada() {}

/// O fundo das prévias. Nada aqui responde ao toque: quem leva é o atalho.
class _Palco extends StatelessWidget {
  const _Palco({required this.child, this.noir = false});
  final Widget child;
  final bool noir;

  @override
  Widget build(BuildContext context) {
    final dentro = SizedBox(
      width: double.infinity,
      child: Padding(padding: const EdgeInsets.all(20), child: child),
    );
    return ExcludeSemantics(
      child: IgnorePointer(
        child: ExcludeFocus(
          child: ColoredBox(
            color: noir
                ? context.cores.surfaceNoir
                : context.cores.surfaceContainer,
            child: dentro,
          ),
        ),
      ),
    );
  }
}

/// Um cartão com a cor da folha, em cima do palco.
class _Cartao extends StatelessWidget {
  const _Cartao({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: ShapeDecoration(
      color: context.cores.surfaceCard,
      shape: Cantos.todos(Raios.xl),
    ),
    child: child,
  );
}

/// O mapa fotografado do próprio app: a prévia abre sem internet e não pede
/// nada a ninguém. Refeito por `tool/mapa_previa_test.dart`.
class _Mapa extends StatelessWidget {
  const _Mapa();

  @override
  Widget build(BuildContext context) {
    final claro = context.cores.surfaceCard.computeLuminance() > .5;
    return ClipPath(
      clipper: ShapeBorderClipper(shape: Cantos.todos(Raios.xl)),
      child: Image.asset(
        'assets/fotos/mapa${claro ? '' : '-escuro'}.webp',
        height: 136,
        width: double.infinity,
        fit: BoxFit.cover,
        // O crédito do mapa fica à direita e não pode ser cortado.
        alignment: Alignment.bottomRight,
      ),
    );
  }
}

class PreviaMapa extends StatelessWidget {
  const PreviaMapa({super.key});

  @override
  Widget build(BuildContext context) => _Palco(
    child: _Cartao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Mapa(),
          const SizedBox(height: 12),
          Text(
            'Mercado do bairro',
            style: Textos.itemTitulo.copyWith(color: context.cores.textPrimary),
          ),
          Text(
            'Avisa quando você chegar',
            style: Textos.apoioTexto.copyWith(
              color: context.cores.textSecondary,
            ),
          ),
        ],
      ),
    ),
  );
}

class PreviaAvisoDoLocal extends StatelessWidget {
  const PreviaAvisoDoLocal({super.key});

  @override
  Widget build(BuildContext context) => const _Palco(
    child: _Cartao(
      child: Column(
        children: [
          _Mapa(),
          SizedBox(height: 10),
          EscolheAvisoDoLocal('sair', aoEscolher: _escolhe),
        ],
      ),
    ),
  );

  static void _escolhe(String _) {}
}

/// A tela de verdade, do tamanho de um celular, encolhida.
class PreviaTocando extends StatelessWidget {
  const PreviaTocando({super.key});
  static const _tela = Size(390, 780);

  @override
  Widget build(BuildContext context) => _Palco(
    child: Center(
      child: SizedBox(
        width: 190,
        height: 380,
        child: FittedBox(
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              size: _tela,
              padding: EdgeInsets.zero,
              viewPadding: const EdgeInsets.only(top: 24),
              textScaler: TextScaler.noScaling,
            ),
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: Cantos.todos(48)),
              child: SizedBox.fromSize(
                size: _tela,
                child: const DesenhoTocando(
                  titulo: 'Ligar pra Ana',
                  hora: '09:00',
                  aoConcluir: _nada,
                  aoAdiar: _nada,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class PreviaAvisoAntes extends StatelessWidget {
  const PreviaAvisoAntes({super.key});

  @override
  Widget build(BuildContext context) => const _Palco(
    child: _Cartao(child: EscolheAvisoAntes(30, aoEscolher: _escolhe)),
  );

  static void _escolhe(int _) {}
}

class PreviaHora extends StatelessWidget {
  const PreviaHora({super.key});

  @override
  Widget build(BuildContext context) => const _Palco(
    child: _Cartao(
      child: EscolheHora(hora: 1117, aoMudar: _muda, atalhos: false),
    ),
  );

  static void _muda(int _) {}
}

class PreviaNomeLongo extends StatelessWidget {
  const PreviaNomeLongo({super.key});

  @override
  Widget build(BuildContext context) => const _Palco(
    noir: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinhaFrase([
          TextoFrase('Próximo em'),
          PilulaNoir(
            'Assistência técnica do centro',
            icone: Duotone.local,
            fundo: Paleta.teal200,
            frente: Paleta.teal900,
          ),
        ]),
        SizedBox(height: 6),
        LinhaFrase([TextoFrase('É às'), PilulaHora('14:00')]),
      ],
    ),
  );
}

class PreviaContagem extends StatelessWidget {
  const PreviaContagem({super.key});

  @override
  Widget build(BuildContext context) => const _Palco(
    noir: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinhaFrase([
          TextoFrase('Hoje são'),
          PilulaNoir('7 lembretes', icone: Duotone.lembrete),
        ]),
        SizedBox(height: 6),
        LinhaFrase([
          TextoFrase('Você tem'),
          PilulaNoir(
            '2 atrasados',
            icone: Duotone.lembrete,
            fundo: Paleta.red200,
            frente: Paleta.red900,
          ),
        ]),
      ],
    ),
  );
}

class PreviaConfiguracoes extends StatelessWidget {
  const PreviaConfiguracoes({super.key});

  @override
  Widget build(BuildContext context) => _Palco(
    child: _Cartao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Configurações',
            style: Textos.tituloPainel.copyWith(
              color: context.cores.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          GrupoLinhas([
            (f) => LinhaAjuste(
              forma: f,
              icone: LucideIcons.bell,
              titulo: 'Avisos',
              fim: const Interruptor(
                ligado: true,
                rotulo: 'Avisos',
                aoMudar: _liga,
              ),
            ),
            (f) => LinhaAjuste(
              forma: f,
              icone: LucideIcons.tag,
              titulo: 'Categorias',
              aoTocar: _nada,
            ),
          ]),
        ],
      ),
    ),
  );

  static void _liga(bool _) {}
}

class PreviaImportou extends StatelessWidget {
  const PreviaImportou({super.key});

  @override
  Widget build(BuildContext context) => const _Palco(
    child: _Cartao(
      child: DesenhoPronto(
        'Tudo importado',
        'Mais 12 notas e 3 lembretes no app.',
        'Ver as notas',
        aoFechar: _nada,
      ),
    ),
  );
}

class PreviaChecklist extends StatelessWidget {
  const PreviaChecklist({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return _Palco(
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: Cantos.todos(Raios.xl)),
        child: ColoredBox(
          color: c.surfaceCard,
          child: CustomPaint(
            painter: PintaPapel(
              FundoDaNota.linhas,
              c.borderSubtle,
              passo: passoDoPapel,
              inicio: const Offset(0, passoDoPapel),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  for (final (t, feito) in [
                    ('Pão', true),
                    ('Leite', false),
                    ('Café', false),
                    ('Banana', false),
                  ])
                    SizedBox(
                      height: passoDoPapel,
                      child: Row(
                        children: [
                          CaixaCheck(feito: feito, aoTocar: null, solta: true),
                          const SizedBox(width: 12),
                          Text(
                            t,
                            style: Textos.itemTitulo.copyWith(
                              color: feito ? c.textSecondary : c.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Texto e checklist na mesma folha, com a grade igual do começo ao fim.
class PreviaPapel extends StatelessWidget {
  const PreviaPapel({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    Widget linha(String t, {bool? feito}) => SizedBox(
      height: passoDoPapel,
      child: Row(
        children: [
          if (feito != null) ...[
            CaixaCheck(feito: feito, aoTocar: null, solta: true),
            const SizedBox(width: 12),
          ],
          Text(t, style: Textos.corpoNota.copyWith(color: c.textPrimary)),
        ],
      ),
    );
    return _Palco(
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: Cantos.todos(Raios.xl)),
        child: ColoredBox(
          color: c.surfaceCard,
          child: CustomPaint(
            painter: PintaPapel(
              FundoDaNota.quadriculado,
              c.borderSubtle,
              inicio: const Offset(16, passoDoPapel * 6 / 7),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, passoDoPapel / 2),
              child: Column(
                children: [
                  linha('Mala da viagem'),
                  linha('Carregador', feito: true),
                  linha('Documentos', feito: false),
                  linha('Sair às 8h'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// O topo quase preto, com o painel logo embaixo. Sempre no noturno.
class PreviaTopo extends StatelessWidget {
  const PreviaTopo({super.key});

  @override
  Widget build(BuildContext context) => Theme(
    data: temaNoturno,
    child: Builder(
      builder: (context) {
        final c = context.cores;
        return ColoredBox(
          color: c.surfaceNoir,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                child: Text(
                  'Boa noite, Ana',
                  style: Textos.tituloPainel.copyWith(color: c.textPrimary),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: ShapeDecoration(
                  color: c.surfaceCard,
                  shape: Cantos.painel,
                ),
                child: Text(
                  'Agenda de hoje',
                  style: Textos.itemTitulo.copyWith(color: c.textPrimary),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

class PreviaBarra extends StatelessWidget {
  const PreviaBarra({super.key});

  @override
  Widget build(BuildContext context) =>
      const _Palco(child: _Cartao(child: BarraDesenho(emCasa: true)));
}
