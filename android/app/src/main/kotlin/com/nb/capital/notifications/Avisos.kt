package com.nb.capital.notifications

import android.Manifest
import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import com.nb.capital.R
import org.json.JSONArray
import org.json.JSONObject
import java.time.LocalDateTime
import java.time.ZoneId

/** Un vencimiento con el momento exacto en que se avisa. Los textos llegan ya traducidos. */
data class Aviso(
    val id: Int,
    val titulo: String,
    val cuerpo: String,
    /** Hora local, `AAAA-MM-DDTHH:MM`: si se viaja, el aviso sigue llegando a la hora elegida. */
    val cuando: String,
    /** Módulo que abre al tocarlo. */
    val seccion: String,
    val posponer: String,
) {
    fun json(): JSONObject = JSONObject()
        .put("id", id).put("titulo", titulo).put("cuerpo", cuerpo)
        .put("cuando", cuando).put("seccion", seccion).put("posponer", posponer)

    fun momento(): Long = LocalDateTime.parse(cuando).atZone(ZoneId.systemDefault()).toInstant().toEpochMilli()

    companion object {
        fun de(o: JSONObject) = Aviso(
            o.getInt("id"), o.getString("titulo"), o.getString("cuerpo"),
            o.getString("cuando"), o.getString("seccion"), o.getString("posponer"),
        )

        fun de(m: Map<*, *>) = de(JSONObject(m))
    }
}

/**
 * Programa los avisos con `AlarmManager`: exactos si se concedió SCHEDULE_EXACT_ALARM y, si no,
 * aproximados. La lista se guarda para volver a programarla tras un reinicio.
 */
class Avisos(private val context: Context) {
    companion object {
        const val EXTRA_ID = "aviso"
        const val POSPONER = "posponer"
        private const val HORA = 3_600_000L
    }

    private val prefs = context.getSharedPreferences("nb_avisos", Context.MODE_PRIVATE)
    private val alarmas = context.getSystemService(AlarmManager::class.java)

    fun reemplazar(avisos: List<Aviso>) {
        val siguen = avisos.map { it.id }.toSet()
        guardados().filter { it.id !in siguen }.forEach { alarmas?.cancel(alarma(it.id)) }
        prefs.edit().putString("lista", JSONArray().apply { avisos.forEach { put(it.json()) } }.toString()).apply()
        programarTodo()
    }

    fun programarTodo() {
        val ahora = System.currentTimeMillis()
        guardados().forEach { a -> a.momento().takeIf { it > ahora }?.let { programar(a.id, it) } }
    }

    fun guardados(): List<Aviso> {
        val lista = JSONArray(prefs.getString("lista", null) ?: return emptyList())
        return (0 until lista.length()).map { Aviso.de(lista.getJSONObject(it)) }
    }

    fun posponer(id: Int) = programar(id, System.currentTimeMillis() + HORA)

    private fun programar(id: Int, cuando: Long) {
        val m = alarmas ?: return
        if (Build.VERSION.SDK_INT < 31 || m.canScheduleExactAlarms()) {
            m.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, cuando, alarma(id))
        } else {
            m.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, cuando, alarma(id))
        }
    }

    private fun alarma(id: Int) = intento(id, null)

    fun intento(id: Int, accion: String?): PendingIntent = PendingIntent.getBroadcast(
        context,
        id,
        Intent(context, AvisoReceiver::class.java).setAction(accion).putExtra(EXTRA_ID, id),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )
}

/** Muestra un aviso cuando llega su hora, o lo deja para dentro de una hora. */
class AvisoReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val avisos = Avisos(context)
        val id = intent.getIntExtra(Avisos.EXTRA_ID, -1)
        val a = avisos.guardados().firstOrNull { it.id == id } ?: return
        if (intent.action == Avisos.POSPONER) {
            avisos.posponer(id)
            NotificationManagerCompat.from(context).cancel(id)
            return
        }
        if (Build.VERSION.SDK_INT >= 33 &&
            ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return
        }
        NotificationChannels.ensure(context)
        val aviso = NotificationCompat.Builder(context, NotificationChannels.VENCIMIENTOS)
            .setSmallIcon(R.drawable.ic_stat_reminder)
            .setContentTitle(a.titulo)
            .setContentText(a.cuerpo)
            .setStyle(NotificationCompat.BigTextStyle().bigText(a.cuerpo))
            .setAutoCancel(true)
            .setCategory(NotificationCompat.CATEGORY_REMINDER)
            // En la pantalla de bloqueo solo se ve que hay un aviso.
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            .setContentIntent(NotificationChannels.abrir(context, id, a.seccion))
            .addAction(0, a.posponer, avisos.intento(id, Avisos.POSPONER))
            .build()
        NotificationManagerCompat.from(context).notify(id, aviso)
    }
}
