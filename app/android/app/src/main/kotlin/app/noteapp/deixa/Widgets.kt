package app.noteapp.deixa

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.appwidget.AppWidgetProviderInfo
import android.content.ComponentName
import android.content.Context
import android.content.res.Configuration
import android.graphics.Color
import android.graphics.RectF
import android.graphics.drawable.Icon
import android.os.Build
import android.os.Bundle
import android.widget.RemoteViews
import org.json.JSONObject
import java.util.Calendar
import kotlin.math.min

/** Os formatos do Figma. A pessoa redimensiona e o widget pula pro mais perto. */
enum class Forma(val l: Float, val a: Float) {
    F1X2(184f, 84f), F1X4(384f, 84f), F2X2(184f, 184f), F2X4(384f, 184f), F4X4(384f, 384f);

    companion object {
        /** Medidas em dp. Três casas já ganham o formato de quatro. */
        fun de(l: Int, a: Int): Forma {
            val larga = l >= 280
            return when {
                a < 150 -> if (larga) F1X4 else F1X2
                !larga -> F2X2
                a < 330 -> F2X4
                else -> F4X4
            }
        }
    }
}

/**
 * Uma família de widget. [classes] começa pela que aparece no seletor. As
 * outras são de antes das famílias: somem do seletor, mas quem já está na
 * tela da pessoa continua vivo.
 */
enum class Tipo(
    val classes: List<Class<*>>, val padrao: Forma, val vai: String, val desenha: Tela.(Forma) -> Unit,
) {
    CABECALHO(listOf(Cabecalho::class.java, Cabecalho2x4::class.java), Forma.F2X4, "agenda", {
        when (it) {
            Forma.F1X2 -> cabecalhoP()
            Forma.F1X4 -> cabecalhoLongo()
            Forma.F2X2 -> cabecalhoM()
            Forma.F2X4 -> cabecalhoG()
            Forma.F4X4 -> cabecalhoGG()
        }
    }),
    AGENDA(listOf(Agenda::class.java, Agenda2x4::class.java, Proximo1x2::class.java), Forma.F2X4, "agenda", {
        when (it) {
            Forma.F1X2 -> proximoP()
            Forma.F1X4 -> proximoLongo()
            Forma.F2X2 -> proximoM()
            Forma.F2X4 -> agenda()
            Forma.F4X4 -> diaInteiro()
        }
    }),
    DIA(listOf(SeuDia::class.java, Dia2x2::class.java, Faltam1x2::class.java), Forma.F2X2, "agenda", {
        when (it) {
            Forma.F1X2 -> faltam()
            Forma.F1X4 -> diaLongo()
            Forma.F2X2, Forma.F2X4 -> seuDia()
            Forma.F4X4 -> diaInteiro()
        }
    }),
    CALENDARIO(listOf(Calendario::class.java), Forma.F2X4, "calendario", {
        when (it) {
            Forma.F1X2 -> data()
            Forma.F1X4 -> semanaLonga()
            Forma.F2X2 -> mesPequeno()
            Forma.F2X4 -> semana()
            Forma.F4X4 -> mes()
        }
    }),
    NOTAS(listOf(Notas::class.java, NotaFoto::class.java, Foto2x2::class.java), Forma.F2X4, "notas", {
        when (it) {
            Forma.F1X2, Forma.F1X4 -> notaLonga(it == Forma.F1X4)
            Forma.F2X2 -> if (!notaComFoto(notas().firstOrNull())) notaFixada()
            // Nos grandes cabem várias. A foto só toma tudo se a pessoa escolheu a nota.
            Forma.F2X4 -> if (!notaComFoto(escolhido.nota)) notasFixadas(2)
            Forma.F4X4 -> if (!notaComFoto(escolhido.nota)) notasFixadas(4)
        }
    }),
    CRIAR(listOf(Criar::class.java, Criar1x2::class.java), Forma.F1X2, "criar", {
        // Só vai até 2 × 2. Onde o launcher deixa passar disso, ajuda mais ver a agenda.
        when (it) {
            Forma.F2X4 -> agenda()
            Forma.F4X4 -> diaInteiro()
            else -> criar(it)
        }
    }),
}

abstract class Peca : AppWidgetProvider() {
    override fun onUpdate(c: Context, m: AppWidgetManager, ids: IntArray) = Widgets.desenha(c, m, tipo(), ids)

    /** Redimensionou: escolhe o formato de novo. */
    override fun onAppWidgetOptionsChanged(c: Context, m: AppWidgetManager, id: Int, o: Bundle) =
        Widgets.desenha(c, m, tipo(), intArrayOf(id))

    override fun onDeleted(c: Context, ids: IntArray) = Escolha.apaga(c, ids)
    override fun onRestored(c: Context, antes: IntArray, depois: IntArray) = Escolha.troca(c, antes, depois)

    /** O primeiro widget liga o relógio que troca o próximo e vira o dia. */
    override fun onEnabled(c: Context) = Alarmes.marca(c)
    private fun tipo() = Tipo.entries.first { javaClass in it.classes }
}

class Cabecalho : Peca()
class Agenda : Peca()
class SeuDia : Peca()
class Calendario : Peca()
class Notas : Peca()
class Criar : Peca()

// De antes das famílias. Podem sair antes de publicar.
class NotaFoto : Peca()
class Cabecalho2x4 : Peca()
class Agenda2x4 : Peca()
class Proximo1x2 : Peca()
class Dia2x2 : Peca()
class Faltam1x2 : Peca()
class Foto2x2 : Peca()
class Criar1x2 : Peca()

