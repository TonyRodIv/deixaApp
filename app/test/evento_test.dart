import 'package:deixa_app/base/ritmo.dart';
import 'package:deixa_app/dados/banco.dart';
import 'package:deixa_app/dados/chamada.dart';
import 'package:deixa_app/dados/exemplo.dart';
import 'package:drift/native.dart';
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

  test('só sala de reunião é entrar', () {
    TipoDeLink t(String l) => tipoDoLink(l);
    expect(t('https://meet.google.com/abc'), TipoDeLink.reuniao);
    expect(t('https://us02web.zoom.us/j/1'), TipoDeLink.reuniao);
    expect(t('https://forms.gle/GwL3'), TipoDeLink.formulario);
    expect(t('https://docs.google.com/forms/d/1'), TipoDeLink.formulario);
    expect(t('https://forms.office.com/r/1'), TipoDeLink.formulario);
    expect(t('https://docs.google.com/document/d/1'), TipoDeLink.link);
    expect(t('https://youtu.be/1'), TipoDeLink.link);
    expect(t('www.exemplo.com/sala'), TipoDeLink.link);
    expect(appDaChamada('https://forms.gle/a', '')?.nome, 'Google Forms');
    expect(
      appDaChamada('https://docs.google.com/document/d/1', '')?.nome,
      'docs.google.com',
    );
  });

  test('a demonstração tem reunião, formulário e nota em conflito', () async {
    final agora = DateTime(2026, 12, 26, 12);
    final tipos = {
      for (final e in eventosDoExemplo(agora))
        if (e.link.isNotEmpty) tipoDoLink(e.link),
    };
    expect(tipos, TipoDeLink.values.toSet());
    final b = Banco(NativeDatabase.memory());
    await duasVersoes(b, agora);
    final s = await b.select(b.sincronias).getSingle();
    expect(s.conflito, contains('Feira de sábado'));
    await b.close();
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
