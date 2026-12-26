package app.noteapp.deixa

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import org.json.JSONObject
import java.util.Calendar

/**
 * Marca no Android só os próximos alarmes. Cada um que toca chama o seguinte,
 * então a agenda inteira cabe sem chegar no limite de 500 do sistema.
 */
object Alarmes {
    private const val QUANTOS = 40
    private const val PREFS = "alarmes"
    private val GUARDA = mapOf("tocar" to "marcados", "antes" to "marcadosAntes")

    private fun intencao(c: Context, tipo: String, chave: String) =
        Intent(c, Receptor::class.java).setAction(tipo).setData(Uri.parse("deixa://$tipo/${Uri.encode(chave)}"))

    private fun pendente(c: Context, i: Intent, criar: Boolean = true): PendingIntent? =
        PendingIntent.getBroadcast(
            c, 0, i,
            PendingIntent.FLAG_IMMUTABLE or
                if (criar) PendingIntent.FLAG_UPDATE_CURRENT else PendingIntent.FLAG_NO_CREATE,
        )

    fun exato(c: Context): Boolean {
        val a = c.getSystemService(AlarmManager::class.java)
        return Build.VERSION.SDK_INT < 31 || a.canScheduleExactAlarms()
    }

    fun marca(c: Context) {
        val r = Retrato.le(c)
        val am = c.getSystemService(AlarmManager::class.java)
        val prefs = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        for (tipo in listOf("tocar", "antes")) {
            for (k in prefs.getStringSet(GUARDA[tipo], emptySet())!!) {
                pendente(c, intencao(c, tipo, k), criar = false)?.let { am.cancel(it); it.cancel() }
            }
        }
        val agora = System.currentTimeMillis()
        val marcados = mapOf("tocar" to mutableSetOf<String>(), "antes" to mutableSetOf())

        fun poe(ms: Long, p: PendingIntent, cheia: Boolean = false) {
            // Com o celular parado há horas, o Android segura os outros tipos
            // por vários minutos e às vezes não deixa abrir a tela. O de
            // despertador ele nunca atrasa.
            if (cheia && exato(c)) {
                am.setAlarmClock(AlarmManager.AlarmClockInfo(ms, Avisos.abre(c, "agenda")), p)
            } else if (exato(c)) am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, ms, p)
            else am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, ms, p)
        }

        if (r.avisos) {
            r.itens.asSequence()
                .filter { !it.feito && !it.evento }
                // Na hora, sempre. O aviso antes é a mais, e some se já passou.
                .flatMap { i ->
                    listOfNotNull(
                        Triple("tocar", i, i.quando),
                        if (i.avisar > 0) Triple("antes", i, i.quando - i.avisar * 60_000L) else null,
                    )
                }
                .filter { it.third > agora }
                .sortedBy { it.third }.take(QUANTOS)
                .forEach { (tipo, i, ms) ->
                    marcados.getValue(tipo) += i.chave
                    poe(ms, pendente(c, intencao(c, tipo, i.chave))!!, tipo == "tocar" && i.cheia(c))
                }
        }
        prefs.edit().apply { marcados.forEach { (t, l) -> putStringSet(GUARDA[t], l) } }.apply()

        val resumo = pendente(c, intencao(c, "resumo", "dia"))!!
        val vez = proximoResumo(r, agora)
        if (vez == null) am.cancel(resumo) else poe(vez, resumo)

        // Os widgets mudam quando a vez de alguém passa e na virada do dia.
        val meiaNoite = Dias.soma(Dias.zera(Dias.hoje()), 1).timeInMillis + 1000
        val troca = minOf(meiaNoite, r.proximo(agora)?.quando?.plus(1000) ?: Long.MAX_VALUE)
        am.set(AlarmManager.RTC, troca, pendente(c, intencao(c, "widgets", "vez"))!!)
    }

    private fun proximoResumo(r: Retrato, agora: Long): Long? {
        val s = r.resumo
        if (!s.optBoolean("ligado")) return null
        val dias = s.optJSONArray("dias") ?: return null
        val quais = (0 until dias.length()).map { dias.getInt(it) }
        val h = s.optInt("hora", 540)
        return (0..7).map { Dias.soma(Dias.zera(Dias.hoje()), it) }
            .filter { it[Calendar.DAY_OF_WEEK] - 1 in quais }
            .map { it.apply { set(Calendar.HOUR_OF_DAY, h / 60); set(Calendar.MINUTE, h % 60) }.timeInMillis }
            .firstOrNull { it > agora }
    }

    /** Ninguém respondeu em 1 minuto: para o som e deixa só o aviso. */
    fun marcaFim(c: Context, chave: String) {
        val am = c.getSystemService(AlarmManager::class.java)
        val p = pendente(c, intencao(c, "cansou", chave))!!
        val ms = System.currentTimeMillis() + 60_000
        // Os outros tipos podem atrasar vários minutos com o celular parado.
        if (exato(c)) am.setAlarmClock(AlarmManager.AlarmClockInfo(ms, Avisos.abre(c, "agenda")), p)
        else am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, ms, p)
    }

    fun tiraFim(c: Context, chave: String) {
        pendente(c, intencao(c, "cansou", chave), criar = false)?.let {
            c.getSystemService(AlarmManager::class.java).cancel(it)
            it.cancel()
        }
    }

    /** Clique num aviso ou widget que muda alguma coisa. */
    fun acao(c: Context, tipo: String, id: String, quando: Long): PendingIntent =
        pendente(c, intencao(c, tipo, "$id@$quando"))!!
}