object Widgets {
    fun atualiza(c: Context) {
        val m = AppWidgetManager.getInstance(c) ?: return
        for (t in Tipo.entries) for (classe in t.classes) {
            val ids = m.getAppWidgetIds(ComponentName(c, classe))
            if (ids.isNotEmpty()) desenha(c, m, t, ids)
        }
    }

    /** Abre o pedido do sistema pra pôr o widget na tela inicial. */
    fun fixa(c: Context, t: Tipo): Boolean {
        val m = AppWidgetManager.getInstance(c) ?: return false
        if (Build.VERSION.SDK_INT < 26 || !m.isRequestPinAppWidgetSupported) return false
        return m.requestPinAppWidget(ComponentName(c, t.classes.first()), null, null)
    }

    fun desenha(c: Context, m: AppWidgetManager, t: Tipo, ids: IntArray) {
        val r = Retrato.le(c)
        for (id in ids) {
            val (l, a) = medida(m, t, id)
            m.updateAppWidget(id, monta(c, t, r, l, a, escolhido = Escolha.de(c, r, id)))
        }
    }

    private fun medida(m: AppWidgetManager, t: Tipo, id: Int): Pair<Int, Int> {
        // Em pé, o Android usa a menor largura e a maior altura.
        val o = m.getAppWidgetOptions(id)
        val l = o.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH).takeIf { it > 0 } ?: t.padrao.l.toInt()
        val a = o.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT).takeIf { it > 0 } ?: t.padrao.a.toInt()
        return l to a
    }

    /** De que família é este widget. Nulo se não é do Deixa. */
    fun tipo(c: Context, id: Int): Tipo? {
        val p = AppWidgetManager.getInstance(c)?.getAppWidgetInfo(id)?.provider ?: return null
        if (p.packageName != c.packageName) return null
        return Tipo.entries.firstOrNull { t -> t.classes.any { it.name == p.className } }
    }

    /** Na Agenda grande aparece o dia todo, e o lembrete escolhido não tem lugar. */
    fun mostraLista(c: Context, t: Tipo, id: Int): Boolean {
        val m = AppWidgetManager.getInstance(c) ?: return false
        val (l, a) = medida(m, t, id)
        return t == Tipo.AGENDA && Forma.de(l, a).let { it == Forma.F2X4 || it == Forma.F4X4 }
    }

    /**
     * Prévia do seletor desenhada pelo próprio widget, com o dia de exemplo do
     * Figma. Antes do Android 15 vale a imagem parada do XML.
     */
    fun previas(c: Context) {
        if (Build.VERSION.SDK_INT < 35) return
        val r = Retrato.amostra(c)
        if (!r.j.has("cores")) return
        val noite = r.escuro(noite(c))
        val prefs = c.getSharedPreferences("widgets", Context.MODE_PRIVATE)
        val m = AppWidgetManager.getInstance(c) ?: return
        val versao = c.packageManager.getPackageInfo(c.packageName, 0).lastUpdateTime
        for (t in Tipo.entries) {
            // O sistema limita quantas trocas por hora: só manda o que mudou.
            val marca = "$versao $noite ${r.nome} ${r.j.optString("foto")}"
            if (prefs.getString(t.name, "") == marca) continue
            val foi = m.setWidgetPreview(
                ComponentName(c, t.classes.first()), AppWidgetProviderInfo.WIDGET_CATEGORY_HOME_SCREEN,
                monta(c, t, r, t.padrao.l.toInt(), t.padrao.a.toInt(), toque = false),
            )
            if (foi) prefs.edit().putString(t.name, marca).apply()
        }
    }

    private fun noite(c: Context) = c.resources.configuration.uiMode and
        Configuration.UI_MODE_NIGHT_MASK == Configuration.UI_MODE_NIGHT_YES

    /** O desenho pronto, sem os toques. */
    fun pinta(
        c: Context, t: Tipo, r: Retrato, l: Int, a: Int, escuro: Boolean, escolhido: Escolhido = Escolhido(),
    ): Tela {
        val k = min(c.resources.displayMetrics.density, 1200f / maxOf(l, a))
        val f = Forma.de(l, a)
        val tela = Tela(c, l * k, a * k, f.l, f.a, r, escuro, escolhido)
        if (r.j.has("cores")) t.desenha(tela, f) else tela.vazio()
        return tela
    }

    private fun monta(
        c: Context, t: Tipo, r: Retrato, l: Int, a: Int, toque: Boolean = true, escolhido: Escolhido = Escolhido(),
    ): RemoteViews {
        val d = c.resources.displayMetrics.density
        val escuro = r.escuro(noite(c))
        val tela = pinta(c, t, r, l, a, escuro, escolhido)
        val v = RemoteViews(c.packageName, R.layout.widget)
        if (Build.VERSION.SDK_INT >= 31 && r.segueCelular) {
            // Vão os dois desenhos: o celular escurece e o widget troca junto, sem esperar o app.
            val outro = Icon.createWithBitmap(pinta(c, t, r, l, a, !escuro, escolhido).bitmap)
            val este = Icon.createWithBitmap(tela.bitmap)
            v.setIcon(R.id.imagem, "setImageIcon", if (escuro) outro else este, if (escuro) este else outro)
        } else {
            v.setImageViewBitmap(R.id.imagem, tela.bitmap)
        }
        if (!toque) return v
        v.setOnClickPendingIntent(R.id.imagem, Avisos.abre(c, t.vai))
        v.setContentDescription(R.id.imagem, "Deixa")
        v.removeAllViews(R.id.zonas)
        for (z in tela.zonas) v.addView(R.id.zonas, zona(c, z, l * d / tela.w, l * d, a * d))
        return v
    }

    private fun zona(c: Context, z: Zona, e: Float, l: Float, a: Float): RemoteViews {
        val v = RemoteViews(c.packageName, R.layout.zona)
        fun px(x: Float) = x.toInt().coerceAtLeast(0)
        v.setViewPadding(
            R.id.zona, px(z.r.left * e), px(z.r.top * e), px(l - z.r.right * e), px(a - z.r.bottom * e),
        )
        val vai: PendingIntent = if (z.acao != null) Alarmes.acao(c, z.acao, z.item!!.id, z.item.quando)
        else Avisos.abre(c, z.vai!!)
        v.setOnClickPendingIntent(R.id.clique, vai)
        v.setContentDescription(R.id.clique, z.fala)
        return v
    }
}

