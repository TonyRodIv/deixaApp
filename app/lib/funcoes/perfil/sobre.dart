import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../base/pecas/linhas.dart';
import '../../base/pecas/painel.dart';
import '../../base/rota.dart';
import '../../base/tema/tema.dart';
import '../../base/versao.g.dart';
import '../../dados/atualiza.dart';
import '../../dados/exemplo.dart';
import 'atualizar.dart';
import 'conta.dart';
import 'novidades.dart';

Future<void> abreSobre(BuildContext context) =>
    abre(context, Chegada.painelAlto, (_) => const _Sobre());

class IconeDoApp extends StatelessWidget {
  const IconeDoApp({super.key, this.tamanho = 96});
  final double tamanho;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/marca/icone_do_app_claro.svg',
    width: tamanho,
    height: tamanho,
    excludeFromSemantics: true,
  );
}

class _Sobre extends ConsumerWidget {
  const _Sobre();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exemplo = ref.watch(exemploProvider) != null;
    final c = context.cores;
    return PainelAlto(
      titulo: 'Sobre',
      filhos: [
        const SizedBox(height: 28),
        const Center(child: IconeDoApp()),
        const SizedBox(height: 14),
        Text(
          'Deixa',
          textAlign: TextAlign.center,
          style: Textos.destaquePilula.copyWith(color: c.textPrimary),
        ),
        Text(
          'Versão $versao',
          textAlign: TextAlign.center,
          style: Textos.apoioTexto.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: 32),
        GrupoLinhas([
          if (Atualizador.existe) (f) => LinhaAtualizar(f),
          (f) => LinhaAjuste(
            forma: f,
            icone: LucideIcons.sparkles,
            titulo: 'Novidades desta versão',
            aoTocar: () => abreNovidades(context),
          ),
          (f) => LinhaAjuste(
            forma: f,
            icone: LucideIcons.flask_conical,
            titulo: 'Dados de exemplo',
            apoio: exemplo
                ? 'Toque pra voltar pros seus'
                : 'Os seus continuam guardados',
            aoTocar: () => trocaExemplo(context, ref),
          ),
          (f) => LinhaAjuste(
            forma: f,
            icone: LucideIcons.code,
            titulo: 'Licenças de código aberto',
            aoTocar: () => abre<void>(
              context,
              Chegada.painelAlto,
              (_) => const _Licencas(),
            ),
          ),
        ]),
      ],
    );
  }
}

class _Licencas extends StatefulWidget {
  const _Licencas();

  @override
  State<_Licencas> createState() => _LicencasState();
}

class _LicencasState extends State<_Licencas> {
  late final _l = _le();

  static Future<Map<String, List<String>>> _le() async {
    final m = <String, List<String>>{};
    await for (final e in LicenseRegistry.licenses) {
      final t = e.paragraphs.map((p) => p.text).join('\n\n');
      for (final p in e.packages) {
        (m[p] ??= []).add(t);
      }
    }
    return Map.fromEntries(
      m.entries.toList()
        ..sort((a, b) => a.key.toLowerCase().compareTo(b.key.toLowerCase())),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _l,
    builder: (context, s) => PainelAlto(
      titulo: 'Licenças',
      filhos: [
        GrupoLinhas([
          for (final e in (s.data ?? const <String, List<String>>{}).entries)
            (f) => LinhaAjuste(
              forma: f,
              icone: LucideIcons.code,
              titulo: e.key,
              aoTocar: () => abre<void>(
                context,
                Chegada.painelAlto,
                (context) => PainelAlto(
                  titulo: e.key,
                  filhos: [
                    for (final t in e.value)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Text(
                          t,
                          style: Textos.apoioTexto.copyWith(
                            color: context.cores.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ]),
      ],
    ),
  );
}
