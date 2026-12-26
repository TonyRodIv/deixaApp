package app.noteapp.deixa

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.util.Calendar

/** Uma vez de um lembrete, ou um compromisso do calendário. */
class Item(val j: JSONObject) {
    val id: String get() = j.getString("id")
    val titulo: String get() = j.getString("titulo")
    val quando: Long get() = j.getLong("quando")
    val feito: Boolean get() = j.optBoolean("feito")
    val evento: Boolean get() = j.optBoolean("evento")
    val diaInteiro: Boolean get() = j.optBoolean("diaInteiro")
    val icone: String get() = j.optString("icone", "geral")
    val local: String get() = j.optString("local")

    /** Minutos do aviso antes. Zero não tem. Na hora, toca sempre. */
    val avisar: Int get() = j.optInt("avisar", 0)

    /** Se abre em tela cheia. Retrato de versão antiga não diz: vale o Perfil. */
    fun cheia(c: Context): Boolean = if (j.has("cheia")) j.optBoolean("cheia") else Toque.cheia(c)
    val chave: String get() = "$id@$quando"
}

/**
 * A cópia da agenda que o app deixa pronta. Alarmes, avisos e widgets leem
 * daqui, sem acordar o Flutter.
 */
class Retrato private constructor(
    private val ctx: Context, val j: JSONObject, val agora: Long = System.currentTimeMillis(),
) {
    val hoje: Calendar get() = Dias.de(agora)
    val itens: List<Item> = j.optJSONArray("itens").objetos().map(::Item)
    val notas: List<JSONObject> = j.optJSONArray("notas").objetos()

    /** O que os widgets pediram e pode não estar nas listas de cima. */
    private val escolhidos: JSONObject? = j.optJSONObject("escolhidos")
    private val lembretesEscolhidos = (escolhidos?.optJSONArray("lembretes")).objetos().map(::Item)
    private val notasEscolhidas = (escolhidos?.optJSONArray("notas")).objetos()
    val avisos: Boolean get() = j.optBoolean("avisos")
    val nome: String get() = j.optString("nome")
    val resumo: JSONObject get() = j.optJSONObject("resumo") ?: JSONObject()

    /** A pessoa deixou o tema por conta do celular. */
    val segueCelular: Boolean get() = j.optString("tema") !in setOf("claro", "escuro")

    fun escuro(sistema: Boolean) = when (j.optString("tema")) {
        "claro" -> false
        "escuro" -> true
        else -> sistema
    }

    fun doDia(c: Calendar): List<Item> {
        val de = Dias.zera(c)
        val ate = Dias.soma(de, 1)
        return itens.filter { it.quando >= de.timeInMillis && it.quando < ate.timeInMillis }
    }

    fun proximo(agora: Long): Item? =
        itens.firstOrNull { !it.feito && !it.diaInteiro && it.quando > agora }

    fun acha(id: String, quando: Long) = itens.firstOrNull { it.id == id && it.quando == quando }

    fun nota(id: String): JSONObject? = (notas + notasEscolhidas).firstOrNull { it.getString("id") == id }

    /** Todas as vezes conhecidas de um lembrete, em ordem. */
    fun vezes(id: String): List<Item> = (lembretesEscolhidos + itens)
        .filter { it.id == id && !it.evento }.distinctBy { it.chave }.sortedBy { it.quando }

    fun atrasados(agora: Long): Int {
        val antes = j.optJSONArray("atrasados").objetos().map(::Item)
        val gerado = j.optLong("gerado")
        val novos = itens.filter { it.quando >= gerado }
        return (antes.map { acha(it.id, it.quando) ?: it } + novos).distinctBy { it.chave }
            .count { !it.feito && !it.evento && it.quando < agora }
    }

    /** Aplica na cópia o que a pessoa fez fora do app. */
    fun aplica(a: JSONObject) {
        val id = a.getString("id")
        val quando = a.getLong("quando")
        // O escolhido de um widget pode estar nas duas listas.
        for (i in (itens + lembretesEscolhidos).filter { it.id == id && it.quando == quando }) {
            when (a.getString("acao")) {
                "concluir" -> i.j.put("feito", true)
                "desfazer" -> i.j.put("feito", false)
                "adiar" -> i.j.put("quando", a.getLong("novo")).put("avisar", 0)
            }
        }
    }

    fun salva() {
        val ordem = itens.sortedBy { it.quando }.map { it.j }
        j.put("itens", JSONArray(ordem))
        grava(arquivo(ctx), j.toString())
    }

    companion object {
        private val tranca = Any()
        private fun arquivo(c: Context) = File(c.filesDir, "retrato.json")
        private fun fila(c: Context) = File(c.filesDir, "pendentes.json")

        /** Troca o arquivo de uma vez, pra nunca ficar pela metade. */
        private fun grava(f: File, t: String) {
            val novo = File(f.path + ".novo")
            novo.writeText(t)
            novo.renameTo(f)
        }

        fun le(c: Context): Retrato {
            val t = runCatching { JSONObject(arquivo(c).readText()) }.getOrDefault(JSONObject())
            return Retrato(c, t)
        }

        /** O dia do Figma, pra prévia dos widgets. Só a cara e as cores são da pessoa. */
        fun amostra(c: Context): Retrato {
            val j = le(c).j
            val dia = Dias.zera(Calendar.getInstance().apply { set(2026, Calendar.DECEMBER, 19) })
            fun hora(d: Int, h: Int, m: Int = 0) =
                Dias.soma(dia, d).apply { set(Calendar.HOUR_OF_DAY, h); set(Calendar.MINUTE, m) }.timeInMillis
            fun item(id: String, t: String, icone: String, q: Long, feito: Boolean = false) =
                JSONObject().put("id", id).put("titulo", t).put("icone", icone).put("quando", q).put("feito", feito)
            fun nota(id: String, t: String, r: String, icone: String, q: Long) =
                JSONObject().put("id", id).put("titulo", t).put("resumo", r).put("icone", icone)
                    .put("fixada", true).put("mudouEm", q)
            val outros = listOf(3 to "agenda", 8 to "projetos", 15 to "agenda", 17 to "projetos", 18 to "feedback", 20 to "pessoal", 24 to "pessoal", 28 to "referencias")
                .map { (d, i) -> item("d$d", "", i, hora(d - 19, 10), d < 19) }
            j.put("nome", j.optString("nome").ifEmpty { "Gabriel" })
            j.put("itens", JSONArray((outros + listOf(
                item("1", "Responder o cliente", "feedback", hora(0, 9), true),
                item("2", "Ligar pra Ana", "pessoal", hora(0, 14)),
                item("3", "Atualizar o briefing", "projetos", hora(0, 15, 30)),
                item("4", "Organizar ideias", "ideias", hora(0, 17)),
                item("5", "Planejar a semana", "agenda", hora(0, 18, 30)),
            )).sortedBy { it.getLong("quando") }))
            j.put("notas", JSONArray(listOf(
                nota("n1", "Briefing do site", "Páginas, prazos e quem aprova.", "projetos", hora(0, 14, 20)),
                nota("n2", "Revisão semanal", "Pendências e o plano de segunda.", "referencias", hora(0, 11, 40)),
                nota("n3", "Tarde na praia", "", "pessoal", hora(-1, 17)).put("foto", "asset:gatos").put("fotos", 6),
            )))
            return Retrato(c, j, hora(0, 12, 30))
        }

        fun recebe(c: Context, json: String) = synchronized(tranca) {
            grava(arquivo(c), json)
            val f = leFila(c)
            if (f.isNotEmpty()) le(c).apply { f.forEach(::aplica); salva() }
        }

        /** Põe na cópia o que acabou de ser escolhido, sem esperar o app abrir. */
        fun poeEscolhido(c: Context, escolha: String, dados: String) {
            val lista = if (escolha.startsWith("nota:")) "notas" else "lembretes"
            val dado = JSONObject(dados)
            synchronized(tranca) {
                val j = le(c).j
                val e = j.optJSONObject("escolhidos") ?: JSONObject().also { j.put("escolhidos", it) }
                val outros = e.optJSONArray(lista).objetos().filter { it.getString("id") != dado.getString("id") }
                e.put(lista, JSONArray(outros + dado))
                grava(arquivo(c), j.toString())
            }
        }

        fun anota(c: Context, a: JSONObject) = synchronized(tranca) {
            grava(fila(c), JSONArray(leFila(c) + a).toString())
            le(c).apply { aplica(a); salva() }
        }

        fun tiraFila(c: Context): String = synchronized(tranca) {
            val t = JSONArray(leFila(c)).toString()
            fila(c).delete()
            t
        }

        private fun leFila(c: Context) =
            runCatching { JSONArray(fila(c).readText()).objetos() }.getOrDefault(emptyList())
    }
}