// Conta que os desenhos usam

private val Tela.agora: Long get() = retrato.agora

private fun Tela.hoje() = retrato.doDia(retrato.hoje).filter { !it.diaInteiro }

/** O próximo de hoje, se ainda houver. */
private fun Tela.proximoHoje() = hoje().firstOrNull { !it.feito && it.quando > agora }

/** O lembrete escolhido pra este widget, ou o próximo. */
private fun Tela.vez() = escolhido.vez ?: retrato.proximo(agora)

/** As notas na ordem do app, com a escolhida pra este widget na frente. */
private fun Tela.notas(): List<JSONObject> {
    val e = escolhido.nota ?: return retrato.notas
    return listOf(e) + retrato.notas.filter { it.getString("id") != e.getString("id") }
}

private fun Tela.titulo(i: Item, x: Float, y: Float, tam: Float, peso: Int, max: Float) =
    texto(i.titulo, x, y, letra(tam, peso, if (i.feito) c.apoio else c.texto), max, riscado = i.feito)

/** A mesma conta do Início: o que ainda falta hoje. Compromisso que já começou não conta. */
private fun Tela.faltamHoje() = hoje().filter { !it.feito && (!it.evento || it.quando > agora) }

private fun ainda(n: Int) = if (n == 1) "falta 1" else "faltam $n"

private fun quantos(n: Int) = if (n == 1) "1 lembrete" else "$n lembretes"

private fun Tela.alvo(i: Item) = if (i.evento) "agenda" else "lembrete:${i.chave}"

private fun Tela.quando(i: Item): String {
    val falta = i.quando - agora
    return if (i.feito) "feito"
    else if (falta <= 0) "atrasado"
    else if (Dias.mesmo(Dias.de(i.quando), retrato.hoje)) Dias.quantoFalta(falta)
    else Dias.falado(i.quando, retrato.hoje).lowercase()
}

/** Antes de o app abrir pela primeira vez não há cores nem dados. */
private fun Tela.vazio() {
    caixa(RectF(0f, 0f, w, h), Color.BLACK, 28f)
    val l = letra(15f, 600, Color.WHITE)
    centro("Abra o Deixa", w / 2, h / 2 - 9, l)
}

// 1 × 2

private fun Tela.cabecalhoP() {
    fundoNoir()
    val p = proximoHoje()
    val l = letra(15f, 600, c.cinza)
    val y = h / 2 - 29
    if (p != null) {
        texto("O próximo é ${Dias.crase(p.quando)}", 16f, y, l)
        frase("", Dias.hora(p.quando), 16f, y + 24, 34f, 19f, w - 32, "hora", hora = true)
    } else {
        val n = faltamHoje().size
        val livre = hoje().isEmpty()
        texto(if (livre) "Hoje seu dia está" else if (n == 0) "Hoje foi" else "Ainda", 16f, y, l, w - 28)
        val fim = if (livre) "livre" else if (n == 0) "tudo feito" else ainda(n)
        frase("", fim, 16f, y + 24, 34f, 19f, w - 32, if (n == 0) "feito" else "lembrete")
    }
}

private fun Tela.proximoP() {
    fundo()
    val p = vez()
    duotone(p?.icone ?: "agenda", 16f, h / 2 - 15, 30f, semCor = p?.feito == true)
    val hoje = p != null && Dias.mesmo(Dias.de(p.quando), retrato.hoje)
    val t = when {
        p == null -> "Dia livre"
        hoje -> Dias.hora(p.quando)
        else -> "${Dias.falado(p.quando, retrato.hoje)} ${Dias.hora(p.quando)}"
    }
    texto(t, 58f, h / 2 - 22, letra(if (hoje) 20f else 16f, 700, c.texto), w - 70)
    texto(
        p?.titulo ?: "Nada marcado", 58f, h / 2 + 4, letra(14f, 500, c.apoio), w - 70, riscado = p?.feito == true,
    )
    if (p != null) zonas += Zona(RectF(0f, 0f, w, h), p.titulo, alvo(p))
}

