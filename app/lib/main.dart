import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'base/pecas/desfoque.dart';
import 'dados/repositorio.dart';
import 'funcoes/casa/abertura.dart';
import 'funcoes/widgets/escolha.dart';

Future<void> _prepara() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await Fotos.prepara();
}

/// Quem chama é o Android, na `ConfiguraWidget.kt`.
@pragma('vm:entry-point')
Future<void> configuraWidget() async {
  await _prepara();
  runApp(const ProviderScope(child: DeixaApp(primeira: EscolhaDoWidget())));
}

Future<void> main() async {
  await _prepara();
  await Future.wait([Abertura.prepara(), Desfoque.prepara()]);
  // As fontes são OFL: a licença precisa ir junto com o app.
  LicenseRegistry.addLicense(() async* {
    for (final fonte in ['GoogleSansFlex', 'GoogleSansCode']) {
      yield LicenseEntryWithLineBreaks([
        fonte,
      ], await rootBundle.loadString('assets/fontes/OFL-$fonte.txt'));
    }
  });
  runApp(const ProviderScope(child: DeixaApp()));
}
