package app.noteapp.deixa

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import java.io.File

/**
 * Desenha toda família em todo formato, nos dois temas, numa imagem só. Só
 * existe na versão de teste:
 * adb shell am broadcast -n app.noteapp.deixa/.Provas
 */
class Provas : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) {
        // As medidas de verdade do launcher da Samsung, em 1 × 2, 1 × 4...
        val casas = listOf(219 to 107, 467 to 107, 219 to 244, 467 to 244, 467 to 518)
        for (escuro in listOf(false, true)) {
            val folha = Bitmap.createBitmap(2000, 7 * 540, Bitmap.Config.ARGB_8888)
            val cv = Canvas(folha).apply { drawColor(0xFF7A8AA0.toInt()) }
            Tipo.entries.forEachIndexed { n, t ->
                var x = 10f
                for ((l, a) in casas) {
                    val b = Widgets.pinta(c, t, Retrato.amostra(c), l, a, escuro).bitmap
                    cv.drawBitmap(Bitmap.createScaledBitmap(b, l, a, true), x, 10f + n * 540, null)
                    x += l + 14
                }
            }
            // Soltos, na medida cheia: servem de prévia no seletor e nas Novidades.
            for (t in Tipo.entries) for ((l, a) in listOf(casas[2], t.padrao.l.toInt() to t.padrao.a.toInt())) {
                val b = Widgets.pinta(c, t, Retrato.amostra(c), l, a, escuro).bitmap
                File(c.filesDir, "previa_${t.name.lowercase()}_${if (l == casas[2].first) "m" else "p"}_${if (escuro) "n" else "c"}.png")
                    .outputStream().use { b.compress(Bitmap.CompressFormat.PNG, 100, it) }
            }
            File(c.filesDir, "provas_${if (escuro) "n" else "c"}.png").outputStream()
                .use { folha.compress(Bitmap.CompressFormat.PNG, 100, it) }
        }
    }
}