object Avisos {
    private const val LEMBRETES = "lembretes"
    private const val RESUMO = "resumo"

    private fun canais(c: Context) {
        if (Build.VERSION.SDK_INT < 26) return
        val m = c.getSystemService(NotificationManager::class.java)
        m.createNotificationChannel(
            NotificationChannel(LEMBRETES, "Lembretes", NotificationManager.IMPORTANCE_HIGH).apply {
                description = "Toca na hora que você marcou"
                enableVibration(true)
                lockscreenVisibility = Notification.VISIBILITY_PRIVATE
            },
        )
        m.createNotificationChannel(
            NotificationChannel(RESUMO, "Resumo do dia", NotificationManager.IMPORTANCE_DEFAULT).apply {
                description = "O que tem pra hoje, na hora que você escolheu"
            },
        )
    }

    fun pode(c: Context) = NotificationManagerCompat.from(c).areNotificationsEnabled()

    fun abre(c: Context, destino: String): PendingIntent = PendingIntent.getActivity(
        c, 0,
        Intent(c, MainActivity::class.java).setAction(Intent.ACTION_VIEW)
            .setData(Uri.parse("deixa://abrir/${Uri.encode(destino)}"))
            .putExtra("destino", destino)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )

    private fun mostra(c: Context, etiqueta: String, n: Notification) {
        if (!pode(c)) return
        try {
            NotificationManagerCompat.from(c).notify(etiqueta, 1, n)
        } catch (_: SecurityException) {
            // Tiraram a permissão entre a conferência e agora.
        }
    }

