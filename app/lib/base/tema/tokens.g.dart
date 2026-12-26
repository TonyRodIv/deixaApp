// Gerado por tool/gera_base.dart a partir de docs/. Não edite à mão.
// dart format off
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Cores cruas. Nas telas, prefira [Cores], que muda com o tema.
abstract final class Paleta {
  static const red50 = Color(0xFFFFEBEA);
  static const red100 = Color(0xFFFFC2BF);
  static const red200 = Color(0xFFFFA5A0);
  static const red300 = Color(0xFFFF7C74);
  static const red400 = Color(0xFFFF6259);
  static const red500 = Color(0xFFFF3B30);
  static const red600 = Color(0xFFE8362C);
  static const red700 = Color(0xFFB52A22);
  static const red800 = Color(0xFF8C201A);
  static const red900 = Color(0xFF6B1914);
  static const orange50 = Color(0xFFFFF4E6);
  static const orange100 = Color(0xFFFFDEB0);
  static const orange200 = Color(0xFFFFCE8A);
  static const orange300 = Color(0xFFFFB854);
  static const orange400 = Color(0xFFFFAA33);
  static const orange500 = Color(0xFFFF9500);
  static const orange600 = Color(0xFFE88800);
  static const orange700 = Color(0xFFB56A00);
  static const orange800 = Color(0xFF8C5200);
  static const orange900 = Color(0xFF6B3F00);
  static const yellow50 = Color(0xFFFFFAE6);
  static const yellow100 = Color(0xFFFFEFB0);
  static const yellow200 = Color(0xFFFFE88A);
  static const yellow300 = Color(0xFFFFDD54);
  static const yellow400 = Color(0xFFFFD633);
  static const yellow500 = Color(0xFFFFCC00);
  static const yellow600 = Color(0xFFE8BA00);
  static const yellow700 = Color(0xFFB59100);
  static const yellow800 = Color(0xFF8C7000);
  static const yellow900 = Color(0xFF6B5600);
  static const green50 = Color(0xFFEBF9EE);
  static const green100 = Color(0xFFC0EECC);
  static const green200 = Color(0xFFA2E5B3);
  static const green300 = Color(0xFF77D990);
  static const green400 = Color(0xFF5DD27A);
  static const green500 = Color(0xFF34C759);
  static const green600 = Color(0xFF2FB551);
  static const green700 = Color(0xFF258D3F);
  static const green800 = Color(0xFF1D6D31);
  static const green900 = Color(0xFF165425);
  static const mint50 = Color(0xFFE6F9F9);
  static const mint100 = Color(0xFFB0EEEB);
  static const mint200 = Color(0xFF8AE5E1);
  static const mint300 = Color(0xFF54D9D3);
  static const mint400 = Color(0xFF33D2CB);
  static const mint500 = Color(0xFF00C7BE);
  static const mint600 = Color(0xFF00B5AD);
  static const mint700 = Color(0xFF008D87);
  static const mint800 = Color(0xFF006D69);
  static const mint900 = Color(0xFF005450);
  static const teal50 = Color(0xFFEAF7F9);
  static const teal100 = Color(0xFFBFE7EE);
  static const teal200 = Color(0xFFA0DBE5);
  static const teal300 = Color(0xFF74CAD9);
  static const teal400 = Color(0xFF59C0D2);
  static const teal500 = Color(0xFF30B0C7);
  static const teal600 = Color(0xFF2CA0B5);
  static const teal700 = Color(0xFF227D8D);
  static const teal800 = Color(0xFF1A616D);
  static const teal900 = Color(0xFF144A54);
  static const cyan50 = Color(0xFFEBF7FD);
  static const cyan100 = Color(0xFFBFE6F7);
  static const cyan200 = Color(0xFFA1D9F4);
  static const cyan300 = Color(0xFF76C8EE);
  static const cyan400 = Color(0xFF5BBDEB);
  static const cyan500 = Color(0xFF32ADE6);
  static const cyan600 = Color(0xFF2E9DD1);
  static const cyan700 = Color(0xFF247BA3);
  static const cyan800 = Color(0xFF1C5F7F);
  static const cyan900 = Color(0xFF154961);
  static const blue50 = Color(0xFFE6F2FF);
  static const blue100 = Color(0xFFB0D6FF);
  static const blue200 = Color(0xFF8AC2FF);
  static const blue300 = Color(0xFF54A6FF);
  static const blue400 = Color(0xFF3395FF);
  static const blue500 = Color(0xFF007AFF);
  static const blue600 = Color(0xFF006FE8);
  static const blue700 = Color(0xFF0057B5);
  static const blue800 = Color(0xFF00438C);
  static const blue900 = Color(0xFF00336B);
  static const indigo50 = Color(0xFFEEEEFB);
  static const indigo100 = Color(0xFFCBCBF2);
  static const indigo200 = Color(0xFFB2B1EC);
  static const indigo300 = Color(0xFF8F8EE4);
  static const indigo400 = Color(0xFF7978DE);
  static const indigo500 = Color(0xFF5856D6);
  static const indigo600 = Color(0xFF504EC3);
  static const indigo700 = Color(0xFF3E3D98);
  static const indigo800 = Color(0xFF302F76);
  static const indigo900 = Color(0xFF25245A);
  static const purple50 = Color(0xFFF7EEFC);
  static const purple100 = Color(0xFFE6C9F5);
  static const purple200 = Color(0xFFDAAFF0);
  static const purple300 = Color(0xFFC98BE9);
  static const purple400 = Color(0xFFBF75E5);
  static const purple500 = Color(0xFFAF52DE);
  static const purple600 = Color(0xFF9F4BCA);
  static const purple700 = Color(0xFF7C3A9E);
  static const purple800 = Color(0xFF602D7A);
  static const purple900 = Color(0xFF4A225D);
  static const neutral0 = Color(0xFFFFFFFF);
  static const neutral50 = Color(0xFFF7F7F5);
  static const neutral100 = Color(0xFFF2F2F0);
  static const neutral200 = Color(0xFFEAEAE6);
  static const neutral300 = Color(0xFFD4D4D0);
  static const neutral400 = Color(0xFFAEAEB2);
  static const neutral500 = Color(0xFF8E8E93);
  static const neutral600 = Color(0xFF636360);
  static const neutral700 = Color(0xFF3A3A3C);
  static const neutral800 = Color(0xFF1C1C1E);
  static const neutral900 = Color(0xFF111111);
  static const neutral950 = Color(0xFF0C0C0C);
  static const yellow650 = Color(0xFFE0A800);
}