/** Lado a lado quando é largo, um em cima do outro quando é quadrado. */
private fun Tela.criar(f: Forma) {
    fundo()
    val empilha = f == Forma.F2X2
    val deitado = f == Forma.F1X4 || empilha
    val um = if (empilha) RectF(10f, 10f, w - 10, h / 2 - 1) else RectF(10f, 10f, w / 2 - 1, h - 10)
    val dois = if (empilha) RectF(10f, h / 2 + 1, w - 10, h - 10) else RectF(w / 2 + 1, 10f, w - 10, h - 10)
    for ((i, x) in listOf(
        Triple("Lembrete", Lucide.DIA, "criar") to um, Triple("Nota", Lucide.NOTA, "criarNota") to dois,
    )) {
        val nota = i.first == "Nota"
        val (ini, fim) = if (nota) 8f to 18f else 18f to 8f
        val cor = if (empilha) botao(x, !nota, ini, ini, fim, fim) else botao(x, !nota, ini, fim, fim, ini)
        val y = x.centerY()
        if (deitado) {
            val l = letra(16f, 600, cor)
            val ini0 = x.centerX() - (30 + l.measureText(i.first)) / 2
            lucide(i.second, ini0, y - 10.5f, 21f, cor)
            texto(i.first, ini0 + 30, y - 10, l)
        } else {
            lucide(i.second, x.centerX() - 10.5f, y - 20, 21f, cor)
            centro(i.first, x.centerX(), y + 4, letra(13f, 600, cor))
        }
        zonas += Zona(x, "Criar ${i.first.lowercase()}", i.third)
    }
}

private fun Tela.faltam() {
    fundo()
    val n = hoje().count { !it.feito }
    val l = letra(46f, 700, c.texto, -.02f)
    val x = 18 + texto("$n", 18f, h / 2 - 29, l) + 12
    texto(if (n == 1) "lembrete" else "lembretes", x, h / 2 - 19, letra(16f, 600, c.texto), w - x - 8)
    texto(if (n == 1) "falta hoje" else "faltam hoje", x, h / 2 + 2, letra(14f, 500, c.apoio), w - x - 8)
}

/** Número grande com duas linhas do lado. Devolve onde o texto acaba. */
private fun Tela.numero(n: String, cima: String, baixo: String, max: Float): Float {
    val x = 18 + texto(n, 18f, h / 2 - 29, letra(46f, 700, c.texto, -.02f)) + 12
    val a = texto(cima, x, h / 2 - 19, letra(16f, 600, c.texto), max - x)
    val b = texto(baixo, x, h / 2 + 2, letra(14f, 500, c.apoio), max - x)
    return x + maxOf(a, b)
}

private fun Tela.data() {
    fundo()
    val hj = retrato.hoje
    numero("${hj[Calendar.DAY_OF_MONTH]}", Dias.semanaInteira(hj), Dias.mes(hj), w - 8)
}

/** A nota do topo numa linha. */
private fun Tela.notaLonga(longa: Boolean) {
    fundo()
    val n = notas().firstOrNull()
    val m = h / 2
    duotone(n?.getString("icone") ?: "nota", 16f, m - 15, 30f)
    val fixa = longa && n?.optBoolean("fixada") == true
    val max = w - 70 - if (fixa) 34 else 0
    texto(n?.getString("titulo") ?: "Nenhuma nota", 58f, m - 21, letra(if (longa) 17f else 15f, 700, c.texto), max)
    val q = n?.getLong("mudouEm")
    val apoio = when {
        n == null -> "Toque pra escrever"
        longa && n.optString("resumo").isNotEmpty() -> n.getString("resumo")
        else -> Dias.falado(q!!, retrato.hoje)
    }
    texto(apoio, 58f, m + 3, letra(14f, 500, c.apoio), max)
    if (fixa) lucide(Lucide.FIXA, w - 38, m - 9, 18f, c.apoio)
    zonas += if (n == null) Zona(RectF(0f, 0f, w, h), "Criar nota", "criarNota")
    else Zona(RectF(0f, 0f, w, h), n.getString("titulo"), "nota:${n.getString("id")}")
}

// 1 × 4

private fun Tela.cabecalhoLongo() {
    fundoNoir()
    val x = 20 + dia(20f, h / 2 - 25, 40f, c.claro) + 18
    resumo(x, h / 2 - 31, 29f, 16.5f, 33f, w - x - 12, 0f)
}

private fun Tela.proximoLongo() {
    fundo()
    val p = vez()
    val m = h / 2
    duotone(p?.icone ?: "agenda", 18f, m - 17, 34f, semCor = p?.feito == true)
    val max = w - 68 - (if (p == null || p.evento) 18 else 62)
    if (p != null) titulo(p, 68f, m - 22, 18f, 700, max)
    else texto("Dia livre", 68f, m - 22, letra(18f, 700, c.texto), max)
    texto(
        p?.let { "${Dias.hora(it.quando)} · ${quando(it)}" } ?: "Nada marcado", 68f, m + 4, letra(14f, 500, c.apoio), max,
    )
    if (p == null) return
    zonas += Zona(RectF(0f, 0f, w, h), p.titulo, alvo(p))
    concluir(p, w - 48, m - 14, 28f, 16f)
}

private fun Tela.diaLongo() {
    fundo()
    val l = hoje().filter { !it.evento }
    val f = l.count { it.feito }
    val n = l.size - f
    val x = when {
        l.isEmpty() -> numero("0", "Dia livre", "Nada marcado", w - 150)
        n == 0 -> numero("$f", if (f == 1) "feito" else "feitos", "hoje", w - 150)
        else -> numero("$n", if (n == 1) "lembrete" else "lembretes", if (n == 1) "falta hoje" else "faltam hoje", w - 150)
    } + 24
    progresso(l.size, f, x, h / 2 - 5, w - 20 - x, 10f)
}

