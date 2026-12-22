package app.noteapp.deixa

import android.content.Context
import android.content.SharedPreferences
import org.json.JSONObject

/** O que a pessoa escolheu num widget. Sem escolha, os dois são nulos e vale o padrão. */
class Escolhido(val nota: JSONObject? = null, val vez: Item? = null)

/**
 * A escolha de cada widget, guardada pelo número dele: "nota:id" ou
 * "lembrete:id". Fica fora do retrato, que o app troca inteiro toda vez.
 */
object Escolha {
    private const val NOTA = "nota:"
    private const val LEMBRETE = "lembrete:"

    private fun prefs(c: Context): SharedPreferences =
        c.getSharedPreferences("escolhas", Context.MODE_PRIVATE)

    /** Dia em que o lembrete escolhido apareceu feito pela primeira vez. */
    private fun feito(widget: Int) = "feito$widget"

    /** Tudo que algum widget pede, pro app mandar junto no retrato. */
    fun todas(c: Context): List<String> =
        prefs(c).all.filterKeys { it.toIntOrNull() != null }.values.map { "$it" }.distinct()

    /** Vazio volta pro padrão. */
    fun guarda(c: Context, widget: Int, escolha: String) {
        val e = prefs(c).edit().remove(feito(widget))
        if (escolha.isEmpty()) e.remove("$widget") else e.putString("$widget", escolha)
        e.apply()
    }

    fun apaga(c: Context, widgets: IntArray) {
        val e = prefs(c).edit()
        for (w in widgets) e.remove("$w").remove(feito(w))
        e.apply()
    }

    /** Backup num celular novo: os widgets voltam com outro número. */
    fun troca(c: Context, antes: IntArray, depois: IntArray) {
        val p = prefs(c)
        val e = p.edit()
        val lidos = antes.map { p.getString("$it", null) to p.getString(feito(it), null) }
        // Um número novo pode ser igual a um antigo: tira todos antes de pôr.
        for (w in antes) e.remove("$w").remove(feito(w))
        lidos.zip(depois.toList()).forEach { (lido, w) ->
            lido.first?.let { e.putString("$w", it) }
            lido.second?.let { e.putString(feito(w), it) }
        }
        e.apply()
    }

    /** A nota ou o lembrete ainda existe? Se não, nulo, e o widget mostra o padrão. */
    fun de(c: Context, r: Retrato, widget: Int): Escolhido {
        val x = prefs(c).getString("$widget", null) ?: return Escolhido()
        return when {
            x.startsWith(NOTA) -> Escolhido(nota = r.nota(x.removePrefix(NOTA)))
            x.startsWith(LEMBRETE) -> Escolhido(vez = vez(c, r, widget, x.removePrefix(LEMBRETE)))
            else -> Escolhido()
        }
    }

    /** O que vale agora, pra tela de escolha marcar. */
    fun atual(c: Context, r: Retrato, widget: Int): String {
        val e = de(c, r, widget)
        return e.nota?.let { NOTA + it.getString("id") } ?: e.vez?.let { LEMBRETE + it.id } ?: ""
    }

    private fun vez(c: Context, r: Retrato, widget: Int, id: String): Item? {
        val vezes = r.vezes(id)
        if (vezes.size > 1 || vezes.any { it.j.optBoolean("repete") }) return vezDeQuemRepete(r, vezes)
        val i = vezes.firstOrNull() ?: return null
        val p = prefs(c)
        val marca = p.getString(feito(widget), null)
        if (!i.feito) {
            if (marca != null) p.edit().remove(feito(widget)).apply()
            return i
        }
        val hoje = Dias.chave(r.hoje)
        if (marca == null) p.edit().putString(feito(widget), hoje).apply()
        if (marca == null || marca == hoje) return i
        // O dia virou: a escolha acabou e o widget volta pro próximo.
        guarda(c, widget, "")
        return null
    }

    /** Hoje ganha: o que ainda vem, o que atrasou, o que foi feito. Depois, a próxima vez. */
    private fun vezDeQuemRepete(r: Retrato, vezes: List<Item>): Item? {
        val hoje = vezes.filter { Dias.mesmo(Dias.de(it.quando), r.hoje) }
        val abertos = hoje.filter { !it.feito }
        return abertos.firstOrNull { it.quando > r.agora } ?: abertos.lastOrNull() ?: hoje.lastOrNull()
            ?: vezes.firstOrNull { !it.feito && it.quando > r.agora }
    }
}
