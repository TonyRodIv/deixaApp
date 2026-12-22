package app.noteapp.deixa

import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.net.ConnectivityManager
import android.os.Build
import java.io.File
import java.security.MessageDigest

/** Instala a versão que o app baixou do GitHub. A Play Store não usa isto. */
object Atualiza {
    fun semLimite(c: Context) =
        c.getSystemService(ConnectivityManager::class.java).let { it.activeNetwork != null && !it.isActiveNetworkMetered }

    /** Só passa o arquivo que confere com o publicado. O Android ainda confere a assinatura. */
    fun instala(c: Context, caminho: String, sha: String) {
        val f = File(caminho)
        check(resumo(f) == sha.lowercase()) { "arquivo diferente do publicado" }
        val pi = c.packageManager.packageInstaller
        pi.mySessions.forEach { s -> runCatching { pi.abandonSession(s.sessionId) } }
        val p = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL).apply {
            setAppPackageName(c.packageName)
            setSize(f.length())
            // Quando o Android deixa, entra sem perguntar de novo.
            if (Build.VERSION.SDK_INT >= 31) {
                setRequireUserAction(PackageInstaller.SessionParams.USER_ACTION_NOT_REQUIRED)
            }
        }
        val id = pi.createSession(p)
        pi.openSession(id).use { s ->
            s.openWrite("deixa.apk", 0, f.length()).use { o ->
                f.inputStream().use { it.copyTo(o) }
                s.fsync(o)
            }
            val muda = if (Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else 0
            val volta = PendingIntent.getBroadcast(
                c, id, Intent(c, Instalacao::class.java), PendingIntent.FLAG_UPDATE_CURRENT or muda,
            )
            s.commit(volta.intentSender)
        }
    }

    private fun resumo(f: File): String {
        val m = MessageDigest.getInstance("SHA-256")
        f.inputStream().use { i ->
            val b = ByteArray(1 shl 16)
            while (true) {
                val n = i.read(b)
                if (n < 0) break
                m.update(b, 0, n)
            }
        }
        return m.digest().joinToString("") { "%02x".format(it) }
    }
}

/** O que o Android respondeu da instalação. Dando certo, o app fecha antes. */
class Instalacao : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) {
        when (i.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE)) {
            PackageInstaller.STATUS_PENDING_USER_ACTION -> {
                @Suppress("DEPRECATION")
                val pergunta = i.getParcelableExtra<Intent>(Intent.EXTRA_INTENT)
                if (pergunta == null || !MainActivity.mostra(pergunta)) MainActivity.instalacao("falhou")
            }
            PackageInstaller.STATUS_SUCCESS -> Unit
            PackageInstaller.STATUS_FAILURE_ABORTED -> MainActivity.instalacao("desistiu")
            else -> MainActivity.instalacao("falhou")
        }
    }
}
