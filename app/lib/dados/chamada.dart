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

/// Pelo link primeiro. Sem link, pelo que a pessoa escreveu no local.
AppDaChamada? appDaChamada(String link, String local) {
  final site =
      Uri.tryParse(
        link.contains('://') ? link : 'https://$link',
      )?.host.toLowerCase() ??
      '';
  if (site.isNotEmpty) {
    for (final (s, _, app) in _apps) {
      if (s.hasMatch(site)) return app;
    }
    return (nome: site.replaceFirst('www.', ''), pacotes: const []);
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
