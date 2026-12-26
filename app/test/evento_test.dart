import 'package:deixa_app/base/ritmo.dart';
import 'package:deixa_app/dados/chamada.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reconhece o app da reunião pelo link e pelo local', () {
    String? n(String link, [String local = '']) =>
        appDaChamada(link, local)?.nome;
    expect(n('https://meet.google.com/abc-defg'), 'Google Meet');
    expect(n('https://us02web.zoom.us/j/1'), 'Zoom');
    expect(n('https://teams.microsoft.com/l/meetup'), 'Microsoft Teams');
    expect(n('https://discord.gg/abc'), 'Discord');
    expect(n('https://www.exemplo.com/sala'), 'exemplo.com');
    expect(n('https://naozoom.us.exemplo.com/a'), 'naozoom.us.exemplo.com');
    expect(n('', 'Discord'), 'Discord');
    expect(n('', 'Reunião do Microsoft Teams'), 'Microsoft Teams');
    expect(n('', 'Rua Zoom, 120'), isNull);
    expect(n('', 'Sala de reunião'), isNull);
    expect(n(''), isNull);
  });

  test('quadro que demora conta como um só, sem o tempo voltar', () {
    Duration ms(int n) => Duration(milliseconds: n);
    final p = PassoCerto();
    expect(p.corrige(ms(1000)), ms(1000));
    expect(p.corrige(ms(1016)), ms(1016));
    // Travou 120 ms: andou só 17.
    expect(p.corrige(ms(1136)), ms(1033));
    expect(p.corrige(ms(1152)), ms(1049));
  });

  test('aparelho sempre lento segue o relógio', () {
    final p = PassoCerto();
    var t = 0;
    p.corrige(Duration.zero);
    for (var i = 0; i < 3; i++) {
      p.corrige(Duration(milliseconds: t += 50));
    }
    final a = p.corrige(Duration(milliseconds: t += 50));
    expect(
      p.corrige(Duration(milliseconds: t += 50)) - a,
      const Duration(milliseconds: 50),
    );
  });
}