fun JSONArray?.objetos(): List<JSONObject> =
    if (this == null) emptyList() else (0 until length()).map { getJSONObject(it) }

object Dias {
    val curtos = listOf("dom", "seg", "ter", "qua", "qui", "sex", "sáb")
    val meses = listOf(
        "janeiro", "fevereiro", "março", "abril", "maio", "junho",
        "julho", "agosto", "setembro", "outubro", "novembro", "dezembro",
    )

    fun hoje(): Calendar = Calendar.getInstance()
    fun de(ms: Long): Calendar = Calendar.getInstance().apply { timeInMillis = ms }

    fun zera(c: Calendar): Calendar = (c.clone() as Calendar).apply {
        set(Calendar.HOUR_OF_DAY, 0); set(Calendar.MINUTE, 0)
        set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0)
    }

    fun soma(c: Calendar, dias: Int): Calendar =
        (c.clone() as Calendar).apply { add(Calendar.DAY_OF_MONTH, dias) }

    fun mesmo(a: Calendar, b: Calendar) =
        a[Calendar.YEAR] == b[Calendar.YEAR] && a[Calendar.DAY_OF_YEAR] == b[Calendar.DAY_OF_YEAR]

    fun semana(c: Calendar) = curtos[c[Calendar.DAY_OF_WEEK] - 1]
    fun semanaInteira(c: Calendar) =
        listOf("domingo", "segunda", "terça", "quarta", "quinta", "sexta", "sábado")[c[Calendar.DAY_OF_WEEK] - 1]
    fun mes(c: Calendar) = meses[c[Calendar.MONTH]]
    fun mesCurto(c: Calendar) = mes(c).take(3)
    fun hora(ms: Long): String = de(ms).let {
        "%02d:%02d".format(it[Calendar.HOUR_OF_DAY], it[Calendar.MINUTE])
    }

    fun chave(c: Calendar) = "%04d-%02d-%02d".format(
        c[Calendar.YEAR], c[Calendar.MONTH] + 1, c[Calendar.DAY_OF_MONTH],
    )

    fun saudacao(c: Calendar) = when (c[Calendar.HOUR_OF_DAY]) {
        in 5..11 -> "Bom dia"
        in 12..17 -> "Boa tarde"
        else -> "Boa noite"
    }

    /** "1 h 30 min" */
    /** "faltam 45 min", "falta 1 h 30 min". Quem manda é o primeiro número. */
    fun quantoFalta(ms: Long): String = falta(ms).let { if (it.startsWith("1 ")) "falta $it" else "faltam $it" }

    /** "às 09:00", mas "à 01:00". */
    fun crase(ms: Long): String = if (hora(ms).startsWith("01")) "à" else "às"

    fun falta(ms: Long): String {
        val m = ((ms + 59_999) / 60_000).toInt()
        return when {
            m >= 2880 -> "${m / 1440} dias"
            m >= 1440 -> "1 dia"
            m < 60 -> "$m min"
            m % 60 == 0 -> "${m / 60} h"
            else -> "${m / 60} h ${m % 60} min"
        }
    }

    fun falado(ms: Long, hoje: Calendar): String {
        val c = de(ms)
        val h = zera(hoje)
        return when {
            mesmo(c, h) -> "Hoje"
            mesmo(c, soma(h, 1)) -> "Amanhã"
            mesmo(c, soma(h, -1)) -> "Ontem"
            else -> "${c[Calendar.DAY_OF_MONTH]} ${mesCurto(c)}"
        }
    }
}
