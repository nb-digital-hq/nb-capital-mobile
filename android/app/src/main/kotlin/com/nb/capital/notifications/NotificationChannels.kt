package com.nb.capital.notifications

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import com.nb.capital.MainActivity
import com.nb.capital.R

/** El canal de los avisos. Son locales: no hay ningún servidor que los mande. */
object NotificationChannels {
    const val VENCIMIENTOS = "vencimientos"

    fun ensure(context: Context) {
        context.getSystemService(NotificationManager::class.java)?.createNotificationChannel(
            NotificationChannel(
                VENCIMIENTOS,
                context.getString(R.string.canal_vencimientos),
                NotificationManager.IMPORTANCE_DEFAULT,
            ).apply { description = context.getString(R.string.canal_vencimientos_detalle) },
        )
    }

    /** Abre la app en [seccion], por el mismo enlace que usa el resto de la suite. */
    fun abrir(context: Context, codigo: Int, seccion: String): PendingIntent = PendingIntent.getActivity(
        context,
        codigo,
        Intent(Intent.ACTION_VIEW, Uri.parse("nb-capital://$seccion"), context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )
}