abstract final class Raios {
  static const double xs = 6;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 18;
  static const double xl = 24;
  static const double xxl = 28;
  static const double max = 32;
}

/// Cores do tema em uso: `context.cores`.
@immutable
class Cores extends ThemeExtension<Cores> {
  const Cores({
    required this.bgCanvas,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceCard,
    required this.surfaceNoir,
    required this.textPrimary,
    required this.textSecondary,
    required this.accentPrimary,
    required this.accentOnPrimary,
    required this.borderSubtle,
    required this.feedbackDangerContainer,
    required this.feedbackOnDanger,
    required this.categoriaPessoal,
    required this.categoriaProjetos,
    required this.categoriaIdeias,
    required this.categoriaAgenda,
    required this.categoriaFeedback,
    required this.categoriaLeitura,
    required this.categoriaReferencias,
    required this.categoriaLembrete,
    required this.categoriaLocal,
    required this.categoriaChecklist,
    required this.categoriaNota,
    required this.categoriaHora,
    required this.categoriaAlarme,
    required this.categoriaCasa,
    required this.categoriaCompras,
    required this.categoriaComida,
    required this.categoriaCafe,
    required this.categoriaDinheiro,
    required this.categoriaSaude,
    required this.categoriaRemedio,
    required this.categoriaPet,
    required this.categoriaTreino,
    required this.categoriaViagem,
    required this.categoriaCarro,
    required this.categoriaTelefone,
    required this.categoriaAniversario,
    required this.categoriaEncomenda,
    required this.categoriaEstudo,
    required this.categoriaLimpeza,
    required this.categoriaPlanta,
    required this.categoriaConserto,
    required this.categoriaMusica,
    required this.categoriaFilme,
    required this.categoriaFoto,
    required this.categoriaDocumento,
    required this.categoriaSono,
    required this.categoriaFeito,
    required this.categoriaAviso,
    required this.categoriaEmail,
    required this.categoriaRepetir,
    required this.categoriaNuvem,
    required this.categoriaAgua,
    required this.categoriaGeral,
    required this.categoriaBebe,
    required this.categoriaCabelo,
    required this.categoriaRoupa,
    required this.categoriaLixo,
    required this.categoriaReuniao,
    required this.categoriaJogo,
    required this.categoriaPresente,
    required this.categoriaChave,
    required this.categoriaComputador,
    required this.categoriaChuva,
    required this.categoriaOnibus,
    required this.categoriaBicicleta,
    required this.categoriaBola,
    required this.categoriaEnergia,
    required this.categoriaBanho,
    required this.categoriaPraia,
    required this.categoriaBar,
    required this.categoriaFe,
    required this.categoriaInternet,
    required this.categoriaNatal,
    required this.categoriaAnonovo,
    required this.categoriaCarnaval,
    required this.categoriaPascoa,
    required this.categoriaSaojoao,
    required this.categoriaBrasil,
    required this.categoriaCoracao,
    required this.categoriaVela,
    required this.categoriaPipa,
    required this.tecladoFundo,
    required this.tecladoTecla,
    required this.bgAtras,
    required this.opacidadeBase,
    required this.opacidadeApoio,
  });

