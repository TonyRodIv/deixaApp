import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'banco.dart';
import 'drive.dart';
import 'repositorio.dart' show repoProvider;

/// Um arquivo lá na nuvem. [mudouEm] é o que diz quem é mais novo.
typedef ArquivoNaNuvem = ({String nome, DateTime mudouEm});

/// O encaixe do Google Drive. O app conversa só com isto: quando o Drive
/// entrar, vira uma classe nova aqui e nenhuma tela muda.
///
/// Falta decidir o que fazer quando a mesma nota muda em dois aparelhos. Por
/// isso ainda não existe quem mande e quem busque sozinho.
abstract interface class Nuvem {
  bool get conectada;
  Future<List<ArquivoNaNuvem>> lista();
  Future<Uint8List> baixa(String nome);
  Future<void> envia(String nome, Uint8List bytes);
  Future<void> apaga(String nome);

  /// Só o que o Deixa guardou. O que está no aparelho não muda.
  Future<void> apagaTudo();
}

/// Sem conta: tudo fica só no aparelho.
class SemNuvem implements Nuvem {
  const SemNuvem();
  @override
  bool get conectada => false;
  @override
  Future<List<ArquivoNaNuvem>> lista() async => const [];
  @override
  Future<Uint8List> baixa(String nome) =>
      throw StateError('Sem conta conectada');
  @override
  Future<void> envia(String nome, Uint8List bytes) async {}
  @override
  Future<void> apaga(String nome) async {}
  @override
  Future<void> apagaTudo() async {}
}

/// Com conta do Google conectada, o Drive; sem conta, só o aparelho.
/// Quem entra/sai invalida este provider (ver perfil/conta.dart).
final nuvemProvider = Provider<Nuvem>((ref) {
  if (!Drive.conectado) return const SemNuvem();
  final n = DriveNuvem();
  ref.onDispose(n.fecha);
  return n;
});

/// Nos ajustes, o e-mail da conta conectada. Só ele: o acesso fica com o Google.
const contaGuardada = 'google';

/// Na abertura: lembra da conta, sem tela e sem internet.
Future<void> voltaConta(ProviderContainer c) async {
  final repo = c.read(repoProvider);
  // No exemplo, a conta continua sendo a de verdade.
  final b = repo.real ?? repo.b;
  final a = await (b.select(
    b.ajustes,
  )..where((t) => t.chave.equals(contaGuardada))).getSingleOrNull();
  if (a == null || a.valor.isEmpty) return;
  Drive.volta(a.valor);
  c.invalidate(nuvemProvider);
}

/// Vai um JSON pequeno por nota e por lembrete. O arquivo do banco nunca sobe,
/// e as fotos vão separadas, em `fotos/`.
abstract final class Pacote {
  static String daNota(String id) => 'notas/$id.json';
  static String doLembrete(String id) => 'lembretes/$id.json';
  static String daFoto(String nome) => 'fotos/$nome';

  static Uint8List nota(Nota n) => _fecha(n.toJson());
  static Uint8List lembrete(Lembrete l) => _fecha(l.toJson());

  static Nota abreNota(Uint8List b) => Nota.fromJson(_abre(b));
  static Lembrete abreLembrete(Uint8List b) =>
      Lembrete.fromJson({...lembreteDeAntes, ..._abre(b)});

  static const _versao = 1;
  static Uint8List _fecha(Map<String, dynamic> m) =>
      utf8.encode(jsonEncode({'versao': _versao, 'dados': m}));

  static Map<String, dynamic> _abre(Uint8List b) {
    final m = jsonDecode(utf8.decode(b)) as Map<String, dynamic>;
    // De um app mais novo: melhor não mexer do que perder o que ele guardou.
    if ((m['versao'] as int) > _versao) {
      throw const FormatException('Feito em uma versão mais nova do Deixa');
    }
    return m['dados'] as Map<String, dynamic>;
  }
}