    /**
     * Com [calado], é o mesmo aviso sem tocar de novo. O de [antes] é só um
     * aviso comum: a tela cheia fica pra hora marcada.
     */
    fun toca(
        c: Context, i: Item, noLocal: String? = null, calado: Boolean = false, antes: Boolean = false,
    ) {
        canais(c)
        val cheia = i.cheia(c) && noLocal == null && !calado && !antes
        val falta = i.quando - System.currentTimeMillis()
        val titulo = if (noLocal == null && falta > 60_000) "${i.titulo} em ${Dias.falta(falta)}" else i.titulo
        val texto = when {
            noLocal != null -> "Você $noLocal · ${i.local}"
            i.local.isNotEmpty() -> "${Dias.hora(i.quando)} · ${i.local}"
            else -> Dias.hora(i.quando)
        }
        val b = NotificationCompat.Builder(c, if (cheia) Toque.canal(c) else LEMBRETES)
            .setSmallIcon(R.drawable.ic_aviso)
            .setContentTitle(titulo).setContentText(texto)
            .setCategory(if (cheia) NotificationCompat.CATEGORY_ALARM else NotificationCompat.CATEGORY_REMINDER)
            .setPriority(if (cheia) NotificationCompat.PRIORITY_MAX else NotificationCompat.PRIORITY_HIGH)
            .setSilent(calado)
            .setAutoCancel(true)
            .setContentIntent(abre(c, "lembrete:${i.chave}"))
            .addAction(0, "Concluir", Alarmes.acao(c, "concluir", i.id, i.quando))
            .addAction(0, "Adiar 10 min", Alarmes.acao(c, "adiar", i.id, i.quando))
        if (!cheia) {
            if (!calado) b.setDefaults(NotificationCompat.DEFAULT_ALL)
            return mostra(c, i.chave, b.build())
        }
        if (Build.VERSION.SDK_INT < 26) {
            b.setSound(Toque.uri(c), android.media.AudioManager.STREAM_ALARM)
            if (Toque.vibra(c)) b.setVibrate(Toque.VIBRA)
        }
        val tela = "tocando:${i.chave}"
        b.setContentIntent(abre(c, tela))
        // Com o app aberto, a tela entra direto. Com o celular bloqueado, quem
        // abre é o Android. Em uso em outro app, ele só mostra o aviso no alto.
        if (!MainActivity.abre(tela)) {
            MainActivity.tocaNoBloqueio(c)
            b.setFullScreenIntent(abre(c, tela), true)
        }
        if (!pode(c)) return
        // O aviso de antes sai: quem fica é o do serviço, que toca o som.
        val comSom = b.build()
        b.setChannelId(Toque.canalQuieto(c)).setSound(null).setVibrate(null).setOngoing(true)
            .setForegroundServiceBehavior(NotificationCompat.FOREGROUND_SERVICE_IMMEDIATE)
            .setDeleteIntent(Alarmes.acao(c, "calou", i.id, i.quando))
        if (TocaSom.comeca(c, i.chave, b.build())) {
            NotificationManagerCompat.from(c).cancel(i.chave, 1)
        } else {
            // Repete o som até alguém responder.
            mostra(c, i.chave, comSom.apply { flags = flags or Notification.FLAG_INSISTENT })
        }
        Alarmes.marcaFim(c, i.chave)
    }

    fun resumo(c: Context) {
        val r = Retrato.le(c)
        val s = r.resumo
        val agora = System.currentTimeMillis()
        val hoje = r.doDia(Dias.hoje()).filter { !it.feito && !it.diaInteiro }
        val linhas = mutableListOf<String>()
        if (s.optBoolean("lembretes", true)) {
            linhas += when (hoje.size) {
                0 -> "Hoje seu dia está livre."
                1 -> "Hoje tem 1 lembrete, ${Dias.crase(hoje[0].quando)} ${Dias.hora(hoje[0].quando)}."
                else -> "Hoje são ${hoje.size} lembretes." +
                    (hoje.firstOrNull { it.quando > agora }
                        ?.let { " O próximo é ${Dias.crase(it.quando)} ${Dias.hora(it.quando)}." } ?: "")
            }
        }
        if (s.optBoolean("atrasados", true)) {
            val n = r.atrasados(Dias.zera(Dias.hoje()).timeInMillis)
            if (n > 0) linhas += if (n == 1) "Tem 1 atrasado." else "Tem $n atrasados."
        }
        if (s.optBoolean("notas")) {
            val f = r.notas.filter { it.optBoolean("fixada") }.map { it.getString("titulo") }
            if (f.isNotEmpty()) linhas += "Notas fixadas: ${f.take(3).joinToString(", ")}."
        }
        if (linhas.isEmpty()) return
        canais(c)
        val oi = Dias.saudacao(Dias.hoje())
        val texto = linhas.joinToString(" ")
        mostra(
            c, "resumo",
            NotificationCompat.Builder(c, RESUMO)
                .setSmallIcon(R.drawable.ic_aviso)
                .setContentTitle(if (r.nome.isEmpty()) oi else "$oi, ${r.nome}")
                .setContentText(texto)
                .setStyle(NotificationCompat.BigTextStyle().bigText(texto))
                .setAutoCancel(true)
                .setContentIntent(abre(c, "agenda"))
                .build(),
        )
    }

