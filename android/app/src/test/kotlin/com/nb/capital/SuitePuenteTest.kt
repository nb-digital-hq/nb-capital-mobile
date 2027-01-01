package com.nb.capital

import android.content.pm.PackageManager
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class SuitePuenteTest {
    @Test
    fun sinPermisoDeFirmaSeRechaza() {
        assertEquals("SUITE_FORBIDDEN", SuitePuente.rechazo(PackageManager.PERMISSION_DENIED))
        assertEquals("SUITE_FORBIDDEN", SuitePuente.rechazo(-42))
    }

    @Test
    fun conPermisoDeFirmaPasa() {
        assertNull(SuitePuente.rechazo(PackageManager.PERMISSION_GRANTED))
    }

    @Test
    fun soloSeccionesSimples() {
        val p = SuitePuente()
        assertEquals("deudas", p.seccionSegura("nb-capital://deudas?id=3"))
        assertEquals("cuentas", p.seccionSegura("cuentas"))
        assertNull(p.seccionSegura("../datos"))
        assertNull(p.seccionSegura(null))
    }
}
