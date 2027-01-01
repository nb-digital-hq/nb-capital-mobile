package com.nb.capital

import android.Manifest
import android.app.AlarmManager
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import androidx.activity.result.ActivityResultLauncher
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.content.ContextCompat
import com.nb.capital.notifications.Aviso
import com.nb.capital.notifications.Avisos
import com.nb.capital.notifications.NotificationChannels
import com.nb.capital.widget.Widgets
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Puente nativo de NB Capital: permisos del sistema, avisos locales, widgets e ícono.
 * Ningún canal habla con servidores remotos.
 */
class MainActivity : FlutterFragmentActivity() {

    companion object {
        private const val SYSTEM_CHANNEL = "com.nb.capital/system"
        private const val NOTIFICATIONS_CHANNEL = "com.nb.capital/notifications"
        private const val APP_ICON_CHANNEL = "com.nb.capital/app_icon"
        private const val UPDATER_CHANNEL = "com.nb.capital/updater"
        private const val PKG = "com.nb.capital"
    }

    private var updater: AppUpdater? = null

    // Cambio de ícono pendiente. Conmutar el activity-alias con la app en primer
    // plano la cierra de golpe (se deshabilita el alias con el que se lanzó), así
    // que se aplica en onStop, cuando la persona ya salió de la app.
    private var pendingIconKey: String? = null
    private var pendingPermissionResult: MethodChannel.Result? = null

    private val bloqueo = Bloqueo(this)

    private val runtimePermissionLauncher: ActivityResultLauncher<String> =
        registerForActivityResult(ActivityResultContracts.RequestPermission()) { granted ->
            pendingPermissionResult?.success(granted)
            pendingPermissionResult = null
        }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        NotificationChannels.ensure(applicationContext)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, SYSTEM_CHANNEL).setMethodCallHandler(::onSystemCall)
        MethodChannel(messenger, NOTIFICATIONS_CHANNEL).setMethodCallHandler(::onNotificationsCall)
        val inicio = MethodChannel(messenger, "com.nb.capital/widgets")
        inicio.setMethodCallHandler { call, result ->
            when (call.method) {
                "publicar" -> {
                    Widgets.publicar(applicationContext, call.argument<String>("cual")!!, call.argument<String>("datos")!!)
                    result.success(null)
                }
                "fijar" -> result.success(Widgets.fijar(applicationContext, call.arguments as String))
                else -> result.notImplemented()
            }
        }
        val u = AppUpdater(this)
        updater = u
        MethodChannel(messenger, UPDATER_CHANNEL).setMethodCallHandler(u)
        // Puente con NB Hub Mobile: Dart entrega aquí el tablero que sirve SuitePuente.
        MethodChannel(messenger, "com.nb.capital/suite").setMethodCallHandler { call, result ->
            if (call.method == "publicar") {
                SuitePuente.publicar(
                    applicationContext,
                    call.argument<String>("tablero")?.takeIf { it.length <= 64 * 1024 },
                    call.argument<String>("contrato")?.takeIf { it.length <= 4 * 1024 },
                )
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
        MethodChannel(messenger, APP_ICON_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "setIcon" -> {
                    pendingIconKey = call.argument<String>("key") ?: ""
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onStop() {
        applyPendingIcon()
        super.onStop()
    }

    override fun onDestroy() {
        updater?.dispose()
        updater = null
        super.onDestroy()
    }

    /** Habilita el alias del ícono elegido y deshabilita los demás. */
    private fun applyPendingIcon() {
        val key = pendingIconKey ?: return
        pendingIconKey = null
        val target = iconComponent(key)
        val pm = packageManager
        val aliases = runCatching {
            pm.getPackageInfo(
                packageName,
                PackageManager.GET_ACTIVITIES or PackageManager.MATCH_DISABLED_COMPONENTS,
            ).activities?.map { it.name }.orEmpty()
        }.getOrDefault(emptyList()).filter { it.startsWith("$PKG.AppIcon") }
        if (aliases.isNotEmpty() && target.className !in aliases) return
        pm.setComponentEnabledSetting(
            target,
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
            PackageManager.DONT_KILL_APP,
        )
        for (name in aliases) {
            if (name == target.className) continue
            pm.setComponentEnabledSetting(
                ComponentName(PKG, name),
                PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                PackageManager.DONT_KILL_APP,
            )
        }
    }

    private fun iconComponent(key: String): ComponentName =
        ComponentName(PKG, if (key.isEmpty()) "$PKG.AppIconDefault" else "$PKG.AppIcon_$key")

    private fun onSystemCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "checkPermission" -> result.success(isGranted(call.argument<String>("permission")!!))
            "requestPermission" -> {
                val permission = call.argument<String>("permission")!!
                when {
                    permission == Manifest.permission.SCHEDULE_EXACT_ALARM -> result.success(openExactAlarmSettings())
                    isGranted(permission) -> result.success(true)
                    else -> {
                        pendingPermissionResult?.success(false)
                        pendingPermissionResult = result
                        runtimePermissionLauncher.launch(permission)
                    }
                }
            }
            "openAppSettings" -> result.success(openAppSettings())
            "deviceModel" -> result.success("${Build.MANUFACTURER} ${Build.MODEL}")
            "tieneBloqueo" -> result.success(bloqueo.disponible())
            "confirmarPersona" ->
                bloqueo.pedir(call.argument<String>("titulo")!!, call.argument<String>("motivo")!!, result)
            "ocultarEnRecientes" -> {
                bloqueo.ocultarEnRecientes(call.arguments as Boolean)
                result.success(null)
            }
            "dial" -> result.success(
                startSafely(Intent(Intent.ACTION_DIAL, Uri.parse("tel:" + call.argument<String>("number")!!))),
            )
            else -> result.notImplemented()
        }
    }

    private fun onNotificationsCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "programar" -> {
                Avisos(applicationContext).reemplazar(call.arguments<List<Map<*, *>>>().orEmpty().map(Aviso::de))
                result.success(true)
            }
            else -> result.notImplemented()
        }
    }

    private fun isGranted(permission: String): Boolean = when (permission) {
        Manifest.permission.SCHEDULE_EXACT_ALARM ->
            Build.VERSION.SDK_INT < 31 || getSystemService(AlarmManager::class.java)?.canScheduleExactAlarms() == true
        Manifest.permission.POST_NOTIFICATIONS ->
            Build.VERSION.SDK_INT < 33 || hasRuntimePermission(permission)
        else -> hasRuntimePermission(permission)
    }

    private fun hasRuntimePermission(permission: String): Boolean =
        ContextCompat.checkSelfPermission(this, permission) == PackageManager.PERMISSION_GRANTED

    private fun openExactAlarmSettings(): Boolean {
        if (Build.VERSION.SDK_INT < 31) return true
        return startSafely(
            Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, Uri.fromParts("package", packageName, null)),
        )
    }

    private fun openAppSettings(): Boolean = startSafely(
        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", packageName, null)),
    )

    private fun startSafely(intent: Intent): Boolean = try {
        startActivity(intent)
        true
    } catch (_: Exception) {
        false
    }
}
