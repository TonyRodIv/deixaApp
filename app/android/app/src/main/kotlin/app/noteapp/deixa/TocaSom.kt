package app.noteapp.deixa

import android.app.Notification
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.os.Build
import android.os.IBinder
import android.os.VibrationEffect
import android.os.Vibrator
import androidx.core.content.ContextCompat

/**
 * O som do lembrete em tela cheia. O app mesmo toca, no volume do alarme: som
 * que vem pela notificação o One UI cala no silencioso, até com uso de alarme.
 * O aviso fica preso ao serviço e sai quando ele para.
 */
class TocaSom : Service() {
    companion object {
        private const val AVISO = 2
        private var vez: Pair<String, Notification>? = null
        private var vivo: TocaSom? = null

        /** Falso quando o Android não deixa começar. Aí toca pelo aviso comum. */
        fun comeca(c: Context, chave: String, n: Notification): Boolean {
            // Dois na mesma hora: o de antes fica quieto na lista.
            vez?.first?.takeIf { it != chave }?.let { Avisos.cala(c, it.substringBeforeLast('@')) }
            vez = chave to n
            return runCatching {
                ContextCompat.startForegroundService(c, Intent(c, TocaSom::class.java))
            }.onFailure { vez = null }.isSuccess
        }

        /** A chave do que tocava, se era deste lembrete. */
        fun para(c: Context, id: String): String? {
            val chave = vez?.first?.takeIf { it.startsWith("$id@") } ?: return null
            vez = null
            // Ainda nascendo: ele se fecha sozinho depois de se apresentar.
            vivo?.fecha()
            return chave
        }
    }

    private var som: MediaPlayer? = null
    private val motor by lazy {
        @Suppress("DEPRECATION")
        getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
    }

    override fun onBind(i: Intent?): IBinder? = null

    override fun onStartCommand(i: Intent?, flags: Int, id: Int): Int {
        val n = vez?.second
        // O Android derruba o app se um serviço destes não se apresenta.
        apresenta(n ?: Avisos.vazio(this))
        if (n == null) {
            fecha()
            return START_NOT_STICKY
        }
        vivo = this
        toca()
        return START_NOT_STICKY
    }

    private fun apresenta(n: Notification) {
        if (Build.VERSION.SDK_INT >= 34) {
            startForeground(AVISO, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_SYSTEM_EXEMPTED)
        } else {
            startForeground(AVISO, n)
        }
    }

    private fun toca() {
        solta()
        if (Toque.vibra(this)) vibra()
        // No meio de uma ligação, só vibra.
        val modo = getSystemService(AudioManager::class.java).mode
        if (modo == AudioManager.MODE_IN_CALL || modo == AudioManager.MODE_IN_COMMUNICATION) return
        val reserva = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
        // O som escolhido pode ter sido apagado do celular.
        for (uri in listOf(Toque.uri(this), Toque.uri(this, "sino"), reserva)) {
            val p = MediaPlayer()
            val foi = runCatching {
                p.setAudioAttributes(Toque.comoAlarme)
                p.setDataSource(this, uri)
                p.isLooping = true
                p.prepare()
                p.start()
            }.isSuccess
            if (foi) {
                som = p
                return
            }
            p.release()
        }
    }

    private fun vibra() {
        if (Build.VERSION.SDK_INT >= 26) {
            @Suppress("DEPRECATION")
            motor.vibrate(VibrationEffect.createWaveform(Toque.VIBRA, 0), Toque.comoAlarme)
        } else {
            @Suppress("DEPRECATION")
            motor.vibrate(Toque.VIBRA, 0, Toque.comoAlarme)
        }
    }

    private fun solta() {
        som?.release()
        som = null
        motor.cancel()
    }

    private fun fecha() {
        solta()
        @Suppress("DEPRECATION")
        stopForeground(true)
        stopSelf()
    }

    override fun onDestroy() {
        solta()
        if (vivo === this) vivo = null
        super.onDestroy()
    }
}
