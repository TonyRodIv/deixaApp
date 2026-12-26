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

- `Drive.entra()` abre o seletor de conta e pede a permissão.
- `Drive.volta()` reconecta sem abrir tela (chamar na abertura do app).
- `Drive.sai()` desconecta. Quem entrar/sair deve invalidar `nuvemProvider`.
- `DriveNuvem` implementa `lista/baixa/envia/apaga` da interface `Nuvem`
  usando a REST do Drive v3 com `spaces=appDataFolder`. Nomes seguem o
  `Pacote` (`notas/<id>.json`, `lembretes/<id>.json`, `fotos/<nome>`),
  guardados com o nome inteiro, sem pastas de verdade.
- Token vencido (401) é renovado e a chamada repetida uma vez.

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
3. **Credenciais → Criar credenciais → ID do cliente OAuth**:
   - Tipo **Android**: package `app.noteapp.deixa` + SHA-1 da chave de
     assinatura (debug e release; `keytool -list -v -keystore ...`).
   - Tipo **Web**: guardar o ID e colar em `Drive.clienteWeb`
     (`app/lib/dados/drive.dart`). Não é segredo, pode ir no código.
4. **Google Auth Platform → Branding**: nome "Deixa", logo, e-mail de
   suporte, página inicial e **política de privacidade no mesmo domínio**
   da página inicial (a landing serve; criar a página de privacidade).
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

1. Chamar `Drive.volta()` na abertura e invalidar `nuvemProvider`.
2. Sincronização em si: decidir quem sobe/baixa e quando, e o que fazer
   quando a mesma nota muda em dois aparelhos (a interface `Nuvem` já
   entrega `mudouEm` para comparar). Ainda não existe quem mande/busque
   sozinho — de propósito, até essa decisão.
3. Tela de conta mostrar e-mail conectado e botão de sair
   (`Drive.email`, `Drive.sai()`).
4. iOS: cliente OAuth iOS + URL scheme no `Info.plist` quando for lançar
   para iPhone.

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
