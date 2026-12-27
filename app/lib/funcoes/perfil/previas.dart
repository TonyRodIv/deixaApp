import 'package:flutter/material.dart' show Theme;
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../base/cantos/cantos.dart';
import '../../base/icones/categorias_icone.dart';
import '../../base/icones/icone_duotone.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/escolhas.dart';
import '../../base/pecas/forma_viva.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/rolagem_suave.dart';
import '../../base/pecas/toque.dart';
import '../../base/pecas/transicoes.dart';
import '../../base/pecas/noir.dart';
import '../../base/tema/tema.dart';
import '../lembretes/campos.dart';
import '../lembretes/texto_com_links.dart';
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

/// O topo quase preto, com o painel logo embaixo.
class PreviaTopo extends StatelessWidget {
  const PreviaTopo({super.key, this.claro = false});
  final bool claro;

  @override
  Widget build(BuildContext context) => Theme(
    data: claro ? temaClaro : temaNoturno,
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
                  claro ? 'Boa tarde, Ana' : 'Boa noite, Ana',
                  style: Textos.tituloPainel.copyWith(color: Paleta.neutral0),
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

class PreviaModo extends StatelessWidget {
  const PreviaModo({super.key});

  @override
  Widget build(BuildContext context) => const _Palco(
    child: _Cartao(child: EscolheModo(true, aoEscolher: _escolhe)),
  );

  static void _escolhe(bool _) {}
}

class PreviaAnotacao extends StatelessWidget {
  const PreviaAnotacao({super.key});

  @override
  Widget build(BuildContext context) => const _Palco(
    child: _Cartao(
      child: QuadroDeTexto(
        'Anotação',
        child: TextoComLinks(
          'Levar os exames.\nResultados em www.laboratorio.com.br',
        ),
      ),
    ),
  );
}

class PreviaEscolheLocal extends StatelessWidget {
  const PreviaEscolheLocal({super.key});

  @override
  Widget build(BuildContext context) => _Palco(
    child: _Cartao(
      child: Column(
        children: [
          LinhaDupla(
            const Quatro.todos(Raios.lg),
            const [
              (LucideIcons.locate_fixed, 'Local atual', _nada),
              (LucideIcons.map, 'No mapa', _nada),
            ],
            fundo: context.cores.surfaceContainerHigh,
          ),
          const SizedBox(height: 10),
          const _Mapa(),
        ],
      ),
    ),
  );
}

class PreviaEvento extends StatelessWidget {
  const PreviaEvento({super.key});

  @override
  Widget build(BuildContext context) => const _Palco(
    child: _Cartao(
      child: GradeDados([
        LinhaDado(
          icone: Duotone.horainicio,
          titulo: '08:30',
          apoio: 'Início',
          grande: true,
        ),
        LinhaDado(
          icone: Duotone.horafim,
          titulo: '09:00',
          apoio: 'Término',
          grande: true,
        ),
        LinhaDado(icone: Duotone.pessoal, titulo: 'Ana', apoio: 'Anfitrião'),
        LinhaDado(
          icone: Duotone.computador,
          titulo: 'Discord',
          apoio: 'Online',
        ),
      ]),
    ),
  );
}

class PreviaConta extends StatelessWidget {
  const PreviaConta({super.key});

  @override
  Widget build(BuildContext context) => const _Palco(
    child: _Cartao(
      child: LinhaDado(
        icone: Duotone.nuvem,
        titulo: 'Conta do Google',
        apoio: 'ana@exemplo.com',
        grande: true,
      ),
    ),
  );
}

/// Abre e fecha no toque, com a mesma peça do app.
class PreviaAnimacao extends StatefulWidget {
  const PreviaAnimacao({super.key});

  @override
  State<PreviaAnimacao> createState() => _PreviaAnimacaoState();
}

class _PreviaAnimacaoState extends State<PreviaAnimacao> {
  bool _aberto = true;

  @override
  Widget build(BuildContext context) => _Palco(
    child: _Cartao(
      child: Toque(
        aoTocar: () => setState(() => _aberto = !_aberto),
        rotulo: _aberto ? 'Fechar' : 'Abrir',
        encolhe: false,
        child: Column(
          children: [
            const LinhaDado(
              icone: Duotone.lembrete,
              titulo: 'Avisar antes',
              apoio: 'Toque pra abrir e fechar',
            ),
            Aparece(
              se: _aberto,
              vao: 14,
              child: const LinhaDado(
                icone: Duotone.aviso,
                titulo: '10 min antes',
                apoio: 'E também na hora',
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class PreviaNotaSimples extends StatefulWidget {
  const PreviaNotaSimples({super.key});

  @override
  State<PreviaNotaSimples> createState() => _PreviaNotaSimplesState();
}

class _PreviaNotaSimplesState extends State<PreviaNotaSimples> {
  final _titulo = TextEditingController(text: 'Perguntas pro médico');

  @override
  void dispose() {
    _titulo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Palco(
    child: _Cartao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          CampoDaDobra(controle: _titulo, dica: 'Título da nota'),
          const BotaoLargo('Criar e conectar', aoTocar: _nada),
        ],
      ),
    ),
  );
}

class PreviaIcones extends StatelessWidget {
  const PreviaIcones({super.key});

  @override
  Widget build(BuildContext context) => _Palco(
    child: _Cartao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, g) in const [
            CategoriaDeIcone.casa,
            CategoriaDeIcone.saude,
          ].indexed) ...[
            if (i > 0) const SizedBox(height: 16),
            Text(
              g.nome,
              style: Textos.apoioTexto.copyWith(
                color: context.cores.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final d in g.icones.take(4)) QuadroIcone(d)],
            ),
          ],
        ],
      ),
    ),
  );
}

class PreviaVersaoNova extends StatelessWidget {
  const PreviaVersaoNova({super.key});

  @override
  Widget build(BuildContext context) => const _Palco(
    child: _Cartao(
      child: LinhaDado(
        icone: Duotone.lembrete,
        titulo: 'Deixa 2.1.0 está disponível',
        apoio: 'Toque pra atualizar.',
      ),
    ),
  );
}

class PreviaDrive extends StatelessWidget {
  const PreviaDrive({super.key});

  @override
  Widget build(BuildContext context) => const _Palco(
    child: _Cartao(
      child: LinhaDado(
        icone: Duotone.nuvem,
        titulo: 'Tudo sincronizado',
        apoio: 'Hoje às 09:00',
        grande: true,
      ),
    ),
  );
}

class PreviaVersoes extends StatelessWidget {
  const PreviaVersoes({super.key});

  @override
  Widget build(BuildContext context) => const _Palco(
    child: _Cartao(
      child: Column(
        spacing: 14,
        children: [
          LinhaDado(
            icone: Duotone.nuvem,
            titulo: 'Do outro aparelho',
            apoio: 'Hoje às 09:30',
          ),
          LinhaDado(
            icone: Duotone.nota,
            titulo: 'Deste celular',
            apoio: 'Hoje às 09:00',
          ),
        ],
      ),
    ),
  );
}

class PreviaSemSincronizar extends StatelessWidget {
  const PreviaSemSincronizar({super.key});

  @override
  Widget build(BuildContext context) => const _Palco(
    noir: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinhaFrase([TextoFrase('Sem sincronizar'), PilulaHora('Há 14 h')]),
        SizedBox(height: 6),
        LinhaFrase([
          TextoFrase('Tudo salvo'),
          PilulaNoir(
            'No celular',
            icone: Duotone.feito,
            fundo: Paleta.green200,
            frente: Paleta.green900,
          ),
        ]),
      ],
    ),
  );
}