  /// bg/canvas
  final Color bgCanvas;
  /// surface/container
  final Color surfaceContainer;
  /// surface/container-high
  final Color surfaceContainerHigh;
  /// surface/card
  final Color surfaceCard;
  /// surface/noir
  final Color surfaceNoir;
  /// text/primary
  final Color textPrimary;
  /// text/secondary
  final Color textSecondary;
  /// accent/primary
  final Color accentPrimary;
  /// accent/on-primary
  final Color accentOnPrimary;
  /// border/subtle
  final Color borderSubtle;
  /// feedback/danger-container
  final Color feedbackDangerContainer;
  /// feedback/on-danger
  final Color feedbackOnDanger;
  /// categoria/pessoal
  final Color categoriaPessoal;
  /// categoria/projetos
  final Color categoriaProjetos;
  /// categoria/ideias
  final Color categoriaIdeias;
  /// categoria/agenda
  final Color categoriaAgenda;
  /// categoria/feedback
  final Color categoriaFeedback;
  /// categoria/leitura
  final Color categoriaLeitura;
  /// categoria/referencias
  final Color categoriaReferencias;
  /// categoria/lembrete
  final Color categoriaLembrete;
  /// categoria/local
  final Color categoriaLocal;
  /// categoria/checklist
  final Color categoriaChecklist;
  /// categoria/nota
  final Color categoriaNota;
  /// categoria/hora
  final Color categoriaHora;
  /// categoria/alarme
  final Color categoriaAlarme;
  /// categoria/casa
  final Color categoriaCasa;
  /// categoria/compras
  final Color categoriaCompras;
  /// categoria/comida
  final Color categoriaComida;
  /// categoria/cafe
  final Color categoriaCafe;
  /// categoria/dinheiro
  final Color categoriaDinheiro;
  /// categoria/saude
  final Color categoriaSaude;
  /// categoria/remedio
  final Color categoriaRemedio;
  /// categoria/pet
  final Color categoriaPet;
  /// categoria/treino
  final Color categoriaTreino;
  /// categoria/viagem
  final Color categoriaViagem;
  /// categoria/carro
  final Color categoriaCarro;
  /// categoria/telefone
  final Color categoriaTelefone;
  /// categoria/aniversario
  final Color categoriaAniversario;
  /// categoria/encomenda
  final Color categoriaEncomenda;
  /// categoria/estudo
  final Color categoriaEstudo;
  /// categoria/limpeza
  final Color categoriaLimpeza;
  /// categoria/planta
  final Color categoriaPlanta;
  /// categoria/conserto
  final Color categoriaConserto;
  /// categoria/musica
  final Color categoriaMusica;
  /// categoria/filme
  final Color categoriaFilme;
  /// categoria/foto
  final Color categoriaFoto;
  /// categoria/documento
  final Color categoriaDocumento;
  /// categoria/sono
  final Color categoriaSono;
  /// categoria/feito
  final Color categoriaFeito;
  /// categoria/aviso
  final Color categoriaAviso;
  /// categoria/email
  final Color categoriaEmail;
  /// categoria/repetir
  final Color categoriaRepetir;
  /// categoria/nuvem
  final Color categoriaNuvem;
  /// categoria/agua
  final Color categoriaAgua;
  /// categoria/geral
  final Color categoriaGeral;
  /// categoria/bebe
  final Color categoriaBebe;
  /// categoria/cabelo
  final Color categoriaCabelo;
  /// categoria/roupa
  final Color categoriaRoupa;
  /// categoria/lixo
  final Color categoriaLixo;
  /// categoria/reuniao
  final Color categoriaReuniao;
  /// categoria/jogo
  final Color categoriaJogo;
  /// categoria/presente
  final Color categoriaPresente;
  /// categoria/chave
  final Color categoriaChave;
  /// categoria/computador
  final Color categoriaComputador;
  /// categoria/chuva
  final Color categoriaChuva;
  /// categoria/onibus
  final Color categoriaOnibus;
  /// categoria/bicicleta
  final Color categoriaBicicleta;
  /// categoria/bola
  final Color categoriaBola;
  /// categoria/energia
  final Color categoriaEnergia;
  /// categoria/banho
  final Color categoriaBanho;
  /// categoria/praia
  final Color categoriaPraia;
  /// categoria/bar
  final Color categoriaBar;
  /// categoria/fe
  final Color categoriaFe;
  /// categoria/internet
  final Color categoriaInternet;
  /// categoria/natal
  final Color categoriaNatal;
  /// categoria/anonovo
  final Color categoriaAnonovo;
  /// categoria/carnaval
  final Color categoriaCarnaval;
  /// categoria/pascoa
  final Color categoriaPascoa;
  /// categoria/saojoao
  final Color categoriaSaojoao;
  /// categoria/brasil
  final Color categoriaBrasil;
  /// categoria/coracao
  final Color categoriaCoracao;
  /// categoria/vela
  final Color categoriaVela;
  /// categoria/pipa
  final Color categoriaPipa;
  /// teclado/fundo
  final Color tecladoFundo;
  /// teclado/tecla
  final Color tecladoTecla;
  /// bg/atras
  final Color bgAtras;
  /// Camada de base do ícone duotone.
  final double opacidadeBase;
  /// Camada de apoio do ícone duotone.
  final double opacidadeApoio;

