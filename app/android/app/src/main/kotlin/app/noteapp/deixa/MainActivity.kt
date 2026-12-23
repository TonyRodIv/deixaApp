package app.noteapp.deixa

import android.Manifest
import android.app.Activity
import android.app.KeyguardManager
import android.app.NotificationManager
import android.content.ActivityNotFoundException
import android.content.BroadcastReceiver
import android.content.ContentUris
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ActivityInfo
import android.content.res.Configuration
import android.location.Geocoder
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.CalendarContract
import android.provider.OpenableColumns
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.lang.ref.WeakReference
import java.util.Calendar
import java.util.Locale
import java.util.TimeZone
import java.util.concurrent.Executors

/** No celular a tela fica em pé. Tablet e dobrável aberto giram à vontade. */
fun Activity.travaNoCelular() {
    val quer = if (resources.configuration.smallestScreenWidthDp < 600) ActivityInfo.SCREEN_ORIENTATION_PORTRAIT
    else ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED
    if (requestedOrientation != quer) requestedOrientation = quer
}

class MainActivity : FlutterActivity() {
    private var canal: MethodChannel? = null
    private var destino: String? = null
    private var pedido: ((Boolean) -> Unit)? = null
    private var naVolta: (() -> Unit)? = null
    private var arquivo: Pair<ByteArray, MethodChannel.Result>? = null
    private var escolha: MethodChannel.Result? = null
    private var som: MethodChannel.Result? = null
    private var naFrente = false

    /** O Flutter já perguntou onde abrir. */
    private var perguntou = false
    private val fundo = Executors.newSingleThreadExecutor()
    private val tela = Handler(Looper.getMainLooper())

    companion object {
        private var viva: WeakReference<MainActivity>? = null

        /** Tem lembrete tocando com o celular bloqueado. */
        private var tocando = false

        /**
         * Libera a tela por cima do bloqueio antes do aviso. O Android só
         * entrega o aviso a uma tela que já pode aparecer: liberar na chegada
         * dele deixava o lembrete preso atrás do bloqueio.
         */
        fun tocaNoBloqueio(c: Context) {
            val ligada = c.getSystemService(PowerManager::class.java).isInteractive
            val trancado = c.getSystemService(KeyguardManager::class.java).isKeyguardLocked
            if (ligada && !trancado) return
            tocando = true
            viva?.get()?.sobreBloqueio()
        }

        fun paraNoBloqueio() {
            tocando = false
            viva?.get()?.sobreBloqueio()
        }

        /** Conta pro Flutter, se ele estiver aberto, que há algo na fila. */
        fun avisaPendentes() {
            viva?.get()?.let { a -> a.tela.post { a.canal?.invokeMethod("pendentes", null) } }
        }

        /** Só com o app na tela. */
        fun abre(destino: String): Boolean {
            val a = viva?.get()?.takeIf { it.naFrente } ?: return false
            a.tela.post { a.canal?.invokeMethod("abrir", destino) }
            return true
        }

        fun instalacao(como: String) {
            viva?.get()?.let { a -> a.tela.post { a.canal?.invokeMethod("instalacao", como) } }
        }

        /** A pergunta do Android antes de instalar. Só abre com o app na tela. */
        fun mostra(i: Intent): Boolean =
            viva?.get()?.let { a -> runCatching { a.startActivity(i) }.isSuccess } ?: false
    }

    override fun onConfigurationChanged(c: Configuration) {
        super.onConfigurationChanged(c)
        travaNoCelular()
    }

    override fun onCreate(b: Bundle?) {
        travaNoCelular()
        super.onCreate(b)
        viva = WeakReference(this)
        // Ao girar ou voltar da lista de recentes o Android repete o intent antigo.
        val repetido = b != null || intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        destino = if (repetido) null else intent.getStringExtra("destino")
        if (destino?.startsWith("tocando:") == true) tocando = true
        sobreBloqueio()
    }

