package app.noteapp.deixa

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.ColorFilter
import android.graphics.ColorMatrix
import android.graphics.ColorMatrixColorFilter
import android.graphics.DashPathEffect
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.Path
import android.graphics.PorterDuff
import android.graphics.PorterDuffColorFilter
import android.graphics.RectF
import android.graphics.Typeface
import android.os.Build
import android.text.TextPaint
import android.text.TextUtils
import androidx.core.graphics.PathParser
import org.json.JSONObject
import java.io.File
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sin
import kotlin.math.sqrt
import kotlin.math.tan

/** Cores de um tema, mandadas pelo app. Assim os tokens têm um dono só. */
class Cores(j: JSONObject?) {
    private val m = j ?: JSONObject()
    private fun cor(k: String) = m.optString(k).let { if (it.isEmpty()) Color.GRAY else Color.parseColor(it) }
    val card = cor("card")
    val container = cor("container")
    val texto = cor("texto")
    val apoio = cor("apoio")
    val acento = cor("acento")
    val sobreAcento = cor("sobreAcento")
    val linha = cor("linha")
    val noir = cor("noir")
    val pilula = cor("pilula")
    val semFoto = cor("semFoto")
    val claro = cor("claro")
    val cinza = cor("cinza")
    val hora = cor("hora")
    val sobreHora = cor("sobreHora")
    val feito = cor("feito")
    val sobreFeito = cor("sobreFeito")
}

/** Traços do Lucide, numa caixa de 24. */
object Lucide {
    const val HORA = "M22 12a10 10 0 1 1-20 0a10 10 0 1 1 20 0M12 6v6l4 2"
    const val LISTA = "M3 17l2 2 4-4M3 7l2 2 4-4M13 6h8M13 12h8M13 18h8"
    const val DIA = "M8 2v4M16 2v4M3 10h18M5 4h14a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2z"
    const val NOTA = "M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7zM14 2v4a2 2 0 0 0 2 2h4M10 9H8M16 13H8M16 17H8"
    const val MAIS = "M5 12h14M12 5v14"
    const val CHECK = "M20 6L9 17l-5-5"
    const val FIXA = "M12 17v5M9 10.76a2 2 0 0 1-1.11 1.79l-1.78.9A2 2 0 0 0 5 15.24V16a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1v-.76a2 2 0 0 0-1.11-1.79l-1.78-.9A2 2 0 0 1 15 10.76V7a1 1 0 0 1 1-1 2 2 0 0 0 0-4H8a2 2 0 0 0 0 4 1 1 0 0 1 1 1z"
}

/** Um lugar do widget que aceita toque. */
class Zona(val r: RectF, val fala: String, val vai: String? = null, val acao: String? = null, val item: Item? = null)

/**
 * Papel de desenho dos widgets, nas medidas do Figma. O RemoteViews não aceita
 * fonte própria nem canto contínuo, então o widget vira uma imagem com zonas
 * de toque por cima.
 */