private fun Tela.semanaLonga() {
    fundo()
    diasDaSemana(9f, h - 9)
}

// 2 × 2

private fun Tela.dia(x: Float, y: Float, tam: Float, cor: Int) =
    texto(Dias.semana(retrato.hoje).replaceFirstChar(Char::uppercase), x, y, letra(tam, 700, cor, -.02f))

private fun Tela.cabecalhoM() {
    fundoNoir()
    dia(16f, 16f, 32f, c.claro)
    val n = faltamHoje().size
    val p = proximoHoje()
    if (hoje().isEmpty()) return frase("Dia", "livre", 16f, h - 50, 34f, 15.5f, w - 26, "feito")
    if (n == 0) return frase("Tudo", "feito", 16f, h - 50, 34f, 15.5f, w - 26, "feito")
    frase(if (n == 1) "Hoje tem" else "Hoje são", "$n", 16f, h - 90, 34f, 15.5f, w - 26, "lembrete")
    if (p != null) frase("Próximo", Dias.hora(p.quando), 16f, h - 50, 34f, 15.5f, w - 24, "hora", hora = true)
    else frase("Ainda", ainda(n), 16f, h - 50, 34f, 15.5f, w - 26, "lembrete")
}

private fun Tela.proximoM() {
    fundo()
    val p = vez()
    val l = letra(15f, 600, c.apoio)
    if (p == null) {
        duotone("agenda", 18f, 18f, 34f)
        texto("Dia livre", 18f, h - 57, letra(17f, 700, c.texto))
        texto("Nada marcado", 18f, h - 34, letra(13f, 500, c.apoio))
        return
    }
    val oProximo = escolhido.vez == null && Dias.mesmo(Dias.de(p.quando), retrato.hoje)
    texto("${if (oProximo) "O próximo é" else Dias.falado(p.quando, retrato.hoje)} ${Dias.crase(p.quando)}", 18f, 18f, l)
    frase("", Dias.hora(p.quando), 18f, 44f, 40f, 23f, w - 36, "hora", hora = true)
    val max = w - 36 - (if (p.evento) 0 else 36)
    titulo(p, 18f, h - 57, 17f, 700, max)
    texto(quando(p).replaceFirstChar(Char::uppercase), 18f, h - 34, letra(13f, 500, c.apoio), max)
    zonas += Zona(RectF(0f, 0f, w, h), p.titulo, alvo(p))
    concluir(p, w - 46, h - 46, 28f, 14f)
}

/** Um pedaço por lembrete do dia, até 12. */
private fun Tela.progresso(total: Int, feitos: Int, x: Float, y: Float, larg: Float, alt: Float) {
    val n = total.coerceIn(1, 12)
    val vao = 2.4f
    val cada = (larg - vao * (n - 1)) / n
    val cheias = if (total == 0) 0 else Math.round(feitos * n / total.toFloat())
    for (i in 0 until n) {
        val px = x + i * (cada + vao)
        caixa(RectF(px, y, px + cada, y + alt), if (i < cheias) c.acento else c.container, alt / 2)
    }
}

private fun Tela.seuDia() {
    fundo()
    dia(18f, 16f, 32f, c.texto)
    val hj = retrato.hoje
    direita("${hj[Calendar.DAY_OF_MONTH]} ${Dias.mesCurto(hj)}", w - 18, 27f, letra(14f, 600, c.apoio))
    val l = hoje().filter { !it.evento }
    val f = l.count { it.feito }
    texto(
        if (l.isEmpty()) "Dia livre" else "$f de ${l.size} ${if (f == 1) "feito" else "feitos"}", 18f, h - 81, letra(17f, 700, c.texto), w - 36,
    )
    progresso(l.size, f, 18f, h - 51, w - 36, 8f)
    val p = proximoHoje()
    texto(
        when {
            p != null -> "Próximo ${Dias.crase(p.quando)} ${Dias.hora(p.quando)}"
            l.isEmpty() -> "Nada marcado"
            f == l.size -> "Tudo feito"
            else -> "Nada mais pra hoje"
        },
        18f, h - 34, letra(13f, 500, c.apoio), w - 36,
    )
}

/** O mês inteiro, só com os números. */
private fun Tela.mesPequeno() {
    fundo()
    val hj = Dias.zera(retrato.hoje)
    texto(Dias.mes(hj).replaceFirstChar(Char::uppercase), 18f, 13f, letra(16f, 700, c.texto), w - 36)
    val primeiro = (hj.clone() as Calendar).apply { set(Calendar.DAY_OF_MONTH, 1) }
    val pula = primeiro[Calendar.DAY_OF_WEEK] - 1
    val dias = hj.getActualMaximum(Calendar.DAY_OF_MONTH)
    val cada = (w - 24) / 7
    val alt = (h - 52) / ((pula + dias + 6) / 7)
    for (i in 0..6) centro(Dias.curtos[i].take(1), 12 + cada * (i + .5f), 33f, letra(9.5f, 600, c.apoio))
    val lado = min(alt, cada) - 1
    for (n in 1..dias) {
        val pos = pula + n - 1
        val x = 12 + cada * (pos % 7 + .5f)
        val y = 45 + alt * (pos / 7 + .5f)
        val ativo = n == hj[Calendar.DAY_OF_MONTH]
        if (ativo) caixa(RectF(x - lado / 2, y - lado / 2, x + lado / 2, y + lado / 2), c.acento, 7f)
        val tem = retrato.doDia(Dias.soma(primeiro, n - 1)).any { !it.feito }
        centro("$n", x, y - 7.2f, letra(11.5f, if (tem || ativo) 700 else 500, if (ativo) c.sobreAcento else if (tem) c.texto else c.apoio))
    }
}