    override fun onNewIntent(i: Intent) {
        super.onNewIntent(i)
        i.getStringExtra("destino")?.let {
            tocando = it.startsWith("tocando:")
            sobreBloqueio()
            // O Flutter ainda está abrindo: ele pergunta quando ficar pronto.
            if (perguntou) canal?.invokeMethod("abrir", it) else destino = it
        }
    }

    /** Só o lembrete tocando aparece por cima da tela bloqueada. */
    private fun sobreBloqueio() {
        if (Build.VERSION.SDK_INT >= 27) {
            setShowWhenLocked(tocando)
            setTurnScreenOn(tocando)
        }
    }

    /** Ligou ou desligou a economia com o app aberto: troca na hora. */
    private val economia = object : BroadcastReceiver() {
        override fun onReceive(c: Context, i: Intent) {
            canal?.invokeMethod("economia", getSystemService(PowerManager::class.java).isPowerSaveMode)
        }
    }

    override fun onStart() {
        super.onStart()
        registerReceiver(economia, IntentFilter(PowerManager.ACTION_POWER_SAVE_MODE_CHANGED))
    }

    override fun onStop() {
        super.onStop()
        unregisterReceiver(economia)
        // Com a tela apagando ou acendendo, o Android para e volta: o lembrete
        // continua por cima até alguém responder ou desbloquear.
        if (!getSystemService(KeyguardManager::class.java).isKeyguardLocked) paraNoBloqueio()
        Toque.ouve(this, null)
    }

    override fun onDestroy() {
        if (viva?.get() === this) viva = null
        fundo.shutdown()
        super.onDestroy()
    }

    override fun configureFlutterEngine(e: FlutterEngine) {
        super.configureFlutterEngine(e)
        canal = MethodChannel(e.dartExecutor.binaryMessenger, "deixa/nativo").apply {
            setMethodCallHandler(::atende)
        }
    }

