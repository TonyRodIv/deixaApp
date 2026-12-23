package app.noteapp.deixa

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.provider.Settings

/** O lembrete em tela cheia: se está ligado, que som toca e se vibra. */
object Toque {
    private const val CANAL = "tocando_"
    val VIBRA = longArrayOf(0, 500, 350, 500, 1200)

    /** Os do app. O mapa também impede que a compilação jogue os sons fora. */
    private val DO_APP = mapOf(
        "sino" to R.raw.toque_sino,
        "marimba" to R.raw.toque_marimba,
        "cristal" to R.raw.toque_cristal,
        "manha" to R.raw.toque_manha,
        "pulso" to R.raw.toque_pulso,
    )

    private fun prefs(c: Context) = c.getSharedPreferences("toque", Context.MODE_PRIVATE)

    fun guarda(c: Context, cheia: Boolean, som: String, vibra: Boolean) =
        prefs(c).edit().putBoolean("cheia", cheia).putString("som", som).putBoolean("vibra", vibra).apply()

    fun cheia(c: Context) = prefs(c).getBoolean("cheia", false)
    fun vibra(c: Context) = prefs(c).getBoolean("vibra", true)

    fun uri(c: Context, som: String = prefs(c).getString("som", null) ?: "sino"): Uri = when {
        som.startsWith("content:") -> Uri.parse(som)
        som in DO_APP -> Uri.parse("android.resource://${c.packageName}/raw/toque_$som")
        else -> RingtoneManager.getActualDefaultRingtoneUri(c, RingtoneManager.TYPE_ALARM)
            ?: Settings.System.DEFAULT_ALARM_ALERT_URI
    }

    /** Volume de alarme: toca mesmo com o celular no silencioso. */
    val comoAlarme = AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM)
        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build()

    /** O Android não deixa trocar o som de um canal pronto: cada escolha tem o dela. */
    fun canal(c: Context): String {
        val som = uri(c)
        val vibra = vibra(c)
        val id = CANAL + Integer.toHexString("$som|$vibra".hashCode())
        if (Build.VERSION.SDK_INT < 26) return id
        val m = c.getSystemService(NotificationManager::class.java)
        m.notificationChannels.filter { it.id.startsWith(CANAL) && it.id != id }
            .forEach { m.deleteNotificationChannel(it.id) }
        m.createNotificationChannel(
            NotificationChannel(id, "Lembrete em tela cheia", NotificationManager.IMPORTANCE_HIGH).apply {
                description = "Toca até você responder"
                setSound(som, comoAlarme)
                enableVibration(vibra)
                if (vibra) vibrationPattern = VIBRA
                lockscreenVisibility = android.app.Notification.VISIBILITY_PUBLIC
            },
        )
        return id
    }

    /** O do serviço, que toca o som ele mesmo. O canal fica quieto. */
    fun canalQuieto(c: Context): String {
        val id = "tela_cheia"
        if (Build.VERSION.SDK_INT < 26) return id
        c.getSystemService(NotificationManager::class.java).createNotificationChannel(
            NotificationChannel(id, "Lembrete em tela cheia", NotificationManager.IMPORTANCE_HIGH).apply {
                description = "O som e a vibração você escolhe no Perfil do Deixa"
                setSound(null, null)
                enableVibration(false)
                lockscreenVisibility = android.app.Notification.VISIBILITY_PUBLIC
            },
        )
        return id
    }

    fun eCanal(id: String?) = id?.startsWith(CANAL) == true

    // A prévia, nos ajustes.

    private var previa: MediaPlayer? = null

    fun ouve(c: Context, som: String?) {
        previa?.release()
        previa = null
        if (som == null) return
        val p = MediaPlayer()
        previa = p
        runCatching {
            p.setAudioAttributes(comoAlarme)
            p.setDataSource(c, uri(c, som))
            p.setOnPreparedListener { if (previa === it) it.start() }
            p.setOnCompletionListener { if (previa === it) ouve(c, null) }
            p.prepareAsync()
        }.onFailure { ouve(c, null) }
    }
}