private fun Tela.notaFixada() {
    fundo()
    val n = notas().firstOrNull()
    if (n == null) {
        duotone("nota", 18f, 18f, 30f)
        texto("Nenhuma nota", 18f, h - 80, letra(17f, 700, c.texto), w - 36)
        paragrafo("Toque pra escrever a primeira", 18f, h - 56, letra(14f, 500, c.apoio), w - 36, 2, 19f)
        zonas += Zona(RectF(0f, 0f, w, h), "Criar nota", "criarNota")
        return
    }
    duotone(n.getString("icone"), 18f, 18f, 30f)
    if (n.optBoolean("fixada")) lucide(Lucide.FIXA, w - 36, 18f, 18f, c.apoio)
    texto(n.getString("titulo"), 18f, h - 80, letra(17f, 700, c.texto), w - 36)
    paragrafo(n.optString("resumo"), 18f, h - 56, letra(14f, 500, c.apoio), w - 36, 2, 19f)
    zonas += Zona(RectF(0f, 0f, w, h), n.getString("titulo"), "nota:${n.getString("id")}")
}

/** A mesma nota de outro jeito: com foto, ela ocupa o widget. Falso se não tem ou não abriu. */
private fun Tela.notaComFoto(n: JSONObject?): Boolean {
    val b = n?.optString("foto")?.takeIf { it.isNotEmpty() }?.let(::abreFoto) ?: return false
    foto(b, RectF(0f, 0f, w, h), 28f)
    caixa(RectF(10f, h - 63, w - 10, h - 10), Color.argb(150, 20, 20, 20), 18f)
    texto(n.getString("titulo"), 22f, h - 54, letra(14f, 600, Color.WHITE), w - 44)
    val f = n.optInt("fotos", 1)
    texto(
        "${Dias.falado(n.getLong("mudouEm"), retrato.hoje)} · ${if (f == 1) "1 foto" else "$f fotos"}",
        22f, h - 35, letra(12f, 500, Color.WHITE), w - 44,
    )
    zonas += Zona(RectF(0f, 0f, w, h), n.getString("titulo"), "nota:${n.getString("id")}")
    return true
}

// 2 × 4

/** As três linhas do cabeçalho do app. */
private fun Tela.linhas(x: Float, y: Float, alt: Float, tam: Float, passo: Float, max: Float, aperto: Float) {
    val oi = Dias.saudacao(retrato.hoje)
    if (retrato.nome.isEmpty()) frase("", oi, x, y, alt, tam, max, foto = true, aperto = aperto)
    else frase("$oi,", retrato.nome, x, y, alt, tam, max, foto = true, aperto = aperto)
    resumo(x, y + passo, alt, tam, passo, max, aperto)
}

private fun Tela.resumo(x: Float, y: Float, alt: Float, tam: Float, passo: Float, max: Float, aperto: Float) {
    val l = faltamHoje()
    val p = proximoHoje()
    if (hoje().isEmpty()) return frase("Hoje seu dia está", "livre", x, y, alt, tam, max, "feito", aperto = aperto)
    if (l.isEmpty()) return frase("Hoje foi", "tudo feito", x, y, alt, tam, max, "feito", aperto = aperto)
    // Um só fala o nome, igual ao Início.
    if (l.size == 1) frase("Hoje tem", l[0].titulo, x, y, alt, tam, max, l[0].icone, aperto = aperto)
    else frase("Hoje são", quantos(l.size), x, y, alt, tam, max, "lembrete", aperto = aperto)
    if (p != null) frase(
        "O próximo é ${Dias.crase(p.quando)}", Dias.hora(p.quando), x, y + passo, alt, tam, max, "hora", hora = true, aperto = aperto,
    )
    else frase("Ainda", ainda(l.size), x, y + passo, alt, tam, max, "lembrete", aperto = aperto)
}

private fun Tela.cabecalhoG() {
    fundoNoir()
    linhas(20f, h / 2 - 69, 42f, 24f, 48f, w - 36, 0f)
}

/** Linha da agenda: hora, desenho, título e quadradinho. */
private fun Tela.linha(i: Item, x: Float, y: Float, l: Float, alt: Float) {
    val m = y + alt / 2
    texto(if (i.diaInteiro) "Dia" else Dias.hora(i.quando), x, m - 8, letra(13f, 500, c.apoio))
    duotone(i.icone, x + 49, m - 11, 22f, semCor = i.feito)
    val fim = if (i.evento) x + l else x + l - 32
    texto(
        i.titulo, x + 82, m - 9.5f, letra(15f, 600, if (i.feito) c.apoio else c.texto), fim - x - 82, riscado = i.feito,
    )
    zonas += Zona(RectF(x, y, fim, y + alt), i.titulo, alvo(i))
    concluir(i, x + l - 22, m - 11, 22f, 12f)
}

private fun Tela.livre(cx: Float, cy: Float, hoje: Boolean) {
    duotone("agenda", cx - 15, cy - 34, 30f)
    centro(if (hoje) "Dia livre" else "Nada marcado", cx, cy + 4, letra(15f, 600, c.texto))
}

