# Google Drive no Deixa — integração e cadastro

> Para quem for continuar (Claude/Antigravity): a integração já está montada
> no código. Falta só o cadastro no Google Cloud (passos abaixo, feitos pelo
> Antony) e ligar a sincronização em si (quem sobe/baixa e quando).
> Não trocar o escopo. Não apagar este arquivo.

## O que já está no código

| Arquivo | O que faz |
| --- | --- |
| `app/lib/dados/drive.dart` | Login com Google + Drive na pasta privada (`Drive`, `DriveNuvem`) |
| `app/lib/dados/nuvem.dart` | Interface `Nuvem` que já existia; `nuvemProvider` agora entrega `DriveNuvem` quando há conta conectada |
| `app/lib/funcoes/perfil/conta.dart` | `entraComGoogle` chama `Drive.entra()` de verdade (antes era aviso) |
| `app/pubspec.yaml` | `google_sign_in: ^7.2.0`, `http: ^1.7.0` |

- `Drive.entra()` abre o seletor de conta e pede a permissão. Também serve pra
  trocar de conta: desistindo no meio, a de antes continua.
- `voltaConta()` lembra da conta na abertura, sem tela e sem internet. Nos
  ajustes fica só o e-mail (chave `google`). Não usar
  `attemptLightweightAuthentication`: no Android ele abre a janela de escolher
  conta pra quem nunca entrou.
- `Drive.sai()` desconecta. Quem entrar/sair deve invalidar `nuvemProvider`.
- `DriveNuvem` implementa a interface `Nuvem` usando a REST do Drive v3 com
  `spaces=appDataFolder`. Nomes seguem o `Pacote` (`notas/<id>.json`,
  `lembretes/<id>.json`, `fotos/<nome>`), guardados com o nome inteiro, sem
  pastas de verdade. `apagaTudo()` limpa só o que o Deixa guardou.
- Token vencido (401) é tirado da memória do Google, renovado, e a chamada é
  repetida uma vez. Google ocupado: tenta de novo, com espera. O resto vira
  `FalhaNoDrive`, com o motivo.
- A tela Sincronização mostra o e-mail e deixa trocar, sair, apagar do Drive e
  apagar do Drive e do celular. Apagar do Drive também desconecta.

## A regra do escopo (o ponto principal)

Usar **só** `https://www.googleapis.com/auth/drive.appdata`.

- `drive.appdata` = pasta oculta, só do app. Escopo **não sensível**:
  o app OAuth pode ser **publicado para todo mundo** sem verificação
  pesada, sem lista de testadores.
- `drive.file` também é não sensível (só arquivos do app / escolhidos
  pela pessoa) — usar só se um dia precisar exportar arquivo visível.
- **Nunca** `drive`, `drive.readonly`, `drive.metadata*`: escopos
  **restritos**, exigem auditoria de segurança CASA anual e cara.
- Foi o modo **Testing** que travava o MareApp/Contaí: só até 100
  e-mails cadastrados e token expirando em 7 dias. Publicar resolve.

## Cadastro no Google Cloud (Antony faz, uma vez)

