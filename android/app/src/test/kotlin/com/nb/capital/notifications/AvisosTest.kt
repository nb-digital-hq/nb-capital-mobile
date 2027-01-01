package com.nb.capital.notifications

import org.junit.Assert.assertEquals
import org.junit.Test
import java.time.LocalDateTime
import java.time.ZoneId

class AvisosTest {
    private val aviso = Aviso(7, "Pago de tarjeta", "Ábrelo en NB Capital.", "2027-01-03T08:00", "cuentas", "En 1 hora")

    @Test
    fun suena_a_la_hora_local_elegida() {
        val esperado = LocalDateTime.of(2027, 1, 3, 8, 0).atZone(ZoneId.systemDefault()).toInstant().toEpochMilli()
        assertEquals(esperado, aviso.momento())
    }
}