    /** Pro serviço que começou sem ter o que tocar. Sai na mesma hora. */
    fun vazio(c: Context): Notification =
        NotificationCompat.Builder(c, Toque.canalQuieto(c)).setSmallIcon(R.drawable.ic_aviso).setSilent(true).build()

    private fun ativos(c: Context, id: String) =
        c.getSystemService(NotificationManager::class.java).activeNotifications
            .filter { it.tag?.startsWith("$id@") == true }

    /** Some com os avisos do lembrete, de qualquer vez. */
    fun para(c: Context, id: String) {
        TocaSom.para(c, id)?.let { Alarmes.tiraFim(c, it) }
        val m = c.getSystemService(NotificationManager::class.java)
        ativos(c, id).forEach {
            m.cancel(it.tag, it.id)
            Alarmes.tiraFim(c, it.tag)
        }
    }

    /** Para o som e deixa o aviso na lista, pra ninguém perder o lembrete. */
    fun cala(c: Context, id: String) {
        val r = Retrato.le(c)
        TocaSom.para(c, id)?.let { chave ->
            Alarmes.tiraFim(c, chave)
            r.acha(id, chave.substringAfterLast('@').toLongOrNull() ?: 0)
                ?.takeIf { !it.feito }?.let { toca(c, it, calado = true) }
        }
        ativos(c, id).filter {
            Build.VERSION.SDK_INT < 26 || Toque.eCanal(it.notification.channelId)
        }.forEach { n ->
            Alarmes.tiraFim(c, n.tag)
            val i = r.acha(id, n.tag.substringAfterLast('@').toLongOrNull() ?: 0)
            if (i != null && !i.feito) toca(c, i, calado = true)
            else c.getSystemService(NotificationManager::class.java).cancel(n.tag, n.id)
        }
    }
}

/** Alarmes, botões dos avisos e dos widgets, e o celular ligando. */
class Receptor : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) {
        val chave = i.data?.lastPathSegment ?: ""
        val id = chave.substringBeforeLast('@')
        val quando = chave.substringAfterLast('@', "0").toLongOrNull() ?: 0
        when (i.action) {
            "tocar", "antes" -> Retrato.le(c).let { r ->
                if (r.avisos) r.acha(id, quando)?.takeIf { !it.feito }
                    ?.let { Avisos.toca(c, it, antes = i.action == "antes") }
            }
            // Arrastou o aviso pro lado: só para de tocar.
            "calou" -> {
                Avisos.para(c, id)
                MainActivity.paraNoBloqueio()
            }
            "cansou" -> {
                Avisos.cala(c, id)
                MainActivity.paraNoBloqueio()
            }
            "resumo" -> Avisos.resumo(c)
            "concluir", "desfazer", "adiar" -> {
                val a = JSONObject().put("id", id).put("quando", quando).put("acao", i.action)
                if (i.action == "adiar") {
                    val m = System.currentTimeMillis() + 10 * 60_000
                    a.put("novo", m - m % 60_000)
                }
                Retrato.anota(c, a)
                Avisos.para(c, id)
                MainActivity.paraNoBloqueio()
                MainActivity.avisaPendentes()
            }
        }
        Alarmes.marca(c)
        Widgets.atualiza(c)
    }
}

/** O Android esquece os alarmes ao reiniciar ou trocar a hora. */
class Religa : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) {
        when (i.action) {
            Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED,
            AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED -> {
                if (i.action == Intent.ACTION_MY_PACKAGE_REPLACED) VersaoNova.some(c)
                Alarmes.marca(c)
                Chegadas.marca(c)
                Widgets.atualiza(c)
            }
        }
    }
}

fun temPermissao(c: Context, p: String) =
    ContextCompat.checkSelfPermission(c, p) == android.content.pm.PackageManager.PERMISSION_GRANTED