  static const claro = Cores(
    bgCanvas: Color(0xFFF3F3F1),
    surfaceContainer: Color(0xFFE6E6E3),
    surfaceContainerHigh: Color(0xFFD8D8D4),
    surfaceCard: Color(0xFFFFFFFF),
    surfaceNoir: Color(0xFF050505),
    textPrimary: Color(0xFF111111),
    textSecondary: Color(0xFF636360),
    accentPrimary: Color(0xFF111111),
    accentOnPrimary: Color(0xFFFFFFFF),
    borderSubtle: Color(0x1A111111),
    feedbackDangerContainer: Paleta.red100,
    feedbackOnDanger: Paleta.red800,
    categoriaPessoal: Paleta.orange500,
    categoriaProjetos: Paleta.indigo500,
    categoriaIdeias: Paleta.mint600,
    categoriaAgenda: Paleta.blue500,
    categoriaFeedback: Paleta.purple500,
    categoriaLeitura: Paleta.green600,
    categoriaReferencias: Paleta.red500,
    categoriaLembrete: Paleta.yellow650,
    categoriaLocal: Paleta.teal600,
    categoriaChecklist: Paleta.cyan600,
    categoriaNota: Paleta.orange500,
    categoriaHora: Paleta.orange500,
    categoriaAlarme: Paleta.red500,
    categoriaCasa: Paleta.indigo500,
    categoriaCompras: Paleta.green600,
    categoriaComida: Paleta.orange500,
    categoriaCafe: Paleta.orange700,
    categoriaDinheiro: Paleta.green600,
    categoriaSaude: Paleta.red500,
    categoriaRemedio: Paleta.purple500,
    categoriaPet: Paleta.orange700,
    categoriaTreino: Paleta.blue500,
    categoriaViagem: Paleta.cyan600,
    categoriaCarro: Paleta.blue500,
    categoriaTelefone: Paleta.green600,
    categoriaAniversario: Paleta.purple500,
    categoriaEncomenda: Paleta.orange600,
    categoriaEstudo: Paleta.indigo500,
    categoriaLimpeza: Paleta.cyan600,
    categoriaPlanta: Paleta.green600,
    categoriaConserto: Paleta.teal600,
    categoriaMusica: Paleta.red500,
    categoriaFilme: Paleta.indigo500,
    categoriaFoto: Paleta.blue500,
    categoriaDocumento: Paleta.teal600,
    categoriaSono: Paleta.indigo500,
    categoriaFeito: Paleta.green600,
    categoriaAviso: Paleta.yellow600,
    categoriaEmail: Paleta.blue500,
    categoriaRepetir: Paleta.blue500,
    categoriaNuvem: Paleta.blue500,
    categoriaAgua: Paleta.blue500,
    categoriaGeral: Paleta.mint600,
    categoriaBebe: Paleta.purple500,
    categoriaCabelo: Paleta.red500,
    categoriaRoupa: Paleta.indigo500,
    categoriaLixo: Paleta.teal600,
    categoriaReuniao: Paleta.blue500,
    categoriaJogo: Paleta.purple500,
    categoriaPresente: Paleta.red500,
    categoriaChave: Paleta.orange700,
    categoriaComputador: Paleta.indigo500,
    categoriaChuva: Paleta.cyan600,
    categoriaOnibus: Paleta.orange500,
    categoriaBicicleta: Paleta.teal600,
    categoriaBola: Paleta.green600,
    categoriaEnergia: Paleta.orange600,
    categoriaBanho: Paleta.cyan600,
    categoriaPraia: Paleta.orange500,
    categoriaBar: Paleta.red500,
    categoriaFe: Paleta.purple500,
    categoriaInternet: Paleta.blue500,
    categoriaNatal: Paleta.green600,
    categoriaAnonovo: Paleta.indigo500,
    categoriaCarnaval: Paleta.purple500,
    categoriaPascoa: Paleta.cyan600,
    categoriaSaojoao: Paleta.orange600,
    categoriaBrasil: Paleta.green600,
    categoriaCoracao: Paleta.red500,
    categoriaVela: Paleta.orange700,
    categoriaPipa: Paleta.blue500,
    tecladoFundo: Paleta.neutral300,
    tecladoTecla: Paleta.neutral0,
    bgAtras: Color(0xFF000000),
    opacidadeBase: 0.3,
    opacidadeApoio: 0.5,
  );

  static const noturno = Cores(
    bgCanvas: Color(0xFF0C0C0C),
    surfaceContainer: Color(0xFF1B1B1B),
    surfaceContainerHigh: Color(0xFF292929),
    surfaceCard: Color(0xFF141414),
    surfaceNoir: Color(0xFF050505),
    textPrimary: Color(0xFFF5F5F5),
    textSecondary: Color(0xFF9A9A9A),
    accentPrimary: Color(0xFFF5F5F5),
    accentOnPrimary: Color(0xFF0C0C0C),
    borderSubtle: Color(0x1AFFFFFF),
    feedbackDangerContainer: Paleta.red900,
    feedbackOnDanger: Paleta.red200,
    categoriaPessoal: Paleta.orange400,
    categoriaProjetos: Paleta.indigo400,
    categoriaIdeias: Paleta.mint500,
    categoriaAgenda: Paleta.blue400,
    categoriaFeedback: Paleta.purple400,
    categoriaLeitura: Paleta.green500,
    categoriaReferencias: Paleta.red400,
    categoriaLembrete: Paleta.yellow500,
    categoriaLocal: Paleta.teal500,
    categoriaChecklist: Paleta.cyan500,
    categoriaNota: Paleta.orange400,
    categoriaHora: Paleta.orange400,
    categoriaAlarme: Paleta.red400,
    categoriaCasa: Paleta.indigo400,
    categoriaCompras: Paleta.green500,
    categoriaComida: Paleta.orange400,
    categoriaCafe: Paleta.orange600,
    categoriaDinheiro: Paleta.green500,
    categoriaSaude: Paleta.red400,
    categoriaRemedio: Paleta.purple400,
    categoriaPet: Paleta.orange600,
    categoriaTreino: Paleta.blue400,
    categoriaViagem: Paleta.cyan500,
    categoriaCarro: Paleta.blue400,
    categoriaTelefone: Paleta.green500,
    categoriaAniversario: Paleta.purple400,
    categoriaEncomenda: Paleta.orange500,
    categoriaEstudo: Paleta.indigo400,
    categoriaLimpeza: Paleta.cyan500,
    categoriaPlanta: Paleta.green500,
    categoriaConserto: Paleta.teal500,
    categoriaMusica: Paleta.red400,
    categoriaFilme: Paleta.indigo400,
    categoriaFoto: Paleta.blue400,
    categoriaDocumento: Paleta.teal500,
    categoriaSono: Paleta.indigo400,
    categoriaFeito: Paleta.green500,
    categoriaAviso: Paleta.yellow500,
    categoriaEmail: Paleta.blue400,
    categoriaRepetir: Paleta.blue400,
    categoriaNuvem: Paleta.blue400,
    categoriaAgua: Paleta.blue400,
    categoriaGeral: Paleta.mint500,
    categoriaBebe: Paleta.purple400,
    categoriaCabelo: Paleta.red400,
    categoriaRoupa: Paleta.indigo400,
    categoriaLixo: Paleta.teal500,
    categoriaReuniao: Paleta.blue400,
    categoriaJogo: Paleta.purple400,
    categoriaPresente: Paleta.red400,
    categoriaChave: Paleta.orange600,
    categoriaComputador: Paleta.indigo400,
    categoriaChuva: Paleta.cyan500,
    categoriaOnibus: Paleta.orange400,
    categoriaBicicleta: Paleta.teal500,
    categoriaBola: Paleta.green500,
    categoriaEnergia: Paleta.orange500,
    categoriaBanho: Paleta.cyan500,
    categoriaPraia: Paleta.orange400,
    categoriaBar: Paleta.red400,
    categoriaFe: Paleta.purple400,
    categoriaInternet: Paleta.blue400,
    categoriaNatal: Paleta.green500,
    categoriaAnonovo: Paleta.indigo400,
    categoriaCarnaval: Paleta.purple400,
    categoriaPascoa: Paleta.cyan500,
    categoriaSaojoao: Paleta.orange500,
    categoriaBrasil: Paleta.green500,
    categoriaCoracao: Paleta.red400,
    categoriaVela: Paleta.orange600,
    categoriaPipa: Paleta.blue400,
    tecladoFundo: Paleta.neutral800,
    tecladoTecla: Paleta.neutral700,
    bgAtras: Color(0xFF000000),
    opacidadeBase: 0.36,
    opacidadeApoio: 0.56,
  );