class PreviaCuriosidade extends StatelessWidget {
  const PreviaCuriosidade({super.key});

  @override
  Widget build(BuildContext context) => const _Palco(
    child: _Cartao(
      child: Column(
        spacing: 14,
        children: [
          LinhaDado(
            icone: Duotone.natal,
            titulo: 'Natal',
            apoio: 'Feriado nacional',
          ),
          LinhaDado(
            icone: Duotone.ideias,
            titulo: 'Você sabia?',
            apoio: 'O primeiro presépio é de 1223',
          ),
        ],
      ),
    ),
  );
}

class PreviaAtalhos extends StatelessWidget {
  const PreviaAtalhos({super.key});

  @override
  Widget build(BuildContext context) => _Palco(
    child: _Cartao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Wrap(
            spacing: 6,
            children: [
              for (final g in const [
                CategoriaDeIcone.casa,
                CategoriaDeIcone.saude,
                CategoriaDeIcone.compras,
              ])
                Etiqueta(
                  g.curto,
                  ativo: g == CategoriaDeIcone.casa,
                  aoTocar: _nada,
                ),
            ],
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final d in CategoriaDeIcone.casa.icones.take(4))
                QuadroIcone(d),
            ],
          ),
        ],
      ),
    ),
  );
}

class PreviaFimSuave extends StatelessWidget {
  const PreviaFimSuave({super.key});

  @override
  Widget build(BuildContext context) => const _Palco(
    child: _Cartao(
      child: Stack(
        children: [
          Column(
            spacing: 14,
            children: [
              LinhaDado(
                icone: Duotone.planta,
                titulo: 'Regar as plantas',
                apoio: 'Hoje às 09:00',
              ),
              LinhaDado(
                icone: Duotone.pet,
                titulo: 'Vacina dos gatos',
                apoio: 'Hoje às 15:00',
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: FaixaSuave.subida,
            child: FaixaSuave(emCima: false, forca: 1),
          ),
        ],
      ),
    ),
  );
}
