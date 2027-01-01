package com.nb.capital.widget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.res.Configuration
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import com.nb.capital.MainActivity
import com.nb.capital.R
import org.json.JSONObject
import java.time.LocalDate

/** Lo gastado este mes y el botón + para anotar. */
class MesWidget : WidgetDeCapital("mes")

/** Los próximos pagos y cobros. */
class ProximosWidget : WidgetDeCapital("proximos")

abstract class WidgetDeCapital(private val cual: String) : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) =
        Widgets.pintar(context, manager, cual, ids)

    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, opciones: Bundle) =
        Widgets.pintar(context, manager, cual, intArrayOf(id))
}

/**
 * Pinta los widgets con lo último que mandó Dart (lib/features/widgets/): los textos llegan en el
 * idioma de la app y los colores son los de su tema. Aquí no se abre la base de datos. El día se
 * calcula aquí para que cambie solo a medianoche, aunque la app esté cerrada.
 */
object Widgets {
    private val CLASES = mapOf("mes" to MesWidget::class.java, "proximos" to ProximosWidget::class.java)
    private val LAYOUTS = mapOf("mes" to R.layout.widget_mes, "proximos" to R.layout.widget_proximos)
    private val COLORES = mapOf(
        "fondo" to R.color.widget_fondo,
        "alta" to R.color.widget_alta,
        "texto" to R.color.widget_texto,
        "texto2" to R.color.widget_texto2,
        "acento" to R.color.widget_acento,
        "tinta" to R.color.widget_tinta,
    )

    private fun prefs(c: Context): SharedPreferences = c.getSharedPreferences("nb_widgets", Context.MODE_PRIVATE)

    /** Guarda lo que enseña [cual] (`mes`, `proximos` o `tema`, en JSON) y lo repinta. */
    fun publicar(c: Context, cual: String, json: String) {
        if (cual != "tema" && cual !in CLASES) return
        prefs(c).edit().putString(cual, json).apply()
        if (cual == "tema") repintarTodo(c) else repintar(c, cual)
    }

    fun repintarTodo(c: Context) = CLASES.keys.forEach { repintar(c, it) }

    /** Pide al sistema añadir el widget; `false` si la pantalla de inicio no lo permite. */
    fun fijar(c: Context, cual: String): Boolean {
        val clase = CLASES[cual] ?: return false
        val manager = AppWidgetManager.getInstance(c) ?: return false
        return manager.isRequestPinAppWidgetSupported &&
            manager.requestPinAppWidget(ComponentName(c, clase), null, null)
    }

    private fun repintar(c: Context, cual: String) {
        val manager = AppWidgetManager.getInstance(c) ?: return
        val ids = manager.getAppWidgetIds(ComponentName(c, CLASES.getValue(cual)))
        if (ids.isNotEmpty()) pintar(c, manager, cual, ids)
    }

    private fun leer(c: Context, cual: String): JSONObject? =
        prefs(c).getString(cual, null)?.let { runCatching { JSONObject(it) }.getOrNull() }

    fun pintar(c: Context, manager: AppWidgetManager, cual: String, ids: IntArray) {
        val tema = leer(c, "tema")
        val color = COLORES.mapValues { (k, r) -> tema?.optLong(k, -1L)?.takeIf { it >= 0 }?.toInt() ?: c.getColor(r) }
        val d = leer(c, cual)
        for (id in ids) {
            val v = RemoteViews(c.packageName, LAYOUTS.getValue(cual))
            val t = Lienzo(c, v, color, tamanoDp(c, manager, id))
            t.tinte(R.id.w_fondo, "fondo")
            t.tinte(R.id.w_icono, "acento")
            v.setTextColor(R.id.w_titulo, color.getValue("texto2"))
            d?.optString("titulo")?.takeIf { it.isNotEmpty() }?.let { v.setTextViewText(R.id.w_titulo, it) }
            v.setTextColor(R.id.w_linea, color.getValue(if (cual == "proximos") "texto" else "texto2"))
            if (cual == "mes") mes(t, d) else proximos(t, d)
            manager.updateAppWidget(id, v)
        }
    }

    private class Lienzo(val c: Context, val v: RemoteViews, val color: Map<String, Int>, val tamano: Pair<Float, Float>) {
        val letra: Float = c.resources.configuration.fontScale

        /** Alto que queda para el contenido, sin los bordes. */
        val alto: Float = tamano.second - 28

        fun tinte(vista: Int, k: String) {
            v.setInt(vista, "setColorFilter", color.getValue(k))
            v.setInt(vista, "setImageAlpha", 255)
        }

        fun ver(vista: Int, si: Boolean) = v.setViewVisibility(vista, if (si) View.VISIBLE else View.GONE)
    }