private fun Tela.agenda() {
    fundo()
    dia(18f, 18f, 32f, c.texto)
    val hj = retrato.hoje
    texto("${hj[Calendar.DAY_OF_MONTH]} ${Dias.mesCurto(hj)}", 18f, 60f, letra(14f, 600, c.apoio))
    val b = RectF(18f, h - 66, 82f, h - 18)
    lucide(Lucide.MAIS, 40f, h - 52, 20f, botao(b, true, 18f, 18f, 18f, 18f))
    zonas += Zona(b, "Criar lembrete", "criar")
    val cabe = ((h - 40) / 48).toInt().coerceAtLeast(1)
    val l = proximos(cabe)
    if (l.isEmpty()) return livre((108 + w) / 2, h / 2, true)
    val alt = (h - 40) / cabe
    l.forEachIndexed { k, i ->
        linha(i, 108f, 20 + k * alt, w - 126, alt)
        if (k < l.size - 1) tracejado(108f, 20 + (k + 1) * alt, w - 18)
    }
}

/** Os de hoje que ainda importam. Se sobrar espaço, mostra os já feitos. */
private fun Tela.proximos(n: Int): List<Item> {
    val l = retrato.doDia(retrato.hoje)
    if (l.size <= n) return l
    val abertos = l.filter { !it.feito }.takeLast(l.size)
    val falta = (n - abertos.size).coerceAtLeast(0)
    return (l.filter { it.feito }.takeLast(falta) + abertos).sortedBy { it.quando }.take(n)
}

/** Duas lado a lado, ou quatro em grade. */
private fun Tela.notasFixadas(max: Int) {
    fundo()
    val l = notas().take(max)
    if (l.isEmpty()) {
        duotone("nota", w / 2 - 15, h / 2 - 34, 30f)
        centro("Nenhuma nota ainda", w / 2, h / 2 + 4, letra(15f, 600, c.texto))
        zonas += Zona(RectF(0f, 0f, w, h), "Criar nota", "criarNota")
        return
    }
    // No quadrado grande, duas notas ficam uma em cima da outra.
    val colunas = if (l.size == 1 || max == 4 && l.size == 2) 1 else 2
    val fileiras = (l.size + colunas - 1) / colunas
    val alt = (h - 20 - 8 * (fileiras - 1)) / fileiras
    l.forEachIndexed { k, n ->
        val ultima = k == l.size - 1 && l.size % colunas == 1
        val cada = if (colunas == 1 || ultima) w - 20 else (w - 28) / 2
        val y = 10 + k / colunas * (alt + 8)
        val x0 = 10 + k % colunas * (cada + 8)
        val r = RectF(x0, y, x0 + cada, y + alt)
        caixa(r, c.container, 18f)
        val x = r.left + 14
        duotone(n.getString("icone"), x, y + 14, 26f)
        if (n.optBoolean("fixada")) lucide(Lucide.FIXA, r.right - 30, y + 14, 16f, c.apoio)
        texto(n.getString("titulo"), x, r.bottom - 84, letra(15f, 600, c.texto), cada - 28)
        paragrafo(n.optString("resumo"), x, r.bottom - 63, letra(13f, 500, c.apoio), cada - 28, 2, 17f)
        val q = n.getLong("mudouEm")
        texto("${Dias.falado(q, retrato.hoje)} · ${Dias.hora(q)}", x, r.bottom - 27, letra(12f, 500, c.apoio), cada - 28)
        zonas += Zona(r, n.getString("titulo"), "nota:${n.getString("id")}")
    }
}

/** Até três pontos, na cor dos ícones do dia. */
private fun Tela.pontos(d: Calendar, cx: Float, y: Float, ativo: Boolean) {
    val cores = retrato.doDia(d).map { corDoIcone(it.icone) }.distinct().take(3)
    val x = cx - (cores.size * 6 - 2) / 2f + 2
    cores.forEachIndexed { i, cor -> bola(x + i * 6, y + 2, 2f, if (ativo) c.sobreAcento else cor) }
}

/** Próximo lembrete numa faixa cinza, embaixo da semana e do mês. */
private fun Tela.faixa(r: RectF, apoio: (Item) -> String) {
    caixa(r, c.container, 18f)
    val p = retrato.proximo(agora)
    val m = r.centerY()
    duotone(p?.icone ?: "agenda", r.left + 16, m - 13, 26f)
    val max = r.width() - 54 - (if (p == null || p.evento) 16 else 54)
    texto(p?.titulo ?: "Nada marcado", r.left + 54, m - 18, letra(15f, 600, c.texto), max)
    texto(p?.let(apoio) ?: "Toque pra criar um lembrete", r.left + 54, m + 2, letra(13f, 500, c.apoio), max)
    zonas += Zona(r, p?.titulo ?: "Criar lembrete", p?.let { alvo(it) } ?: "criar")
    if (p != null) concluir(p, r.right - 42, m - 13, 26f, 14f)
}