1. [Google Cloud Console](https://console.cloud.google.com) → projeto
   novo de produção (separado de qualquer projeto de teste).
2. **APIs e serviços → Biblioteca** → ativar **Google Drive API**.
3. **Google Auth Platform → Clients → Create client**, três vezes, no mesmo
   projeto. O pacote dos dois Android é `app.noteapp.deixa`:
   - **Android**, chave definitiva, SHA-1
     `7F:22:79:9A:E6:93:6D:10:49:36:BB:65:E1:AA:CD:75:A0:05:CB:9F`
   - **Android**, chave antiga, SHA-1
     `8B:3D:D5:06:85:AD:37:87:FF:02:54:3E:7E:40:18:4E:8D:5B:87:09`. É a mesma
     de debug do computador do Tony, então vale pro `flutter run` e pro
     Android 8 ou anterior.
   - **Web**: sem origem nem redirecionamento. Colar o ID em
     `Drive.clienteWeb` (`app/lib/dados/drive.dart`). O ID não é segredo; a
     chave secreta que aparece junto não é usada e não vai pro código.
   - Se um dia for pra Play Store, falta mais um Android, com o SHA-1 que a
     loja usa pra assinar.
4. **Google Auth Platform → Branding**: nome "Deixa", logo, e-mail de
   suporte, página inicial e **política de privacidade no mesmo domínio**
   da página inicial (a landing serve; criar a página de privacidade). Só é
   obrigatório pra publicar com marca verificada. O Google pede domínio
   próprio e não diz se aceita `vercel.app`: conferir antes.
5. Verificar a propriedade do domínio no
   [Google Search Console](https://search.google.com/search-console)
   com a mesma conta dona/editora do projeto; cadastrar os domínios
   autorizados no Auth Platform.
6. **Data Access**: declarar só `drive.appdata` (+ `openid`, `email`,
   `profile` se o login usar).
7. **Audience → External → Publish app** e concluir a verificação de
   marca (geralmente minutos; revisão manual pode levar 2–3 dias úteis).
8. Testar com uma conta Google qualquer, fora da lista de testadores:
   tem que entrar sem tela de "app não verificado".

## O que falta no app (próximos passos)

1. Sincronização em si: decidir quem sobe/baixa e quando, e o que fazer
   quando a mesma nota muda em dois aparelhos (a interface `Nuvem` já
   entrega `mudouEm` para comparar). Ainda não existe quem mande/busque
   sozinho — de propósito, até essa decisão.
2. iOS: cliente OAuth iOS + URL scheme no `Info.plist` quando for lançar
   para iPhone.

## Sincronização: fica pra 2.1.1

Decidido pelo Tony em 26/12/2026:

- A mesma nota mudou em dois aparelhos: ficam guardadas as duas versões, até
  ele escolher.
- Ao abrir a nota, ela avisa que há um conflito, mostra o que mudou de uma
  versão pra outra e sugere ficar com a mais nova. Ele escolhe qual fica.
- No Perfil, um cartão avisa que há conflito pra resolver, e ele acende o
  pontinho da foto do Perfil (`temNovidadeProvider`).

Proposta, ainda sem o sim dele:

- Quando: baixa ao abrir o app e sobe alguns segundos depois de editar. Na
  economia de bateria, só ao abrir, ao sair e em Sincronizar agora. É o que já
  está em `docs/design.md`.
- Lembrete mudado nos dois: vale o mais novo. Concluídos: junta os dois.
- Apagada em um e editada no outro: fica a editada.
- Guardar, por arquivo, como ele estava na última sincronização. É assim que se
  sabe quem mudou e o que foi apagado.
- Um arquivo de marca na pasta do Drive. Se ele sumiu ou é outro, a pasta foi
  limpa: juntar tudo de novo, nunca apagar o que está no celular.
- Com a nota aberta, não trocar o texto por baixo: a tela gravaria por cima.
- Importar substituindo passa a apagar no Drive também. A pergunta precisa
  dizer isso.

## Aviso do Play Protect (instalar/atualizar APK fora da Play)

Assinar o APK **não** remove o aviso. O que remove é registrar o app:

1. Conta no **Play Console**: taxa única de **US$ 25** (≈ R$ 130–150) +
   verificação de identidade com documento.
2. Conta pessoal criada após 13/11/2023: antes da produção exige
   **teste fechado com 12 testadores opt-in por 14 dias seguidos**.
3. Publicar o Deixa (teste fechado já serve). Com Play App Signing o
   app é registrado automaticamente na verificação de desenvolvedor;
   atualização pela Play não mostra aviso.
4. APK direto continua possível registrando package + SHA-256 da chave
   no Play Console (ou no Android Developer Console, mesmos US$ 25;
   conta limitada gratuita cobre até 50 dispositivos).
5. Falso positivo do Play Protect: apelar com package + SHA-256 em
   https://support.google.com/googleplay/android-developer/contact/protectappeals

Contexto: desde 30/09/2026 o Brasil entrou na regra de desenvolvedor
verificado (aviso novo para app não registrado); em 2027 expande
globalmente, inclusive sideload.

## Fontes (conferidas em 26/12/2026)

- Escopos do Drive: https://developers.google.com/workspace/docs/api/auth
- Consentimento OAuth: https://developers.google.com/workspace/guides/configure-oauth-consent
- Publicar o app: https://developers.google.com/identity/protocols/oauth2/production-readiness/overview
- Verificação de desenvolvedor: https://developer.android.com/developer-verification/guides/android-developer-console
- Teste fechado: https://support.google.com/googleplay/android-developer/answer/14151465