    private fun atende(m: MethodCall, r: MethodChannel.Result) {
        when (m.method) {
            "destino" -> {
                perguntou = true
                r.success(destino.also { destino = null })
            }
            "agenda" -> {
                val json = m.arguments as String
                emFundo(r) {
                    Retrato.recebe(this, json)
                    Alarmes.marca(this)
                    Chegadas.marca(this)
                    Widgets.atualiza(this)
                    Widgets.previas(this)
                    null
                }
            }
            "escolhidos" -> r.success(Escolha.todas(this))
            "pendentes" -> r.success(Retrato.tiraFila(this))
            "para" -> {
                Avisos.para(this, m.arguments as String)
                paraNoBloqueio()
                r.success(null)
            }
            "cala" -> {
                Avisos.cala(this, m.arguments as String)
                paraNoBloqueio()
                r.success(null)
            }
            "toque" -> {
                Toque.guarda(this, m.argument("cheia")!!, m.argument("som")!!, m.argument("vibra")!!)
                r.success(null)
            }
            "ouve" -> {
                Toque.ouve(this, m.arguments as String?)
                r.success(null)
            }
            "escolheSom" -> {
                som?.success(null)
                som = r
                val atual = (m.arguments as String).takeIf { it.startsWith("content:") }?.let(Uri::parse)
                lanca(
                    Intent(RingtoneManager.ACTION_RINGTONE_PICKER)
                        .putExtra(RingtoneManager.EXTRA_RINGTONE_TYPE, RingtoneManager.TYPE_ALARM)
                        .putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_DEFAULT, false)
                        .putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_SILENT, false)
                        .putExtra(RingtoneManager.EXTRA_RINGTONE_EXISTING_URI, atual),
                    SOM,
                )
            }
            "tem" -> r.success(tem(m.arguments as String))
            "pede" -> pede(m.arguments as String) { r.success(it) }
            "eventos" -> {
                val de = m.argument<Number>("de")!!.toLong()
                val ate = m.argument<Number>("ate")!!.toLong()
                emFundo(r) { eventos(de, ate) }
            }
            "lugares" -> lugares(m.arguments as String, r)
            "rota" -> r.success(rota(m.argument("nome")!!, m.argument("lat"), m.argument("lon")))
            "link" -> r.success(abre(m.arguments as String))
            "guarda" -> {
                arquivo?.second?.success(false)
                arquivo = m.argument<ByteArray>("bytes")!! to r
                lanca(
                    Intent(Intent.ACTION_CREATE_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE)
                        .setType(m.argument("tipo")).putExtra(Intent.EXTRA_TITLE, m.argument<String>("nome")),
                    GUARDA,
                )
            }
            "escolhe" -> {
                escolha?.success(emptyList<Any>())
                escolha = r
                val tipos = m.arguments as List<*>
                lanca(
                    Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE)
                        .setType("*/*").putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
                        .putExtra(Intent.EXTRA_MIME_TYPES, tipos.map { "$it" }.toTypedArray()),
                    ESCOLHE,
                )
            }
            "fixaWidget" -> r.success(Widgets.fixa(this, Tipo.valueOf(m.arguments as String)))
            "semLimite" -> r.success(Atualiza.semLimite(this))
            "instala" -> {
                val caminho = m.argument<String>("caminho")!!
                val sha = m.argument<String>("sha")!!
                emFundo(r) {
                    Atualiza.instala(this, caminho, sha)
                    true
                }
            }
            "economia" -> r.success(getSystemService(PowerManager::class.java).isPowerSaveMode)
            else -> r.notImplemented()
        }
    }

    /** Trabalho de disco fora da tela, com a resposta de volta nela. */
    private fun emFundo(r: MethodChannel.Result, f: () -> Any?) = fundo.execute {
        val x = runCatching(f)
        tela.post {
            x.onSuccess { r.success(it) }
                .onFailure { r.error("nativo", it.message, null) }
        }
    }

    // Permissões

    private fun tem(p: String): Boolean = when (p) {
        "avisos" -> Avisos.pode(this)
        "calendario" -> temPermissao(this, Manifest.permission.READ_CALENDAR)
        "chegada" -> Chegadas.pode(this)
        "exato" -> Alarmes.exato(this)
        "instalar" -> Build.VERSION.SDK_INT < 26 || packageManager.canRequestPackageInstalls()
        "telaCheia" -> Build.VERSION.SDK_INT < 34 ||
            getSystemService(NotificationManager::class.java).canUseFullScreenIntent()
        else -> false
    }

    private fun pede(p: String, fim: (Boolean) -> Unit) {
        if (tem(p)) return fim(true)
        when (p) {
            "avisos" ->
                if (Build.VERSION.SDK_INT >= 33) permissao(Manifest.permission.POST_NOTIFICATIONS) { fim(tem(p)) }
                else fim(false)
            "calendario" -> permissao(Manifest.permission.READ_CALENDAR, fim = fim)
            // O Android só deixa pedir o "sempre" depois do "durante o uso".
            "chegada" -> permissao(
                Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION,
            ) {
                if (Build.VERSION.SDK_INT < 29 || !temPermissao(this, Manifest.permission.ACCESS_FINE_LOCATION)) {
                    fim(tem(p))
                } else {
                    permissao(Manifest.permission.ACCESS_BACKGROUND_LOCATION) { fim(tem(p)) }
                }
            }
            "exato" ->
                if (Build.VERSION.SDK_INT >= 31) ajuste(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, p, fim)
                else fim(true)
            "instalar" -> ajuste(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, p, fim)
            "telaCheia" ->
                if (Build.VERSION.SDK_INT >= 34) ajuste(Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT, p, fim)
                else fim(true)
            else -> fim(false)
        }
    }

    private fun permissao(vararg p: String, fim: (Boolean) -> Unit) {
        pedido?.invoke(false)
        pedido = fim
        requestPermissions(p, PERMISSAO)
    }

    /** Abre a tela de ajustes e responde quando a pessoa volta. */
    private fun ajuste(acao: String, p: String, fim: (Boolean) -> Unit) {
        naVolta = { fim(tem(p)) }
        try {
            startActivity(Intent(acao, Uri.parse("package:$packageName")))
        } catch (_: ActivityNotFoundException) {
            naVolta = null
            fim(false)
        }
    }

    override fun onPause() {
        naFrente = false
        super.onPause()
    }

    override fun onResume() {
        super.onResume()
        naFrente = true
        naVolta?.let { naVolta = null; it() }
    }

    override fun onRequestPermissionsResult(codigo: Int, p: Array<out String>, r: IntArray) {
        super.onRequestPermissionsResult(codigo, p, r)
        if (codigo != PERMISSAO) return
        val f = pedido
        pedido = null
        f?.invoke(r.isNotEmpty() && r[0] == 0)
    }

    // Calendário. Só leitura.

    private fun eventos(de: Long, ate: Long): List<Map<String, Any?>> {
        if (!tem("calendario")) return emptyList()
        val uri = CalendarContract.Instances.CONTENT_URI.buildUpon().let {
            ContentUris.appendId(it, de)
            ContentUris.appendId(it, ate)
            it.build()
        }
        val l = mutableListOf<Map<String, Any?>>()
        val ids = mutableSetOf<Long>()
        val i = arrayOf(
                CalendarContract.Instances.EVENT_ID, CalendarContract.Instances.TITLE,
                CalendarContract.Instances.BEGIN, CalendarContract.Instances.END,
                CalendarContract.Instances.ALL_DAY, CalendarContract.Instances.EVENT_LOCATION,
                CalendarContract.Instances.DESCRIPTION, CalendarContract.Instances.OWNER_ACCOUNT,
            )
        contentResolver.query(
            uri, i,
            "${CalendarContract.Instances.VISIBLE} = 1 AND " +
                "${CalendarContract.Instances.SELF_ATTENDEE_STATUS} != ${CalendarContract.Attendees.ATTENDEE_STATUS_DECLINED}",
            null, CalendarContract.Instances.BEGIN,
        )?.use { c ->
            while (c.moveToNext()) {
                val inteiro = c.getInt(4) == 1
                val local = c.getString(5).orEmpty()
                val link = LINK.find(local)?.value ?: LINK.find(c.getString(6).orEmpty())?.value
                ids += c.getLong(0)
                l += mapOf(
                    "id" to c.getString(0),
                    "titulo" to c.getString(1).orEmpty().ifBlank { "Sem título" },
                    "inicio" to if (inteiro) daqui(c.getLong(2)) else c.getLong(2),
                    "fim" to if (inteiro) daqui(c.getLong(3)) else c.getLong(3),
                    "diaInteiro" to inteiro,
                    "local" to if (LINK.containsMatchIn(local)) "" else local,
                    "link" to link,
                    "dono" to c.getString(7).orEmpty(),
                )
            }
        }
        val pessoas = pessoas(ids)
        return l.map { it + ("pessoas" to pessoas[(it["id"] as String).toLong()].orEmpty()) }
    }

    /** Só de quem está na janela lida. */
    private fun pessoas(ids: Set<Long>): Map<Long, List<String>> {
        val m = mutableMapOf<Long, MutableList<String>>()
        for (parte in ids.chunked(400)) contentResolver.query(
            CalendarContract.Attendees.CONTENT_URI,
            arrayOf(
                CalendarContract.Attendees.EVENT_ID, CalendarContract.Attendees.ATTENDEE_NAME,
                CalendarContract.Attendees.ATTENDEE_EMAIL,
            ), "${CalendarContract.Attendees.EVENT_ID} IN (${parte.joinToString(",")})", null, null,
        )?.use { c ->
            while (c.moveToNext()) {
                val nome = c.getString(1).orEmpty().ifBlank { c.getString(2).orEmpty().substringBefore('@') }
                if (nome.isNotBlank()) m.getOrPut(c.getLong(0)) { mutableListOf() } += nome
            }
        }
        return m
    }

    /** Dia inteiro vem em UTC. Passa pra meia-noite daqui. */
    private fun daqui(utc: Long): Long {
        val u = Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply { timeInMillis = utc }
        return Calendar.getInstance().apply {
            clear()
            set(u[Calendar.YEAR], u[Calendar.MONTH], u[Calendar.DAY_OF_MONTH])
        }.timeInMillis
    }

    // Lugares

    private fun lugares(texto: String, r: MethodChannel.Result) {
        if (!Geocoder.isPresent()) return r.success(emptyList<Any>())
        emFundo(r) {
            @Suppress("DEPRECATION")
            val l = Geocoder(this, Locale("pt", "BR")).getFromLocationName(texto, 4).orEmpty()
            l.map {
                val linha = it.getAddressLine(0) ?: it.featureName.orEmpty()
                mapOf(
                    "nome" to (it.featureName?.takeIf { n -> n.any(Char::isLetter) } ?: linha.substringBefore(',')),
                    "endereco" to linha, "lat" to it.latitude, "lon" to it.longitude,
                )
            }
        }
    }

    private fun rota(nome: String, lat: Double?, lon: Double?): Boolean {
        val onde = Uri.encode(nome)
        return abre(if (lat != null && lon != null) "geo:$lat,$lon?q=$lat,$lon($onde)" else "geo:0,0?q=$onde")
    }

    private fun abre(link: String): Boolean {
        val u = Uri.parse(if (link.contains(':')) link else "https://$link")
        // O link vem do texto da pessoa ou de um convite: só tipos conhecidos.
        if (u.scheme?.lowercase() !in listOf("http", "https", "geo", "mailto", "tel")) return false
        return try {
            startActivity(Intent(Intent.ACTION_VIEW, u))
            true
        } catch (_: ActivityNotFoundException) {
            false
        }
    }

    // Arquivos

    private fun lanca(i: Intent, codigo: Int) = try {
        @Suppress("DEPRECATION")
        startActivityForResult(i, codigo)
    } catch (_: ActivityNotFoundException) {
        responde(codigo, null)
    }

    @Deprecated("O FlutterActivity ainda usa este caminho")
    override fun onActivityResult(codigo: Int, resultado: Int, dados: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(codigo, resultado, dados)
        if (codigo == GUARDA || codigo == ESCOLHE || codigo == SOM) {
            responde(codigo, dados.takeIf { resultado == Activity.RESULT_OK })
        }
    }

    private fun responde(codigo: Int, dados: Intent?) {
        if (codigo == SOM) {
            val r = som ?: return
            som = null
            @Suppress("DEPRECATION")
            val u = dados?.getParcelableExtra<Uri>(RingtoneManager.EXTRA_RINGTONE_PICKED_URI)
                ?: return r.success(null)
            val nome = runCatching { RingtoneManager.getRingtone(this, u).getTitle(this) }.getOrNull()
            return r.success(mapOf("som" to "$u", "nome" to (nome ?: "Som do celular")))
        }
        if (codigo == GUARDA) {
            val (bytes, r) = arquivo ?: return
            arquivo = null
            val u = dados?.data ?: return r.success(false)
            emFundo(r) {
                contentResolver.openOutputStream(u, "wt")!!.use { it.write(bytes) }
                true
            }
        } else {
            val r = escolha ?: return
            escolha = null
            val uris = buildList {
                dados?.clipData?.let { c -> for (i in 0 until c.itemCount) add(c.getItemAt(i).uri) }
                if (isEmpty()) dados?.data?.let(::add)
            }
            emFundo(r) {
                uris.map { u ->
                    mapOf(
                        "nome" to nomeDe(u),
                        "bytes" to contentResolver.openInputStream(u)!!.use { it.readBytes() },
                    )
                }
            }
        }
    }

    private fun nomeDe(u: Uri): String =
        contentResolver.query(u, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { if (it.moveToFirst()) it.getString(0) else null } ?: "arquivo"
}

private const val PERMISSAO = 41
private const val GUARDA = 42
private const val ESCOLHE = 43
private const val SOM = 44
private val LINK = Regex("""https?://[^\s"<>]+""")