  @override
  Cores copyWith({
    Color? bgCanvas,
    Color? surfaceContainer,
    Color? surfaceContainerHigh,
    Color? surfaceCard,
    Color? surfaceNoir,
    Color? textPrimary,
    Color? textSecondary,
    Color? accentPrimary,
    Color? accentOnPrimary,
    Color? borderSubtle,
    Color? feedbackDangerContainer,
    Color? feedbackOnDanger,
    Color? categoriaPessoal,
    Color? categoriaProjetos,
    Color? categoriaIdeias,
    Color? categoriaAgenda,
    Color? categoriaFeedback,
    Color? categoriaLeitura,
    Color? categoriaReferencias,
    Color? categoriaLembrete,
    Color? categoriaLocal,
    Color? categoriaChecklist,
    Color? categoriaNota,
    Color? categoriaHora,
    Color? categoriaAlarme,
    Color? categoriaCasa,
    Color? categoriaCompras,
    Color? categoriaComida,
    Color? categoriaCafe,
    Color? categoriaDinheiro,
    Color? categoriaSaude,
    Color? categoriaRemedio,
    Color? categoriaPet,
    Color? categoriaTreino,
    Color? categoriaViagem,
    Color? categoriaCarro,
    Color? categoriaTelefone,
    Color? categoriaAniversario,
    Color? categoriaEncomenda,
    Color? categoriaEstudo,
    Color? categoriaLimpeza,
    Color? categoriaPlanta,
    Color? categoriaConserto,
    Color? categoriaMusica,
    Color? categoriaFilme,
    Color? categoriaFoto,
    Color? categoriaDocumento,
    Color? categoriaSono,
    Color? categoriaFeito,
    Color? categoriaAviso,
    Color? categoriaEmail,
    Color? categoriaRepetir,
    Color? categoriaNuvem,
    Color? categoriaAgua,
    Color? categoriaGeral,
    Color? categoriaBebe,
    Color? categoriaCabelo,
    Color? categoriaRoupa,
    Color? categoriaLixo,
    Color? categoriaReuniao,
    Color? categoriaJogo,
    Color? categoriaPresente,
    Color? categoriaChave,
    Color? categoriaComputador,
    Color? categoriaChuva,
    Color? categoriaOnibus,
    Color? categoriaBicicleta,
    Color? categoriaBola,
    Color? categoriaEnergia,
    Color? categoriaBanho,
    Color? categoriaPraia,
    Color? categoriaBar,
    Color? categoriaFe,
    Color? categoriaInternet,
    Color? categoriaNatal,
    Color? categoriaAnonovo,
    Color? categoriaCarnaval,
    Color? categoriaPascoa,
    Color? categoriaSaojoao,
    Color? categoriaBrasil,
    Color? categoriaCoracao,
    Color? categoriaVela,
    Color? categoriaPipa,
    Color? tecladoFundo,
    Color? tecladoTecla,
    Color? bgAtras,
    double? opacidadeBase,
    double? opacidadeApoio,
  }) => Cores(
    bgCanvas: bgCanvas ?? this.bgCanvas,
    surfaceContainer: surfaceContainer ?? this.surfaceContainer,
    surfaceContainerHigh: surfaceContainerHigh ?? this.surfaceContainerHigh,
    surfaceCard: surfaceCard ?? this.surfaceCard,
    surfaceNoir: surfaceNoir ?? this.surfaceNoir,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    accentPrimary: accentPrimary ?? this.accentPrimary,
    accentOnPrimary: accentOnPrimary ?? this.accentOnPrimary,
    borderSubtle: borderSubtle ?? this.borderSubtle,
    feedbackDangerContainer: feedbackDangerContainer ?? this.feedbackDangerContainer,
    feedbackOnDanger: feedbackOnDanger ?? this.feedbackOnDanger,
    categoriaPessoal: categoriaPessoal ?? this.categoriaPessoal,
    categoriaProjetos: categoriaProjetos ?? this.categoriaProjetos,
    categoriaIdeias: categoriaIdeias ?? this.categoriaIdeias,
    categoriaAgenda: categoriaAgenda ?? this.categoriaAgenda,
    categoriaFeedback: categoriaFeedback ?? this.categoriaFeedback,
    categoriaLeitura: categoriaLeitura ?? this.categoriaLeitura,
    categoriaReferencias: categoriaReferencias ?? this.categoriaReferencias,
    categoriaLembrete: categoriaLembrete ?? this.categoriaLembrete,
    categoriaLocal: categoriaLocal ?? this.categoriaLocal,
    categoriaChecklist: categoriaChecklist ?? this.categoriaChecklist,
    categoriaNota: categoriaNota ?? this.categoriaNota,
    categoriaHora: categoriaHora ?? this.categoriaHora,
    categoriaAlarme: categoriaAlarme ?? this.categoriaAlarme,
    categoriaCasa: categoriaCasa ?? this.categoriaCasa,
    categoriaCompras: categoriaCompras ?? this.categoriaCompras,
    categoriaComida: categoriaComida ?? this.categoriaComida,
    categoriaCafe: categoriaCafe ?? this.categoriaCafe,
    categoriaDinheiro: categoriaDinheiro ?? this.categoriaDinheiro,
    categoriaSaude: categoriaSaude ?? this.categoriaSaude,
    categoriaRemedio: categoriaRemedio ?? this.categoriaRemedio,
    categoriaPet: categoriaPet ?? this.categoriaPet,
    categoriaTreino: categoriaTreino ?? this.categoriaTreino,
    categoriaViagem: categoriaViagem ?? this.categoriaViagem,
    categoriaCarro: categoriaCarro ?? this.categoriaCarro,
    categoriaTelefone: categoriaTelefone ?? this.categoriaTelefone,
    categoriaAniversario: categoriaAniversario ?? this.categoriaAniversario,
    categoriaEncomenda: categoriaEncomenda ?? this.categoriaEncomenda,
    categoriaEstudo: categoriaEstudo ?? this.categoriaEstudo,
    categoriaLimpeza: categoriaLimpeza ?? this.categoriaLimpeza,
    categoriaPlanta: categoriaPlanta ?? this.categoriaPlanta,
    categoriaConserto: categoriaConserto ?? this.categoriaConserto,
    categoriaMusica: categoriaMusica ?? this.categoriaMusica,
    categoriaFilme: categoriaFilme ?? this.categoriaFilme,
    categoriaFoto: categoriaFoto ?? this.categoriaFoto,
    categoriaDocumento: categoriaDocumento ?? this.categoriaDocumento,
    categoriaSono: categoriaSono ?? this.categoriaSono,
    categoriaFeito: categoriaFeito ?? this.categoriaFeito,
    categoriaAviso: categoriaAviso ?? this.categoriaAviso,
    categoriaEmail: categoriaEmail ?? this.categoriaEmail,
    categoriaRepetir: categoriaRepetir ?? this.categoriaRepetir,
    categoriaNuvem: categoriaNuvem ?? this.categoriaNuvem,
    categoriaAgua: categoriaAgua ?? this.categoriaAgua,
    categoriaGeral: categoriaGeral ?? this.categoriaGeral,
    categoriaBebe: categoriaBebe ?? this.categoriaBebe,
    categoriaCabelo: categoriaCabelo ?? this.categoriaCabelo,
    categoriaRoupa: categoriaRoupa ?? this.categoriaRoupa,
    categoriaLixo: categoriaLixo ?? this.categoriaLixo,
    categoriaReuniao: categoriaReuniao ?? this.categoriaReuniao,
    categoriaJogo: categoriaJogo ?? this.categoriaJogo,
    categoriaPresente: categoriaPresente ?? this.categoriaPresente,
    categoriaChave: categoriaChave ?? this.categoriaChave,
    categoriaComputador: categoriaComputador ?? this.categoriaComputador,
    categoriaChuva: categoriaChuva ?? this.categoriaChuva,
    categoriaOnibus: categoriaOnibus ?? this.categoriaOnibus,
    categoriaBicicleta: categoriaBicicleta ?? this.categoriaBicicleta,
    categoriaBola: categoriaBola ?? this.categoriaBola,
    categoriaEnergia: categoriaEnergia ?? this.categoriaEnergia,
    categoriaBanho: categoriaBanho ?? this.categoriaBanho,
    categoriaPraia: categoriaPraia ?? this.categoriaPraia,
    categoriaBar: categoriaBar ?? this.categoriaBar,
    categoriaFe: categoriaFe ?? this.categoriaFe,
    categoriaInternet: categoriaInternet ?? this.categoriaInternet,
    categoriaNatal: categoriaNatal ?? this.categoriaNatal,
    categoriaAnonovo: categoriaAnonovo ?? this.categoriaAnonovo,
    categoriaCarnaval: categoriaCarnaval ?? this.categoriaCarnaval,
    categoriaPascoa: categoriaPascoa ?? this.categoriaPascoa,
    categoriaSaojoao: categoriaSaojoao ?? this.categoriaSaojoao,
    categoriaBrasil: categoriaBrasil ?? this.categoriaBrasil,
    categoriaCoracao: categoriaCoracao ?? this.categoriaCoracao,
    categoriaVela: categoriaVela ?? this.categoriaVela,
    categoriaPipa: categoriaPipa ?? this.categoriaPipa,
    tecladoFundo: tecladoFundo ?? this.tecladoFundo,
    tecladoTecla: tecladoTecla ?? this.tecladoTecla,
    bgAtras: bgAtras ?? this.bgAtras,
    opacidadeBase: opacidadeBase ?? this.opacidadeBase,
    opacidadeApoio: opacidadeApoio ?? this.opacidadeApoio,
  );

