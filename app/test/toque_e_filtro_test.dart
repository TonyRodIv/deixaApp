import 'package:deixa_app/dados/banco.dart';
import 'package:deixa_app/dados/repositorio.dart';
import 'package:deixa_app/funcoes/inicio/estado.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final agora = DateTime(2026, 12, 22, 12);
  ItemAgenda item(String id, int hora, {bool feito = false, int min = 0}) =>
      ItemAgenda(
        lembrete: Lembrete(
          id: id,
          titulo: id,
          dia: '2026-12-22',
          hora: hora * 60 + min,
          avisar: 0,
          repetir: '',
          local: '',
          avisaLocal: 'chegar',
          anotacao: '',
          modoAviso: '',
          icone: '',
          fotos: '',
          mudouEm: agora,
        ),
        quando: DateTime(2026, 12, 22, hora, min),
        feito: feito,
      );

  test('o filtro mostra o mesmo que o cabeçalho conta', () {
    final cedo = item('cedo', 9), jaJa = item('jaJa', 12, min: 30);
    final hoje = [
      cedo,
      jaJa,
      item('feito', 15, feito: true),
      item('tarde', 18),
    ];
    List<String> ids(Foco f) => [
      for (final i in itensDoFoco(
        f,
        agora: agora,
        hoje: hoje,
        atrasados: [cedo],
      ))
        i.titulo,
    ];
    expect(ids(Foco.nenhum), hasLength(4));
    expect(ids(Foco.hoje), ['jaJa', 'tarde']);
    expect(ids(Foco.jaJa), ['jaJa']);
    expect(ids(Foco.atrasados), ['cedo']);
  });

  test('sair da agenda desfaz o filtro', () {
    final e = EstadoCasa(dia: agora, foco: Foco.atrasados);
    expect(e.com(foco: Foco.hoje).foco, Foco.hoje);
    expect(e.com(aba: Aba.perfil).foco, Foco.nenhum);
    expect(e.com(notas: true).foco, Foco.nenhum);
  });

  test('ajuste feito no exemplo continua depois de fechar o app', () async {
    final b = Banco(NativeDatabase.memory());
    final c = ProviderContainer(
      overrides: [bancoRealProvider.overrideWithValue(b)],
    );
    addTearDown(() async {
      c.dispose();
      await b.close();
    });
    await ligaExemplo(c);
    await c.read(repoProvider).ajusta({'tema': 'escuro', 'telaCheia': 'sim'});
    final real = {
      for (final a in await b.select(b.ajustes).get()) a.chave: a.valor,
    };
    expect(real['tema'], 'escuro');
    expect(real['telaCheia'], 'sim');
    // O conteúdo inventado nunca vai pro banco de verdade.
    expect(await b.select(b.notas).get(), isEmpty);
    expect(await b.select(b.lembretes).get(), isEmpty);
  });
}
