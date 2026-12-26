import 'dart:convert';
import 'dart:typed_data';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import 'nuvem.dart';

/// Integração com o Google Drive, na pasta privada do app (`appDataFolder`).
///
/// O escopo é só `drive.appdata`: o app enxerga apenas os arquivos que ele
/// mesmo guardou, nada mais do Drive da pessoa. É um escopo NÃO sensível,
/// então o app OAuth pode ser publicado para todo mundo sem a verificação
/// pesada do Google (sem lista de testadores). Nunca trocar por `drive` ou
/// `drive.readonly`: são escopos restritos e exigem auditoria anual cara.
/// Passo a passo do cadastro: docs/drive.md.
abstract final class Drive {
  static const escopo = 'https://www.googleapis.com/auth/drive.appdata';

  /// ID do cliente OAuth do tipo "Web" do projeto no Google Cloud.
  /// Preencher depois de criar o projeto (docs/drive.md, passo 2).
  /// Não é segredo: pode ir no código.
  static const clienteWeb = '';

  static bool _iniciado = false;
  static GoogleSignInAccount? _conta;
  static String? _token;

  static bool get conectado => _conta != null;
  static String? get email => _conta?.email;

  static Future<void> _inicia() async {
    if (_iniciado) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: clienteWeb.isEmpty ? null : clienteWeb,
    );
    _iniciado = true;
  }

  /// Abre o seletor de conta do Google e pede a permissão da pasta privada.
  /// Devolve a conta, ou null se a pessoa desistir.
  static Future<GoogleSignInAccount?> entra() async {
    await _inicia();
    try {
      final conta = await GoogleSignIn.instance.authenticate(
        scopeHint: const [escopo],
      );
      final autorizacao = await conta.authorizationClient.authorizeScopes(
        const [escopo],
      );
      _conta = conta;
      _token = autorizacao.accessToken;
      return conta;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  /// Tenta voltar para a conta já autorizada, sem abrir tela nenhuma.
  static Future<bool> volta() async {
    await _inicia();
    final conta = await GoogleSignIn.instance
        .attemptLightweightAuthentication();
    if (conta == null) return false;
    final autorizacao = await conta.authorizationClient.authorizationForScopes(
      const [escopo],
    );
    if (autorizacao == null) return false;
    _conta = conta;
    _token = autorizacao.accessToken;
    return true;
  }

  static Future<void> sai() async {
    await _inicia();
    await GoogleSignIn.instance.signOut();
    _conta = null;
    _token = null;
  }

  static Future<String> token() async {
    if (_token != null) return _token!;
    if (!await volta()) throw StateError('Sem conta do Google conectada');
    return _token!;
  }

  static void _expirou() => _token = null;
}

/// A [Nuvem] de verdade: arquivos na pasta privada do app no Drive.
/// Os nomes seguem o [Pacote] (`notas/<id>.json` etc.); no Drive eles são
/// guardados com o nome inteiro, sem pastas.
class DriveNuvem implements Nuvem {
  DriveNuvem({http.Client? cliente}) : _http = cliente ?? http.Client();

  final http.Client _http;
  final _ids = <String, String>{};

  static const _api = 'https://www.googleapis.com/drive/v3';
  static const _upload = 'https://www.googleapis.com/upload/drive/v3';

  @override
  bool get conectada => Drive.conectado;

  Future<Map<String, String>> get _cabecalho async => {
    'Authorization': 'Bearer ${await Drive.token()}',
  };

  Future<http.Response> _pede(Future<http.Response> Function() faz) async {
    var r = await faz();
    if (r.statusCode == 401) {
      // Token vencido: busca outro e tenta uma vez só.
      Drive._expirou();
      r = await faz();
    }
    if (r.statusCode >= 400) {
      throw StateError('Drive respondeu ${r.statusCode}: ${r.body}');
    }
    return r;
  }

  @override
  Future<List<ArquivoNaNuvem>> lista() async {
    final arquivos = <ArquivoNaNuvem>[];
    String? pagina;
    do {
      final uri = Uri.parse('$_api/files').replace(
        queryParameters: {
          'spaces': 'appDataFolder',
          'fields': 'nextPageToken,files(id,name,modifiedTime)',
          'pageSize': '1000',
          if (pagina != null) 'pageToken': pagina,
        },
      );
      final r = await _pede(
        () async => _http.get(uri, headers: await _cabecalho),
      );
      final corpo = jsonDecode(r.body) as Map<String, dynamic>;
      for (final f in corpo['files'] as List<dynamic>) {
        final arquivo = f as Map<String, dynamic>;
        _ids[arquivo['name'] as String] = arquivo['id'] as String;
        arquivos.add((
          nome: arquivo['name'] as String,
          mudouEm: DateTime.parse(arquivo['modifiedTime'] as String),
        ));
      }
      pagina = corpo['nextPageToken'] as String?;
    } while (pagina != null);
    return arquivos;
  }

  Future<String?> _idDe(String nome) async {
    if (_ids.containsKey(nome)) return _ids[nome];
    await lista();
    return _ids[nome];
  }

  @override
  Future<Uint8List> baixa(String nome) async {
    final id = await _idDe(nome);
    if (id == null) throw StateError('Não achei $nome no Drive');
    final r = await _pede(
      () async => _http.get(
        Uri.parse('$_api/files/$id?alt=media'),
        headers: await _cabecalho,
      ),
    );
    return r.bodyBytes;
  }

  @override
  Future<void> envia(String nome, Uint8List bytes) async {
    final id = await _idDe(nome);
    if (id == null) {
      // Multipart: metadados (nome + pasta privada) e o conteúdo.
      const fronteira = 'deixa-fronteira';
      final corpo = BytesBuilder()
        ..add(
          utf8.encode(
            '--$fronteira\r\n'
            'Content-Type: application/json; charset=UTF-8\r\n\r\n'
            '${jsonEncode({
              'name': nome,
              'parents': ['appDataFolder'],
            })}\r\n'
            '--$fronteira\r\n'
            'Content-Type: application/octet-stream\r\n\r\n',
          ),
        )
        ..add(bytes)
        ..add(utf8.encode('\r\n--$fronteira--'));
      final r = await _pede(
        () async => _http.post(
          Uri.parse('$_upload/files?uploadType=multipart&fields=id'),
          headers: {
            ...await _cabecalho,
            'Content-Type': 'multipart/related; boundary=$fronteira',
          },
          body: corpo.toBytes(),
        ),
      );
      _ids[nome] = (jsonDecode(r.body) as Map<String, dynamic>)['id'] as String;
    } else {
      await _pede(
        () async => _http.patch(
          Uri.parse('$_upload/files/$id?uploadType=media'),
          headers: {
            ...await _cabecalho,
            'Content-Type': 'application/octet-stream',
          },
          body: bytes,
        ),
      );
    }
  }

  @override
  Future<void> apaga(String nome) async {
    final id = await _idDe(nome);
    if (id == null) return;
    await _pede(
      () async =>
          _http.delete(Uri.parse('$_api/files/$id'), headers: await _cabecalho),
    );
    _ids.remove(nome);
  }
}
