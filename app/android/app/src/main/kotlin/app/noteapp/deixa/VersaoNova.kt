package app.noteapp.deixa

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.ComponentName
import android.content.Context
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import kotlin.concurrent.thread

/**
 * Confere no GitHub, umas duas vezes por dia, se saiu versão nova. Só avisa,
 * uma vez por versão. Quem baixa e instala é o app. A Play Store não usa isto.
 */
class VersaoNova : JobService() {
    override fun onStartJob(p: JobParameters): Boolean {
        thread {
            // Sem internet ou com o GitHub fora, a próxima vez resolve.
            runCatching { confere(applicationContext) }
            jobFinished(p, false)
        }
        return true
    }

    override fun onStopJob(p: JobParameters) = false

    companion object {
        private const val TAREFA = 7
        private const val CANAL = "versao"
        private const val ONDE = "https://api.github.com/repos/TonyRodIv/deixaApp/releases/latest"
        private const val PREFS = "versao"

        /** Continua valendo com o app fechado e depois de reiniciar. */
        fun vigia(c: Context) {
            val s = c.getSystemService(JobScheduler::class.java)
            // Marcar de novo zera a contagem: quem abre o app todo dia nunca seria avisado.
            if (s.allPendingJobs.any { it.id == TAREFA }) return
            s.schedule(
                JobInfo.Builder(TAREFA, ComponentName(c, VersaoNova::class.java))
                    .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY)
                    .setPeriodic(12 * 60 * 60 * 1000L)
                    .setPersisted(true).build(),
            )
        }

        private fun confere(c: Context) {
            if (!Avisos.pode(c) || !Retrato.le(c).avisos || MainActivity.aberto()) return
            val h = URL(ONDE).openConnection() as HttpURLConnection
            val m = try {
                h.connectTimeout = 15_000
                h.readTimeout = 15_000
                h.setRequestProperty("User-Agent", "Deixa")
                h.setRequestProperty("Accept", "application/vnd.github+json")
                if (h.responseCode != 200) return
                JSONObject(h.inputStream.bufferedReader().use { it.readText() })
            } finally {
                h.disconnect()
            }
            val nova = m.getString("tag_name").removePrefix("v")
            val a = m.optJSONArray("assets") ?: return
            if ((0 until a.length()).none { a.getJSONObject(it).optString("name").endsWith(".apk") }) return
            val minha = c.packageManager.getPackageInfo(c.packageName, 0).versionName ?: return
            val prefs = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            if (!maisNova(nova, minha) || prefs.getString("avisada", null) == nova) return
            avisa(c, nova)
            prefs.edit().putString("avisada", nova).apply()
        }

        private fun avisa(c: Context, versao: String) {
            if (Build.VERSION.SDK_INT >= 26) {
                c.getSystemService(NotificationManager::class.java).createNotificationChannel(
                    NotificationChannel(CANAL, "Versão nova", NotificationManager.IMPORTANCE_DEFAULT).apply {
                        description = "Avisa quando dá pra atualizar o Deixa"
                    },
                )
            }
            try {
                NotificationManagerCompat.from(c).notify(
                    CANAL, 1,
                    NotificationCompat.Builder(c, CANAL)
                        .setSmallIcon(R.drawable.ic_aviso)
                        .setContentTitle("Deixa $versao está disponível")
                        .setContentText("Toque pra atualizar.")
                        .setCategory(NotificationCompat.CATEGORY_RECOMMENDATION)
                        .setAutoCancel(true)
                        .setContentIntent(Avisos.abre(c, "versao"))
                        .build(),
                )
            } catch (_: SecurityException) {
                // Tiraram a permissão entre a conferência e agora.
            }
        }

        /** Atualizou: o aviso já não serve. */
        fun some(c: Context) = NotificationManagerCompat.from(c).cancel(CANAL, 1)

        /** A mesma conta do `maisNova`, no Dart: a estável fica acima das betas dela. */
        fun maisNova(a: String, b: String): Boolean {
            fun partes(v: String): List<Int> {
                val l = v.split('.').map { it.toIntOrNull() ?: 0 }.toMutableList()
                while (l.size < 3) l += 0
                return if (l.size == 3) l + 9999 else l
            }
            val x = partes(a)
            val y = partes(b)
            for (i in 0 until 4) if (x[i] != y[i]) return x[i] > y[i]
            return false
        }
    }
}