class Tela(
    val ctx: Context, largura: Float, altura: Float, baseL: Float, baseA: Float,
    val retrato: Retrato, val escuro: Boolean, val escolhido: Escolhido = Escolhido(),
) {
    private val e = min(largura / baseL, altura / baseA)
    val w = largura / e
    val h = altura / e
    val zonas = mutableListOf<Zona>()
    val c = Cores(retrato.j.optJSONObject("cores")?.optJSONObject(if (escuro) "noturno" else "claro"))
    val bitmap: Bitmap = Bitmap.createBitmap(
        largura.toInt().coerceAtLeast(1), altura.toInt().coerceAtLeast(1), Bitmap.Config.ARGB_8888,
    )
    val cv = Canvas(bitmap).apply { scale(e, e) }
    private val pasta = File(retrato.j.optString("pasta"))
    private val p = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)

    // Texto

    fun letra(tam: Float, peso: Int, cor: Int, aperto: Float = 0f) = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
        typeface = fonte(ctx, peso)
        textSize = tam
        color = cor
        letterSpacing = aperto
        isSubpixelText = true
    }

    /** [y] é o topo da caixa, como no Figma. Devolve a largura. */
    fun texto(t: String, x: Float, y: Float, l: TextPaint, max: Float = 9999f, riscado: Boolean = false): Float {
        val s = TextUtils.ellipsize(t, l, max, TextUtils.TruncateAt.END).toString()
        val b = y - l.fontMetrics.ascent
        cv.drawText(s, x, b, l)
        val n = l.measureText(s)
        if (riscado) {
            p.reset(); p.isAntiAlias = true; p.color = l.color; p.strokeWidth = 1.4f
            val m = b - l.textSize * .3f
            cv.drawLine(x, m, x + n, m, p)
        }
        return n
    }

    fun centro(t: String, x: Float, y: Float, l: TextPaint) = texto(t, x - l.measureText(t) / 2, y, l)
    fun direita(t: String, x: Float, y: Float, l: TextPaint) = texto(t, x - l.measureText(t), y, l)

    /** Quebra em até [linhas]. Devolve quantas usou. */
    fun paragrafo(t: String, x: Float, y: Float, l: TextPaint, larg: Float, linhas: Int, alt: Float): Int {
        val partes = mutableListOf<String>()
        var atual = ""
        for (palavra in t.split(Regex("\\s+")).filter { it.isNotEmpty() }) {
            val junto = if (atual.isEmpty()) palavra else "$atual $palavra"
            if (atual.isEmpty() || l.measureText(junto) <= larg) atual = junto
            else { partes += atual; atual = palavra }
        }
        if (atual.isNotEmpty()) partes += atual
        val vai = if (partes.size <= linhas) partes
        else partes.take(linhas - 1) + partes.drop(linhas - 1).joinToString(" ")
        vai.forEachIndexed { i, s -> texto(s, x, y + i * alt, l, larg) }
        return vai.size
    }

    // Formas

    fun caixa(r: RectF, cor: Int, raio: Float) = caixa(r, cor, raio, raio, raio, raio)

    fun caixa(r: RectF, cor: Int, ce: Float, cd: Float, bd: Float, be: Float) {
        p.reset(); p.isAntiAlias = true; p.color = cor
        cv.drawPath(canto(r, ce, cd, bd, be), p)
    }

    fun contorno(r: RectF, cor: Int, raio: Float, grosso: Float) {
        p.reset(); p.isAntiAlias = true; p.color = cor
        p.style = Paint.Style.STROKE; p.strokeWidth = grosso
        val d = RectF(r).apply { inset(grosso / 2, grosso / 2) }
        cv.drawPath(canto(d, raio, raio, raio, raio), p)
    }

    fun bola(x: Float, y: Float, raio: Float, cor: Int) {
        p.reset(); p.isAntiAlias = true; p.color = cor
        cv.drawCircle(x, y, raio, p)
    }

    fun tracejado(x: Float, y: Float, ate: Float) {
        p.reset(); p.isAntiAlias = true; p.color = c.linha
        p.style = Paint.Style.STROKE; p.strokeWidth = 1f
        p.pathEffect = DashPathEffect(floatArrayOf(4f, 4f), 0f)
        cv.drawLine(x, y, ate, y, p)
    }

    fun lucide(d: String, x: Float, y: Float, tam: Float, cor: Int, grosso: Float = 2f) {
        p.reset(); p.isAntiAlias = true; p.color = cor
        p.style = Paint.Style.STROKE; p.strokeWidth = grosso * tam / 24
        p.strokeCap = Paint.Cap.ROUND; p.strokeJoin = Paint.Join.ROUND
        val path = PathParser.createPathFromPathData(d)
        path.transform(Matrix().apply { setScale(tam / 24, tam / 24); postTranslate(x, y) })
        cv.drawPath(path, p)
    }

    // Imagens

    private val cinza = ColorMatrixColorFilter(ColorMatrix().apply { setSaturation(0f) })

    private fun imagem(b: Bitmap, r: RectF, filtro: ColorFilter? = null) {
        p.reset(); p.isAntiAlias = true; p.isFilterBitmap = true; p.colorFilter = filtro
        cv.drawBitmap(b, null, r, p)
    }

    /** Concluído fica em preto e branco, igual ao app. */
    fun duotone(
        nome: String, x: Float, y: Float, tam: Float, semCor: Boolean = false, cor: Int? = null, noturno: Boolean = escuro,
    ) {
        val f = File(pasta, "icones/${nome}_${if (noturno) "n" else "c"}.png")
        val b = BitmapFactory.decodeFile(f.path) ?: return
        imagem(b, RectF(x, y, x + tam, y + tam), when {
            cor != null -> PorterDuffColorFilter(cor, PorterDuff.Mode.SRC_IN)
            semCor -> cinza
            else -> null
        })
    }

    fun corDoIcone(nome: String): Int {
        val l = retrato.j.optJSONObject("coresIcone")?.optJSONArray(nome) ?: return c.apoio
        return Color.parseColor(l.getString(if (escuro) 1 else 0))
    }

    /** Preenche [r] sem esticar, cortando o que sobra. */
    fun foto(b: Bitmap, r: RectF, raio: Float) {
        cv.save()
        cv.clipPath(canto(r, raio, raio, raio, raio))
        val k = max(r.width() / b.width, r.height() / b.height)
        val lw = b.width * k
        val lh = b.height * k
        imagem(b, RectF(r.centerX() - lw / 2, r.centerY() - lh / 2, r.centerX() + lw / 2, r.centerY() + lh / 2))
        cv.restore()
    }

    private fun doApp(nome: String): Bitmap? = runCatching {
        ctx.assets.open("flutter_assets/assets/fotos/$nome.webp").use(BitmapFactory::decodeStream)
    }.getOrNull()

    fun abreFoto(caminho: String): Bitmap? = runCatching {
        if (caminho.startsWith("asset:")) return doApp(caminho.removePrefix("asset:"))
        val o = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(caminho, o)
        var n = 1
        while (min(o.outWidth, o.outHeight) / (n * 2) >= max(bitmap.width, bitmap.height)) n *= 2
        BitmapFactory.decodeFile(caminho, BitmapFactory.Options().apply { inSampleSize = n })
    }.getOrNull()

    fun avatar(x: Float, y: Float, tam: Float) {
        val r = RectF(x, y, x + tam, y + tam)
        val b = retrato.j.optString("foto").takeIf { it.isNotEmpty() }?.let(::abreFoto)
        if (b != null) return foto(b, r, tam / 2)
        // Sem foto, o ícone de pessoa. Sempre sobre noir.
        caixaRedonda(r, c.semFoto)
        duotone("pessoal", x + tam * .2f, y + tam * .2f, tam * .6f, cor = c.claro, noturno = true)
    }

    // Peças

    fun fundo(cor: Int = c.card) = caixa(RectF(0f, 0f, w, h), cor, 28f)

    fun fundoNoir() {
        fundo(c.noir)
        val b = BitmapFactory.decodeFile(File(pasta, "icones/estrelas.png").path) ?: return
        cv.save()
        cv.clipPath(canto(RectF(0f, 0f, w, h), 28f, 28f, 28f, 28f))
        val k = max(1f, (w + 8) / 448)
        imagem(b, RectF(-4f, -2f, -4 + 448 * k, -2 + 448f * b.height / b.width * k))
        cv.restore()
    }

    /** Texto seguido de pílula, cabendo em [max]. */
    fun frase(
        antes: String, t: String, x: Float, y: Float, alt: Float, tam: Float, max: Float,
        icone: String? = null, foto: Boolean = false, hora: Boolean = false, aperto: Float = 0f,
    ) {
        val la = letra(tam, 600, c.cinza, aperto)
        var px = x
        if (antes.isNotEmpty()) px += texto(antes, x, y + (alt - caixaDe(la)) / 2, la) + alt * .2f
        // Check é coisa boa: dia livre ou tudo feito, em verde como no Início.
        val bom = icone == "feito"
        val frente = if (hora) c.sobreHora else if (bom) c.sobreFeito else c.claro
        val l = letra(tam, 600, frente, aperto)
        val ini = if (foto) alt * .095f else if (icone != null) alt * .17f else alt * .36f
        val ic = if (foto) alt * .81f else if (icone != null) alt * .66f else 0f
        val vao = if (ic > 0) alt * .12f else 0f
        val fim = alt * .34f
        val cabe = x + max - px - ini - ic - vao - fim
        val s = TextUtils.ellipsize(t, l, cabe, TextUtils.TruncateAt.END).toString()
        val larg = ini + ic + vao + l.measureText(s) + fim
        caixaRedonda(RectF(px, y, px + larg, y + alt), if (hora) c.hora else if (bom) c.feito else c.pilula)
        if (foto) avatar(px + ini, y + (alt - ic) / 2, ic)
        else if (icone != null) duotone(icone, px + ini, y + (alt - ic) / 2, ic, cor = frente, noturno = !hora && !bom)
        texto(s, px + ini + ic + vao, y + (alt - caixaDe(l)) / 2, l)
    }

    private fun caixaDe(l: TextPaint) = l.fontMetrics.run { descent - ascent }

    private fun caixaRedonda(r: RectF, cor: Int) {
        p.reset(); p.isAntiAlias = true; p.color = cor
        cv.drawRoundRect(r, r.height() / 2, r.height() / 2, p)
    }

    /** Quadradinho de concluir, com a área de toque maior que o desenho. */
    fun concluir(i: Item, x: Float, y: Float, tam: Float, folga: Float = 10f) {
        if (i.evento) return
        val r = RectF(x, y, x + tam, y + tam)
        val raio = tam * .32f
        if (i.feito) {
            caixa(r, c.acento, raio)
            lucide(Lucide.CHECK, x + tam * .2f, y + tam * .2f, tam * .6f, c.sobreAcento, 3f)
        } else {
            contorno(r, c.apoio, raio, 1.6f)
        }
        zonas += Zona(
            RectF(r).apply { inset(-folga, -folga) },
            if (i.feito) "Desfazer ${i.titulo}" else "Concluir ${i.titulo}",
            acao = if (i.feito) "desfazer" else "concluir", item = i,
        )
    }

    fun botao(r: RectF, forte: Boolean, ce: Float, cd: Float, bd: Float, be: Float): Int {
        caixa(r, if (forte) c.acento else c.container, ce, cd, bd, be)
        return if (forte) c.sobreAcento else c.texto
    }

    companion object {
        private val fontes = mutableMapOf<Int, Typeface>()

        fun fonte(c: Context, peso: Int): Typeface = fontes.getOrPut(peso) {
            val caminho = "flutter_assets/assets/fontes/GoogleSansFlex.ttf"
            runCatching {
                if (Build.VERSION.SDK_INT >= 26) {
                    Typeface.Builder(c.assets, caminho).setFontVariationSettings("'wght' $peso").build()
                } else {
                    Typeface.createFromAsset(c.assets, caminho)
                }
            }.getOrNull() ?: if (peso >= 600) Typeface.DEFAULT_BOLD else Typeface.DEFAULT
        }

        private fun rad(g: Float) = (g * PI / 180).toFloat()

        /** Canto contínuo do Figma, com 60% de suavização. */
        fun canto(r: RectF, ce: Float, cd: Float, bd: Float, be: Float): Path {
            val lim = min(r.width(), r.height()) / 2
            val path = Path()
            var primeiro = true
            // Cada canto é desenhado como se fosse o de cima à direita, girado.
            val cantos = listOf(
                Triple(cd, r.right to r.top, 0f), Triple(bd, r.right to r.bottom, 90f),
                Triple(be, r.left to r.bottom, 180f), Triple(ce, r.left to r.top, 270f),
            )
            for ((raio0, pt, giro) in cantos) {
                val raio = min(raio0, lim)
                val g = rad(giro)
                val sn = sin(g)
                val cs = cos(g)
                // Ponto do canto girado: x pra trás da borda, y pra dentro.
                fun px(x: Float, y: Float) = pt.first + x * cs - y * sn
                fun py(x: Float, y: Float) = pt.second + x * sn + y * cs
                if (raio <= 0f) {
                    if (primeiro) path.moveTo(pt.first, pt.second) else path.lineTo(pt.first, pt.second)
                    primeiro = false
                    continue
                }
                val s = min(.6f, lim / raio - 1).coerceAtLeast(0f)
                val total = (1 + s) * raio
                val arco = 90 * (1 - s)
                val seca = sin(rad(arco / 2)) * raio * sqrt(2f)
                val alfa = (90 - arco) / 2
                val k = raio * tan(rad(alfa / 2))
                val beta = 45 * s
                val cc = k * cos(rad(beta))
                val dd = cc * tan(rad(beta))
                val bb = (total - seca - cc - dd) / 3
                val aa = 2 * bb
                if (primeiro) path.moveTo(px(-total, 0f), py(-total, 0f))
                else path.lineTo(px(-total, 0f), py(-total, 0f))
                primeiro = false
                val x1 = -total + aa + bb + cc
                path.cubicTo(
                    px(-total + aa, 0f), py(-total + aa, 0f),
                    px(-total + aa + bb, 0f), py(-total + aa + bb, 0f),
                    px(x1, dd), py(x1, dd),
                )
                val ox = px(-raio, raio)
                val oy = py(-raio, raio)
                path.arcTo(RectF(ox - raio, oy - raio, ox + raio, oy + raio), -90 + giro + alfa, arco, false)
                path.cubicTo(
                    px(0f, total - aa - bb), py(0f, total - aa - bb),
                    px(0f, total - aa), py(0f, total - aa),
                    px(0f, total), py(0f, total),
                )
            }
            path.close()
            return path
        }
    }
}