  @override
  Cores lerp(Cores? other, double t) => other == null ? this : Cores(
    bgCanvas: Color.lerp(bgCanvas, other.bgCanvas, t)!,
    surfaceContainer: Color.lerp(surfaceContainer, other.surfaceContainer, t)!,
    surfaceContainerHigh: Color.lerp(surfaceContainerHigh, other.surfaceContainerHigh, t)!,
    surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
    surfaceNoir: Color.lerp(surfaceNoir, other.surfaceNoir, t)!,
    textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
    textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
    accentPrimary: Color.lerp(accentPrimary, other.accentPrimary, t)!,
    accentOnPrimary: Color.lerp(accentOnPrimary, other.accentOnPrimary, t)!,
    borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
    feedbackDangerContainer: Color.lerp(feedbackDangerContainer, other.feedbackDangerContainer, t)!,
    feedbackOnDanger: Color.lerp(feedbackOnDanger, other.feedbackOnDanger, t)!,
    categoriaPessoal: Color.lerp(categoriaPessoal, other.categoriaPessoal, t)!,
    categoriaProjetos: Color.lerp(categoriaProjetos, other.categoriaProjetos, t)!,
    categoriaIdeias: Color.lerp(categoriaIdeias, other.categoriaIdeias, t)!,
    categoriaAgenda: Color.lerp(categoriaAgenda, other.categoriaAgenda, t)!,
    categoriaFeedback: Color.lerp(categoriaFeedback, other.categoriaFeedback, t)!,
    categoriaLeitura: Color.lerp(categoriaLeitura, other.categoriaLeitura, t)!,
    categoriaReferencias: Color.lerp(categoriaReferencias, other.categoriaReferencias, t)!,
    categoriaLembrete: Color.lerp(categoriaLembrete, other.categoriaLembrete, t)!,
    categoriaLocal: Color.lerp(categoriaLocal, other.categoriaLocal, t)!,
    categoriaChecklist: Color.lerp(categoriaChecklist, other.categoriaChecklist, t)!,
    categoriaNota: Color.lerp(categoriaNota, other.categoriaNota, t)!,
    categoriaHora: Color.lerp(categoriaHora, other.categoriaHora, t)!,
    categoriaAlarme: Color.lerp(categoriaAlarme, other.categoriaAlarme, t)!,
    categoriaCasa: Color.lerp(categoriaCasa, other.categoriaCasa, t)!,
    categoriaCompras: Color.lerp(categoriaCompras, other.categoriaCompras, t)!,
    categoriaComida: Color.lerp(categoriaComida, other.categoriaComida, t)!,
    categoriaCafe: Color.lerp(categoriaCafe, other.categoriaCafe, t)!,
    categoriaDinheiro: Color.lerp(categoriaDinheiro, other.categoriaDinheiro, t)!,
    categoriaSaude: Color.lerp(categoriaSaude, other.categoriaSaude, t)!,
    categoriaRemedio: Color.lerp(categoriaRemedio, other.categoriaRemedio, t)!,
    categoriaPet: Color.lerp(categoriaPet, other.categoriaPet, t)!,
    categoriaTreino: Color.lerp(categoriaTreino, other.categoriaTreino, t)!,
    categoriaViagem: Color.lerp(categoriaViagem, other.categoriaViagem, t)!,
    categoriaCarro: Color.lerp(categoriaCarro, other.categoriaCarro, t)!,
    categoriaTelefone: Color.lerp(categoriaTelefone, other.categoriaTelefone, t)!,
    categoriaAniversario: Color.lerp(categoriaAniversario, other.categoriaAniversario, t)!,
    categoriaEncomenda: Color.lerp(categoriaEncomenda, other.categoriaEncomenda, t)!,
    categoriaEstudo: Color.lerp(categoriaEstudo, other.categoriaEstudo, t)!,
    categoriaLimpeza: Color.lerp(categoriaLimpeza, other.categoriaLimpeza, t)!,
    categoriaPlanta: Color.lerp(categoriaPlanta, other.categoriaPlanta, t)!,
    categoriaConserto: Color.lerp(categoriaConserto, other.categoriaConserto, t)!,
    categoriaMusica: Color.lerp(categoriaMusica, other.categoriaMusica, t)!,
    categoriaFilme: Color.lerp(categoriaFilme, other.categoriaFilme, t)!,
    categoriaFoto: Color.lerp(categoriaFoto, other.categoriaFoto, t)!,
    categoriaDocumento: Color.lerp(categoriaDocumento, other.categoriaDocumento, t)!,
    categoriaSono: Color.lerp(categoriaSono, other.categoriaSono, t)!,
    categoriaFeito: Color.lerp(categoriaFeito, other.categoriaFeito, t)!,
    categoriaAviso: Color.lerp(categoriaAviso, other.categoriaAviso, t)!,
    categoriaEmail: Color.lerp(categoriaEmail, other.categoriaEmail, t)!,
    categoriaRepetir: Color.lerp(categoriaRepetir, other.categoriaRepetir, t)!,
    categoriaNuvem: Color.lerp(categoriaNuvem, other.categoriaNuvem, t)!,
    categoriaAgua: Color.lerp(categoriaAgua, other.categoriaAgua, t)!,
    categoriaGeral: Color.lerp(categoriaGeral, other.categoriaGeral, t)!,
    categoriaBebe: Color.lerp(categoriaBebe, other.categoriaBebe, t)!,
    categoriaCabelo: Color.lerp(categoriaCabelo, other.categoriaCabelo, t)!,
    categoriaRoupa: Color.lerp(categoriaRoupa, other.categoriaRoupa, t)!,
    categoriaLixo: Color.lerp(categoriaLixo, other.categoriaLixo, t)!,
    categoriaReuniao: Color.lerp(categoriaReuniao, other.categoriaReuniao, t)!,
    categoriaJogo: Color.lerp(categoriaJogo, other.categoriaJogo, t)!,
    categoriaPresente: Color.lerp(categoriaPresente, other.categoriaPresente, t)!,
    categoriaChave: Color.lerp(categoriaChave, other.categoriaChave, t)!,
    categoriaComputador: Color.lerp(categoriaComputador, other.categoriaComputador, t)!,
    categoriaChuva: Color.lerp(categoriaChuva, other.categoriaChuva, t)!,
    categoriaOnibus: Color.lerp(categoriaOnibus, other.categoriaOnibus, t)!,
    categoriaBicicleta: Color.lerp(categoriaBicicleta, other.categoriaBicicleta, t)!,
    categoriaBola: Color.lerp(categoriaBola, other.categoriaBola, t)!,
    categoriaEnergia: Color.lerp(categoriaEnergia, other.categoriaEnergia, t)!,
    categoriaBanho: Color.lerp(categoriaBanho, other.categoriaBanho, t)!,
    categoriaPraia: Color.lerp(categoriaPraia, other.categoriaPraia, t)!,
    categoriaBar: Color.lerp(categoriaBar, other.categoriaBar, t)!,
    categoriaFe: Color.lerp(categoriaFe, other.categoriaFe, t)!,
    categoriaInternet: Color.lerp(categoriaInternet, other.categoriaInternet, t)!,
    categoriaNatal: Color.lerp(categoriaNatal, other.categoriaNatal, t)!,
    categoriaAnonovo: Color.lerp(categoriaAnonovo, other.categoriaAnonovo, t)!,
    categoriaCarnaval: Color.lerp(categoriaCarnaval, other.categoriaCarnaval, t)!,
    categoriaPascoa: Color.lerp(categoriaPascoa, other.categoriaPascoa, t)!,
    categoriaSaojoao: Color.lerp(categoriaSaojoao, other.categoriaSaojoao, t)!,
    categoriaBrasil: Color.lerp(categoriaBrasil, other.categoriaBrasil, t)!,
    categoriaCoracao: Color.lerp(categoriaCoracao, other.categoriaCoracao, t)!,
    categoriaVela: Color.lerp(categoriaVela, other.categoriaVela, t)!,
    categoriaPipa: Color.lerp(categoriaPipa, other.categoriaPipa, t)!,
    tecladoFundo: Color.lerp(tecladoFundo, other.tecladoFundo, t)!,
    tecladoTecla: Color.lerp(tecladoTecla, other.tecladoTecla, t)!,
    bgAtras: Color.lerp(bgAtras, other.bgAtras, t)!,
    opacidadeBase: lerpDouble(opacidadeBase, other.opacidadeBase, t)!,
    opacidadeApoio: lerpDouble(opacidadeApoio, other.opacidadeApoio, t)!,
  );
}

