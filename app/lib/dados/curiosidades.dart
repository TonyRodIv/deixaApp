/// Curiosidades das datas do Brasil, pelo id de `datasBrasileiras`. Ficam no
/// app pra funcionar sem internet. Só entra fato conferido e que não muda.
const curiosidades = <String, List<String>>{
  'anonovo': [
    'O 1º de janeiro virou o começo do ano na Roma antiga, em 153 a.C. Antes, o ano começava em março.',
    'Janeiro vem de Jano, o deus romano das portas e dos começos.',
    'O nome oficial do feriado é Confraternização Universal.',
    'Pular sete ondas é um costume ligado a Iemanjá, a orixá do mar.',
    'Kiribati, no Pacífico, é o primeiro país a entrar no ano novo: 17 horas antes de Brasília.',
  ],
  'segundadecarnaval': _carnaval,
  'carnaval': _carnaval,
  'cinzas': [
    'As cinzas da missa vêm dos ramos do Domingo de Ramos do ano anterior.',
    'A data abre a Quaresma, o período de preparação pra Páscoa.',
    'Daqui até a Páscoa são 46 dias. A Quaresma conta 40 porque os domingos ficam de fora.',
    'Não é feriado nacional. Em muitas repartições, o expediente começa à tarde.',
  ],
  'mulher': [
    'A ONU começou a celebrar a data em 1975, o Ano Internacional da Mulher.',
    'As brasileiras conquistaram o direito de votar em 1932.',
    'Celina Guimarães, de Mossoró, se registrou pra votar em 1927, cinco anos antes de a lei valer no país todo.',
    'Em 1910, Clara Zetkin propôs um dia internacional das mulheres, numa conferência em Copenhague.',
    'Em 8 de março de 1917, operárias russas entraram em greve por pão e paz.',
  ],
  'paixao': [
    'A Igreja Católica não celebra missa hoje. A cerimônia é outra, a Celebração da Paixão.',
    'Em Nova Jerusalém, em Pernambuco, a Paixão de Cristo é encenada num dos maiores teatros ao ar livre do mundo.',
    'Comer peixe vem do costume católico de não comer carne na data.',
    'A data acompanha a Páscoa: cai sempre dois dias antes.',
  ],
  'pascoa': [
    'A Páscoa pode cair entre 22 de março e 25 de abril. Quem decide é a lua cheia.',
    'O nome vem de Pessach, a Páscoa judaica, que lembra a saída do Egito.',
    'Em Ouro Preto, os moradores passam a madrugada montando tapetes de serragem e flores nas ruas.',
    'A colomba pascal nasceu na Itália, com massa parecida com a do panetone.',
    'Antes do chocolate, os ovos de Páscoa eram de galinha, pintados à mão.',
  ],
  'tiradentes': [
    'Joaquim José da Silva Xavier era alferes. O apelido veio porque ele também tratava dentes.',
    'Não existe retrato dele feito em vida. A barba e o cabelo longos foram ideia de pintores, bem depois.',
    'Brasília foi inaugurada neste mesmo dia, em 1960.',
    'Ele morreu no Rio de Janeiro, em 21 de abril de 1792.',
    'Tiradentes é, por lei, o patrono cívico do Brasil desde 1965.',
  ],
  'trabalho': [
    'A data lembra a greve de 1886 em Chicago, por uma jornada de 8 horas.',
    'O salário mínimo brasileiro foi criado em 1º de maio de 1940.',
    'A CLT, com as leis do trabalho, foi assinada em 1º de maio de 1943.',
    'Os Estados Unidos comemoram em setembro, não em maio.',
    'A data virou feriado no Brasil por um decreto de 1924.',
  ],
  'maes': [
    'Anna Jarvis criou a data nos Estados Unidos. Depois, brigou contra o comércio em volta dela.',
    'No Brasil, o segundo domingo de maio virou oficial em 1932.',
    'Em Portugal, o Dia da Mãe é no primeiro domingo de maio.',
    'A primeira comemoração brasileira que se conhece foi em Porto Alegre, em 1918.',
  ],
  'corpuschristi': [
    'O nome vem do latim e quer dizer Corpo de Cristo.',
    'Cai sempre numa quinta-feira, 60 dias depois da Páscoa.',
    'A festa foi criada pelo papa Urbano IV, em 1264.',
    'Os tapetes coloridos nas ruas são uma tradição que veio de Portugal.',
    'Não é feriado nacional. Cada cidade decide se para.',
  ],
  'namorados': [
    'No Brasil é em 12 de junho, véspera de Santo Antônio, o santo casamenteiro.',
    'A data brasileira foi ideia do publicitário João Doria, no fim dos anos 1940, pra ajudar as lojas em junho.',
    'Em boa parte do mundo, a data é 14 de fevereiro, dia de São Valentim.',
    'No Japão, as mulheres dão chocolate em 14 de fevereiro, e os homens retribuem em 14 de março.',
  ],
  'saojoao': [
    'João Batista é um dos poucos santos lembrados no dia em que nasceram, e não no dia da morte.',
    'A quadrilha veio das danças de salão francesas. “Anarriê” é “en arrière”, pra trás.',
    'Campina Grande e Caruaru disputam o título de maior São João do mundo.',
    'As festas juninas lembram três santos: Antônio no dia 13, João no 24 e Pedro no 29.',
    'Tem tanta comida de milho porque junho é tempo de colher no Nordeste.',
  ],
  'pais': [
    'No Brasil, a data começou em 1953, ideia do publicitário Sylvio Bhering.',
    'Em Portugal, o Dia do Pai é em 19 de março, dia de São José.',
    'Nos Estados Unidos, é no terceiro domingo de junho.',
    'A data americana foi ideia de Sonora Dodd, pra homenagear o pai, que criou seis filhos sozinho.',
  ],
  'independencia': [
    'O quadro famoso do grito, de Pedro Américo, ficou pronto em 1888, 66 anos depois.',
    'Dom Pedro devia estar numa mula, mais comum em viagens longas. O cavalo é do quadro.',
    'A letra do Hino Nacional só virou oficial em 1922, na véspera dos 100 anos da Independência.',
    'Na Bahia, a luta seguiu até 2 de julho de 1823. A data é feriado no estado.',
    'Portugal só reconheceu a Independência em 1825.',
  ],
  'aparecida': [
    'A imagem foi encontrada por três pescadores no rio Paraíba do Sul, em 1717.',
    'A data virou feriado nacional em 1980, ano da primeira visita de João Paulo II ao Brasil.',
    'Ela é a padroeira do Brasil desde 1930.',
    'A imagem é de barro cozido e tem menos de 40 centímetros.',
  ],
  'criancas': [
    'A data é oficial desde 1924, mas só pegou nos anos 1960, com campanhas de brinquedos.',
    'A ONU comemora o Dia Mundial da Criança em 20 de novembro.',
    'No Japão, a data é 5 de maio, e as famílias penduram carpas de pano do lado de fora.',
    'Em Portugal, o Dia da Criança é em 1º de junho.',
  ],
  'professor': [
    'Em 15 de outubro de 1827, Dom Pedro I assinou a lei que mandava criar escolas pelo país.',
    'O dia virou feriado escolar em 1963.',
    'O Dia Mundial dos Professores é em 5 de outubro.',
    'Paulo Freire é o patrono da educação brasileira desde 2012.',
  ],
  'finados': [
    'A data em 2 de novembro começou na abadia de Cluny, na França, por volta do ano 1000.',
    'No México, a festa tem altares, flores laranja e caveiras de açúcar.',
    'No Brasil, o crisântemo é uma das flores mais levadas aos cemitérios.',
    'O feriado nacional está numa lei de 2002.',
  ],
  'republica': [
    'Foi em 1889, no Rio de Janeiro, que era a capital do país.',
    'O marechal Deodoro, que liderou o movimento, era amigo do imperador.',
    'As estrelas da bandeira mostram o céu do Rio na manhã de 15 de novembro de 1889.',
    'A bandeira atual foi adotada quatro dias depois, em 19 de novembro.',
    'Dom Pedro II e a família deixaram o Brasil dois dias depois.',
  ],
  'conscienciaNegra': [
    'A data lembra a morte de Zumbi dos Palmares, em 20 de novembro de 1695.',
    'Foi feriado no país todo pela primeira vez em 2024.',
    'A ideia da data nasceu em 1971, com o Grupo Palmares, de Porto Alegre.',
    'O Quilombo dos Palmares ficava na Serra da Barriga, em Alagoas, e durou cerca de um século.',
    'Dandara e Luísa Mahin entraram em 2019 no livro oficial de heróis e heroínas do Brasil.',
  ],
  'vesperadenatal': [
    'A Missa do Galo tem esse nome por causa de um galo que teria cantado na noite em que Jesus nasceu.',
    '“Noite Feliz” foi cantada pela primeira vez na véspera de Natal de 1818, na Áustria.',
    'O serviço que mostra o Papai Noel no radar começou em 1955, com um telefone impresso errado num anúncio.',
    'Na Alemanha, os presentes são abertos na noite de hoje, não na manhã de amanhã.',
  ],
  'natal': [
    'O primeiro presépio é atribuído a São Francisco de Assis, na Itália, em 1223.',
    'O Papai Noel nasceu da história de São Nicolau, um bispo que viveu onde hoje é a Turquia.',
    'A cidade de Natal tem esse nome porque foi fundada em 25 de dezembro de 1599.',
    'A Bíblia não diz o dia em que Jesus nasceu. O 25 de dezembro foi adotado em Roma, no século 4.',
    'O panetone é de Milão e chegou ao Brasil com os imigrantes italianos.',
  ],
  'vesperadeanonovo': [
    '“Réveillon” vem do francês e tem a ver com ficar acordado. Era a ceia que varava a noite.',
    'Usar branco na virada vem das religiões de matriz africana.',
    'Na Espanha, comem 12 uvas, uma a cada badalada da meia-noite.',
    'A Corrida de São Silvestre acontece neste dia, em São Paulo, desde 1925.',
    'A lentilha é um costume italiano: os grãos lembram moedas.',
  ],
};

const _carnaval = [
  'A data depende da Páscoa: a terça de Carnaval cai sempre 47 dias antes dela.',
  'Carnaval não é feriado nacional. Cada estado ou cidade decide se para.',
  '“Ó abre alas”, de Chiquinha Gonzaga, é de 1899 e costuma ser chamada de primeira marchinha.',
  'O Galo da Madrugada, do Recife, já entrou no Guinness como o maior bloco do mundo.',
  'O Sambódromo do Rio é projeto de Oscar Niemeyer e abriu em 1984.',
  'O frevo é Patrimônio Cultural da Humanidade desde 2012.',
];

/// Qual mostrar e o que guardar. [visto] é "número data" da última vez que a
/// pessoa abriu. No mesmo dia repete; num dia depois, vem a próxima.
(int, String) curiosidadeDoDia(String? visto, DateTime agora, int total) {
  final hoje = '${agora.year}-${agora.month}-${agora.day}';
  final p = (visto ?? '').split(' ');
  final ultima = p.length == 2 ? int.tryParse(p[0]) : null;
  if (ultima == null) return (0, '0 $hoje');
  final qual = (p[1] == hoje ? ultima : ultima + 1) % total;
  return (qual, '$qual $hoje');
}