    private fun mes(t: Lienzo, d: JSONObject?) {
        val v = t.v
        v.setOnClickPendingIntent(R.id.w_raiz, abrir(t.c, "hoy", 30))
        v.setOnClickPendingIntent(R.id.w_nuevo, abrir(t.c, "nuevo", 31))
        t.tinte(R.id.w_nuevo_fondo, "acento")
        t.tinte(R.id.w_nuevo_mas, "tinta")
        v.setTextColor(R.id.w_cifra, t.color.getValue("texto"))
        // En dos casillas el botón + deja poco sitio: antes sobra el ícono que cortar el título.
        val estrecho = t.tamano.first < 180 * t.letra
        t.ver(R.id.w_icono, !estrecho)
        v.setTextViewTextSize(R.id.w_titulo, TypedValue.COMPLEX_UNIT_SP, if (estrecho) 12f else 13f)
        // En un widget bajo sobra primero la barra y luego el renglón; el botón + nunca.
        val cifra = 30 * t.letra
        val linea = 17 * t.letra
        t.ver(R.id.w_cifra, d != null)
        t.ver(R.id.w_linea, d == null || t.alto >= 44 + cifra + linea)
        t.ver(R.id.w_barra, d != null && d.optDouble("parte", -1.0) >= 0 && t.alto >= 58 + cifra + linea)
        if (d == null) return
        // Un mes nuevo empieza en cero aunque la app no se haya abierto.
        val vigente = d.optString("mes") == LocalDate.now().toString().take(7)
        val texto = d.optString(if (vigente) "cifra" else "cero")
        v.setTextViewText(R.id.w_cifra, texto)
        // La cifra crece con el widget, sin cortarse.
        val sp = ((t.tamano.first - 28) / (texto.length.coerceAtLeast(4) * 0.58f) / t.letra).coerceIn(12f, 30f)
        v.setTextViewTextSize(R.id.w_cifra, TypedValue.COMPLEX_UNIT_SP, sp)
        v.setTextViewText(R.id.w_linea, if (vigente) d.optString("linea") else "")
        t.tinte(R.id.w_pista, "alta")
        t.tinte(R.id.w_avance, "acento")
        val parte = if (vigente) d.optDouble("parte", 0.0).coerceIn(0.0, 1.0) else 0.0
        v.setInt(R.id.w_avance, "setImageLevel", (parte * 10000).toInt())
    }

    private fun proximos(t: Lienzo, d: JSONObject?) {
        val v = t.v
        v.setOnClickPendingIntent(R.id.w_raiz, abrir(t.c, "hoy", 30))
        v.removeAllViews(R.id.w_filas)
        val hoy = LocalDate.now()
        val todas = d?.optJSONArray("filas")
        // Lo ya vencido se va solo, salvo lo que sigue pendiente hasta que se resuelva.
        val filas = (0 until (todas?.length() ?: 0)).map { todas!!.getJSONObject(it) }
            .filter { it.optBoolean("sigue") || it.optString("fecha") >= hoy.toString() }
        val caben = ((t.alto - 20 * t.letra) / 44).toInt().coerceIn(1, 8)
        val visibles = filas.take(caben)
        t.ver(R.id.w_filas, visibles.isNotEmpty())
        t.ver(R.id.w_linea, visibles.isEmpty())
        if (d == null) return
        if (visibles.isEmpty()) v.setTextViewText(R.id.w_linea, d.optString("vacio"))
        visibles.forEachIndexed { i, x ->
            val f = RemoteViews(t.c.packageName, R.layout.widget_proximo)
            val dia = when (x.optString("fecha")) {
                hoy.toString() -> d.optString("hoy")
                hoy.plusDays(1).toString() -> d.optString("manana")
                else -> x.optString("dia")
            }
            f.setTextViewText(R.id.f_nombre, x.optString("nombre"))
            f.setTextViewText(R.id.f_detalle, listOf(dia, x.optString("tipo")).filter { it.isNotEmpty() }.joinToString(" · "))
            f.setTextViewText(R.id.f_cifra, x.optString("cifra"))
            f.setTextColor(R.id.f_nombre, t.color.getValue("texto"))
            f.setTextColor(R.id.f_detalle, t.color.getValue("texto2"))
            f.setTextColor(R.id.f_cifra, t.color.getValue("texto"))
            // Con la letra muy grande solo cabe el nombre y la cifra.
            f.setViewVisibility(R.id.f_detalle, if (t.letra > 1.25f) View.GONE else View.VISIBLE)
            // Con identificador propio, Android 12+ no recicla la fila equivocada al repintar.
            if (Build.VERSION.SDK_INT >= 31) v.addStableView(R.id.w_filas, f, i) else v.addView(R.id.w_filas, f)
        }
    }

    private fun abrir(c: Context, seccion: String, codigo: Int): PendingIntent = PendingIntent.getActivity(
        c,
        codigo,
        Intent(Intent.ACTION_VIEW, Uri.parse("nb-capital://$seccion"), c, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    /** En vertical, ancho mínimo y alto máximo; girado, al revés. */
    private fun tamanoDp(c: Context, manager: AppWidgetManager, id: Int): Pair<Float, Float> {
        val o = manager.getAppWidgetOptions(id)
        val girado = c.resources.configuration.orientation == Configuration.ORIENTATION_LANDSCAPE
        val ancho = o.getInt(if (girado) AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH else AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
        val alto = o.getInt(if (girado) AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT else AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
        return if (ancho > 0 && alto > 0) Pair(ancho.toFloat(), alto.toFloat()) else Pair(150f, 150f)
    }
}
