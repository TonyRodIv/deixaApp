package app.noteapp.deixa

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Intent
import android.os.Bundle
import android.os.PowerManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * A tela que o celular abre pra escolher o que o widget mostra. Fica separada
 * da MainActivity: roda na pilha do launcher, devolve um resultado pra ele e
 * não carrega o Início.
 */
class ConfiguraWidget : FlutterActivity() {
    private var widget = AppWidgetManager.INVALID_APPWIDGET_ID
    private var tipo: Tipo? = null

    override fun onCreate(b: Bundle?) {
        travaNoCelular()
        widget = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID)
        // A tela é aberta de fora: só vale pra um widget que é mesmo do Deixa.
        tipo = Widgets.tipo(this, widget)
        // Vale até a pessoa escolher. Sair pelo voltar não muda nada.
        responde(Activity.RESULT_CANCELED)
        super.onCreate(b)
        if (tipo == null) finish()
    }

    private fun responde(resultado: Int) =
        setResult(resultado, Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widget))

    /** Função do main.dart que abre só a escolha. */
    override fun getDartEntrypointFunctionName(): String = "configuraWidget"

    override fun configureFlutterEngine(e: FlutterEngine) {
        super.configureFlutterEngine(e)
        MethodChannel(e.dartExecutor.binaryMessenger, "deixa/nativo").setMethodCallHandler(::atende)
    }

    private fun atende(m: MethodCall, r: MethodChannel.Result) {
        val t = tipo
        when (m.method) {
            "widget" -> r.success(
                t?.let {
                    mapOf(
                        "tipo" to it.name,
                        "atual" to Escolha.atual(this, Retrato.le(this), widget),
                        "lista" to Widgets.mostraLista(this, it, widget),
                    )
                },
            )
            "escolheWidget" -> {
                if (t != null) {
                    val escolha = m.argument<String>("escolha").orEmpty()
                    m.argument<String>("dados")?.let { Retrato.poeEscolhido(this, escolha, it) }
                    Escolha.guarda(this, widget, escolha)
                    // Quem configura desenha: o sistema não manda atualizar depois daqui.
                    AppWidgetManager.getInstance(this)?.let { Widgets.desenha(this, it, t, intArrayOf(widget)) }
                    responde(Activity.RESULT_OK)
                }
                r.success(null)
                finish()
            }
            "economia" -> r.success(getSystemService(PowerManager::class.java).isPowerSaveMode)
            else -> r.notImplemented()
        }
    }
}
