package com.nb.capital.notifications

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import com.nb.capital.widget.Widgets

/** Las alarmas de Android se pierden al reiniciar o cambiar la hora: se vuelven a programar. */
class RescheduleReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            "android.app.action.SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED",
            -> {
                Avisos(context).programarTodo()
                Widgets.repintarTodo(context)
            }
        }
    }
}
