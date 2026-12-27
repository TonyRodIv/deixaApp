# Versões

Todo agente que entrega uma versão do app segue estas regras. O número nunca é escrito à mão: quem mexe nele é `app/tool/versao.dart`.

## Como ler o número

`grande.meio.direita`, e mais quatro dígitos quando é beta.

| Parte | Quando muda | Exemplo |
|---|---|---|
| Direita | Toda atualização comum: correção, ajuste ou função nova, com os testes passando | 1.0.0 → 1.0.1 |
| Meio | Quando a entrega é muito grande, quando a direita passa de 10 ou quando o Tony pede. A direita volta pro 0 | 1.0.10 → 1.1.0 |
| Grande | Só com o sim do Tony. O resto volta pro zero | 1.4.6 → 2.0.0 |
| Beta | Só o que não foi testado ou é experimental. Começa em 0010 | 1.0.1.0010 → 1.0.1.0011 |

O meio não tem limite: depois de 1.9.10 vem 1.10.0. A grande nunca muda por contagem.

## Comum ou beta

Atualização comum é o normal. Use beta só quando pelo menos uma destas vale:

- não deu pra testar antes de instalar;
- é uma experiência, que pode sair ou mudar de rumo.

Ir pro celular do Tony não faz a versão ser beta.

Em 22/12/2026 a contagem foi refeita com essa regra. As de 1.0.0.0010 até 1.0.0.0015 fecharam a 1.0.0, e a que seria 1.0.0.0016 virou 1.0.1.

## Versões beta

- A beta leva o número da estável que ela **vai virar**. 1.0.1.0010 e 1.0.1.0011 são betas de 1.0.1.
- Aprovou, os quatro dígitos caem e sai 1.0.1.
- A próxima estável recomeça em 0010.

## Quando pular pro próximo do meio

Rode `meio` no lugar de `publica` quando a entrega é muito grande, mesmo que a direita não tenha chegado em 10. Não precisa perguntar. Vale quando acontece pelo menos uma destas:

- entra uma função de peso, como guardar no Google Drive;
- várias telas mudam ou ganham função nova na mesma entrega.

Correção e ajuste, mesmo em quantidade, ficam na direita. Exemplo: a que vem depois da 2.0.5 traz o Drive, a anotação, o modo de aviso e o mapa, então é a 2.1.0.

## O que muda o primeiro número

Pergunte ao Tony quando acontecer pelo menos uma destas:

- a cara ou o jeito de navegar muda no app todo;
- os dados mudam de um jeito que a versão antiga não lê mais;
- entra algo que muda o que o app é, como compartilhar com outras pessoas.

Muitas mudanças juntas não mudam o primeiro número. Na dúvida, pergunte. Sem um sim claro nesta conversa, use a direita ou o meio.

## Comandos

Rode dentro de `app/`.

| Comando | O que faz |
|---|---|
| `dart run tool/versao.dart` | Mostra a versão atual |
| `dart run tool/versao.dart teste` | Próxima beta |
| `dart run tool/versao.dart publica` | Próxima atualização comum. Se a atual é beta, só tira os quatro dígitos |
| `dart run tool/versao.dart meio` | Pula pro próximo do meio, como 1.0.4 → 1.1.0. Em entrega muito grande ou quando o Tony pedir |
| `dart run tool/versao.dart grande` | Abre as betas da próxima grande. Só depois do sim |

A beta precisa do nome completo na hora de gerar o APK, porque o `pubspec.yaml` só aceita três partes:

```sh
flutter build apk --build-name=$(dart run tool/versao.dart)
```

## Passo a passo do agente

1. Atualização comum? Rode `publica`, ou `meio` se a entrega é muito grande. Confira se os testes passam, gere e instale.
2. Não testou ou é experiência? Rode `teste`, uma vez por instalação que muda alguma coisa.
3. Commit comum não muda o número. Só entrega muda.
4. Escreva as Novidades antes de instalar. Veja abaixo.
5. O commit da versão estável leva a tag, como `v1.0.1`. Depois rode `dart run tool/entrega.dart sobe`: ele gera, assina, envia o commit com a tag e publica o APK. A partir da 2.0.1, é assim que a versão chega no celular.
6. Conte pra ele o número novo e o que entrou.

## Atualização pelo GitHub

- O app consulta a última publicação de `TonyRodIv/deixaApp` ao abrir, no máximo a cada 6 horas. No Wi-Fi já baixa. Instalar é sempre com o toque da pessoa.
- Antes de instalar, o resumo SHA-256 do arquivo é comparado com o que o GitHub informa, e o Android confere a assinatura.
- Cada publicação leva dois arquivos iguais: `deixa-<versão>.apk` e `deixa.apk`. O botão Baixar do site usa `releases/latest/download/deixa.apk`, que o GitHub leva sempre à última versão estável. Publicar sem o `deixa.apk` quebra o botão.
- Beta sobe como prévia e não chega em quem usa a estável.
- A chave definitiva mora fora do projeto, na pasta que `app/android/key.properties` indica. **Perdeu a chave, ninguém mais atualiza.** Nem a pasta nem o `key.properties` sobem pro GitHub.
- A pasta também guarda a chave de debug antiga e a linhagem, que prova pro Android que uma sucede a outra. Todo APK sai com a linhagem, então quem tem a 2.0.0 atualiza sem desinstalar. Num celular com Android 8 ou anterior vale a chave antiga.
- `flutter run` em debug usa a chave de debug, e não instala por cima da versão assinada.
- **Play Store:** a loja proíbe o app de se atualizar. Gere com `--dart-define=LOJA=true` e tire do manifesto `REQUEST_INSTALL_PACKAGES` e `UPDATE_PACKAGES_WITHOUT_USER_ACTION`.

## Novidades

Toda atualização entra em `app/lib/funcoes/perfil/novidades.dart`, no topo da lista. Um teste falha se a primeira versão de lá não for a atual.

- Cada item diz o que mudou em uma ou duas frases, do jeito que a pessoa fala.
- Se a novidade fica em alguma tela, ponha o atalho que leva até ela.
- Se dá pra ver, ponha uma prévia. Use as peças do app, que nunca ficam velhas. Imagem só pro que mora fora dele, como widget.
- Se é uma mudança, mostre o antes e o agora.
- Ficam as 3 últimas versões, numa lista só, com a atual em cima. O título dela é "Versão 1.0.3 · Atual", e o das outras é só "Versão 1.0.2". As etiquetas do alto levam direto até cada uma. Entrou uma nova, sai a mais velha. Mora tudo no app, sem site: funciona sem internet.
- Depois de atualizar, o Perfil mostra um cartão que leva até lá. Tocar nele abre as Novidades, e o X de dispensar só aparece depois de 20 segundos. Ele some ao abrir ou ao dispensar.
- Imagem em webp, até uns 60 KB cada. Passou disso, troque por uma peça do app.

## Por baixo

- `pubspec.yaml` é a única fonte. O número depois do `+` guarda tudo: 1.0.1.0010 é `100010010` e a estável 1.0.1 é `100019999`. Assim ele sempre cresce, e o Android aceita instalar uma por cima da outra.
- `lib/base/versao.g.dart` é gerado e é o que a tela Sobre mostra.
- No iPhone o nome fica com três partes, porque a Apple não aceita quatro. A beta aparece no número de build.