/// Estilos de texto do Figma. A cor vem de quem usa.
abstract final class Textos {
  /// Display/Dia
  static const displayDia = TextStyle(fontFamily: 'Google Sans Flex', fontSize: 50, height: 1.0, letterSpacing: -1.0, fontWeight: FontWeight.w700, fontVariations: [FontVariation('wght', 700)], leadingDistribution: TextLeadingDistribution.even);
  /// Título/Tela
  static const tituloTela = TextStyle(fontFamily: 'Google Sans Flex', fontSize: 40, height: 1.1, letterSpacing: -0.8, fontWeight: FontWeight.w700, fontVariations: [FontVariation('wght', 700)], leadingDistribution: TextLeadingDistribution.even);
  /// Título/Nota
  static const tituloNota = TextStyle(fontFamily: 'Google Sans Flex', fontSize: 32, height: 1.2, letterSpacing: -0.64, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)], leadingDistribution: TextLeadingDistribution.even);
  /// Destaque/Pílula
  static const destaquePilula = TextStyle(fontFamily: 'Google Sans Flex', fontSize: 28, height: 1.25, letterSpacing: -0.56, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)], leadingDistribution: TextLeadingDistribution.even);
  /// Título/Painel
  static const tituloPainel = TextStyle(fontFamily: 'Google Sans Flex', fontSize: 23, height: 1.22, letterSpacing: 0.0, fontWeight: FontWeight.w700, fontVariations: [FontVariation('wght', 700)], leadingDistribution: TextLeadingDistribution.even);
  /// Campo/Principal
  static const campoPrincipal = TextStyle(fontFamily: 'Google Sans Flex', fontSize: 20, height: 1.3, letterSpacing: 0.0, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)], leadingDistribution: TextLeadingDistribution.even);
  /// Corpo/Nota
  static const corpoNota = TextStyle(fontFamily: 'Google Sans Flex', fontSize: 17, height: 1.56, letterSpacing: 0.0, fontWeight: FontWeight.w500, fontVariations: [FontVariation('wght', 500)], leadingDistribution: TextLeadingDistribution.even);
  /// Item/Título
  static const itemTitulo = TextStyle(fontFamily: 'Google Sans Flex', fontSize: 16, height: 1.3, letterSpacing: 0.0, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)], leadingDistribution: TextLeadingDistribution.even);
  /// Botão/Rótulo
  static const botaoRotulo = TextStyle(fontFamily: 'Google Sans Flex', fontSize: 15, height: 1.3, letterSpacing: 0.0, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)], leadingDistribution: TextLeadingDistribution.even);
  /// Apoio/Texto
  static const apoioTexto = TextStyle(fontFamily: 'Google Sans Flex', fontSize: 14, height: 1.4, letterSpacing: 0.0, fontWeight: FontWeight.w500, fontVariations: [FontVariation('wght', 500)], leadingDistribution: TextLeadingDistribution.even);
  /// Apoio/Mínimo
  static const apoioMinimo = TextStyle(fontFamily: 'Google Sans Flex', fontSize: 12, height: 1.4, letterSpacing: 0.0, fontWeight: FontWeight.w500, fontVariations: [FontVariation('wght', 500)], leadingDistribution: TextLeadingDistribution.even);
  /// Código/Bloco
  static const codigoBloco = TextStyle(fontFamily: 'Google Sans Code', fontSize: 14, height: 1.55, letterSpacing: 0.0, fontWeight: FontWeight.w400, fontVariations: [FontVariation('wght', 400)], leadingDistribution: TextLeadingDistribution.even);
}
