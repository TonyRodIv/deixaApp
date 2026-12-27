package app.noteapp.deixa

import android.app.Activity
import android.os.Build
import android.os.PerformanceHintManager
import android.os.PowerManager
import android.os.Process
import android.os.SystemClock
import android.view.Choreographer
import androidx.annotation.RequiresApi
import java.io.File

/**
 * Com a tela parada, o Android baixa o processador, e a primeira animação sai
 * travada até ele perceber. No toque, o app avisa que vem trabalho e mantém o
 * aviso só enquanto a animação dura. Na economia de bateria, não pede nada.
 */
class Embalo(private val tela: Activity) : Choreographer.FrameCallback {
    private var sessao: Any? = null
    private var tentou = false
    private var ate = 0L
    private var quadros = 0
    private var rodando = false
    private var alvo = 0L

    private var ultimo = 0L

    fun prepara() {
        if (Build.VERSION.SDK_INT < 31 || tentou) return
        tentou = true
        Thread {
            sessao = runCatching { cria() }.getOrNull()
        }.start()
    }

    fun vai(forca: Boolean = true) {
        if (Build.VERSION.SDK_INT < 31) return
        if (tela.getSystemService(PowerManager::class.java).isPowerSaveMode) return
        val agora = SystemClock.uptimeMillis()
        if (!forca && agora - ultimo < 250L) return
        ultimo = agora
        if (!tentou) {
            prepara()
            return
        }
        if (sessao == null) return
        ate = agora + DURA
        quadros = 0
        if (rodando) return
        rodando = true
        doFrame(0)
    }

    fun para() {
        ate = 0
    }

    override fun doFrame(agora: Long) {
        if (Build.VERSION.SDK_INT < 31 || SystemClock.uptimeMillis() > ate) {
            rodando = false
            return
        }
        // Os primeiros dizem "atrasou muito": é o que faz o relógio subir.
        val quanto = if (quadros++ < 4) alvo * 3 else alvo + alvo / 10
        runCatching { (sessao as PerformanceHintManager.Session).reportActualWorkDuration(quanto) }
        Choreographer.getInstance().postFrameCallback(this)
    }

    @RequiresApi(31)
    private fun cria(): Any? {
        // A linha principal monta a tela e a "raster" desenha.
        val linhas = File("/proc/self/task").listFiles().orEmpty()
            .filter { runCatching { File(it, "comm").readText().trim().endsWith(".raster") }.getOrDefault(false) }
            .mapNotNull { it.name.toIntOrNull() }
        @Suppress("DEPRECATION")
        val hz = tela.windowManager.defaultDisplay.supportedModes.maxOf { it.refreshRate }
        alvo = (1_000_000_000 / hz).toLong()
        return tela.getSystemService(PerformanceHintManager::class.java)
            ?.createHintSession((linhas + Process.myTid()).toIntArray(), alvo)
    }

    private companion object {
        /** A animação mais longa e um pouco de folga. */
        const val DURA = 700L
    }
}
