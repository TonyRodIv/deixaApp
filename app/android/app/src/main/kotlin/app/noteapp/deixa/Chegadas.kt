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
import org.json.JSONObject

/** Avisa ao chegar no lugar do lembrete ou ao sair dele, só no dia. */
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
            .filter { r.avisos && !it.feito && it.j.has("lat") && quando(it) != "nao" && fimDoDia(it.quando) > agora }
            .take(LIMITE)
            .map {
                Geofence.Builder().setRequestId(it.chave)
                    .setCircularRegion(it.j.getDouble("lat"), it.j.getDouble("lon"), RAIO)
                    .setTransitionTypes(
                        if (quando(it) == "sair") Geofence.GEOFENCE_TRANSITION_EXIT
                        else Geofence.GEOFENCE_TRANSITION_ENTER,
                    )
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

    /** chegar, sair ou nao. */
    fun quando(i: Item): String = i.j.optString("avisaLocal", "chegar")

    private fun fimDoDia(ms: Long) = Dias.soma(Dias.zera(Dias.de(ms)), 1).timeInMillis
}

class Chegou : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) {
        val e = GeofencingEvent.fromIntent(i) ?: return
        if (e.hasError()) return
        val saiu = e.geofenceTransition == Geofence.GEOFENCE_TRANSITION_EXIT
        val r = Retrato.le(c)
        for (g in e.triggeringGeofences.orEmpty()) {
            val id = g.requestId.substringBeforeLast('@')
            val q = g.requestId.substringAfterLast('@').toLong()
            val item = r.acha(id, q) ?: continue
            // A cerca antiga ainda pode disparar logo depois de a pessoa mudar.
            if (Chegadas.quando(item) != if (saiu) "sair" else "chegar") continue
            if (item.feito || !Dias.mesmo(Dias.de(q), Dias.hoje())) continue
            if (!saiu) {
                // O cabeçalho do Início mostra onde a pessoa acabou de chegar.
                Retrato.anota(
                    c,
                    JSONObject().put("id", id).put("quando", q).put("acao", "chegou")
                        .put("em", System.currentTimeMillis()),
                )
                MainActivity.avisaPendentes()
            }
            Avisos.toca(c, item, noLocal = if (saiu) "saiu" else "chegou")
        }
    }
}
