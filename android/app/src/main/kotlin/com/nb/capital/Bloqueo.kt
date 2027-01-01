package com.nb.capital

import android.app.KeyguardManager
import android.hardware.biometrics.BiometricManager.Authenticators
import android.hardware.biometrics.BiometricPrompt
import android.os.Build
import android.os.CancellationSignal
import android.view.WindowManager
import androidx.activity.result.contract.ActivityResultContracts
import androidx.fragment.app.FragmentActivity
import io.flutter.plugin.common.MethodChannel

/**
 * Bloqueo de la app con la huella, la cara o la clave del propio teléfono. La comprobación la
 * hace Android: la app solo recibe un sí o un no, nunca la huella ni la clave.
 */
class Bloqueo(private val activity: FragmentActivity) {
    private var pendiente: MethodChannel.Result? = null

    // Antes de Android 11 el sistema enseña su propia pantalla de confirmación.
    private val confirmar =
        activity.registerForActivityResult(ActivityResultContracts.StartActivityForResult()) {
            responder(it.resultCode == android.app.Activity.RESULT_OK)
        }

    private val teclado get() = activity.getSystemService(KeyguardManager::class.java)

    fun disponible(): Boolean = teclado?.isDeviceSecure == true

    fun pedir(titulo: String, motivo: String, result: MethodChannel.Result) {
        responder(false)
        // Sin bloqueo en el teléfono no hay con qué comprobar, y dejar fuera a su dueño sería peor.
        if (!disponible()) return result.success(true)
        pendiente = result
        if (Build.VERSION.SDK_INT >= 30) {
            BiometricPrompt.Builder(activity)
                .setTitle(titulo)
                .setSubtitle(motivo)
                .setAllowedAuthenticators(Authenticators.BIOMETRIC_WEAK or Authenticators.DEVICE_CREDENTIAL)
                .build()
                .authenticate(
                    CancellationSignal(),
                    activity.mainExecutor,
                    object : BiometricPrompt.AuthenticationCallback() {
                        override fun onAuthenticationSucceeded(r: BiometricPrompt.AuthenticationResult?) {
                            if (pendiente === result) responder(true)
                        }

                        override fun onAuthenticationError(codigo: Int, mensaje: CharSequence?) {
                            if (pendiente === result) responder(false)
                        }
                    },
                )
        } else {
            @Suppress("DEPRECATION")
            val pantalla = teclado?.createConfirmDeviceCredentialIntent(titulo, motivo)
            if (pantalla == null) responder(true) else confirmar.launch(pantalla)
        }
    }

    /** Con el bloqueo puesto, la vista de apps recientes no enseña las cifras. */
    fun ocultarEnRecientes(ocultar: Boolean) {
        when {
            Build.VERSION.SDK_INT >= 33 -> activity.setRecentsScreenshotEnabled(!ocultar)
            ocultar -> activity.window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
            else -> activity.window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }

    private fun responder(si: Boolean) {
        pendiente?.success(si)
        pendiente = null
    }
}
