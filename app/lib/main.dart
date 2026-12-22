import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'dados/repositorio.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await Fotos.prepara();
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
