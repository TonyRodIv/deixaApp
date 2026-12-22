package app.noteapp.deixa

import android.Manifest
import android.annotation.SuppressLint
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import com.google.android.gms.location.Geofence
import com.google.android.gms.location.GeofencingEvent
import com.google.android.gms.location.GeofencingRequest
import com.google.android.gms.location.LocationServices

/** Avisa ao chegar no lugar do lembrete, só no dia dele. */
object Chegadas {
    private const val RAIO = 150f

    /** O sistema aceita 100 por app. */
    private const val LIMITE = 90

    fun pode(c: Context) = temPermissao(c, Manifest.permission.ACCESS_FINE_LOCATION) &&
        (Build.VERSION.SDK_INT < 29 || temPermissao(c, Manifest.permission.ACCESS_BACKGROUND_LOCATION))

    @SuppressLint("MissingPermission")
    fun marca(c: Context) {
        if (!pode(c)) return
        val cliente = LocationServices.getGeofencingClient(c)
        val p = PendingIntent.getBroadcast(
            c, 0, Intent(c, Chegou::class.java),
            // O sistema escreve nele quem chegou, então não pode ser imutável.
            PendingIntent.FLAG_UPDATE_CURRENT or
                if (Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else 0,
        )
        val r = Retrato.le(c)
        val agora = System.currentTimeMillis()
        val cercas = r.itens
            .filter { r.avisos && !it.feito && it.j.has("lat") && fimDoDia(it.quando) > agora }
            .take(LIMITE)
            .map {
                Geofence.Builder().setRequestId(it.chave)
                    .setCircularRegion(it.j.getDouble("lat"), it.j.getDouble("lon"), RAIO)
                    .setTransitionTypes(Geofence.GEOFENCE_TRANSITION_ENTER)
                    .setExpirationDuration(fimDoDia(it.quando) - agora)
                    .build()
            }
        cliente.removeGeofences(p).addOnCompleteListener {
            if (cercas.isEmpty()) return@addOnCompleteListener
            cliente.addGeofences(
                GeofencingRequest.Builder().setInitialTrigger(0).addGeofences(cercas).build(), p,
            )
        }
    }

    private fun fimDoDia(ms: Long) = Dias.soma(Dias.zera(Dias.de(ms)), 1).timeInMillis
}

class Chegou : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) {
        val e = GeofencingEvent.fromIntent(i) ?: return
        if (e.hasError()) return
        val r = Retrato.le(c)
        for (g in e.triggeringGeofences.orEmpty()) {
            val id = g.requestId.substringBeforeLast('@')
            val q = g.requestId.substringAfterLast('@').toLong()
            val item = r.acha(id, q) ?: continue
            if (!item.feito && Dias.mesmo(Dias.de(q), Dias.hoje())) Avisos.toca(c, item, chegou = true)
        }
    }
}