/** Os sete dias, de [y] até [ate]. */
private fun Tela.diasDaSemana(y: Float, ate: Float) {
    val hj = Dias.zera(retrato.hoje)
    val seg = Dias.soma(hj, -((hj[Calendar.DAY_OF_WEEK] + 5) % 7))
    val cada = (w - 34) / 7
    val m = (y + ate) / 2
    for (i in 0..6) {
        val d = Dias.soma(seg, i)
        val x = 17 + i * cada
        val r = RectF(x, y, x + cada, ate)
        val ativo = Dias.mesmo(d, hj)
        if (ativo) caixa(r, c.acento, 18f)
        centro("${d[Calendar.DAY_OF_MONTH]}", r.centerX(), m - 23, letra(18f, 700, if (ativo) c.sobreAcento else c.texto))
        centro(Dias.semana(d), r.centerX(), m + 2, letra(12f, 600, if (ativo) c.sobreAcento else c.apoio))
        pontos(d, r.centerX(), m + 19, ativo)
        zonas += Zona(r, "Dia ${d[Calendar.DAY_OF_MONTH]}", "agenda:${Dias.chave(d)}")
    }
}

private fun Tela.semana() {
    fundo()
    diasDaSemana(16f, h - 102)
    faixa(RectF(16f, h - 78, w - 16, h - 16)) { "${Dias.hora(it.quando)} · ${quando(it)}" }
}

// 4 × 4

private fun Tela.cabecalhoGG() {
    fundoNoir()
    dia(22f, 22f, 40f, c.claro)
    val hj = retrato.hoje
    val l = letra(15f, 600, c.cinza)
    direita("${hj[Calendar.DAY_OF_MONTH]} de ${Dias.mes(hj)}", w - 22, 27f, l)
    direita("${hj[Calendar.YEAR]}", w - 22, 47f, l)
    linhas(22f, 72 + (h - 144) / 2 - 78, 48f, 27f, 54f, w - 40, -.02f)
    val m = w / 2
    for ((i, r) in listOf(
        Triple("Lembrete", Lucide.DIA, "criar") to RectF(22f, h - 72, m - 1, h - 20),
        Triple("Nota", Lucide.NOTA, "criarNota") to RectF(m + 1, h - 72, w - 22, h - 20),
    )) {
        val dir = i.first == "Nota"
        val cor = if (dir) c.claro else c.noir
        caixa(
            r, if (dir) c.pilula else c.claro,
            if (dir) 8f else 18f, if (dir) 18f else 8f, if (dir) 18f else 8f, if (dir) 8f else 18f,
        )
        val t = letra(16f, 600, cor)
        val x = r.centerX() - (28 + t.measureText(i.first)) / 2
        lucide(i.second, x, r.centerY() - 10, 20f, cor)
        texto(i.first, x + 28, r.centerY() - 10, t)
        zonas += Zona(r, "Criar ${i.first.lowercase()}", i.third)
    }
}

private fun Tela.diaInteiro() {
    fundoNoir()
    resumo(24f, 18f, 38f, 21f, 44f, w - 44, 0f)
    val r = RectF(10f, 114f, w - 10, h - 10)
    caixa(r, c.card, 18f)
    val cabe = ((r.height() - 26) / 44).toInt().coerceAtLeast(1)
    val l = proximos(cabe)
    if (l.isEmpty()) return livre(r.centerX(), r.centerY(), true)
    val alt = min((r.height() - 26) / cabe, 52f)
    l.forEachIndexed { k, i ->
        val y = r.top + 13 + k * alt
        linha(i, 24f, y, w - 48, alt)
        if (k < l.size - 1) tracejado(24f, y + alt, w - 24)
    }
}

private fun Tela.mes() {
    fundo()
    val hj = Dias.zera(retrato.hoje)
    texto(Dias.mes(hj).replaceFirstChar(Char::uppercase), 18f, 20f, letra(26f, 700, c.texto, -.02f), w - 90)
    val b = RectF(w - 74, 16f, w - 18, 56f)
    lucide(Lucide.MAIS, b.centerX() - 10, b.centerY() - 10, 20f, botao(b, true, 18f, 18f, 18f, 18f))
    zonas += Zona(b, "Criar lembrete", "criar")
    val primeiro = (hj.clone() as Calendar).apply { set(Calendar.DAY_OF_MONTH, 1) }
    val pula = primeiro[Calendar.DAY_OF_WEEK] - 1
    val dias = hj.getActualMaximum(Calendar.DAY_OF_MONTH)
    val semanas = (pula + dias + 6) / 7
    val cada = (w - 42) / 7
    for (i in 0..6) centro(Dias.curtos[i], 21 + cada * (i + .5f), 74f, letra(12f, 500, c.apoio))
    val alt = (h - 91 - 82) / semanas
    for (n in 1..dias) {
        val pos = pula + n - 1
        val x = 21 + pos % 7 * cada
        val y = 91 + pos / 7 * alt
        val d = Dias.soma(primeiro, n - 1)
        val ativo = Dias.mesmo(d, hj)
        val m = y + alt / 2
        if (ativo) caixa(RectF(x, m - min(alt, 41f) / 2, x + cada, m + min(alt, 41f) / 2), c.acento, 18f)
        centro("$n", x + cada / 2, m - 12.5f, letra(15f, 600, if (ativo) c.sobreAcento else c.texto))
        pontos(d, x + cada / 2, m + 8.5f, ativo)
        zonas += Zona(RectF(x, y, x + cada, y + alt), "Dia $n", "calendario:${Dias.chave(d)}")
    }
    faixa(RectF(18f, h - 72, w - 18, h - 18)) { p ->
        val depois = retrato.doDia(Dias.de(p.quando)).count { !it.feito && !it.diaInteiro && it.quando > p.quando }
        "${Dias.falado(p.quando, retrato.hoje)} ${Dias.crase(p.quando)} ${Dias.hora(p.quando)}" + if (depois > 0) " · mais $depois depois" else ""
    }
}
