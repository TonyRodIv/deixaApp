import '../base/icones/duotone.g.dart';
import 'banco.dart';

/// O app por onde a reunião acontece. O ícone vem do próprio celular.
typedef AppDaChamada = ({String nome, List<String> pacotes});

/// Site, nome escrito à mão no campo de local e pacotes no Android. Pacote novo
/// aqui também entra em `queries`, no AndroidManifest.
final _apps = <(RegExp, RegExp, AppDaChamada)>[
  (
    RegExp(r'(^|\.)meet\.google\.com$'),
    RegExp(r'\bgoogle ?meet\b|^meet$'),
    (
      nome: 'Google Meet',
      pacotes: [
        'com.google.android.apps.tachyon',
        'com.google.android.apps.meetings',
      ],
    ),
  ),
  (
    RegExp(r'(^|\.)teams\.(microsoft|live)\.com$'),
    RegExp(r'\b(microsoft|ms) ?teams\b|^teams$'),
    (nome: 'Microsoft Teams', pacotes: ['com.microsoft.teams']),
  ),
  (
    RegExp(r'(^|\.)zoom\.(us|com)$'),
    RegExp(r'\bzoom\b'),
    (nome: 'Zoom', pacotes: ['us.zoom.videomeetings']),
  ),
  (
    RegExp(r'(^|\.)discord(app)?\.(com|gg)$'),
    RegExp(r'\bdiscord\b'),
    (nome: 'Discord', pacotes: ['com.discord']),
  ),
  (
    RegExp(r'(^|\.)(whatsapp\.com|wa\.me)$'),
    RegExp(r'\bwhats ?app\b'),
    (nome: 'WhatsApp', pacotes: ['com.whatsapp', 'com.whatsapp.w4b']),
  ),
  (
    RegExp(r'(^|\.)webex\.com$'),
    RegExp(r'\bwebex\b'),
    (nome: 'Webex', pacotes: ['com.cisco.webex.meetings']),
  ),
  (
    RegExp(r'(^|\.)slack\.com$'),
    RegExp(r'\bslack\b'),
    (nome: 'Slack', pacotes: ['com.Slack']),
  ),
  (
    RegExp(r'(^|\.)(t|telegram)\.me$'),
    RegExp(r'\btelegram\b'),
    (nome: 'Telegram', pacotes: ['org.telegram.messenger']),
  ),
  (
    RegExp(r'(^|\.)(youtube\.com|youtu\.be)$'),
    RegExp(r'\byoutube\b'),
    (nome: 'YouTube', pacotes: ['com.google.android.youtube']),
  ),
];

/// O que o link de um compromisso abre. Só sala de reunião é "entrar".
enum TipoDeLink {
  reuniao('Entrar agora', 'Online'),
  formulario('Abrir formulário', 'Formulário'),
  link('Abrir link', 'Link');

  const TipoDeLink(this.acao, this.apoio);
  final String acao, apoio;
}

final _salas = RegExp(
  r'(^|\.)(meet\.google\.com|teams\.(microsoft|live)\.com|zoom\.(us|com)'
  r'|discord(app)?\.(com|gg)|webex\.com|slack\.com|call\.whatsapp\.com'
  r'|meet\.jit\.si|whereby\.com)$',
);
final _formularios = RegExp(
  r'^forms?\.|(^|\.)(typeform\.com|jotform\.com|tally\.so|surveymonkey\.com)$',
);

Uri? _endereco(String link) =>
    Uri.tryParse(link.contains('://') ? link : 'https://$link');

TipoDeLink tipoDoLink(String link) {
  final u = _endereco(link);
  final site = u?.host.toLowerCase() ?? '';
  if (_salas.hasMatch(site)) return TipoDeLink.reuniao;
  return _formularios.hasMatch(site) ||
          site == 'docs.google.com' && u!.path.startsWith('/forms')
      ? TipoDeLink.formulario
      : TipoDeLink.link;
}

/// Pelo link primeiro. Sem link, pelo que a pessoa escreveu no local.
AppDaChamada? appDaChamada(String link, String local) {
  final site = _endereco(link)?.host.toLowerCase() ?? '';
  if (site.isNotEmpty) {
    for (final (s, _, app) in _apps) {
      if (s.hasMatch(site)) return app;
    }
    final nome = switch (site) {
      'forms.gle' || 'docs.google.com'
          when tipoDoLink(link) == TipoDeLink.formulario =>
        'Google Forms',
      'forms.office.com' ||
      'forms.microsoft.com' ||
      'forms.cloud.microsoft' => 'Microsoft Forms',
      _ => site.replaceFirst('www.', ''),
    };
    return (nome: nome, pacotes: const []);
  }
  return appEscrito(local);
}

/// "Discord", "Reunião do Microsoft Teams". Um endereço de verdade tem número,
/// e aí o nome do app é só parte dele.
AppDaChamada? appEscrito(String local) {
  final l = local.toLowerCase().trim();
  if (l.isEmpty || l.contains(RegExp(r'\d'))) return null;
  for (final (_, n, app) in _apps) {
    if (n.hasMatch(l)) return app;
  }
  return null;
}

/// O app escrito no local de um lembrete. Com ponto no mapa, é um lugar.
AppDaChamada? appDoLembrete(Lembrete l) =>
    l.lat == null ? appEscrito(l.local) : null;

/// Lugar tem alfinete. App não tem onde chegar.
Duotone iconeDoLocal(AppDaChamada? app) =>
    app == null ? Duotone.local : Duotone.computador;
