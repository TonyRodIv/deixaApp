import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../base/frase/datas.dart';
import '../../base/pecas/aviso.dart';
import '../../base/pecas/botoes.dart';
import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../dados/repositorio.dart';
import 'campos.dart';
import 'rascunho.dart';

/// Troca a hora sem escrever tudo de novo. Serve pra adiar e pra remarcar.
Future<void> abreRemarcar(BuildContext context, ItemAgenda i) =>
    abre(context, Chegada.painelBaixo, (_) => _Remarcar(i));

class _Remarcar extends ConsumerStatefulWidget {
  const _Remarcar(this.item);
  final ItemAgenda item;

  @override
  ConsumerState<_Remarcar> createState() => _RemarcarState();
}

class _RemarcarState extends ConsumerState<_Remarcar> {
  bool _escolhendo = false;
  late final _r = Rascunho(original: widget.item.lembrete);

  Future<void> _vai(DateTime novo) async {
    final repo = ref.read(repoProvider);
    final l = widget.item.lembrete!;
    final de = widget.item.quando;
    final x = await repo.remarca(l, de, novo);
    if (!mounted) return;
    final agora = DateTime.now();
    final fora = Navigator.of(context).overlay!.context;
    Navigator.pop(context);
    Aviso.mostra(
      fora,
      'Ficou pra ${diaFalado(novo, agora)}, ${horaDe(novo)}',
      botao: 'Desfazer',
      aoTocar: () async {
        if (x.id != l.id) {
          await repo.excluiLembrete(x.id);
          await repo.desfaz(l, de);
        } else {
          await repo.salvaLembrete(l);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final agora = DateTime.now();
    final passou = widget.item.quando.isBefore(agora);
    final de = passou ? agora : widget.item.quando;
    DateTime as(int dias, int h) =>
        DateTime(agora.year, agora.month, agora.day + dias, h);
    final hora = widget.item.quando;
    final seg = (8 - diaDaSemana(agora)) % 7 == 0
        ? 7
        : (8 - diaDaSemana(agora)) % 7;
    final opcoes = [
      (
        passou ? 'Daqui a 10 min' : 'Mais 10 min',
        de.add(const Duration(minutes: 10)),
      ),
      (
        passou ? 'Daqui a 1 hora' : 'Mais 1 hora',
        de.add(const Duration(hours: 1)),
      ),
      if (agora.hour < 18) ('Hoje à noite', as(0, 20)),
      (
        'Amanhã',
        DateTime(
          agora.year,
          agora.month,
          agora.day + 1,
          hora.hour,
          hora.minute,
        ),
      ),
      if (seg > 1)
        (
          'Segunda',
          DateTime(
            agora.year,
            agora.month,
            agora.day + seg,
            hora.hour,
            hora.minute,
          ),
        ),
    ];
    return PainelBaixo(
      rola: true,

      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              passou ? 'Remarcar' : 'Adiar',
              style: Textos.tituloPainel.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: 2),
            Text(
              widget.item.titulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Textos.apoioTexto.copyWith(
                color: c.textSecondary,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 16),
            if (!_escolhendo)
              GrupoLinhas([
                for (final (nome, d) in opcoes)
                  (f) => LinhaAjuste(
                    forma: f,
                    icone: LucideIcons.clock,
                    titulo: nome,
                    valor: entreDias(agora, d) == 0
                        ? horaDe(d)
                        : '${diaCurto(d)}, ${horaDe(d)}',
                    seta: false,
                    aoTocar: () => _vai(d),
                  ),
                (f) => LinhaAjuste(
                  forma: f,
                  icone: LucideIcons.calendar,
                  titulo: 'Escolher dia e hora',
                  aoTocar: () => setState(() {
                    _escolhendo = true;
                    if (passou) _r.dia = agora;
                  }),
                ),
              ])
            else ...[
              ConteudoCampo(
                campo: Campo.dia,
                r: _r,
                aoMudar: ({bool fecha = false}) => setState(() {}),
              ),
              const SizedBox(height: 12),
              ConteudoCampo(
                campo: Campo.hora,
                r: _r,
                aoMudar: ({bool fecha = false}) => setState(() {}),
              ),
              const SizedBox(height: 16),
              BotaoLargo(
                '${passou ? 'Remarcar' : 'Adiar'} pra ${diaFalado(_r.dia, agora)}, ${horaTexto(_r.hora)}',
                aoTocar: _r.quando.isAfter(agora)
                    ? () => _vai(_r.quando)
                    : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
