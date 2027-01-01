// GENERADO por scripts/exportar-textos-movil.mjs de NB Capital. No se edita a mano.
// ignore_for_file: type=lint
// dart format off

String _pl(Object n, String uno, String varios) => '$n ${'$n' == '1' ? uno : varios}';

class TextosCapitalComun {
  const TextosCapitalComun({required this.nuevo, required this.monto, required this.moneda, required this.fecha, required this.nombre, required this.notas, required this.nota, required this.descripcion, required this.cuenta, required this.categoria, required this.bolsillo, required this.ninguno, required this.ninguna, required this.sinCategoria, required this.tasaEa, required this.dia, required this.meses, required this.dias, required this.enDias, required this.haceDias, required this.total, required this.saldo, required this.pagado, required this.pendiente, required this.guardar, required this.crear, required this.editar, required this.eliminar, required this.archivar, required this.desarchivar, required this.compartir, required this.copiado, required this.acciones, required this.verTodo, required this.calcular, required this.actualizar, required this.enLinea, required this.actualizadas, required this.sinTasa, required this.faltaTasa, required this.obligatorio, required this.ea, required this.subir, required this.bajar});
  final String nuevo;
  final String monto;
  final String moneda;
  final String fecha;
  final String nombre;
  final String notas;
  final String nota;
  final String descripcion;
  final String cuenta;
  final String categoria;
  final String bolsillo;
  final String ninguno;
  final String ninguna;
  final String sinCategoria;
  final String tasaEa;
  final String dia;
  final String Function(int n) meses;
  final String Function(int n) dias;
  final String Function(int n) enDias;
  final String Function(int n) haceDias;
  final String total;
  final String saldo;
  final String pagado;
  final String pendiente;
  final String guardar;
  final String crear;
  final String editar;
  final String eliminar;
  final String archivar;
  final String desarchivar;
  final String compartir;
  final String copiado;
  final String acciones;
  final String verTodo;
  final String calcular;
  final String actualizar;
  final String enLinea;
  final String Function(int n) actualizadas;
  final String Function(String monedas) sinTasa;
  final String faltaTasa;
  final String obligatorio;
  final String ea;
  final String subir;
  final String bajar;
}

class TextosCapitalPerfil {
  const TextosCapitalPerfil({required this.pestanas, required this.paisMoneda, required this.monedaAyuda, required this.colchon, required this.colchonAyuda, required this.discretos, required this.discretosAyuda, required this.categoriasSub, required this.nuevaCategoria, required this.editarCategoria, required this.icono, required this.tiposCategoria, required this.archivadas});
  final Map<String, String> pestanas;
  final String paisMoneda;
  final String monedaAyuda;
  final String colchon;
  final String colchonAyuda;
  final String discretos;
  final String discretosAyuda;
  final String categoriasSub;
  final String nuevaCategoria;
  final String editarCategoria;
  final String icono;
  final Map<String, String> tiposCategoria;
  final String archivadas;
}

class TextosCapitalAjustes {
  const TextosCapitalAjustes({required this.horaResumen, required this.diasAntes, required this.queAvisar, required this.temas, required this.servicios, required this.posponer, required this.serviciosAyuda});
  final String horaResumen;
  final String diasAntes;
  final String queAvisar;
  final Map<String, String> temas;
  final Map<String, String> servicios;
  final String posponer;
  final String serviciosAyuda;
}

class TextosCapitalBienvenida {
  const TextosCapitalBienvenida({required this.pasoDe, required this.sobreTi, required this.sobreTiSub, required this.nombre, required this.moneda, required this.pais, required this.nomina, required this.nominaSub, required this.diasDePago, required this.agregarDia, required this.quitarDia, required this.cuentas, required this.cuentasSub, required this.agregarCuenta, required this.quitarCuenta, required this.efectivo, required this.cuentaBancaria, required this.empezar, required this.empezarSub, required this.telefono, required this.telefonoSub, required this.copia, required this.copiaSub, required this.atras, required this.siguiente, required this.crear});
  final String Function(int paso, int total) pasoDe;
  final String sobreTi;
  final String sobreTiSub;
  final String nombre;
  final String moneda;
  final String pais;
  final String nomina;
  final String nominaSub;
  final String diasDePago;
  final String agregarDia;
  final String Function(int d) quitarDia;
  final String cuentas;
  final String cuentasSub;
  final String agregarCuenta;
  final String quitarCuenta;
  final String efectivo;
  final String cuentaBancaria;
  final String empezar;
  final String empezarSub;
  final String telefono;
  final String telefonoSub;
  final String copia;
  final String copiaSub;
  final String atras;
  final String siguiente;
  final String crear;
}

class TextosCapitalPanel {
  const TextosCapitalPanel({required this.saludoManana, required this.saludoTarde, required this.saludoNoche, required this.sub, required this.patrimonio, required this.activos, required this.pasivos, required this.flujoMes, required this.ingresos, required this.gastos, required this.ahorro, required this.porAsignar, required this.asignar, required this.colchon, required this.colchonMeses, required this.colchonMeta, required this.otrasCategorias, required this.porCategoria, required this.sinGastos, required this.tendencia, required this.vencimientos, required this.sinVencimientos, required this.hallazgos, required this.sinHallazgos, required this.verMovimientos, required this.revisarCargos, required this.fuga, required this.fugaAnual, required this.duplicado, required this.duplicadoDetalle, required this.inflacion, required this.inflacionDetalle, required this.primerMovimiento, required this.primerMovimientoSub, required this.inflacionTitulo, required this.inflacionSub, required this.agenda, required this.verAgenda, required this.tasaAhorro, required this.ahorrado, required this.composicion, required this.atajos, required this.simular});
  final String saludoManana;
  final String saludoTarde;
  final String saludoNoche;
  final String sub;
  final String patrimonio;
  final String activos;
  final String pasivos;
  final String flujoMes;
  final String ingresos;
  final String gastos;
  final String ahorro;
  final String porAsignar;
  final String asignar;
  final String colchon;
  final String Function(String m) colchonMeses;
  final String Function(int m) colchonMeta;
  final String Function(int n, String m) otrasCategorias;
  final String porCategoria;
  final String sinGastos;
  final String tendencia;
  final String vencimientos;
  final String sinVencimientos;
  final String hallazgos;
  final String sinHallazgos;
  final String verMovimientos;
  final String revisarCargos;
  final String Function(String comercio, int veces) fuga;
  final String Function(String monto) fugaAnual;
  final String Function(String comercio) duplicado;
  final String Function(String monto, String fecha) duplicadoDetalle;
  final String Function(String categoria) inflacion;
  final String Function(String pct) inflacionDetalle;
  final String primerMovimiento;
  final String primerMovimientoSub;
  final String inflacionTitulo;
  final String inflacionSub;
  final String agenda;
  final String verAgenda;
  final String tasaAhorro;
  final String ahorrado;
  final String composicion;
  final String atajos;
  final String simular;
}

class TextosCapitalMovimientos {
  const TextosCapitalMovimientos({required this.titulo, required this.sub, required this.nuevo, required this.editar, required this.tipo, required this.desde, required this.hasta, required this.importar, required this.factura, required this.buscar, required this.todas, required this.todos, required this.todasCategorias, required this.tipos, required this.comercio, required this.hacia, required this.cuotas, required this.pendienteCheck, required this.otraMoneda, required this.sinDestino, required this.elegirDestino, required this.masCategorias, required this.menosCategorias, required this.masDetalles, required this.vacio, required this.vacioTodo, required this.vacioTodoTexto, required this.seleccionados, required this.recategorizar, required this.borrarSeleccion, required this.borrarMensaje, required this.origen, required this.mas, required this.porCategoria, required this.deTotal});
  final String titulo;
  final String sub;
  final String nuevo;
  final String editar;
  final String tipo;
  final String desde;
  final String hasta;
  final String importar;
  final String factura;
  final String buscar;
  final String todas;
  final String todos;
  final String todasCategorias;
  final Map<String, String> tipos;
  final String comercio;
  final String hacia;
  final String cuotas;
  final String pendienteCheck;
  final String Function(String moneda) otraMoneda;
  final String Function(String moneda) sinDestino;
  final String elegirDestino;
  final String masCategorias;
  final String menosCategorias;
  final String masDetalles;
  final String vacio;
  final String vacioTodo;
  final String vacioTodoTexto;
  final String Function(int n) seleccionados;
  final String recategorizar;
  final String borrarSeleccion;
  final String Function(int n) borrarMensaje;
  final Map<String, String> origen;
  final String mas;
  final String porCategoria;
  final String Function(int n, int total) deTotal;
}

class TextosCapitalImportar {
  const TextosCapitalImportar({required this.claveTitulo, required this.claveTexto, required this.clave, required this.claveMal, required this.abrir, required this.invertirTodo, required this.sinMovimientos, required this.titulo, required this.sub, required this.cuenta, required this.elegir, required this.dialogo, required this.vista, required this.ignoradas, required this.anotada, required this.yaEstaba, required this.invertir, required this.todas, required this.ninguna, required this.confirmar, required this.hecho, required this.descartar});
  final String claveTitulo;
  final String claveTexto;
  final String clave;
  final String claveMal;
  final String abrir;
  final String invertirTodo;
  final String sinMovimientos;
  final String titulo;
  final String sub;
  final String cuenta;
  final String elegir;
  final String dialogo;
  final String Function(int n, String archivo) vista;
  final String Function(int n) ignoradas;
  final String Function(String d) anotada;
  final String yaEstaba;
  final String invertir;
  final String todas;
  final String ninguna;
  final String Function(int n) confirmar;
  final String Function(int n) hecho;
  final String descartar;
}

class TextosCapitalFactura {
  const TextosCapitalFactura({required this.titulo, required this.sub, required this.foto, required this.dialogo, required this.texto, required this.leer, required this.noLeida, required this.numero, required this.emisor, required this.iva, required this.usar, required this.ticket, required this.dialogoTicket, required this.comercio});
  final String titulo;
  final String sub;
  final String foto;
  final String dialogo;
  final String texto;
  final String leer;
  final String noLeida;
  final String numero;
  final String emisor;
  final String iva;
  final String usar;
  final String ticket;
  final String dialogoTicket;
  final String comercio;
}

class TextosCapitalCuentas {
  const TextosCapitalCuentas({required this.titulo, required this.sub, required this.pestanas, required this.nueva, required this.editar, required this.tipos, required this.entidad, required this.saldoInicial, required this.cupo, required this.diaCorte, required this.diaPago, required this.cuotaManejo, required this.ultimosCuatro, required this.enPatrimonio, required this.archivadas, required this.vacio, required this.borrarMensaje});
  final String titulo;
  final String sub;
  final Map<String, String> pestanas;
  final String nueva;
  final String editar;
  final Map<String, String> tipos;
  final String entidad;
  final String saldoInicial;
  final String cupo;
  final String diaCorte;
  final String diaPago;
  final String cuotaManejo;
  final String ultimosCuatro;
  final String enPatrimonio;
  final String archivadas;
  final String vacio;
  final String borrarMensaje;
}

class TextosCapitalTarjetas {
  const TextosCapitalTarjetas({required this.vacio, required this.deuda, required this.uso, required this.proximoCorte, required this.proximoPago, required this.diaOptimo, required this.diaOptimoSub, required this.graciaHoy, required this.manejoAnual, required this.simulador, required this.simuladorSub, required this.compra, required this.numeroCuotas, required this.cuotaMensual, required this.totalPagado, required this.intereses, required this.avance, required this.avanceSub, required this.montoAvance, required this.comision, required this.sobrecosto});
  final String vacio;
  final String deuda;
  final String uso;
  final String proximoCorte;
  final String proximoPago;
  final String diaOptimo;
  final String diaOptimoSub;
  final String Function(int n) graciaHoy;
  final String manejoAnual;
  final String simulador;
  final String simuladorSub;
  final String compra;
  final String numeroCuotas;
  final String cuotaMensual;
  final String totalPagado;
  final String intereses;
  final String avance;
  final String avanceSub;
  final String montoAvance;
  final String comision;
  final String Function(String pct) sobrecosto;
}

class TextosCapitalCdts {
  const TextosCapitalCdts({required this.nuevo, required this.vacio, required this.entidad, required this.capital, required this.plazo, required this.retencion, required this.apertura, required this.vence, required this.renovacion, required this.bruto, required this.retenido, required this.neto, required this.cerrar, required this.reabrir, required this.cerrado});
  final String nuevo;
  final String vacio;
  final String entidad;
  final String capital;
  final String plazo;
  final String retencion;
  final String apertura;
  final String vence;
  final String renovacion;
  final String bruto;
  final String retenido;
  final String neto;
  final String cerrar;
  final String reabrir;
  final String cerrado;
}

class TextosCapitalBolsillos {
  const TextosCapitalBolsillos({required this.titulo, required this.sub, required this.nuevo, required this.editar, required this.tipos, required this.metaMensual, required this.acumula, required this.disponible, required this.gastadoMes, required this.promedio, required this.porAsignar, required this.porAsignarSub, required this.mover, required this.desde, required this.hacia, required this.sinAsignar, required this.reparto, required this.repartoSub, required this.recibido, required this.vistaPrevia, required this.repartir, required this.reglas, required this.reglasSub, required this.modos, required this.valor, required this.agregarRegla, required this.sugerencias, required this.sugerencia, required this.aplicar, required this.vacio});
  final String titulo;
  final String sub;
  final String nuevo;
  final String editar;
  final Map<String, String> tipos;
  final String metaMensual;
  final String acumula;
  final String disponible;
  final String gastadoMes;
  final String promedio;
  final String porAsignar;
  final String porAsignarSub;
  final String mover;
  final String desde;
  final String hacia;
  final String sinAsignar;
  final String reparto;
  final String repartoSub;
  final String recibido;
  final String vistaPrevia;
  final String repartir;
  final String reglas;
  final String reglasSub;
  final Map<String, String> modos;
  final String valor;
  final String agregarRegla;
  final String sugerencias;
  final String Function(String nombre, String actual, String sugerida) sugerencia;
  final String aplicar;
  final String vacio;
}

class TextosCapitalMetas {
  const TextosCapitalMetas({required this.titulo, required this.sub, required this.pestanas, required this.nueva, required this.editar, required this.titulo_, required this.historia, required this.objetivo, required this.ahorrado, required this.fechaLimite, required this.ritmo, required this.ritmos, required this.aporte, required this.ritmoTexto, required this.imagen, required this.dialogoImagen, required this.lograda, required this.marcarLograda, required this.hitos, required this.nuevoHito, required this.vacio, required this.mover, required this.moverConTeclado});
  final String titulo;
  final String sub;
  final Map<String, String> pestanas;
  final String nueva;
  final String editar;
  final String titulo_;
  final String historia;
  final String objetivo;
  final String ahorrado;
  final String fechaLimite;
  final String ritmo;
  final Map<String, String> ritmos;
  final String Function(String monto, String ritmo) aporte;
  final Map<String, String> ritmoTexto;
  final String imagen;
  final String dialogoImagen;
  final String lograda;
  final String marcarLograda;
  final String hitos;
  final String nuevoHito;
  final String vacio;
  final String mover;
  final String moverConTeclado;
}

class TextosCapitalDeseos {
  const TextosCapitalDeseos({required this.nuevo, required this.editar, required this.titulo, required this.precio, required this.prioridad, required this.nivel, required this.niveles, required this.paraCuando, required this.luces, required this.mesesPara, required this.comprado, required this.descartado, required this.vacio, required this.explicacion});
  final String nuevo;
  final String editar;
  final String titulo;
  final String precio;
  final String prioridad;
  final String nivel;
  final Map<String, String> niveles;
  final String paraCuando;
  final Map<String, String> luces;
  final String Function(int n) mesesPara;
  final String comprado;
  final String descartado;
  final String vacio;
  final String explicacion;
}

class TextosCapitalDeudas {
  const TextosCapitalDeudas({required this.titulo, required this.sub, required this.nueva, required this.editar, required this.tipos, required this.acreedor, required this.capitalInicial, required this.saldoActual, required this.cuotaMinima, required this.plazo, required this.inicio, required this.abonar, required this.extra, required this.desdeCuenta, required this.avance, required this.interesesPagados, required this.vacio, required this.estrategia, required this.estrategiaSub, required this.presupuesto, required this.bolaDeNieve, required this.bolaDeNieveSub, required this.avalancha, required this.avalanchaSub, required this.libreEn, required this.interesesTotales, required this.noAlcanza, required this.orden, required this.liquidadaEn, required this.comparar, required this.impacto, required this.extraMensual, required this.ahorras, required this.cerrada, required this.ultimoPago, required this.deshacer, required this.deshacerMensaje});
  final String titulo;
  final String sub;
  final String nueva;
  final String editar;
  final Map<String, String> tipos;
  final String acreedor;
  final String capitalInicial;
  final String saldoActual;
  final String cuotaMinima;
  final String plazo;
  final String inicio;
  final String abonar;
  final String extra;
  final String desdeCuenta;
  final String Function(String pct) avance;
  final String interesesPagados;
  final String vacio;
  final String estrategia;
  final String estrategiaSub;
  final String presupuesto;
  final String bolaDeNieve;
  final String bolaDeNieveSub;
  final String avalancha;
  final String avalanchaSub;
  final String Function(String meses) libreEn;
  final String interesesTotales;
  final String noAlcanza;
  final String orden;
  final String Function(int mes) liquidadaEn;
  final String Function(int meses, String monto) comparar;
  final String impacto;
  final String extraMensual;
  final String Function(int meses, String monto) ahorras;
  final String cerrada;
  final String Function(String fecha) ultimoPago;
  final String deshacer;
  final String deshacerMensaje;
}

class TextosCapitalInversiones {
  const TextosCapitalInversiones({required this.titulo, required this.sub, required this.pestanas, required this.nueva, required this.editar, required this.simbolo, required this.tipos, required this.cotizacionEnLinea, required this.cotizacionEnLineaSub, required this.operar, required this.lados, required this.cantidad, required this.precio, required this.comision, required this.precioManual, required this.posicion, required this.costoPromedio, required this.costoTotal, required this.valorActual, required this.noRealizada, required this.realizada, required this.dividendos, required this.peso, required this.precioDel, required this.sinPrecio, required this.operaciones, required this.vacio, required this.ningunaEnLinea, required this.actualizarPrecios});
  final String titulo;
  final String sub;
  final Map<String, String> pestanas;
  final String nueva;
  final String editar;
  final String simbolo;
  final Map<String, String> tipos;
  final String cotizacionEnLinea;
  final String cotizacionEnLineaSub;
  final String operar;
  final Map<String, String> lados;
  final String cantidad;
  final String precio;
  final String comision;
  final String precioManual;
  final String posicion;
  final String costoPromedio;
  final String costoTotal;
  final String valorActual;
  final String noRealizada;
  final String realizada;
  final String dividendos;
  final String peso;
  final String Function(String fecha) precioDel;
  final String sinPrecio;
  final String operaciones;
  final String vacio;
  final String ningunaEnLinea;
  final String actualizarPrecios;
}

class TextosCapitalActivos {
  const TextosCapitalActivos({required this.nuevo, required this.editar, required this.tipos, required this.valor, required this.adquirido, required this.enArriendo, required this.registrar, required this.registros, required this.ingresos12, required this.egresos12, required this.rentabilidad, required this.vacio});
  final String nuevo;
  final String editar;
  final Map<String, String> tipos;
  final String valor;
  final String adquirido;
  final String enArriendo;
  final String registrar;
  final Map<String, String> registros;
  final String ingresos12;
  final String egresos12;
  final String rentabilidad;
  final String vacio;
}

class TextosCapitalCuaderno {
  const TextosCapitalCuaderno({required this.titulo, required this.sub, required this.clientes, required this.nuevoCliente, required this.editarCliente, required this.telefono, required this.nuevoAcuerdo, required this.tipos, required this.queFue, required this.valor, required this.interes, required this.cuotas, required this.cadaDias, required this.primeraCuota, required this.aCobrar, required this.abonar, required this.abonos, required this.calendario, required this.cuota, required this.vencidas, required this.alDia, required this.saldado, required this.reciboPdf, required this.reciboDialogo, required this.reciboImagen, required this.imagenCopiada, required this.imagenFallo, required this.reciboTexto, required this.vencida, required this.archivados, required this.reciboNombre, required this.reciboGuardado, required this.totalPorCobrar, required this.vacio, required this.sinAcuerdos, required this.elige, required this.imagen});
  final String titulo;
  final String sub;
  final String clientes;
  final String nuevoCliente;
  final String editarCliente;
  final String telefono;
  final String nuevoAcuerdo;
  final Map<String, String> tipos;
  final String queFue;
  final String valor;
  final String interes;
  final String cuotas;
  final String cadaDias;
  final String primeraCuota;
  final String aCobrar;
  final String abonar;
  final String abonos;
  final String calendario;
  final String Function(int n) cuota;
  final String Function(int n) vencidas;
  final String alDia;
  final String saldado;
  final String reciboPdf;
  final String reciboDialogo;
  final String reciboImagen;
  final String imagenCopiada;
  final String imagenFallo;
  final String reciboTexto;
  final String vencida;
  final String archivados;
  final String Function(String cliente) reciboNombre;
  final String reciboGuardado;
  final String totalPorCobrar;
  final String vacio;
  final String sinAcuerdos;
  final String elige;
  final Map<String, String> imagen;
}

class TextosCapitalGrupos {
  const TextosCapitalGrupos({required this.titulo, required this.sub, required this.nuevo, required this.tipos, required this.integrantes, required this.integrantesAyuda, required this.agregarIntegrante, required this.yo, required this.gasto, required this.pago, required this.reparto, required this.iguales, required this.exactos, required this.entre, required this.faltan, required this.sobran, required this.pagado, required this.leToca, required this.saldo, required this.paraSaldar, required this.transferencia, required this.teTocaRecibir, required this.teTocaPagar, required this.enPaz, required this.cerrar, required this.reabrir, required this.cerrado, required this.gastos, required this.vacio});
  final String titulo;
  final String sub;
  final String nuevo;
  final Map<String, String> tipos;
  final String integrantes;
  final String integrantesAyuda;
  final String agregarIntegrante;
  final String yo;
  final String gasto;
  final String pago;
  final String reparto;
  final String iguales;
  final String exactos;
  final String entre;
  final String Function(String monto) faltan;
  final String Function(String monto) sobran;
  final String pagado;
  final String leToca;
  final String saldo;
  final String paraSaldar;
  final String Function(String de, String para) transferencia;
  final String Function(String de) teTocaRecibir;
  final String Function(String para) teTocaPagar;
  final String enPaz;
  final String cerrar;
  final String reabrir;
  final String cerrado;
  final String gastos;
  final String vacio;
}

class TextosCapitalSuscripciones {
  const TextosCapitalSuscripciones({required this.titulo, required this.sub, required this.pestanas, required this.nueva, required this.editar, required this.ciclos, required this.proximoCobro, required this.finPrueba, required this.avisar, required this.alAno, required this.totalAnual, required this.cobrar, required this.cancelar, required this.reactivar, required this.cancelada, required this.prueba, required this.detectadas, required this.detectadasSub, required this.veces, required this.agregar, required this.vacio});
  final String titulo;
  final String sub;
  final Map<String, String> pestanas;
  final String nueva;
  final String editar;
  final Map<String, String> ciclos;
  final String proximoCobro;
  final String finPrueba;
  final String avisar;
  final String alAno;
  final String totalAnual;
  final String cobrar;
  final String cancelar;
  final String reactivar;
  final String cancelada;
  final String prueba;
  final String detectadas;
  final String detectadasSub;
  final String Function(int n) veces;
  final String agregar;
  final String vacio;
}

class TextosCapitalMercado {
  const TextosCapitalMercado({required this.buscar, required this.nuevoPrecio, required this.producto, required this.marca, required this.unidad, required this.unidades, required this.unidadCorta, required this.tienda, required this.cantidad, required this.codigo, required this.mejor, required this.porUnidad, required this.porCien, required this.variacion, required this.historial, required this.vacio});
  final String buscar;
  final String nuevoPrecio;
  final String producto;
  final String marca;
  final String unidad;
  final Map<String, String> unidades;
  final Map<String, String> unidadCorta;
  final String tienda;
  final String cantidad;
  final String codigo;
  final String mejor;
  final String Function(String precio, String unidad) porUnidad;
  final String Function(String precio, String unidad) porCien;
  final String Function(String pct) variacion;
  final String historial;
  final String vacio;
}

class TextosCapitalLaboratorio {
  const TextosCapitalLaboratorio({required this.plazoResultado, required this.titulo, required this.sub, required this.pestanas, required this.capital, required this.plazo, required this.extraMensual, required this.cuota, required this.saldoPorAno, required this.totalIntereses, required this.mes, required this.interes, required this.abonoCapital, required this.saldo, required this.inicial, required this.aporte, required this.anos, required this.final_, required this.aportado, required this.rendimiento, required this.saldoActual, required this.mesesRestantes, required this.abono, required this.reducirPlazo, required this.reducirCuota, required this.mesesMenos, required this.ahorro, required this.cuotaNueva, required this.dias, required this.rendimientoBruto, required this.de, required this.a, required this.resultado, required this.sinTasa, required this.tasas, required this.tasa, required this.fijar, required this.origen});
  final String plazoResultado;
  final String titulo;
  final String sub;
  final Map<String, String> pestanas;
  final String capital;
  final String plazo;
  final String extraMensual;
  final String cuota;
  final String saldoPorAno;
  final String totalIntereses;
  final String mes;
  final String interes;
  final String abonoCapital;
  final String saldo;
  final String inicial;
  final String aporte;
  final String anos;
  final String final_;
  final String aportado;
  final String rendimiento;
  final String saldoActual;
  final String mesesRestantes;
  final String abono;
  final String reducirPlazo;
  final String reducirCuota;
  final String Function(int antes, int despues) mesesMenos;
  final String Function(String monto) ahorro;
  final String Function(String monto) cuotaNueva;
  final String dias;
  final String rendimientoBruto;
  final String de;
  final String a;
  final String resultado;
  final String sinTasa;
  final String tasas;
  final String Function(String moneda, String base) tasa;
  final String fijar;
  final Map<String, String> origen;
}

class TextosCapitalWrapped {
  const TextosCapitalWrapped({required this.titulo, required this.sub, required this.ano, required this.ganaste, required this.gastaste, required this.ahorraste, required this.movimientos, required this.topCategorias, required this.topComercios, required this.vecesComercio, required this.mesMasCaro, required this.mesMasAhorrador, required this.metas, required this.deudas, required this.intereses, required this.suscripciones, required this.diaFavorito, required this.diasSemana, required this.vacio});
  final String titulo;
  final String sub;
  final String ano;
  final String ganaste;
  final String gastaste;
  final String Function(String pct) ahorraste;
  final String Function(int n) movimientos;
  final String topCategorias;
  final String topComercios;
  final String Function(int n) vecesComercio;
  final String mesMasCaro;
  final String mesMasAhorrador;
  final String Function(int n) metas;
  final String Function(int n) deudas;
  final String intereses;
  final String suscripciones;
  final String diaFavorito;
  final List<String> diasSemana;
  final String vacio;
}

class TextosCapital {
  const TextosCapital({required this.monedas, required this.comun, required this.perfil, required this.ajustes, required this.bienvenida, required this.paises, required this.panel, required this.vencimientos, required this.movimientos, required this.importar, required this.factura, required this.cuentas, required this.tarjetas, required this.cdts, required this.bolsillos, required this.metas, required this.deseos, required this.deudas, required this.inversiones, required this.activos, required this.cuaderno, required this.grupos, required this.suscripciones, required this.mercado, required this.laboratorio, required this.wrapped});
  final Map<String, String> monedas;
  final TextosCapitalComun comun;
  final TextosCapitalPerfil perfil;
  final TextosCapitalAjustes ajustes;
  final TextosCapitalBienvenida bienvenida;
  final Map<String, String> paises;
  final TextosCapitalPanel panel;
  final Map<String, String> vencimientos;
  final TextosCapitalMovimientos movimientos;
  final TextosCapitalImportar importar;
  final TextosCapitalFactura factura;
  final TextosCapitalCuentas cuentas;
  final TextosCapitalTarjetas tarjetas;
  final TextosCapitalCdts cdts;
  final TextosCapitalBolsillos bolsillos;
  final TextosCapitalMetas metas;
  final TextosCapitalDeseos deseos;
  final TextosCapitalDeudas deudas;
  final TextosCapitalInversiones inversiones;
  final TextosCapitalActivos activos;
  final TextosCapitalCuaderno cuaderno;
  final TextosCapitalGrupos grupos;
  final TextosCapitalSuscripciones suscripciones;
  final TextosCapitalMercado mercado;
  final TextosCapitalLaboratorio laboratorio;
  final TextosCapitalWrapped wrapped;
}

class TextosExperienciasMetas {
  const TextosExperienciasMetas({required this.ilustracion, required this.ilustracionAyuda, required this.foto, required this.ninguna, required this.escenas});
  final String ilustracion;
  final String ilustracionAyuda;
  final String foto;
  final String ninguna;
  final Map<String, String> escenas;
}

class TextosExperienciasAno {
  const TextosExperienciasAno({required this.ver, required this.cerrar, required this.anterior, required this.siguiente, required this.pausar, required this.seguir, required this.conMontos, required this.copiar, required this.copiada, required this.copiarFallo, required this.lamina, required this.inicio, required this.anotaste, required this.masPeso, required this.deLoQueSalio, required this.lugar, required this.veces, required this.guardaste, required this.sinGuardar, required this.sinGuardarDetalle, required this.mesTranquilo, required this.dia, required this.logros, required this.metas, required this.deudas, required this.fin, required this.guardado, required this.entro, required this.salio});
  final String ver;
  final String cerrar;
  final String anterior;
  final String siguiente;
  final String pausar;
  final String seguir;
  final String conMontos;
  final String copiar;
  final String copiada;
  final String copiarFallo;
  final String Function(int n, int total) lamina;
  final String inicio;
  final String Function(int n) anotaste;
  final String masPeso;
  final String Function(String pct) deLoQueSalio;
  final String lugar;
  final String Function(int n) veces;
  final String guardaste;
  final String sinGuardar;
  final String sinGuardarDetalle;
  final String mesTranquilo;
  final String Function(String d) dia;
  final String logros;
  final String Function(int n) metas;
  final String Function(int n) deudas;
  final String fin;
  final String guardado;
  final String entro;
  final String salio;
}

class TextosExperienciasMostrador {
  const TextosExperienciasMostrador({required this.titulo, required this.sub, required this.pestanas, required this.aviso, required this.negocio, required this.negocioNombre, required this.negocioContacto, required this.logo, required this.foto, required this.elegirImagen, required this.quitarImagen, required this.imagenFallo, required this.cuentaVentas, required this.sinCuenta, required this.guardado, required this.vacio, required this.vacioDetalle, required this.nuevo, required this.editar, required this.buscar, required this.nadaEncontrado, required this.nombre, required this.precio, required this.costo, required this.costoAyuda, required this.contar, required this.hay, required this.avisar, required this.quedan, required this.agotado, required this.porAcabarse, required this.deja, required this.entrada, required this.entradaCantidad, required this.entradaAyuda, required this.entradaCosto, required this.archivar, required this.desarchivar, required this.archivados, required this.suelto, required this.sueltoNombre, required this.agregar, required this.ticket, required this.ticketVacio, required this.uno, required this.menos, required this.descuento, required this.total, required this.vaciar, required this.comoPaga, required this.metodos, required this.recibido, required this.vueltas, required this.falta, required this.quien, required this.elegirQuien, required this.otraPersona, required this.cuotas, required this.cadaDias, required this.fiadoAyuda, required this.cobrar, required this.fiar, required this.vendido, required this.fiado, required this.otraVenta, required this.recibo, required this.copiarImagen, required this.copiarTexto, required this.copiado, required this.copiarFallo, required this.reciboPara, required this.reciboPie, required this.gracias, required this.periodo, required this.periodos, required this.sinVentas, required this.cuantas, required this.vendiste, required this.ganaste, required this.sinCosto, required this.loQueDeja, required this.unidades, required this.costoSinAnotar, required this.anular, required this.anulada, required this.anularPregunta, required this.anularDetalle, required this.cajaDe, required this.base, required this.debeHaber, required this.contado, required this.cuadra, required this.sobra, required this.faltan, required this.nota, required this.cerrarCaja, required this.corregirCaja, required this.cajaCerrada});
  final String titulo;
  final String sub;
  final Map<String, String> pestanas;
  final String aviso;
  final String negocio;
  final String negocioNombre;
  final String negocioContacto;
  final String logo;
  final String foto;
  final String elegirImagen;
  final String quitarImagen;
  final String imagenFallo;
  final String cuentaVentas;
  final String sinCuenta;
  final String guardado;
  final String vacio;
  final String vacioDetalle;
  final String nuevo;
  final String editar;
  final String buscar;
  final String nadaEncontrado;
  final String nombre;
  final String precio;
  final String costo;
  final String costoAyuda;
  final String contar;
  final String hay;
  final String avisar;
  final String Function(int n) quedan;
  final String agotado;
  final String porAcabarse;
  final String Function(String monto) deja;
  final String entrada;
  final String entradaCantidad;
  final String entradaAyuda;
  final String entradaCosto;
  final String archivar;
  final String desarchivar;
  final String archivados;
  final String suelto;
  final String sueltoNombre;
  final String agregar;
  final String ticket;
  final String ticketVacio;
  final String Function(String nombre) uno;
  final String Function(String nombre) menos;
  final String descuento;
  final String total;
  final String vaciar;
  final String comoPaga;
  final Map<String, String> metodos;
  final String recibido;
  final String Function(String monto) vueltas;
  final String Function(String monto) falta;
  final String quien;
  final String elegirQuien;
  final String otraPersona;
  final String cuotas;
  final String cadaDias;
  final String fiadoAyuda;
  final String Function(String monto) cobrar;
  final String Function(String monto) fiar;
  final String vendido;
  final String fiado;
  final String otraVenta;
  final String recibo;
  final String copiarImagen;
  final String copiarTexto;
  final String copiado;
  final String copiarFallo;
  final String Function(String nombre) reciboPara;
  final String reciboPie;
  final String gracias;
  final String periodo;
  final Map<String, String> periodos;
  final String sinVentas;
  final String Function(int n) cuantas;
  final String vendiste;
  final String ganaste;
  final String Function(int n) sinCosto;
  final String loQueDeja;
  final String Function(int n) unidades;
  final String costoSinAnotar;
  final String anular;
  final String anulada;
  final String anularPregunta;
  final String anularDetalle;
  final String cajaDe;
  final String base;
  final String debeHaber;
  final String contado;
  final String cuadra;
  final String Function(String monto) sobra;
  final String Function(String monto) faltan;
  final String nota;
  final String cerrarCaja;
  final String corregirCaja;
  final String cajaCerrada;
}

class TextosExperienciasRio {
  const TextosExperienciasRio({required this.titulo, required this.sub, required this.ano, required this.todoElAno, required this.mes, required this.reproducir, required this.pausar, required this.entraron, required this.seFue, required this.quedo, required this.tomaste, required this.fuentes, required this.ramas, required this.deudas, required this.sinCategoria, required this.resto, required this.queda, required this.ahorros, required this.entrar, required this.cerrarRama, required this.lugares, required this.deDonde, required this.veces, required this.verMovimientos, required this.vacio, required this.vacioDetalle, required this.mesVacio, required this.tabla});
  final String titulo;
  final String sub;
  final String ano;
  final String todoElAno;
  final String mes;
  final String reproducir;
  final String pausar;
  final String Function(String cuando, String monto) entraron;
  final String Function(String rama, String pct) seFue;
  final String Function(String monto) quedo;
  final String Function(String monto) tomaste;
  final String fuentes;
  final String ramas;
  final String deudas;
  final String sinCategoria;
  final String resto;
  final String queda;
  final String ahorros;
  final String Function(String rama) entrar;
  final String cerrarRama;
  final String lugares;
  final String deDonde;
  final String Function(int n) veces;
  final String verMovimientos;
  final String vacio;
  final String vacioDetalle;
  final String mesVacio;
  final String tabla;
}

class TextosExperienciasCierre {
  const TextosExperienciasCierre({required this.titulo, required this.sub, required this.mes, required this.pasos, required this.paso, required this.nombres, required this.listo, required this.nadaPendiente, required this.anterior, required this.siguiente, required this.masTarde, required this.cerrar, required this.reabrir, required this.cerradoTitulo, required this.cerradoDetalle, required this.vacio, required this.vacioDetalle, required this.entraron, required this.salieron, required this.quedaron, required this.faltaron, required this.masQueAntes, required this.menosQueAntes, required this.igualQueAntes, required this.verRio, required this.sinCategoriaDetalle, required this.juntos, required this.sinNombre, required this.sugerida, required this.otraCategoria, required this.repetidosDetalle, required this.estaBien, required this.quitarUno, required this.quitarPregunta, required this.quitarDetalle, required this.suscripcionesDetalle, required this.subio, required this.bajo, required this.actualizar, required this.soloEstaVez, required this.parecenSuscripcion, required this.cadaMes, required this.seguirla, required this.bolsillosDetalle, required this.deMeta, required this.sinMeta, required this.quedan, required this.enRojo, required this.cubrir, required this.sinBolsillos, required this.sinBolsillosDetalle, required this.irBolsillos, required this.loQueViene, required this.sinFecha, required this.esperas, required this.comprometido, required this.libre, required this.repartir, required this.repartoAsi, required this.sinReglas, required this.repartido, required this.verFuturo});
  final String titulo;
  final String sub;
  final String mes;
  final String pasos;
  final String Function(int n, int total) paso;
  final Map<String, String> nombres;
  final String listo;
  final String nadaPendiente;
  final String anterior;
  final String siguiente;
  final String masTarde;
  final String cerrar;
  final String reabrir;
  final String Function(String mes) cerradoTitulo;
  final String cerradoDetalle;
  final String vacio;
  final String vacioDetalle;
  final String entraron;
  final String salieron;
  final String quedaron;
  final String faltaron;
  final String Function(String monto) masQueAntes;
  final String Function(String monto) menosQueAntes;
  final String igualQueAntes;
  final String verRio;
  final String sinCategoriaDetalle;
  final String Function(int n) juntos;
  final String sinNombre;
  final String Function(String nombre) sugerida;
  final String otraCategoria;
  final String repetidosDetalle;
  final String estaBien;
  final String quitarUno;
  final String quitarPregunta;
  final String Function(String nombre, String monto, String fecha) quitarDetalle;
  final String suscripcionesDetalle;
  final String Function(String antes, String ahora) subio;
  final String Function(String antes, String ahora) bajo;
  final String actualizar;
  final String soloEstaVez;
  final String parecenSuscripcion;
  final String Function(String monto) cadaMes;
  final String seguirla;
  final String bolsillosDetalle;
  final String Function(String gastado, String meta) deMeta;
  final String Function(String gastado) sinMeta;
  final String Function(String monto) quedan;
  final String Function(String monto) enRojo;
  final String cubrir;
  final String sinBolsillos;
  final String sinBolsillosDetalle;
  final String irBolsillos;
  final String Function(String mes) loQueViene;
  final String sinFecha;
  final String Function(String monto) esperas;
  final String Function(String monto) comprometido;
  final String Function(String monto) libre;
  final String repartir;
  final String repartoAsi;
  final String sinReglas;
  final String repartido;
  final String verFuturo;
}

class TextosExperienciasFuturoResumenDecision {
  const TextosExperienciasFuturoResumenDecision({required this.compra, required this.trabajo, required this.pausa, required this.mensual, required this.unico, required this.menos});
  final String Function(String precio) compra;
  final String Function(String monto) trabajo;
  final String Function(int meses, String parte) pausa;
  final String Function(String monto) mensual;
  final String Function(String monto) unico;
  final String Function(String monto) menos;
}

class TextosExperienciasFuturoHito {
  const TextosExperienciasFuturoHito({required this.deudaPagada, required this.sinDeudas, required this.faltaDinero, required this.seRecupera});
  final String Function(String nombre) deudaPagada;
  final String sinDeudas;
  final String faltaDinero;
  final String seRecupera;
}

class TextosExperienciasFuturoCerca {
  const TextosExperienciasFuturoCerca({required this.corto, required this.porque, required this.alcanza, required this.masJusto, required this.ingreso, required this.diario, required this.eventos, required this.sinEventos, required this.grafica, required this.diaQueMiras, required this.quedan});
  final String Function(String dia, String monto) corto;
  final String Function(String lista) porque;
  final String alcanza;
  final String Function(String dia, String monto) masJusto;
  final String ingreso;
  final String Function(String monto) diario;
  final String eventos;
  final String sinEventos;
  final String grafica;
  final String diaQueMiras;
  final String Function(String monto) quedan;
}

class TextosExperienciasFuturo {
  const TextosExperienciasFuturo({required this.titulo, required this.sub, required this.vista, required this.vistas, required this.hoy, required this.cargando, required this.sinHistoria, required this.sinHistoriaDetalle, required this.pocaHistoria, required this.escribirSupuestos, required this.resumen, required this.entre, required this.diferenciaMas, required this.diferenciaMenos, required this.diferenciaIgual, required this.faltaria, required this.masJusto, required this.estimacion, required this.grafica, required this.mirar, required this.leyenda, required this.globo, required this.sinDinero, required this.plan, required this.planes, required this.comparar, required this.copiarAlOtro, required this.soltar, required this.soltarAyuda, required this.soltarAqui, required this.lleno, required this.plantillas, required this.decisiones, required this.sinDecisiones, required this.sinDecisionesDetalle, required this.ejemplo, required this.activa, required this.quitar, required this.quitada, required this.deshacer, required this.volver, required this.nombre, required this.empieza, required this.antes, required this.despues, required this.dentroDe, required this.marcador, required this.precio, required this.inicial, required this.deContado, required this.tasa, required this.plazo, required this.cuota, required this.mantener, required this.ingresoNuevo, required this.duracion, required this.paraSiempre, required this.parte, required this.unico, required this.alMes, required this.recorte, required this.deuda, required this.sinDeudas, required this.abonoUnico, required this.abonoMensual, required this.resumenDecision, required this.supuestos, required this.supuestosSub, required this.supuestosDe, required this.supuestosResumen, required this.ingreso, required this.gasto, required this.variacion, required this.rendimiento, required this.tuHistoria, required this.volverHistoria, required this.enDineroDeHoy, required this.cuotasAparte, required this.hitos, required this.hito, required this.noBajan, required this.intereses, required this.monedasSinTasa, required this.tabla, required this.cerca});
  final String titulo;
  final String sub;
  final String vista;
  final Map<String, String> vistas;
  final String hoy;
  final String cargando;
  final String sinHistoria;
  final String sinHistoriaDetalle;
  final String pocaHistoria;
  final String escribirSupuestos;
  final String Function(String mes, String monto) resumen;
  final String Function(String bajo, String alto) entre;
  final String Function(String monto) diferenciaMas;
  final String Function(String monto) diferenciaMenos;
  final String diferenciaIgual;
  final String Function(String mes, String monto) faltaria;
  final String Function(String mes, String monto) masJusto;
  final String estimacion;
  final String grafica;
  final String mirar;
  final Map<String, String> leyenda;
  final Map<String, String> globo;
  final String sinDinero;
  final String plan;
  final Map<String, String> planes;
  final String comparar;
  final String copiarAlOtro;
  final String soltar;
  final String soltarAyuda;
  final String Function(String mes) soltarAqui;
  final String lleno;
  final Map<String, String> plantillas;
  final String decisiones;
  final String sinDecisiones;
  final String sinDecisionesDetalle;
  final String ejemplo;
  final String activa;
  final String quitar;
  final String quitada;
  final String deshacer;
  final String volver;
  final String nombre;
  final String empieza;
  final String antes;
  final String despues;
  final String Function(int n) dentroDe;
  final String Function(String nombre) marcador;
  final String precio;
  final String inicial;
  final String deContado;
  final String tasa;
  final String plazo;
  final String Function(String monto, int meses) cuota;
  final String mantener;
  final String ingresoNuevo;
  final String duracion;
  final String paraSiempre;
  final String parte;
  final String unico;
  final String alMes;
  final String recorte;
  final String deuda;
  final String sinDeudas;
  final String abonoUnico;
  final String abonoMensual;
  final TextosExperienciasFuturoResumenDecision resumenDecision;
  final String supuestos;
  final String supuestosSub;
  final String Function(int n) supuestosDe;
  final String Function(String entra, String sale) supuestosResumen;
  final String ingreso;
  final String gasto;
  final String variacion;
  final String rendimiento;
  final String Function(String monto) tuHistoria;
  final String volverHistoria;
  final String enDineroDeHoy;
  final String Function(String monto) cuotasAparte;
  final String hitos;
  final TextosExperienciasFuturoHito hito;
  final String Function(String nombre) noBajan;
  final String Function(String monto) intereses;
  final String Function(String lista) monedasSinTasa;
  final String tabla;
  final TextosExperienciasFuturoCerca cerca;
}

class TextosExperiencias {
  const TextosExperiencias({required this.metas, required this.ano, required this.mostrador, required this.rio, required this.cierre, required this.futuro});
  final TextosExperienciasMetas metas;
  final TextosExperienciasAno ano;
  final TextosExperienciasMostrador mostrador;
  final TextosExperienciasRio rio;
  final TextosExperienciasCierre cierre;
  final TextosExperienciasFuturo futuro;
}

final TextosCapital textosEs = TextosCapital(monedas: <String, String>{'COP': 'Peso colombiano', 'USD': 'Dólar estadounidense', 'EUR': 'Euro', 'MXN': 'Peso mexicano', 'BRL': 'Real brasileño', 'ARS': 'Peso argentino', 'CLP': 'Peso chileno', 'PEN': 'Sol peruano', 'UYU': 'Peso uruguayo', 'GTQ': 'Quetzal', 'CRC': 'Colón costarricense', 'DOP': 'Peso dominicano'}, comun: TextosCapitalComun(nuevo: 'Nuevo', monto: 'Monto', moneda: 'Moneda', fecha: 'Fecha', nombre: 'Nombre', notas: 'Notas', nota: 'Nota', descripcion: 'Descripción', cuenta: 'Cuenta', categoria: 'Categoría', bolsillo: 'Bolsillo', ninguno: 'Ninguno', ninguna: 'Ninguna', sinCategoria: 'Sin categoría', tasaEa: 'Tasa efectiva anual (%)', dia: 'Día', meses: (int n) => (n == 1 ? '1 mes' : '${n} meses'), dias: (int n) => (n == 1 ? '1 día' : '${n} días'), enDias: (int n) => (n == 0 ? 'hoy' : n == 1 ? 'mañana' : 'en ${n} días'), haceDias: (int n) => (n == 1 ? 'hace 1 día' : 'hace ${n} días'), total: 'Total', saldo: 'Saldo', pagado: 'Pagado', pendiente: 'Pendiente', guardar: 'Guardar', crear: 'Crear', editar: 'Editar', eliminar: 'Eliminar', archivar: 'Archivar', desarchivar: 'Recuperar', compartir: 'Copiar para compartir', copiado: 'Copiado. Ya puedes pegarlo en un mensaje.', acciones: 'Acciones', verTodo: 'Ver todo', calcular: 'Calcular', actualizar: 'Actualizar', enLinea: 'Actualizar en línea', actualizadas: (int n) => (n == 1 ? '1 actualizada.' : '${n} actualizadas.'), sinTasa: (String monedas) => 'Sin tasa de cambio para ${monedas}: no suman al total.', faltaTasa: 'Falta la tasa de cambio para saber cuánto llevas.', obligatorio: 'Obligatorio', ea: 'EA', subir: 'Subir', bajar: 'Bajar'), perfil: TextosCapitalPerfil(pestanas: <String, String>{'dinero': 'Tu dinero', 'categorias': 'Categorías'}, paisMoneda: 'País y moneda', monedaAyuda: 'La moneda principal suma el patrimonio y el panel. Las cuentas en otras monedas se convierten con las tasas del laboratorio.', colchon: 'Meses de gastos en el fondo de emergencia', colchonAyuda: 'La meta del bolsillo de emergencia: tus gastos de un mes por esta cantidad.', discretos: 'Avisos discretos', discretosAyuda: 'Las notificaciones no muestran montos ni nombres, solo que hay algo pendiente.', categoriasSub: 'Las categorías ordenan tus movimientos. Las de fábrica se pueden renombrar pero no borrar.', nuevaCategoria: 'Nueva categoría', editarCategoria: 'Editar categoría', icono: 'Icono', tiposCategoria: <String, String>{'expense': 'Gastos', 'income': 'Ingresos'}, archivadas: 'Archivadas'), ajustes: TextosCapitalAjustes(horaResumen: 'Hora del resumen de vencimientos', diasAntes: 'Avisar con cuántos días de antelación', queAvisar: 'De qué avisar', temas: <String, String>{'suscripciones': 'Cobros de suscripciones', 'pruebasGratis': 'Fin de pruebas gratis', 'tarjetas': 'Corte y pago de tarjetas', 'deudas': 'Cuotas de deudas', 'cuaderno': 'Cuotas por cobrar en El Cuaderno', 'cdts': 'Vencimiento de CDT'}, servicios: <String, String>{'cotizaciones': 'Precios de acciones y ETF', 'cripto': 'Precios de criptomonedas', 'tasasDeCambio': 'Tasas de cambio'}, posponer: 'Silenciar avisos 1 hora', serviciosAyuda: 'Solo se consultan precios públicos cuando tú lo pides, sin enviar tus cantidades ni credenciales de ningún bróker.'), bienvenida: TextosCapitalBienvenida(pasoDe: (int paso, int total) => 'Paso ${paso} de ${total}', sobreTi: 'Sobre ti', sobreTiSub: 'Tu nombre, tu moneda y tu país. Todo se queda en este equipo.', nombre: 'Tu nombre', moneda: 'Moneda principal', pais: 'País', nomina: 'Cuándo te pagan', nominaSub: 'Los días del mes en que recibes ingresos. Con ellos se reparte la nómina y se calculan los compromisos hasta el próximo pago.', diasDePago: 'Días de pago', agregarDia: 'Añadir día', quitarDia: (int d) => 'Quitar el día ${d}', cuentas: 'Tus cuentas', cuentasSub: 'Con cuánto empiezas en cada una. Puedes añadir más después, también tarjetas de crédito.', agregarCuenta: 'Añadir cuenta', quitarCuenta: 'Quitar esta cuenta', efectivo: 'Efectivo', cuentaBancaria: 'Cuenta bancaria', empezar: 'Empezar', empezarSub: 'Tres pasos cortos: tú, cuándo te pagan y tus cuentas.', telefono: 'Traer del teléfono', telefonoSub: 'Tus cuentas y movimientos de NB Capital Mobile, por tu propia red.', copia: 'Restaurar una copia', copiaSub: 'Todo lo que guardaste en otro equipo, tal como estaba.', atras: 'Atrás', siguiente: 'Siguiente', crear: 'Empezar a usar NB Capital'), paises: <String, String>{'CO': 'Colombia', 'MX': 'México', 'AR': 'Argentina', 'CL': 'Chile', 'PE': 'Perú', 'EC': 'Ecuador', 'UY': 'Uruguay', 'BR': 'Brasil', 'ES': 'España', 'US': 'Estados Unidos', 'GT': 'Guatemala', 'CR': 'Costa Rica', 'DO': 'República Dominicana', 'PA': 'Panamá', 'VE': 'Venezuela', 'BO': 'Bolivia', 'PY': 'Paraguay', 'ZZ': 'Otro'}, panel: TextosCapitalPanel(saludoManana: 'Buenos días', saludoTarde: 'Buenas tardes', saludoNoche: 'Buenas noches', sub: 'Tu dinero de un vistazo.', patrimonio: 'Patrimonio neto', activos: 'Lo que tienes', pasivos: 'Lo que debes', flujoMes: 'Este mes', ingresos: 'Ingresos', gastos: 'Gastos', ahorro: 'Ahorro', porAsignar: 'Por asignar a bolsillos', asignar: 'Repartir', colchon: 'Colchón de emergencia', colchonMeses: (String m) => '${m} ${m == '1' ? 'mes' : 'meses'} de gastos', colchonMeta: (int m) => 'Meta: ${_pl(m, 'mes', 'meses')}', otrasCategorias: (int n, String m) => '${n == 1 ? 'Otra categoría' : 'Otras ${n} categorías'}: ${m}', porCategoria: 'En qué se va el dinero este mes', sinGastos: 'Todavía no hay gastos este mes.', tendencia: 'Últimos meses', vencimientos: 'Lo que viene', sinVencimientos: 'Nada vence en las próximas dos semanas.', hallazgos: 'Hallazgos', sinHallazgos: 'No hay nada raro en tus movimientos recientes.', verMovimientos: 'Ver esos movimientos', revisarCargos: 'Revisar los dos cargos', fuga: (String comercio, int veces) => 'Fuga invisible: ${comercio}, ${veces} veces en tres meses', fugaAnual: (String monto) => 'Al año serían ${monto}', duplicado: (String comercio) => 'Posible cobro duplicado en ${comercio}', duplicadoDetalle: (String monto, String fecha) => 'Dos cargos de ${monto} cerca del ${fecha}', inflacion: (String categoria) => 'Tu inflación personal en ${categoria}', inflacionDetalle: (String pct) => 'Gastas ${pct} más que hace un año en el mismo periodo', primerMovimiento: 'Registra tu primer movimiento', primerMovimientoSub: 'O importa el extracto de tu banco: NB Capital lo lee en este equipo y no lo envía a ninguna parte.', inflacionTitulo: 'Tu inflación personal', inflacionSub: 'Lo que gastas por categoría en los últimos 3 meses frente a los mismos meses del año pasado.', agenda: 'Próximos 45 días', verAgenda: 'Ver los próximos 45 días', tasaAhorro: 'Tasa de ahorro', ahorrado: 'ahorrado', composicion: 'Lo que tienes frente a lo que debes', atajos: 'Atajos', simular: 'Simular un crédito'), vencimientos: <String, String>{'suscripcion': 'Cobro de suscripción', 'pruebaGratis': 'Termina la prueba gratis', 'corteTarjeta': 'Corte de tarjeta', 'pagoTarjeta': 'Pago de tarjeta', 'cuotaDeuda': 'Cuota de deuda', 'cobroCuaderno': 'Cuota por cobrar', 'vencimientoCdt': 'Vence el CDT'}, movimientos: TextosCapitalMovimientos(titulo: 'Movimientos', sub: 'Todo lo que entra y sale, de todas tus cuentas.', nuevo: 'Nuevo movimiento', editar: 'Editar movimiento', tipo: 'Tipo', desde: 'Desde', hasta: 'Hasta', importar: 'Importar extracto', factura: 'Leer factura electrónica', buscar: 'Buscar por descripción o comercio', todas: 'Todas', todos: 'Todos', todasCategorias: 'Todas', tipos: <String, String>{'income': 'Ingreso', 'expense': 'Gasto', 'transfer': 'Transferencia', 'adjustment': 'Ajuste'}, comercio: 'Comercio', hacia: 'Hacia la cuenta', cuotas: 'Cuotas', pendienteCheck: 'Todavía no se refleja en el banco', otraMoneda: (String moneda) => 'Aquí solo aparecen tus cuentas en ${moneda}. Para cambiar de moneda, registra un ajuste en cada cuenta: lo que sale de una y lo que llega a la otra.', sinDestino: (String moneda) => 'No tienes otra cuenta en ${moneda} a la que transferir.', elegirDestino: 'Elige la cuenta que recibe el dinero.', masCategorias: 'Más categorías', menosCategorias: 'Menos categorías', masDetalles: 'Más detalles', vacio: 'No hay movimientos con estos filtros.', vacioTodo: 'Todavía no hay movimientos.', vacioTodoTexto: 'Registra el primero o importa el extracto de tu banco: se lee en este equipo.', seleccionados: (int n) => (n == 1 ? '1 seleccionado' : '${n} seleccionados'), recategorizar: 'Cambiar categoría', borrarSeleccion: 'Eliminar seleccionados', borrarMensaje: (int n) => n == 1 ? 'Se elimina este movimiento.' : 'Se eliminan ${n} movimientos.', origen: <String, String>{'manual': 'Manual', 'import': 'Extracto', 'receipt': 'Recibo', 'qr_dian': 'Factura electrónica', 'voice': 'Voz', 'hub': 'NB Hub'}, mas: 'Cargar más', porCategoria: 'Por categoría en este periodo', deTotal: (int n, int total) => '${n} de ${total}'), importar: TextosCapitalImportar(claveTitulo: 'Este extracto pide una clave', claveTexto: 'Muchos bancos usan tu número de documento. Solo se usa para abrirlo ahora y no se guarda.', clave: 'Clave del archivo', claveMal: 'Esa clave no abre este archivo.', abrir: 'Abrir extracto', invertirTodo: 'Invertir todos los signos', sinMovimientos: 'No se encontró ningún movimiento en ese archivo. Prueba con el CSV u OFX que ofrece tu banco.', titulo: 'Importar extracto', sub: 'CSV, OFX o PDF de tu banco. Se lee en este equipo; el archivo no sale de él.', cuenta: 'Cuenta del extracto', elegir: 'Elegir archivo', dialogo: 'Elegir el extracto del banco', vista: (int n, String archivo) => '${_pl(n, 'movimiento', 'movimientos')} en ${archivo}', ignoradas: (int n) => n == 1 ? '1 línea no se pudo leer.' : '${n} líneas no se pudieron leer.', anotada: (String d) => 'Ya lo tienes: ${d}', yaEstaba: 'Ya importado', invertir: 'Invertir signo', todas: 'Marcar todas', ninguna: 'Desmarcar todas', confirmar: (int n) => n == 0 ? 'Nada que importar' : n == 1 ? 'Importar 1 movimiento' : 'Importar ${n} movimientos', hecho: (int n) => n == 1 ? 'Se importó 1 movimiento.' : 'Se importaron ${n} movimientos.', descartar: 'Descartar'), factura: TextosCapitalFactura(titulo: 'Factura electrónica', sub: 'Elige la foto del código QR de la factura, el ticket en PDF o texto, o pega su texto. Se lee aquí, sin conexión.', foto: 'Elegir foto del QR', dialogo: 'Elegir la foto del código QR', texto: 'Texto del QR o del ticket', leer: 'Leer texto', noLeida: 'No se encontró una factura en ese código.', numero: 'Número', emisor: 'NIT del emisor', iva: 'IVA', usar: 'Registrar como gasto', ticket: 'Elegir ticket (PDF o texto)', dialogoTicket: 'Elegir el ticket de compra', comercio: 'Comercio'), cuentas: TextosCapitalCuentas(titulo: 'Cuentas y productos', sub: 'Cuentas, tarjetas de crédito y CDT.', pestanas: <String, String>{'cuentas': 'Cuentas', 'tarjetas': 'Tarjetas de crédito', 'cdts': 'CDT'}, nueva: 'Nueva cuenta', editar: 'Editar cuenta', tipos: <String, String>{'cash': 'Efectivo', 'bank': 'Cuenta bancaria', 'savings': 'Ahorros', 'credit_card': 'Tarjeta de crédito', 'digital_wallet': 'Billetera digital', 'investment': 'Inversión', 'loan': 'Préstamo'}, entidad: 'Entidad', saldoInicial: 'Saldo inicial', cupo: 'Cupo', diaCorte: 'Día de corte', diaPago: 'Día de pago', cuotaManejo: 'Cuota de manejo mensual', ultimosCuatro: 'Últimos cuatro dígitos', enPatrimonio: 'Cuenta en el patrimonio neto', archivadas: 'Mostrar archivadas', vacio: 'Todavía no hay cuentas.', borrarMensaje: 'Solo se puede eliminar una cuenta sin movimientos. Si tiene, archívala.'), tarjetas: TextosCapitalTarjetas(vacio: 'Añade una cuenta de tipo tarjeta de crédito para ver sus pronósticos.', deuda: 'Deuda', uso: 'Uso del cupo', proximoCorte: 'Próximo corte', proximoPago: 'Fecha límite de pago', diaOptimo: 'Mejor día para comprar', diaOptimoSub: 'Lo que compres ese día tiene el mayor plazo hasta el pago.', graciaHoy: (int n) => 'Si compras hoy, pagas en ${_pl(n, 'día', 'días')}', manejoAnual: 'Cuota de manejo al año', simulador: 'Cuotas o contado', simuladorSub: 'Lo que cuesta de verdad diferir una compra.', compra: 'Valor de la compra', numeroCuotas: 'Número de cuotas', cuotaMensual: 'Cuota mensual', totalPagado: 'Total pagado', intereses: 'Intereses', avance: 'Adelantos en efectivo', avanceSub: 'Un adelanto causa intereses desde el primer día y suele cobrar una comisión por retiro.', montoAvance: 'Valor del adelanto', comision: 'Comisión por retiro', sobrecosto: (String pct) => 'Pagas un ${pct} más de lo que recibes.'), cdts: TextosCapitalCdts(nuevo: 'Nuevo CDT', vacio: 'Sin CDT registrados.', entidad: 'Entidad', capital: 'Capital', plazo: 'Plazo (días)', retencion: 'Retención en la fuente (%)', apertura: 'Apertura', vence: 'Vence', renovacion: 'Renovación automática', bruto: 'Rendimiento bruto', retenido: 'Retención', neto: 'Rendimiento neto', cerrar: 'Marcar como cobrado', reabrir: 'Reabrir', cerrado: 'Cobrado'), bolsillos: TextosCapitalBolsillos(titulo: 'Bolsillos', sub: 'Cada peso con un trabajo. Lo que entra se reparte; lo que sale, sale de un bolsillo.', nuevo: 'Nuevo bolsillo', editar: 'Editar bolsillo', tipos: <String, String>{'spending': 'Gasto del mes', 'savings': 'Ahorro', 'emergency': 'Emergencias', 'goal': 'Meta'}, metaMensual: 'Asignación mensual', acumula: 'Lo que sobra pasa al mes siguiente', disponible: 'Disponible', gastadoMes: 'Gastado este mes', promedio: 'Promedio de 3 meses', porAsignar: 'Por asignar', porAsignarSub: 'Dinero de tus cuentas que todavía no está en ningún bolsillo.', mover: 'Mover dinero', desde: 'Desde', hacia: 'Hacia', sinAsignar: 'Sin asignar', reparto: 'Repartir nómina', repartoSub: 'Escribe lo que recibiste: se reparte con tus reglas en un clic.', recibido: 'Monto recibido', vistaPrevia: 'Así quedaría', repartir: 'Repartir ahora', reglas: 'Reglas de reparto', reglasSub: 'Primero los montos fijos, después los porcentajes y, al final, lo que sobre.', modos: <String, String>{'fixed': 'Monto fijo', 'percent': 'Porcentaje', 'remainder': 'Lo que sobre'}, valor: 'Valor', agregarRegla: 'Añadir regla', sugerencias: 'Sugerencias de reasignación', sugerencia: (String nombre, String actual, String sugerida) => '${nombre}: asignas ${actual} y gastas en promedio ${sugerida}.', aplicar: 'Aplicar', vacio: 'Crea tu primer bolsillo: mercado, transporte, ahorro…'), metas: TextosCapitalMetas(titulo: 'Metas y deseos', sub: 'Tu tablero de sueños y el semáforo de lo que quieres comprar.', pestanas: <String, String>{'tablero': 'Tablero de metas', 'deseos': 'Semáforo de deseos'}, nueva: 'Nueva meta', editar: 'Editar meta', titulo_: 'Qué quieres lograr', historia: 'Por qué te importa', objetivo: 'Cuánto necesitas', ahorrado: 'Ahorrado', fechaLimite: 'Para cuándo', ritmo: 'Aportes', ritmos: <String, String>{'weekly': 'Semanales', 'monthly': 'Mensuales'}, aporte: (String monto, String ritmo) => 'Aporta ${monto} ${ritmo}', ritmoTexto: <String, String>{'weekly': 'cada semana', 'monthly': 'cada mes'}, imagen: 'Poner imagen', dialogoImagen: 'Elegir la imagen de la meta', lograda: 'Lograda', marcarLograda: 'Marcar como lograda', hitos: 'Hitos', nuevoHito: 'Nuevo hito', vacio: 'Tu tablero está vacío. Pon aquí lo que sueñas: un viaje, una casa, tu libertad.', mover: 'Arrastra las metas para ordenar tu tablero.', moverConTeclado: 'Mueve con las flechas'), deseos: TextosCapitalDeseos(nuevo: 'Nuevo deseo', editar: 'Editar deseo', titulo: 'Qué quieres comprar', precio: 'Precio', prioridad: 'Prioridad', nivel: 'Lo necesitas o lo quieres', niveles: <String, String>{'need': 'Lo necesito', 'want': 'Lo quiero'}, paraCuando: 'Para cuándo', luces: <String, String>{'verde': 'Puedes comprarlo sin tocar tus compromisos', 'amarillo': 'Puedes, pero ajustando', 'rojo': 'Todavía no', 'sinTasa': 'Falta la tasa de cambio para compararlo con tu dinero'}, mesesPara: (int n) => (n <= 1 ? 'Lo tendrías el próximo mes' : 'Lo tendrías en ${n} meses'), comprado: 'Lo compré', descartado: 'Ya no lo quiero', vacio: 'Anota lo que quieres comprar y el semáforo te dirá si es buen momento.', explicacion: 'El semáforo mira tu dinero libre después de compromisos hasta el próximo pago y tu colchón de emergencia.'), deudas: TextosCapitalDeudas(titulo: 'Deudas', sub: 'Lo que debes, cuánto te cuesta y el camino más corto para salir.', nueva: 'Nueva deuda', editar: 'Editar deuda', tipos: <String, String>{'credit_card': 'Tarjeta de crédito', 'loan': 'Crédito de libre inversión', 'personal': 'Préstamo personal', 'mortgage': 'Hipotecario', 'vehicle': 'Vehículo', 'student': 'Educativo'}, acreedor: 'Acreedor', capitalInicial: 'Monto original', saldoActual: 'Saldo actual', cuotaMinima: 'Cuota mínima', plazo: 'Plazo (meses)', inicio: 'Inicio', abonar: 'Registrar pago', extra: 'Del pago, abono extra a capital', desdeCuenta: 'Pagado desde', avance: (String pct) => '${pct} pagado', interesesPagados: 'Intereses pagados', vacio: 'Sin deudas registradas. Si las tienes, anótalas para ver cómo salir más rápido.', estrategia: 'Descompresor de deudas', estrategiaSub: 'Cuánto puedes destinar cada mes y en qué orden pagar.', presupuesto: 'Presupuesto mensual para deudas', bolaDeNieve: 'Bola de nieve', bolaDeNieveSub: 'Primero la más pequeña: victorias rápidas.', avalancha: 'Avalancha', avalanchaSub: 'Primero la más cara: menos intereses.', libreEn: (String meses) => 'Libre de deudas en ${meses}', interesesTotales: 'Intereses totales', noAlcanza: 'Ese presupuesto no cubre los intereses: las deudas crecerían.', orden: 'Orden de pago', liquidadaEn: (int mes) => 'Liquidada en el mes ${mes}', comparar: (int meses, String monto) => 'La avalancha termina ${meses == 0 ? 'al mismo tiempo' : '${_pl(meses, 'mes', 'meses')} antes'} y ahorra ${monto} frente a la bola de nieve.', impacto: 'Impacto de un abono extra', extraMensual: 'Abono extra cada mes', ahorras: (int meses, String monto) => 'Terminas ${_pl(meses, 'mes', 'meses')} antes y ahorras ${monto} en intereses.', cerrada: 'Pagada', ultimoPago: (String fecha) => 'Último pago: ${fecha}', deshacer: 'Deshacer el último pago', deshacerMensaje: 'El saldo de la deuda vuelve a como estaba antes de ese pago y se elimina el gasto que creó en tu cuenta.'), inversiones: TextosCapitalInversiones(titulo: 'Inversiones y activos', sub: 'Tu portafolio, tus propiedades y lo que rentan.', pestanas: <String, String>{'portafolio': 'Portafolio', 'activos': 'Activos y arriendos'}, nueva: 'Nueva inversión', editar: 'Editar inversión', simbolo: 'Símbolo', tipos: <String, String>{'stock': 'Acción', 'etf': 'ETF', 'crypto': 'Cripto', 'fund': 'Fondo', 'other': 'Otro'}, cotizacionEnLinea: 'Actualizar su precio en línea', cotizacionEnLineaSub: 'Solo el símbolo viaja a la fuente pública de precios. Nunca credenciales.', operar: 'Registrar operación', lados: <String, String>{'buy': 'Compra', 'sell': 'Venta', 'dividend': 'Dividendo', 'fee': 'Comisión'}, cantidad: 'Cantidad', precio: 'Precio', comision: 'Comisión', precioManual: 'Fijar precio actual', posicion: 'Posición', costoPromedio: 'Costo promedio', costoTotal: 'Costo total', valorActual: 'Valor actual', noRealizada: 'Ganancia no realizada', realizada: 'Ganancia realizada', dividendos: 'Dividendos', peso: 'Peso en el portafolio', precioDel: (String fecha) => 'Precio del ${fecha}', sinPrecio: 'Sin precio actual', operaciones: 'Operaciones', vacio: 'Registra tus acciones, ETF o cripto para ver costo promedio y ganancias.', ningunaEnLinea: 'No se actualizó ningún precio: solo se consultan las inversiones que tienen activada la actualización en línea.', actualizarPrecios: 'Actualizar precios en línea'), activos: TextosCapitalActivos(nuevo: 'Nuevo activo', editar: 'Editar activo', tipos: <String, String>{'property': 'Inmueble', 'vehicle': 'Vehículo', 'equipment': 'Equipo', 'other': 'Otro'}, valor: 'Valor estimado', adquirido: 'Adquirido', enArriendo: 'En arriendo', registrar: 'Registrar ingreso o gasto', registros: <String, String>{'income': 'Arriendo o ingreso', 'maintenance': 'Mantenimiento', 'tax': 'Impuesto', 'insurance': 'Seguro', 'fee': 'Administración', 'other': 'Otro'}, ingresos12: 'Ingresos 12 meses', egresos12: 'Gastos 12 meses', rentabilidad: 'Rentabilidad neta anual', vacio: 'Sin activos registrados.'), cuaderno: TextosCapitalCuaderno(titulo: 'El Cuaderno', sub: 'Préstamos y ventas a cuotas: a quién, cuánto, cuándo te pagan.', clientes: 'Clientes', nuevoCliente: 'Nuevo cliente', editarCliente: 'Editar cliente', telefono: 'Teléfono', nuevoAcuerdo: 'Nuevo préstamo o venta', tipos: <String, String>{'loan': 'Préstamo', 'sale': 'Venta a cuotas'}, queFue: 'Qué fue', valor: 'Valor', interes: 'Interés total (%)', cuotas: 'Número de cuotas', cadaDias: 'Cada cuántos días', primeraCuota: 'Fecha de inicio', aCobrar: 'A cobrar', abonar: 'Registrar abono', abonos: 'Abonos', calendario: 'Calendario de cuotas', cuota: (int n) => 'Cuota ${n}', vencidas: (int n) => (n == 1 ? '1 cuota vencida' : '${n} cuotas vencidas'), alDia: 'Al día', saldado: 'Saldado', reciboPdf: 'Recibo en PDF', reciboDialogo: 'Guardar el recibo', reciboImagen: 'Copiar recibo como imagen', imagenCopiada: 'Imagen copiada. Pégala en el chat del cliente.', imagenFallo: 'No se pudo copiar la imagen en este equipo. Usa el PDF.', reciboTexto: 'Copiar recibo como texto', vencida: 'Vencida', archivados: 'Ver archivados', reciboNombre: (String cliente) => 'Recibo ${cliente}.pdf', reciboGuardado: 'Recibo guardado.', totalPorCobrar: 'Total por cobrar', vacio: 'Anota a quién le prestas o le vendes a cuotas y deja de llevar la cuenta de memoria.', sinAcuerdos: 'Este cliente no tiene préstamos ni ventas.', elige: 'Elige un cliente para ver sus cuentas.', imagen: <String, String>{'de': 'De', 'para': 'Para', 'generado': 'Generado con NB Capital'}), grupos: TextosCapitalGrupos(titulo: 'Gastos compartidos', sub: 'Viajes, salidas y convivencia: quién pagó qué y quién le debe a quién.', nuevo: 'Nuevo grupo', tipos: <String, String>{'trip': 'Viaje', 'outing': 'Salida', 'home': 'Convivencia'}, integrantes: 'Integrantes', integrantesAyuda: 'Uno por línea. Tú ya estás incluido.', agregarIntegrante: 'Añadir integrante', yo: 'Tú', gasto: 'Nuevo gasto', pago: 'Pagó', reparto: 'Cómo se reparte', iguales: 'En partes iguales', exactos: 'Montos exactos', entre: 'Entre', faltan: (String monto) => 'Faltan ${monto} por repartir', sobran: (String monto) => 'Sobran ${monto}', pagado: 'Pagó', leToca: 'Le toca', saldo: 'Saldo', paraSaldar: 'Para quedar a paz y salvo', transferencia: (String de, String para) => '${de} le paga a ${para}', teTocaRecibir: (String de) => '${de} te paga', teTocaPagar: (String para) => 'Le pagas a ${para}', enPaz: 'Todos están a paz y salvo.', cerrar: 'Cerrar grupo', reabrir: 'Reabrir', cerrado: 'Cerrado', gastos: 'Gastos', vacio: 'Crea un grupo para tu próximo viaje o salida.'), suscripciones: TextosCapitalSuscripciones(titulo: 'Suscripciones y mercado', sub: 'El radar de lo que se cobra solo y el comparador del supermercado.', pestanas: <String, String>{'radar': 'Radar de suscripciones', 'mercado': 'Comparador del mercado'}, nueva: 'Nueva suscripción', editar: 'Editar suscripción', ciclos: <String, String>{'weekly': 'Semanal', 'monthly': 'Mensual', 'quarterly': 'Trimestral', 'semiannual': 'Semestral', 'yearly': 'Anual'}, proximoCobro: 'Próximo cobro', finPrueba: 'Fin de la prueba gratis', avisar: 'Avisar días antes', alAno: 'Al año', totalAnual: 'Gastas al año en suscripciones', cobrar: 'Registrar el cobro', cancelar: 'Marcar cancelada', reactivar: 'Reactivar', cancelada: 'Cancelada', prueba: 'Prueba gratis', detectadas: 'Posibles suscripciones', detectadasSub: 'Cobros que se repiten en tus movimientos y aún no están en el radar.', veces: (int n) => '${n} cobros', agregar: 'Añadir al radar', vacio: 'Sin suscripciones. Anótalas para que ningún cobro te sorprenda.'), mercado: TextosCapitalMercado(buscar: 'Buscar producto', nuevoPrecio: 'Anotar precio', producto: 'Producto', marca: 'Marca', unidad: 'Unidad', unidades: <String, String>{'g': 'Gramos', 'ml': 'Mililitros', 'unit': 'Unidades'}, unidadCorta: <String, String>{'g': 'g', 'ml': 'ml', 'unit': 'u'}, tienda: 'Tienda', cantidad: 'Cantidad en el empaque', codigo: 'Código de barras', mejor: 'Más barato por unidad', porUnidad: (String precio, String unidad) => '${precio} por ${unidad}', porCien: (String precio, String unidad) => '${precio} por 100 ${unidad}', variacion: (String pct) => 'Variación desde el primer precio: ${pct}', historial: 'Historial de precios', vacio: 'Anota precios cuando compras y compara por unidad entre tiendas.'), laboratorio: TextosCapitalLaboratorio(plazoResultado: 'Plazo', titulo: 'Laboratorio financiero', sub: 'Calculadoras para decidir con números.', pestanas: <String, String>{'amortizacion': 'Amortización', 'compuesto': 'Interés compuesto', 'abono': 'Abono a capital', 'cdt': 'CDT', 'divisas': 'Conversor de monedas'}, capital: 'Capital', plazo: 'Plazo (meses)', extraMensual: 'Abono extra mensual', cuota: 'Cuota', saldoPorAno: 'Lo que falta por pagar cada año', totalIntereses: 'Total intereses', mes: 'Mes', interes: 'Interés', abonoCapital: 'Capital', saldo: 'Saldo', inicial: 'Monto inicial', aporte: 'Aporte mensual', anos: 'Años', final_: 'Valor final', aportado: 'Aportado', rendimiento: 'Rendimiento', saldoActual: 'Saldo actual', mesesRestantes: 'Meses restantes', abono: 'Abono único', reducirPlazo: 'Si reduces el plazo', reducirCuota: 'Si reduces la cuota', mesesMenos: (int antes, int despues) => 'De ${antes} a ${_pl(despues, 'mes', 'meses')}', ahorro: (String monto) => 'Ahorras ${monto} en intereses', cuotaNueva: (String monto) => 'Nueva cuota: ${monto}', dias: 'Plazo (días)', rendimientoBruto: 'Rendimiento bruto', de: 'De', a: 'A', resultado: 'Resultado', sinTasa: 'No hay tasa entre estas monedas. Escríbela o actualízala en línea.', tasas: 'Tasas de cambio', tasa: (String moneda, String base) => '1 ${moneda} en ${base}', fijar: 'Guardar tasa', origen: <String, String>{'manual': 'Manual', 'online': 'En línea'}), wrapped: TextosCapitalWrapped(titulo: 'Tu año en dinero', sub: 'Tu resumen, disponible todo el año.', ano: 'Año', ganaste: 'Ganaste', gastaste: 'Gastaste', ahorraste: (String pct) => 'Ahorraste el ${pct} de lo que ganaste', movimientos: (int n) => _pl(n, 'movimiento registrado', 'movimientos registrados'), topCategorias: 'Donde más gastaste', topComercios: 'Tus lugares de siempre', vecesComercio: (int n) => (n == 1 ? '1 vez' : '${n} veces'), mesMasCaro: 'Tu mes más caro', mesMasAhorrador: 'Tu mes más ahorrador', metas: (int n) => (n == 1 ? 'Lograste 1 meta' : 'Lograste ${n} metas'), deudas: (int n) => (n == 1 ? 'Liquidaste 1 deuda' : 'Liquidaste ${n} deudas'), intereses: 'Pagaste en intereses', suscripciones: 'Tus suscripciones cuestan al año', diaFavorito: 'El día que más gastas', diasSemana: <String>['domingo', 'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado'], vacio: 'No hay movimientos ese año.'));

final TextosCapital textosEn = TextosCapital(monedas: <String, String>{'COP': 'Colombian peso', 'USD': 'US dollar', 'EUR': 'Euro', 'MXN': 'Mexican peso', 'BRL': 'Brazilian real', 'ARS': 'Argentine peso', 'CLP': 'Chilean peso', 'PEN': 'Peruvian sol', 'UYU': 'Uruguayan peso', 'GTQ': 'Quetzal', 'CRC': 'Costa Rican colón', 'DOP': 'Dominican peso'}, comun: TextosCapitalComun(nuevo: 'New', monto: 'Amount', moneda: 'Currency', fecha: 'Date', nombre: 'Name', notas: 'Notes', nota: 'Note', descripcion: 'Description', cuenta: 'Account', categoria: 'Category', bolsillo: 'Envelope', ninguno: 'None', ninguna: 'None', sinCategoria: 'Uncategorized', tasaEa: 'Annual effective rate (%)', dia: 'Day', meses: (int n) => (n == 1 ? '1 month' : '${n} months'), dias: (int n) => (n == 1 ? '1 day' : '${n} days'), enDias: (int n) => (n == 0 ? 'today' : n == 1 ? 'tomorrow' : 'in ${n} days'), haceDias: (int n) => (n == 1 ? '1 day ago' : '${n} days ago'), total: 'Total', saldo: 'Balance', pagado: 'Paid', pendiente: 'Pending', guardar: 'Save', crear: 'Create', editar: 'Edit', eliminar: 'Delete', archivar: 'Archive', desarchivar: 'Restore', compartir: 'Copy to share', copiado: 'Copied. You can paste it in a message.', acciones: 'Actions', verTodo: 'See all', calcular: 'Calculate', actualizar: 'Update', enLinea: 'Update online', actualizadas: (int n) => (n == 1 ? '1 updated.' : '${n} updated.'), sinTasa: (String monedas) => 'No exchange rate for ${monedas}: not included in the total.', faltaTasa: 'The exchange rate is missing, so your progress is unknown.', obligatorio: 'Required', ea: 'APR', subir: 'Move up', bajar: 'Move down'), perfil: TextosCapitalPerfil(pestanas: <String, String>{'dinero': 'Your money', 'categorias': 'Categories'}, paisMoneda: 'Country and currency', monedaAyuda: 'Your main currency adds up your net worth and dashboard. Accounts in other currencies are converted with the rates in the lab.', colchon: 'Months of expenses in your emergency fund', colchonAyuda: 'The target of your emergency envelope: one month of expenses times this number.', discretos: 'Discreet notifications', discretosAyuda: 'Notifications show no amounts or names, only that something is due.', categoriasSub: 'Categories organize your transactions. Built-in ones can be renamed but not deleted.', nuevaCategoria: 'New category', editarCategoria: 'Edit category', icono: 'Icon', tiposCategoria: <String, String>{'expense': 'Expenses', 'income': 'Income'}, archivadas: 'Archived'), ajustes: TextosCapitalAjustes(horaResumen: 'Time of the due-dates summary', diasAntes: 'How many days in advance to notify', queAvisar: 'What to notify about', temas: <String, String>{'suscripciones': 'Subscription charges', 'pruebasGratis': 'Free trials ending', 'tarjetas': 'Card statement and payment dates', 'deudas': 'Debt payments', 'cuaderno': 'Payments due in The Notebook', 'cdts': 'Term deposits maturing'}, servicios: <String, String>{'cotizaciones': 'Stock and ETF prices', 'cripto': 'Crypto prices', 'tasasDeCambio': 'Exchange rates'}, posponer: 'Mute notifications for 1 hour', serviciosAyuda: 'Public prices are only fetched when you ask, without sending your amounts or any broker credentials.'), bienvenida: TextosCapitalBienvenida(pasoDe: (int paso, int total) => 'Step ${paso} of ${total}', sobreTi: 'About you', sobreTiSub: 'Your name, currency and country. Everything stays on this computer.', nombre: 'Your name', moneda: 'Main currency', pais: 'Country', nomina: 'When you get paid', nominaSub: 'The days of the month you receive income. They are used to split your paycheck and to work out what is due before the next payday.', diasDePago: 'Paydays', agregarDia: 'Add day', quitarDia: (int d) => 'Remove day ${d}', cuentas: 'Your accounts', cuentasSub: 'How much you start with in each. You can add more later, including credit cards.', agregarCuenta: 'Add account', quitarCuenta: 'Remove this account', efectivo: 'Cash', cuentaBancaria: 'Bank account', empezar: 'Get started', empezarSub: 'Three short steps: you, your paydays and your accounts.', telefono: 'Bring from phone', telefonoSub: 'Your accounts and transactions from NB Capital Mobile, over your own network.', copia: 'Restore a backup', copiaSub: 'Everything you saved on another computer, just as it was.', atras: 'Back', siguiente: 'Next', crear: 'Start using NB Capital'), paises: <String, String>{'CO': 'Colombia', 'MX': 'Mexico', 'AR': 'Argentina', 'CL': 'Chile', 'PE': 'Peru', 'EC': 'Ecuador', 'UY': 'Uruguay', 'BR': 'Brazil', 'ES': 'Spain', 'US': 'United States', 'GT': 'Guatemala', 'CR': 'Costa Rica', 'DO': 'Dominican Republic', 'PA': 'Panama', 'VE': 'Venezuela', 'BO': 'Bolivia', 'PY': 'Paraguay', 'ZZ': 'Other'}, panel: TextosCapitalPanel(saludoManana: 'Good morning', saludoTarde: 'Good afternoon', saludoNoche: 'Good evening', sub: 'Your money at a glance.', patrimonio: 'Net worth', activos: 'What you own', pasivos: 'What you owe', flujoMes: 'This month', ingresos: 'Income', gastos: 'Expenses', ahorro: 'Savings', porAsignar: 'To assign to envelopes', asignar: 'Split', colchon: 'Emergency fund', colchonMeses: (String m) => '${m} ${m == '1' ? 'month' : 'months'} of expenses', colchonMeta: (int m) => 'Target: ${_pl(m, 'month', 'months')}', otrasCategorias: (int n, String m) => '${n == 1 ? 'One more category' : '${n} more categories'}: ${m}', porCategoria: 'Where your money goes this month', sinGastos: 'No expenses this month yet.', tendencia: 'Recent months', vencimientos: 'Coming up', sinVencimientos: 'Nothing is due in the next two weeks.', hallazgos: 'Findings', sinHallazgos: 'Nothing unusual in your recent transactions.', verMovimientos: 'See those transactions', revisarCargos: 'Review both charges', fuga: (String comercio, int veces) => 'Hidden leak: ${comercio}, ${veces} times in three months', fugaAnual: (String monto) => 'That is ${monto} a year', duplicado: (String comercio) => 'Possible duplicate charge at ${comercio}', duplicadoDetalle: (String monto, String fecha) => 'Two charges of ${monto} around ${fecha}', inflacion: (String categoria) => 'Your personal inflation in ${categoria}', inflacionDetalle: (String pct) => 'You spend ${pct} more than a year ago in the same period', primerMovimiento: 'Record your first transaction', primerMovimientoSub: 'Or import your bank statement: NB Capital reads it on this computer and never sends it anywhere.', inflacionTitulo: 'Your personal inflation', inflacionSub: 'What you spend per category in the last 3 months versus the same months last year.', agenda: 'Next 45 days', verAgenda: 'See the next 45 days', tasaAhorro: 'Savings rate', ahorrado: 'saved', composicion: 'What you own against what you owe', atajos: 'Shortcuts', simular: 'Simulate a loan'), vencimientos: <String, String>{'suscripcion': 'Subscription charge', 'pruebaGratis': 'Free trial ends', 'corteTarjeta': 'Card statement date', 'pagoTarjeta': 'Card payment', 'cuotaDeuda': 'Debt payment', 'cobroCuaderno': 'Payment to collect', 'vencimientoCdt': 'Term deposit matures'}, movimientos: TextosCapitalMovimientos(titulo: 'Transactions', sub: 'Everything that comes in and goes out, from all your accounts.', nuevo: 'New transaction', editar: 'Edit transaction', tipo: 'Type', desde: 'From', hasta: 'To', importar: 'Import statement', factura: 'Read e-invoice', buscar: 'Search by description or merchant', todas: 'All', todos: 'All', todasCategorias: 'All', tipos: <String, String>{'income': 'Income', 'expense': 'Expense', 'transfer': 'Transfer', 'adjustment': 'Adjustment'}, comercio: 'Merchant', hacia: 'To account', cuotas: 'Installments', pendienteCheck: 'Not yet reflected at the bank', otraMoneda: (String moneda) => 'Only your ${moneda} accounts appear here. To exchange money, record an adjustment in each account: what leaves one and what reaches the other.', sinDestino: (String moneda) => 'You have no other ${moneda} account to transfer to.', elegirDestino: 'Choose the account that receives the money.', masCategorias: 'More categories', menosCategorias: 'Fewer categories', masDetalles: 'More details', vacio: 'No transactions match these filters.', vacioTodo: 'No transactions yet.', vacioTodoTexto: 'Add the first one or import your bank statement: it is read on this device.', seleccionados: (int n) => (n == 1 ? '1 selected' : '${n} selected'), recategorizar: 'Change category', borrarSeleccion: 'Delete selected', borrarMensaje: (int n) => n == 1 ? 'This transaction will be deleted.' : '${n} transactions will be deleted.', origen: <String, String>{'manual': 'Manual', 'import': 'Statement', 'receipt': 'Receipt', 'qr_dian': 'E-invoice', 'voice': 'Voice', 'hub': 'NB Hub'}, mas: 'Load more', porCategoria: 'By category in this period', deTotal: (int n, int total) => '${n} of ${total}'), importar: TextosCapitalImportar(claveTitulo: 'This statement asks for a password', claveTexto: 'Many banks use your ID number. It is only used to open the file now and is not saved.', clave: 'File password', claveMal: 'That password does not open this file.', abrir: 'Open statement', invertirTodo: 'Flip every sign', sinMovimientos: 'No transactions were found in that file. Try the CSV or OFX your bank offers.', titulo: 'Import statement', sub: 'CSV, OFX or PDF from your bank. It is read on this computer; the file never leaves it.', cuenta: 'Statement account', elegir: 'Choose file', dialogo: 'Choose the bank statement', vista: (int n, String archivo) => '${_pl(n, 'transaction', 'transactions')} in ${archivo}', ignoradas: (int n) => n == 1 ? '1 line could not be read.' : '${n} lines could not be read.', anotada: (String d) => 'You already have it: ${d}', yaEstaba: 'Already imported', invertir: 'Flip sign', todas: 'Select all', ninguna: 'Select none', confirmar: (int n) => n == 0 ? 'Nothing to import' : n == 1 ? 'Import 1 transaction' : 'Import ${n} transactions', hecho: (int n) => (n == 1 ? '1 transaction imported.' : '${n} transactions imported.'), descartar: 'Discard'), factura: TextosCapitalFactura(titulo: 'E-invoice', sub: 'Choose a photo of the invoice QR code, the receipt as PDF or text, or paste its text. It is read here, offline.', foto: 'Choose QR photo', dialogo: 'Choose the QR code photo', texto: 'QR or receipt text', leer: 'Read text', noLeida: 'No invoice was found in that code.', numero: 'Number', emisor: 'Issuer tax ID', iva: 'VAT', usar: 'Record as expense', ticket: 'Choose receipt (PDF or text)', dialogoTicket: 'Choose the purchase receipt', comercio: 'Merchant'), cuentas: TextosCapitalCuentas(titulo: 'Accounts and products', sub: 'Accounts, credit cards and term deposits.', pestanas: <String, String>{'cuentas': 'Accounts', 'tarjetas': 'Credit cards', 'cdts': 'Term deposits'}, nueva: 'New account', editar: 'Edit account', tipos: <String, String>{'cash': 'Cash', 'bank': 'Bank account', 'savings': 'Savings', 'credit_card': 'Credit card', 'digital_wallet': 'Digital wallet', 'investment': 'Investment', 'loan': 'Loan'}, entidad: 'Institution', saldoInicial: 'Opening balance', cupo: 'Credit limit', diaCorte: 'Statement day', diaPago: 'Payment day', cuotaManejo: 'Monthly card fee', ultimosCuatro: 'Last four digits', enPatrimonio: 'Count in net worth', archivadas: 'Show archived', vacio: 'No accounts yet.', borrarMensaje: 'Only an account without transactions can be deleted. If it has any, archive it.'), tarjetas: TextosCapitalTarjetas(vacio: 'Add a credit card account to see its forecasts.', deuda: 'Balance owed', uso: 'Credit used', proximoCorte: 'Next statement', proximoPago: 'Payment due', diaOptimo: 'Best day to buy', diaOptimoSub: 'Purchases on that day get the longest time until payment.', graciaHoy: (int n) => 'Buy today and you pay in ${_pl(n, 'day', 'days')}', manejoAnual: 'Card fee per year', simulador: 'Installments or cash', simuladorSub: 'What deferring a purchase really costs.', compra: 'Purchase amount', numeroCuotas: 'Number of installments', cuotaMensual: 'Monthly payment', totalPagado: 'Total paid', intereses: 'Interest', avance: 'Cash advances', avanceSub: 'A cash advance accrues interest from day one and usually carries a withdrawal fee.', montoAvance: 'Advance amount', comision: 'Withdrawal fee', sobrecosto: (String pct) => 'You pay ${pct} more than you receive.'), cdts: TextosCapitalCdts(nuevo: 'New term deposit', vacio: 'No term deposits recorded.', entidad: 'Institution', capital: 'Principal', plazo: 'Term (days)', retencion: 'Withholding tax (%)', apertura: 'Opened', vence: 'Matures', renovacion: 'Automatic renewal', bruto: 'Gross return', retenido: 'Withholding', neto: 'Net return', cerrar: 'Mark as collected', reabrir: 'Reopen', cerrado: 'Collected'), bolsillos: TextosCapitalBolsillos(titulo: 'Envelopes', sub: 'Every peso with a job. What comes in is split; what goes out comes from an envelope.', nuevo: 'New envelope', editar: 'Edit envelope', tipos: <String, String>{'spending': 'Monthly spending', 'savings': 'Savings', 'emergency': 'Emergencies', 'goal': 'Goal'}, metaMensual: 'Monthly allocation', acumula: 'Leftovers roll over to next month', disponible: 'Available', gastadoMes: 'Spent this month', promedio: '3-month average', porAsignar: 'To assign', porAsignarSub: 'Money in your accounts that is not in any envelope yet.', mover: 'Move money', desde: 'From', hacia: 'To', sinAsignar: 'Unassigned', reparto: 'Split paycheck', repartoSub: 'Enter what you received: it is split with your rules in one click.', recibido: 'Amount received', vistaPrevia: 'This is how it would look', repartir: 'Split now', reglas: 'Split rules', reglasSub: 'Fixed amounts first, then percentages and, last, whatever is left.', modos: <String, String>{'fixed': 'Fixed amount', 'percent': 'Percentage', 'remainder': 'Whatever is left'}, valor: 'Value', agregarRegla: 'Add rule', sugerencias: 'Reallocation suggestions', sugerencia: (String nombre, String actual, String sugerida) => '${nombre}: you allocate ${actual} and spend ${sugerida} on average.', aplicar: 'Apply', vacio: 'Create your first envelope: groceries, transport, savings…'), metas: TextosCapitalMetas(titulo: 'Goals and wishes', sub: 'Your dream board and the traffic light for what you want to buy.', pestanas: <String, String>{'tablero': 'Goal board', 'deseos': 'Wish traffic light'}, nueva: 'New goal', editar: 'Edit goal', titulo_: 'What you want to achieve', historia: 'Why it matters to you', objetivo: 'How much you need', ahorrado: 'Saved', fechaLimite: 'By when', ritmo: 'Contributions', ritmos: <String, String>{'weekly': 'Weekly', 'monthly': 'Monthly'}, aporte: (String monto, String ritmo) => 'Put in ${monto} ${ritmo}', ritmoTexto: <String, String>{'weekly': 'every week', 'monthly': 'every month'}, imagen: 'Set image', dialogoImagen: 'Choose the goal image', lograda: 'Achieved', marcarLograda: 'Mark as achieved', hitos: 'Milestones', nuevoHito: 'New milestone', vacio: 'Your board is empty. Put your dreams here: a trip, a home, your freedom.', mover: 'Drag goals to arrange your board.', moverConTeclado: 'Move with the arrow keys'), deseos: TextosCapitalDeseos(nuevo: 'New wish', editar: 'Edit wish', titulo: 'What you want to buy', precio: 'Price', prioridad: 'Priority', nivel: 'Need it or want it', niveles: <String, String>{'need': 'I need it', 'want': 'I want it'}, paraCuando: 'By when', luces: <String, String>{'verde': 'You can buy it without touching your commitments', 'amarillo': 'You can, with some adjustments', 'rojo': 'Not yet', 'sinTasa': 'The exchange rate is missing, so it cannot be compared with your money'}, mesesPara: (int n) => n <= 1 ? 'You could have it next month' : 'You could have it in ${n} months', comprado: 'I bought it', descartado: 'I no longer want it', vacio: 'Write down what you want to buy and the traffic light will tell you if it is a good time.', explicacion: 'The traffic light looks at your free money after commitments until the next payday and at your emergency fund.'), deudas: TextosCapitalDeudas(titulo: 'Debts', sub: 'What you owe, what it costs and the shortest way out.', nueva: 'New debt', editar: 'Edit debt', tipos: <String, String>{'credit_card': 'Credit card', 'loan': 'Personal loan', 'personal': 'Private loan', 'mortgage': 'Mortgage', 'vehicle': 'Car loan', 'student': 'Student loan'}, acreedor: 'Lender', capitalInicial: 'Original amount', saldoActual: 'Current balance', cuotaMinima: 'Minimum payment', plazo: 'Term (months)', inicio: 'Start', abonar: 'Record payment', extra: 'Of the payment, extra toward principal', desdeCuenta: 'Paid from', avance: (String pct) => '${pct} paid', interesesPagados: 'Interest paid', vacio: 'No debts recorded. If you have any, add them to see how to get out faster.', estrategia: 'Debt decompressor', estrategiaSub: 'How much you can put in each month and in which order to pay.', presupuesto: 'Monthly budget for debts', bolaDeNieve: 'Snowball', bolaDeNieveSub: 'Smallest first: quick wins.', avalancha: 'Avalanche', avalanchaSub: 'Most expensive first: less interest.', libreEn: (String meses) => 'Debt-free in ${meses}', interesesTotales: 'Total interest', noAlcanza: 'That budget does not cover the interest: your debts would grow.', orden: 'Payment order', liquidadaEn: (int mes) => 'Paid off in month ${mes}', comparar: (int meses, String monto) => 'The avalanche finishes ${meses == 0 ? 'at the same time' : '${_pl(meses, 'month', 'months')} earlier'} and saves ${monto} compared with the snowball.', impacto: 'Impact of an extra payment', extraMensual: 'Extra payment each month', ahorras: (int meses, String monto) => 'You finish ${_pl(meses, 'month', 'months')} earlier and save ${monto} in interest.', cerrada: 'Paid off', ultimoPago: (String fecha) => 'Last payment: ${fecha}', deshacer: 'Undo the last payment', deshacerMensaje: 'The debt balance goes back to what it was before that payment, and the expense it created in your account is deleted.'), inversiones: TextosCapitalInversiones(titulo: 'Investments and assets', sub: 'Your portfolio, your properties and what they earn.', pestanas: <String, String>{'portafolio': 'Portfolio', 'activos': 'Assets and rentals'}, nueva: 'New investment', editar: 'Edit investment', simbolo: 'Symbol', tipos: <String, String>{'stock': 'Stock', 'etf': 'ETF', 'crypto': 'Crypto', 'fund': 'Fund', 'other': 'Other'}, cotizacionEnLinea: 'Update its price online', cotizacionEnLineaSub: 'Only the symbol goes to the public price source. Never credentials.', operar: 'Record trade', lados: <String, String>{'buy': 'Buy', 'sell': 'Sell', 'dividend': 'Dividend', 'fee': 'Fee'}, cantidad: 'Quantity', precio: 'Price', comision: 'Fee', precioManual: 'Set current price', posicion: 'Position', costoPromedio: 'Average cost', costoTotal: 'Total cost', valorActual: 'Current value', noRealizada: 'Unrealized gain', realizada: 'Realized gain', dividendos: 'Dividends', peso: 'Portfolio weight', precioDel: (String fecha) => 'Price as of ${fecha}', sinPrecio: 'No current price', operaciones: 'Trades', vacio: 'Record your stocks, ETFs or crypto to see average cost and gains.', ningunaEnLinea: 'No prices were updated: only investments with online updates turned on are checked.', actualizarPrecios: 'Update prices online'), activos: TextosCapitalActivos(nuevo: 'New asset', editar: 'Edit asset', tipos: <String, String>{'property': 'Property', 'vehicle': 'Vehicle', 'equipment': 'Equipment', 'other': 'Other'}, valor: 'Estimated value', adquirido: 'Acquired', enArriendo: 'Rented out', registrar: 'Record income or expense', registros: <String, String>{'income': 'Rent or income', 'maintenance': 'Maintenance', 'tax': 'Tax', 'insurance': 'Insurance', 'fee': 'HOA fees', 'other': 'Other'}, ingresos12: 'Income, 12 months', egresos12: 'Expenses, 12 months', rentabilidad: 'Net annual yield', vacio: 'No assets recorded.'), cuaderno: TextosCapitalCuaderno(titulo: 'The Notebook', sub: 'Loans and installment sales: to whom, how much, when they pay you.', clientes: 'Clients', nuevoCliente: 'New client', editarCliente: 'Edit client', telefono: 'Phone', nuevoAcuerdo: 'New loan or sale', tipos: <String, String>{'loan': 'Loan', 'sale': 'Installment sale'}, queFue: 'What it was', valor: 'Amount', interes: 'Total interest (%)', cuotas: 'Number of installments', cadaDias: 'Every how many days', primeraCuota: 'Start date', aCobrar: 'To collect', abonar: 'Record payment', abonos: 'Payments', calendario: 'Installment schedule', cuota: (int n) => 'Installment ${n}', vencidas: (int n) => (n == 1 ? '1 installment overdue' : '${n} installments overdue'), alDia: 'Up to date', saldado: 'Settled', reciboPdf: 'PDF receipt', reciboDialogo: 'Save the receipt', reciboImagen: 'Copy receipt as image', imagenCopiada: 'Image copied. Paste it in the client chat.', imagenFallo: 'The image could not be copied on this computer. Use the PDF.', reciboTexto: 'Copy receipt as text', vencida: 'Overdue', archivados: 'Show archived', reciboNombre: (String cliente) => 'Receipt ${cliente}.pdf', reciboGuardado: 'Receipt saved.', totalPorCobrar: 'Total to collect', vacio: 'Write down who you lend to or sell to in installments and stop keeping track from memory.', sinAcuerdos: 'This client has no loans or sales.', elige: 'Choose a client to see their accounts.', imagen: <String, String>{'de': 'From', 'para': 'To', 'generado': 'Made with NB Capital'}), grupos: TextosCapitalGrupos(titulo: 'Shared expenses', sub: 'Trips, outings and shared homes: who paid what and who owes whom.', nuevo: 'New group', tipos: <String, String>{'trip': 'Trip', 'outing': 'Outing', 'home': 'Shared home'}, integrantes: 'Members', integrantesAyuda: 'One per line. You are already included.', agregarIntegrante: 'Add member', yo: 'You', gasto: 'New expense', pago: 'Paid by', reparto: 'How it is split', iguales: 'Equally', exactos: 'Exact amounts', entre: 'Between', faltan: (String monto) => '${monto} left to split', sobran: (String monto) => 'Over by ${monto}', pagado: 'Paid', leToca: 'Share', saldo: 'Balance', paraSaldar: 'To settle up', transferencia: (String de, String para) => '${de} pays ${para}', teTocaRecibir: (String de) => '${de} pays you', teTocaPagar: (String para) => 'You pay ${para}', enPaz: 'Everyone is settled up.', cerrar: 'Close group', reabrir: 'Reopen', cerrado: 'Closed', gastos: 'Expenses', vacio: 'Create a group for your next trip or outing.'), suscripciones: TextosCapitalSuscripciones(titulo: 'Subscriptions & groceries', sub: 'The radar for what charges itself and the grocery comparison.', pestanas: <String, String>{'radar': 'Subscription radar', 'mercado': 'Grocery comparison'}, nueva: 'New subscription', editar: 'Edit subscription', ciclos: <String, String>{'weekly': 'Weekly', 'monthly': 'Monthly', 'quarterly': 'Quarterly', 'semiannual': 'Every six months', 'yearly': 'Yearly'}, proximoCobro: 'Next charge', finPrueba: 'Free trial ends', avisar: 'Notify days before', alAno: 'Per year', totalAnual: 'You spend per year on subscriptions', cobrar: 'Record the charge', cancelar: 'Mark as cancelled', reactivar: 'Reactivate', cancelada: 'Cancelled', prueba: 'Free trial', detectadas: 'Possible subscriptions', detectadasSub: 'Charges that repeat in your transactions and are not on the radar yet.', veces: (int n) => '${n} charges', agregar: 'Add to radar', vacio: 'No subscriptions. Add them so no charge takes you by surprise.'), mercado: TextosCapitalMercado(buscar: 'Search product', nuevoPrecio: 'Record price', producto: 'Product', marca: 'Brand', unidad: 'Unit', unidades: <String, String>{'g': 'Grams', 'ml': 'Milliliters', 'unit': 'Units'}, unidadCorta: <String, String>{'g': 'g', 'ml': 'ml', 'unit': 'u'}, tienda: 'Store', cantidad: 'Quantity in the package', codigo: 'Barcode', mejor: 'Cheapest per unit', porUnidad: (String precio, String unidad) => '${precio} per ${unidad}', porCien: (String precio, String unidad) => '${precio} per 100 ${unidad}', variacion: (String pct) => 'Change since the first price: ${pct}', historial: 'Price history', vacio: 'Record prices when you shop and compare per unit across stores.'), laboratorio: TextosCapitalLaboratorio(plazoResultado: 'Term', titulo: 'Financial lab', sub: 'Calculators to decide with numbers.', pestanas: <String, String>{'amortizacion': 'Amortization', 'compuesto': 'Compound interest', 'abono': 'Extra principal', 'cdt': 'Term deposit', 'divisas': 'Currency converter'}, capital: 'Principal', plazo: 'Term (months)', extraMensual: 'Extra monthly payment', cuota: 'Payment', saldoPorAno: 'Left to pay each year', totalIntereses: 'Total interest', mes: 'Month', interes: 'Interest', abonoCapital: 'Principal', saldo: 'Balance', inicial: 'Initial amount', aporte: 'Monthly contribution', anos: 'Years', final_: 'Final value', aportado: 'Contributed', rendimiento: 'Return', saldoActual: 'Current balance', mesesRestantes: 'Months left', abono: 'One-off payment', reducirPlazo: 'If you shorten the term', reducirCuota: 'If you lower the payment', mesesMenos: (int antes, int despues) => 'From ${antes} to ${_pl(despues, 'month', 'months')}', ahorro: (String monto) => 'You save ${monto} in interest', cuotaNueva: (String monto) => 'New payment: ${monto}', dias: 'Term (days)', rendimientoBruto: 'Gross return', de: 'From', a: 'To', resultado: 'Result', sinTasa: 'There is no rate between these currencies. Enter it or update it online.', tasas: 'Exchange rates', tasa: (String moneda, String base) => '1 ${moneda} in ${base}', fijar: 'Save rate', origen: <String, String>{'manual': 'Manual', 'online': 'Online'}), wrapped: TextosCapitalWrapped(titulo: 'Your year in money', sub: 'Your summary, available all year round.', ano: 'Year', ganaste: 'You earned', gastaste: 'You spent', ahorraste: (String pct) => 'You saved ${pct} of what you earned', movimientos: (int n) => '${_pl(n, 'transaction', 'transactions')} recorded', topCategorias: 'Where you spent the most', topComercios: 'Your usual places', vecesComercio: (int n) => (n == 1 ? 'once' : '${n} times'), mesMasCaro: 'Your most expensive month', mesMasAhorrador: 'Your best saving month', metas: (int n) => (n == 1 ? 'You achieved 1 goal' : 'You achieved ${n} goals'), deudas: (int n) => (n == 1 ? 'You paid off 1 debt' : 'You paid off ${n} debts'), intereses: 'You paid in interest', suscripciones: 'Your subscriptions cost per year', diaFavorito: 'The day you spend the most', diasSemana: <String>['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'], vacio: 'No transactions that year.'));

final TextosCapital textosPt = TextosCapital(monedas: <String, String>{'COP': 'Peso colombiano', 'USD': 'Dólar americano', 'EUR': 'Euro', 'MXN': 'Peso mexicano', 'BRL': 'Real brasileiro', 'ARS': 'Peso argentino', 'CLP': 'Peso chileno', 'PEN': 'Sol peruano', 'UYU': 'Peso uruguaio', 'GTQ': 'Quetzal', 'CRC': 'Colón costarriquenho', 'DOP': 'Peso dominicano'}, comun: TextosCapitalComun(nuevo: 'Novo', monto: 'Valor', moneda: 'Moeda', fecha: 'Data', nombre: 'Nome', notas: 'Notas', nota: 'Nota', descripcion: 'Descrição', cuenta: 'Conta', categoria: 'Categoria', bolsillo: 'Envelope', ninguno: 'Nenhum', ninguna: 'Nenhuma', sinCategoria: 'Sem categoria', tasaEa: 'Taxa efetiva anual (%)', dia: 'Dia', meses: (int n) => (n == 1 ? '1 mês' : '${n} meses'), dias: (int n) => (n == 1 ? '1 dia' : '${n} dias'), enDias: (int n) => (n == 0 ? 'hoje' : n == 1 ? 'amanhã' : 'em ${n} dias'), haceDias: (int n) => (n == 1 ? 'há 1 dia' : 'há ${n} dias'), total: 'Total', saldo: 'Saldo', pagado: 'Pago', pendiente: 'Pendente', guardar: 'Salvar', crear: 'Criar', editar: 'Editar', eliminar: 'Excluir', archivar: 'Arquivar', desarchivar: 'Recuperar', compartir: 'Copiar para compartilhar', copiado: 'Copiado. Já pode colar em uma mensagem.', acciones: 'Ações', verTodo: 'Ver tudo', calcular: 'Calcular', actualizar: 'Atualizar', enLinea: 'Atualizar on-line', actualizadas: (int n) => (n == 1 ? '1 atualizada.' : '${n} atualizadas.'), sinTasa: (String monedas) => 'Sem taxa de câmbio para ${monedas}: não entram no total.', faltaTasa: 'Falta a taxa de câmbio para saber quanto você já tem.', obligatorio: 'Obrigatório', ea: 'a.a.', subir: 'Subir', bajar: 'Descer'), perfil: TextosCapitalPerfil(pestanas: <String, String>{'dinero': 'Seu dinheiro', 'categorias': 'Categorias'}, paisMoneda: 'País e moeda', monedaAyuda: 'A moeda principal soma o patrimônio e o painel. Contas em outras moedas são convertidas com as taxas do laboratório.', colchon: 'Meses de gastos na reserva de emergência', colchonAyuda: 'A meta do envelope de emergência: seus gastos de um mês vezes este número.', discretos: 'Avisos discretos', discretosAyuda: 'As notificações não mostram valores nem nomes, só que há algo pendente.', categoriasSub: 'As categorias organizam suas movimentações. As de fábrica podem ser renomeadas, mas não excluídas.', nuevaCategoria: 'Nova categoria', editarCategoria: 'Editar categoria', icono: 'Ícone', tiposCategoria: <String, String>{'expense': 'Gastos', 'income': 'Receitas'}, archivadas: 'Arquivadas'), ajustes: TextosCapitalAjustes(horaResumen: 'Horário do resumo de vencimentos', diasAntes: 'Avisar com quantos dias de antecedência', queAvisar: 'Do que avisar', temas: <String, String>{'suscripciones': 'Cobranças de assinaturas', 'pruebasGratis': 'Fim de testes grátis', 'tarjetas': 'Fechamento e pagamento de cartões', 'deudas': 'Parcelas de dívidas', 'cuaderno': 'Parcelas a receber no Caderno', 'cdts': 'Vencimento de CDB'}, servicios: <String, String>{'cotizaciones': 'Preços de ações e ETF', 'cripto': 'Preços de criptomoedas', 'tasasDeCambio': 'Taxas de câmbio'}, posponer: 'Silenciar avisos por 1 hora', serviciosAyuda: 'Só se consultam preços públicos quando você pede, sem enviar seus valores nem credenciais de nenhuma corretora.'), bienvenida: TextosCapitalBienvenida(pasoDe: (int paso, int total) => 'Passo ${paso} de ${total}', sobreTi: 'Sobre você', sobreTiSub: 'Seu nome, sua moeda e seu país. Tudo fica neste computador.', nombre: 'Seu nome', moneda: 'Moeda principal', pais: 'País', nomina: 'Quando você recebe', nominaSub: 'Os dias do mês em que você recebe. Com eles o salário é distribuído e os compromissos até o próximo pagamento são calculados.', diasDePago: 'Dias de pagamento', agregarDia: 'Adicionar dia', quitarDia: (int d) => 'Remover o dia ${d}', cuentas: 'Suas contas', cuentasSub: 'Com quanto você começa em cada uma. Pode adicionar mais depois, inclusive cartões de crédito.', agregarCuenta: 'Adicionar conta', quitarCuenta: 'Remover esta conta', efectivo: 'Dinheiro', cuentaBancaria: 'Conta bancária', empezar: 'Começar', empezarSub: 'Três passos curtos: você, quando recebe e suas contas.', telefono: 'Trazer do celular', telefonoSub: 'Suas contas e transações do NB Capital Mobile, pela sua própria rede.', copia: 'Restaurar um backup', copiaSub: 'Tudo o que você salvou em outro computador, exatamente como estava.', atras: 'Voltar', siguiente: 'Avançar', crear: 'Começar a usar o NB Capital'), paises: <String, String>{'CO': 'Colômbia', 'MX': 'México', 'AR': 'Argentina', 'CL': 'Chile', 'PE': 'Peru', 'EC': 'Equador', 'UY': 'Uruguai', 'BR': 'Brasil', 'ES': 'Espanha', 'US': 'Estados Unidos', 'GT': 'Guatemala', 'CR': 'Costa Rica', 'DO': 'República Dominicana', 'PA': 'Panamá', 'VE': 'Venezuela', 'BO': 'Bolívia', 'PY': 'Paraguai', 'ZZ': 'Outro'}, panel: TextosCapitalPanel(saludoManana: 'Bom dia', saludoTarde: 'Boa tarde', saludoNoche: 'Boa noite', sub: 'Seu dinheiro num relance.', patrimonio: 'Patrimônio líquido', activos: 'O que você tem', pasivos: 'O que você deve', flujoMes: 'Este mês', ingresos: 'Receitas', gastos: 'Gastos', ahorro: 'Poupança', porAsignar: 'A distribuir nos envelopes', asignar: 'Distribuir', colchon: 'Reserva de emergência', colchonMeses: (String m) => '${m} ${m == '1' ? 'mês' : 'meses'} de gastos', colchonMeta: (int m) => 'Meta: ${_pl(m, 'mês', 'meses')}', otrasCategorias: (int n, String m) => '${n == 1 ? 'Outra categoria' : 'Outras ${n} categorias'}: ${m}', porCategoria: 'Para onde vai o dinheiro este mês', sinGastos: 'Ainda não há gastos este mês.', tendencia: 'Últimos meses', vencimientos: 'O que vem por aí', sinVencimientos: 'Nada vence nas próximas duas semanas.', hallazgos: 'Descobertas', sinHallazgos: 'Nada estranho nas suas movimentações recentes.', verMovimientos: 'Ver essas transações', revisarCargos: 'Revisar as duas cobranças', fuga: (String comercio, int veces) => 'Vazamento invisível: ${comercio}, ${veces} vezes em três meses', fugaAnual: (String monto) => 'No ano seriam ${monto}', duplicado: (String comercio) => 'Possível cobrança duplicada em ${comercio}', duplicadoDetalle: (String monto, String fecha) => 'Duas cobranças de ${monto} perto de ${fecha}', inflacion: (String categoria) => 'Sua inflação pessoal em ${categoria}', inflacionDetalle: (String pct) => 'Você gasta ${pct} a mais que há um ano no mesmo período', primerMovimiento: 'Registre sua primeira movimentação', primerMovimientoSub: 'Ou importe o extrato do seu banco: o NB Capital o lê neste computador e não o envia a lugar nenhum.', inflacionTitulo: 'Sua inflação pessoal', inflacionSub: 'O que você gasta por categoria nos últimos 3 meses frente aos mesmos meses do ano passado.', agenda: 'Próximos 45 dias', verAgenda: 'Ver os próximos 45 dias', tasaAhorro: 'Taxa de poupança', ahorrado: 'poupado', composicion: 'O que você tem frente ao que deve', atajos: 'Atalhos', simular: 'Simular um crédito'), vencimientos: <String, String>{'suscripcion': 'Cobrança de assinatura', 'pruebaGratis': 'Termina o teste grátis', 'corteTarjeta': 'Fechamento do cartão', 'pagoTarjeta': 'Pagamento do cartão', 'cuotaDeuda': 'Parcela de dívida', 'cobroCuaderno': 'Parcela a receber', 'vencimientoCdt': 'Vence o CDB'}, movimientos: TextosCapitalMovimientos(titulo: 'Movimentações', sub: 'Tudo o que entra e sai, de todas as suas contas.', nuevo: 'Nova movimentação', editar: 'Editar movimentação', tipo: 'Tipo', desde: 'De', hasta: 'Até', importar: 'Importar extrato', factura: 'Ler nota fiscal eletrônica', buscar: 'Buscar por descrição ou estabelecimento', todas: 'Todas', todos: 'Todos', todasCategorias: 'Todas', tipos: <String, String>{'income': 'Receita', 'expense': 'Gasto', 'transfer': 'Transferência', 'adjustment': 'Ajuste'}, comercio: 'Estabelecimento', hacia: 'Para a conta', cuotas: 'Parcelas', pendienteCheck: 'Ainda não aparece no banco', otraMoneda: (String moneda) => 'Aqui aparecem só as suas contas em ${moneda}. Para trocar de moeda, registre um ajuste em cada conta: o que sai de uma e o que chega à outra.', sinDestino: (String moneda) => 'Você não tem outra conta em ${moneda} para transferir.', elegirDestino: 'Escolha a conta que recebe o dinheiro.', masCategorias: 'Mais categorias', menosCategorias: 'Menos categorias', masDetalles: 'Mais detalhes', vacio: 'Não há movimentações com estes filtros.', vacioTodo: 'Ainda não há movimentações.', vacioTodoTexto: 'Registre a primeira ou importe o extrato do seu banco: ele é lido neste dispositivo.', seleccionados: (int n) => (n == 1 ? '1 selecionada' : '${n} selecionadas'), recategorizar: 'Mudar categoria', borrarSeleccion: 'Excluir selecionadas', borrarMensaje: (int n) => n == 1 ? 'Esta movimentação será excluída.' : '${n} movimentações serão excluídas.', origen: <String, String>{'manual': 'Manual', 'import': 'Extrato', 'receipt': 'Recibo', 'qr_dian': 'Nota eletrônica', 'voice': 'Voz', 'hub': 'NB Hub'}, mas: 'Carregar mais', porCategoria: 'Por categoria neste período', deTotal: (int n, int total) => '${n} de ${total}'), importar: TextosCapitalImportar(claveTitulo: 'Este extrato pede uma senha', claveTexto: 'Muitos bancos usam o número do seu documento. Ela só serve para abrir o arquivo agora e não é salva.', clave: 'Senha do arquivo', claveMal: 'Essa senha não abre este arquivo.', abrir: 'Abrir extrato', invertirTodo: 'Inverter todos os sinais', sinMovimientos: 'Nenhuma transação foi encontrada nesse arquivo. Tente o CSV ou OFX que seu banco oferece.', titulo: 'Importar extrato', sub: 'CSV, OFX ou PDF do seu banco. É lido neste computador; o arquivo não sai dele.', cuenta: 'Conta do extrato', elegir: 'Escolher arquivo', dialogo: 'Escolher o extrato do banco', vista: (int n, String archivo) => '${_pl(n, 'movimentação', 'movimentações')} em ${archivo}', ignoradas: (int n) => n == 1 ? '1 linha não pôde ser lida.' : '${n} linhas não puderam ser lidas.', anotada: (String d) => 'Você já tem: ${d}', yaEstaba: 'Já importada', invertir: 'Inverter sinal', todas: 'Marcar todas', ninguna: 'Desmarcar todas', confirmar: (int n) => n == 0 ? 'Nada para importar' : n == 1 ? 'Importar 1 movimentação' : 'Importar ${n} movimentações', hecho: (int n) => n == 1 ? '1 movimentação importada.' : '${n} movimentações importadas.', descartar: 'Descartar'), factura: TextosCapitalFactura(titulo: 'Nota fiscal eletrônica', sub: 'Escolha a foto do QR code da nota, o cupom em PDF ou texto, ou cole o texto. É lido aqui, sem conexão.', foto: 'Escolher foto do QR', dialogo: 'Escolher a foto do QR code', texto: 'Texto do QR ou do cupom', leer: 'Ler texto', noLeida: 'Nenhuma nota foi encontrada nesse código.', numero: 'Número', emisor: 'CNPJ/NIT do emissor', iva: 'Imposto', usar: 'Registrar como gasto', ticket: 'Escolher cupom (PDF ou texto)', dialogoTicket: 'Escolher o cupom da compra', comercio: 'Estabelecimento'), cuentas: TextosCapitalCuentas(titulo: 'Contas e produtos', sub: 'Contas, cartões de crédito e CDB.', pestanas: <String, String>{'cuentas': 'Contas', 'tarjetas': 'Cartões de crédito', 'cdts': 'CDB'}, nueva: 'Nova conta', editar: 'Editar conta', tipos: <String, String>{'cash': 'Dinheiro', 'bank': 'Conta bancária', 'savings': 'Poupança', 'credit_card': 'Cartão de crédito', 'digital_wallet': 'Carteira digital', 'investment': 'Investimento', 'loan': 'Empréstimo'}, entidad: 'Instituição', saldoInicial: 'Saldo inicial', cupo: 'Limite', diaCorte: 'Dia de fechamento', diaPago: 'Dia de vencimento', cuotaManejo: 'Anuidade mensal', ultimosCuatro: 'Últimos quatro dígitos', enPatrimonio: 'Conta no patrimônio líquido', archivadas: 'Mostrar arquivadas', vacio: 'Ainda não há contas.', borrarMensaje: 'Só é possível excluir uma conta sem movimentações. Se tiver, arquive-a.'), tarjetas: TextosCapitalTarjetas(vacio: 'Adicione uma conta do tipo cartão de crédito para ver as previsões.', deuda: 'Fatura', uso: 'Uso do limite', proximoCorte: 'Próximo fechamento', proximoPago: 'Vencimento', diaOptimo: 'Melhor dia de compra', diaOptimoSub: 'O que você comprar nesse dia tem o maior prazo até o pagamento.', graciaHoy: (int n) => 'Se comprar hoje, paga em ${_pl(n, 'dia', 'dias')}', manejoAnual: 'Anuidade por ano', simulador: 'Parcelado ou à vista', simuladorSub: 'Quanto custa de verdade parcelar uma compra.', compra: 'Valor da compra', numeroCuotas: 'Número de parcelas', cuotaMensual: 'Parcela mensal', totalPagado: 'Total pago', intereses: 'Juros', avance: 'Saques em dinheiro', avanceSub: 'Um saque no crédito cobra juros desde o primeiro dia e costuma ter uma tarifa por saque.', montoAvance: 'Valor do saque', comision: 'Tarifa por saque', sobrecosto: (String pct) => 'Você paga ${pct} a mais do que recebe.'), cdts: TextosCapitalCdts(nuevo: 'Novo CDB', vacio: 'Nenhum CDB registrado.', entidad: 'Instituição', capital: 'Capital', plazo: 'Prazo (dias)', retencion: 'Imposto retido (%)', apertura: 'Aplicação', vence: 'Vence', renovacion: 'Renovação automática', bruto: 'Rendimento bruto', retenido: 'Imposto', neto: 'Rendimento líquido', cerrar: 'Marcar como resgatado', reabrir: 'Reabrir', cerrado: 'Resgatado'), bolsillos: TextosCapitalBolsillos(titulo: 'Envelopes', sub: 'Cada real com uma função. O que entra é distribuído; o que sai, sai de um envelope.', nuevo: 'Novo envelope', editar: 'Editar envelope', tipos: <String, String>{'spending': 'Gasto do mês', 'savings': 'Poupança', 'emergency': 'Emergências', 'goal': 'Meta'}, metaMensual: 'Valor mensal', acumula: 'O que sobra passa para o mês seguinte', disponible: 'Disponível', gastadoMes: 'Gasto este mês', promedio: 'Média de 3 meses', porAsignar: 'A distribuir', porAsignarSub: 'Dinheiro das suas contas que ainda não está em nenhum envelope.', mover: 'Mover dinheiro', desde: 'De', hacia: 'Para', sinAsignar: 'Sem envelope', reparto: 'Distribuir salário', repartoSub: 'Digite o que recebeu: é distribuído com suas regras em um clique.', recibido: 'Valor recebido', vistaPrevia: 'Ficaria assim', repartir: 'Distribuir agora', reglas: 'Regras de distribuição', reglasSub: 'Primeiro os valores fixos, depois as porcentagens e, por último, o que sobrar.', modos: <String, String>{'fixed': 'Valor fixo', 'percent': 'Porcentagem', 'remainder': 'O que sobrar'}, valor: 'Valor', agregarRegla: 'Adicionar regra', sugerencias: 'Sugestões de redistribuição', sugerencia: (String nombre, String actual, String sugerida) => '${nombre}: você reserva ${actual} e gasta em média ${sugerida}.', aplicar: 'Aplicar', vacio: 'Crie seu primeiro envelope: mercado, transporte, poupança…'), metas: TextosCapitalMetas(titulo: 'Metas e desejos', sub: 'Seu quadro de sonhos e o semáforo do que você quer comprar.', pestanas: <String, String>{'tablero': 'Quadro de metas', 'deseos': 'Semáforo de desejos'}, nueva: 'Nova meta', editar: 'Editar meta', titulo_: 'O que você quer conquistar', historia: 'Por que isso importa', objetivo: 'Quanto você precisa', ahorrado: 'Guardado', fechaLimite: 'Para quando', ritmo: 'Aportes', ritmos: <String, String>{'weekly': 'Semanais', 'monthly': 'Mensais'}, aporte: (String monto, String ritmo) => 'Aporte ${monto} ${ritmo}', ritmoTexto: <String, String>{'weekly': 'por semana', 'monthly': 'por mês'}, imagen: 'Pôr imagem', dialogoImagen: 'Escolher a imagem da meta', lograda: 'Conquistada', marcarLograda: 'Marcar como conquistada', hitos: 'Marcos', nuevoHito: 'Novo marco', vacio: 'Seu quadro está vazio. Coloque aqui o que você sonha: uma viagem, uma casa, sua liberdade.', mover: 'Arraste as metas para organizar seu quadro.', moverConTeclado: 'Mova com as setas'), deseos: TextosCapitalDeseos(nuevo: 'Novo desejo', editar: 'Editar desejo', titulo: 'O que você quer comprar', precio: 'Preço', prioridad: 'Prioridade', nivel: 'Precisa ou quer', niveles: <String, String>{'need': 'Eu preciso', 'want': 'Eu quero'}, paraCuando: 'Para quando', luces: <String, String>{'verde': 'Pode comprar sem mexer nos seus compromissos', 'amarillo': 'Pode, mas ajustando', 'rojo': 'Ainda não', 'sinTasa': 'Falta a taxa de câmbio para comparar com o seu dinheiro'}, mesesPara: (int n) => (n <= 1 ? 'Você teria no próximo mês' : 'Você teria em ${n} meses'), comprado: 'Comprei', descartado: 'Não quero mais', vacio: 'Anote o que quer comprar e o semáforo dirá se é um bom momento.', explicacion: 'O semáforo olha seu dinheiro livre depois dos compromissos até o próximo pagamento e sua reserva de emergência.'), deudas: TextosCapitalDeudas(titulo: 'Dívidas', sub: 'O que você deve, quanto custa e o caminho mais curto para sair.', nueva: 'Nova dívida', editar: 'Editar dívida', tipos: <String, String>{'credit_card': 'Cartão de crédito', 'loan': 'Crédito pessoal', 'personal': 'Empréstimo particular', 'mortgage': 'Financiamento imobiliário', 'vehicle': 'Financiamento de veículo', 'student': 'Crédito estudantil'}, acreedor: 'Credor', capitalInicial: 'Valor original', saldoActual: 'Saldo atual', cuotaMinima: 'Parcela mínima', plazo: 'Prazo (meses)', inicio: 'Início', abonar: 'Registrar pagamento', extra: 'Do pagamento, amortização extra', desdeCuenta: 'Pago com', avance: (String pct) => '${pct} pago', interesesPagados: 'Juros pagos', vacio: 'Nenhuma dívida registrada. Se tiver, anote para ver como sair mais rápido.', estrategia: 'Descompressor de dívidas', estrategiaSub: 'Quanto você pode destinar por mês e em que ordem pagar.', presupuesto: 'Orçamento mensal para dívidas', bolaDeNieve: 'Bola de neve', bolaDeNieveSub: 'Primeiro a menor: vitórias rápidas.', avalancha: 'Avalanche', avalanchaSub: 'Primeiro a mais cara: menos juros.', libreEn: (String meses) => 'Livre de dívidas em ${meses}', interesesTotales: 'Juros totais', noAlcanza: 'Esse orçamento não cobre os juros: as dívidas cresceriam.', orden: 'Ordem de pagamento', liquidadaEn: (int mes) => 'Quitada no mês ${mes}', comparar: (int meses, String monto) => 'A avalanche termina ${meses == 0 ? 'ao mesmo tempo' : '${_pl(meses, 'mês', 'meses')} antes'} e economiza ${monto} em relação à bola de neve.', impacto: 'Impacto de uma amortização extra', extraMensual: 'Amortização extra por mês', ahorras: (int meses, String monto) => 'Você termina ${_pl(meses, 'mês', 'meses')} antes e economiza ${monto} em juros.', cerrada: 'Quitada', ultimoPago: (String fecha) => 'Último pagamento: ${fecha}', deshacer: 'Desfazer o último pagamento', deshacerMensaje: 'O saldo da dívida volta a como estava antes desse pagamento e a despesa criada na sua conta é excluída.'), inversiones: TextosCapitalInversiones(titulo: 'Investimentos e bens', sub: 'Sua carteira, seus imóveis e quanto rendem.', pestanas: <String, String>{'portafolio': 'Carteira', 'activos': 'Bens e aluguéis'}, nueva: 'Novo investimento', editar: 'Editar investimento', simbolo: 'Código', tipos: <String, String>{'stock': 'Ação', 'etf': 'ETF', 'crypto': 'Cripto', 'fund': 'Fundo', 'other': 'Outro'}, cotizacionEnLinea: 'Atualizar o preço on-line', cotizacionEnLineaSub: 'Só o código vai para a fonte pública de preços. Nunca credenciais.', operar: 'Registrar operação', lados: <String, String>{'buy': 'Compra', 'sell': 'Venda', 'dividend': 'Dividendo', 'fee': 'Taxa'}, cantidad: 'Quantidade', precio: 'Preço', comision: 'Taxa', precioManual: 'Definir preço atual', posicion: 'Posição', costoPromedio: 'Preço médio', costoTotal: 'Custo total', valorActual: 'Valor atual', noRealizada: 'Ganho não realizado', realizada: 'Ganho realizado', dividendos: 'Dividendos', peso: 'Peso na carteira', precioDel: (String fecha) => 'Preço de ${fecha}', sinPrecio: 'Sem preço atual', operaciones: 'Operações', vacio: 'Registre suas ações, ETF ou cripto para ver preço médio e ganhos.', ningunaEnLinea: 'Nenhum preço foi atualizado: só são consultados os investimentos com a atualização on-line ativada.', actualizarPrecios: 'Atualizar preços on-line'), activos: TextosCapitalActivos(nuevo: 'Novo bem', editar: 'Editar bem', tipos: <String, String>{'property': 'Imóvel', 'vehicle': 'Veículo', 'equipment': 'Equipamento', 'other': 'Outro'}, valor: 'Valor estimado', adquirido: 'Adquirido', enArriendo: 'Alugado', registrar: 'Registrar receita ou despesa', registros: <String, String>{'income': 'Aluguel ou receita', 'maintenance': 'Manutenção', 'tax': 'Imposto', 'insurance': 'Seguro', 'fee': 'Condomínio', 'other': 'Outro'}, ingresos12: 'Receitas em 12 meses', egresos12: 'Despesas em 12 meses', rentabilidad: 'Rentabilidade líquida anual', vacio: 'Nenhum bem registrado.'), cuaderno: TextosCapitalCuaderno(titulo: 'O Caderno', sub: 'Empréstimos e vendas parceladas: para quem, quanto, quando pagam você.', clientes: 'Clientes', nuevoCliente: 'Novo cliente', editarCliente: 'Editar cliente', telefono: 'Telefone', nuevoAcuerdo: 'Novo empréstimo ou venda', tipos: <String, String>{'loan': 'Empréstimo', 'sale': 'Venda parcelada'}, queFue: 'O que foi', valor: 'Valor', interes: 'Juros totais (%)', cuotas: 'Número de parcelas', cadaDias: 'A cada quantos dias', primeraCuota: 'Data de início', aCobrar: 'A receber', abonar: 'Registrar pagamento', abonos: 'Pagamentos', calendario: 'Calendário de parcelas', cuota: (int n) => 'Parcela ${n}', vencidas: (int n) => (n == 1 ? '1 parcela vencida' : '${n} parcelas vencidas'), alDia: 'Em dia', saldado: 'Quitado', reciboPdf: 'Recibo em PDF', reciboDialogo: 'Salvar o recibo', reciboImagen: 'Copiar recibo como imagem', imagenCopiada: 'Imagem copiada. Cole no chat do cliente.', imagenFallo: 'Não foi possível copiar a imagem neste computador. Use o PDF.', reciboTexto: 'Copiar recibo como texto', vencida: 'Vencida', archivados: 'Ver arquivados', reciboNombre: (String cliente) => 'Recibo ${cliente}.pdf', reciboGuardado: 'Recibo salvo.', totalPorCobrar: 'Total a receber', vacio: 'Anote para quem você empresta ou vende parcelado e pare de guardar as contas de cabeça.', sinAcuerdos: 'Este cliente não tem empréstimos nem vendas.', elige: 'Escolha um cliente para ver as contas dele.', imagen: <String, String>{'de': 'De', 'para': 'Para', 'generado': 'Gerado com o NB Capital'}), grupos: TextosCapitalGrupos(titulo: 'Gastos compartilhados', sub: 'Viagens, saídas e convivência: quem pagou o quê e quem deve a quem.', nuevo: 'Novo grupo', tipos: <String, String>{'trip': 'Viagem', 'outing': 'Saída', 'home': 'Convivência'}, integrantes: 'Participantes', integrantesAyuda: 'Um por linha. Você já está incluído.', agregarIntegrante: 'Adicionar participante', yo: 'Você', gasto: 'Novo gasto', pago: 'Pagou', reparto: 'Como se divide', iguales: 'Em partes iguais', exactos: 'Valores exatos', entre: 'Entre', faltan: (String monto) => 'Faltam ${monto} para dividir', sobran: (String monto) => 'Sobram ${monto}', pagado: 'Pagou', leToca: 'Parte', saldo: 'Saldo', paraSaldar: 'Para acertar as contas', transferencia: (String de, String para) => '${de} paga a ${para}', teTocaRecibir: (String de) => '${de} te paga', teTocaPagar: (String para) => 'Você paga a ${para}', enPaz: 'Todos estão quites.', cerrar: 'Fechar grupo', reabrir: 'Reabrir', cerrado: 'Fechado', gastos: 'Gastos', vacio: 'Crie um grupo para sua próxima viagem ou saída.'), suscripciones: TextosCapitalSuscripciones(titulo: 'Assinaturas e mercado', sub: 'O radar do que é cobrado sozinho e o comparador do supermercado.', pestanas: <String, String>{'radar': 'Radar de assinaturas', 'mercado': 'Comparador do mercado'}, nueva: 'Nova assinatura', editar: 'Editar assinatura', ciclos: <String, String>{'weekly': 'Semanal', 'monthly': 'Mensal', 'quarterly': 'Trimestral', 'semiannual': 'Semestral', 'yearly': 'Anual'}, proximoCobro: 'Próxima cobrança', finPrueba: 'Fim do teste grátis', avisar: 'Avisar dias antes', alAno: 'Por ano', totalAnual: 'Você gasta por ano em assinaturas', cobrar: 'Registrar a cobrança', cancelar: 'Marcar como cancelada', reactivar: 'Reativar', cancelada: 'Cancelada', prueba: 'Teste grátis', detectadas: 'Possíveis assinaturas', detectadasSub: 'Cobranças que se repetem nas suas movimentações e ainda não estão no radar.', veces: (int n) => '${n} cobranças', agregar: 'Adicionar ao radar', vacio: 'Sem assinaturas. Anote-as para que nenhuma cobrança te surpreenda.'), mercado: TextosCapitalMercado(buscar: 'Buscar produto', nuevoPrecio: 'Anotar preço', producto: 'Produto', marca: 'Marca', unidad: 'Unidade', unidades: <String, String>{'g': 'Gramas', 'ml': 'Mililitros', 'unit': 'Unidades'}, unidadCorta: <String, String>{'g': 'g', 'ml': 'ml', 'unit': 'un'}, tienda: 'Loja', cantidad: 'Quantidade na embalagem', codigo: 'Código de barras', mejor: 'Mais barato por unidade', porUnidad: (String precio, String unidad) => '${precio} por ${unidad}', porCien: (String precio, String unidad) => '${precio} por 100 ${unidad}', variacion: (String pct) => 'Variação desde o primeiro preço: ${pct}', historial: 'Histórico de preços', vacio: 'Anote preços quando comprar e compare por unidade entre lojas.'), laboratorio: TextosCapitalLaboratorio(plazoResultado: 'Prazo', titulo: 'Laboratório financeiro', sub: 'Calculadoras para decidir com números.', pestanas: <String, String>{'amortizacion': 'Amortização', 'compuesto': 'Juros compostos', 'abono': 'Amortização extra', 'cdt': 'CDB', 'divisas': 'Conversor de moedas'}, capital: 'Capital', plazo: 'Prazo (meses)', extraMensual: 'Amortização extra mensal', cuota: 'Parcela', saldoPorAno: 'Quanto falta pagar a cada ano', totalIntereses: 'Total de juros', mes: 'Mês', interes: 'Juros', abonoCapital: 'Amortização', saldo: 'Saldo', inicial: 'Valor inicial', aporte: 'Aporte mensal', anos: 'Anos', final_: 'Valor final', aportado: 'Aportado', rendimiento: 'Rendimento', saldoActual: 'Saldo atual', mesesRestantes: 'Meses restantes', abono: 'Amortização única', reducirPlazo: 'Se reduzir o prazo', reducirCuota: 'Se reduzir a parcela', mesesMenos: (int antes, int despues) => 'De ${antes} para ${_pl(despues, 'mês', 'meses')}', ahorro: (String monto) => 'Você economiza ${monto} em juros', cuotaNueva: (String monto) => 'Nova parcela: ${monto}', dias: 'Prazo (dias)', rendimientoBruto: 'Rendimento bruto', de: 'De', a: 'Para', resultado: 'Resultado', sinTasa: 'Não há taxa entre estas moedas. Digite-a ou atualize on-line.', tasas: 'Taxas de câmbio', tasa: (String moneda, String base) => '1 ${moneda} em ${base}', fijar: 'Salvar taxa', origen: <String, String>{'manual': 'Manual', 'online': 'On-line'}), wrapped: TextosCapitalWrapped(titulo: 'Seu ano em dinheiro', sub: 'Seu resumo, disponível o ano todo.', ano: 'Ano', ganaste: 'Você ganhou', gastaste: 'Você gastou', ahorraste: (String pct) => 'Você guardou ${pct} do que ganhou', movimientos: (int n) => _pl(n, 'movimentação registrada', 'movimentações registradas'), topCategorias: 'Onde você mais gastou', topComercios: 'Seus lugares de sempre', vecesComercio: (int n) => (n == 1 ? '1 vez' : '${n} vezes'), mesMasCaro: 'Seu mês mais caro', mesMasAhorrador: 'Seu mês mais econômico', metas: (int n) => (n == 1 ? 'Você conquistou 1 meta' : 'Você conquistou ${n} metas'), deudas: (int n) => (n == 1 ? 'Você quitou 1 dívida' : 'Você quitou ${n} dívidas'), intereses: 'Você pagou em juros', suscripciones: 'Suas assinaturas custam por ano', diaFavorito: 'O dia em que você mais gasta', diasSemana: <String>['domingo', 'segunda-feira', 'terça-feira', 'quarta-feira', 'quinta-feira', 'sexta-feira', 'sábado'], vacio: 'Não há movimentações nesse ano.'));

final TextosExperiencias experienciasEs = TextosExperiencias(metas: TextosExperienciasMetas(ilustracion: 'Ilustración', ilustracionAyuda: 'Se va pintando a medida que ahorras.', foto: 'Tu propia foto', ninguna: 'Sin ilustración', escenas: <String, String>{'travel': 'Viaje', 'home': 'Casa', 'car': 'Carro', 'study': 'Estudio', 'tech': 'Tecnología', 'family': 'Familia', 'rainy': 'Para imprevistos', 'business': 'Negocio'}), ano: TextosExperienciasAno(ver: 'Ver como historia', cerrar: 'Cerrar la historia', anterior: 'Anterior', siguiente: 'Siguiente', pausar: 'Pausar', seguir: 'Seguir', conMontos: 'Mostrar montos', copiar: 'Copiar imagen', copiada: 'Imagen copiada: pégala donde quieras', copiarFallo: 'No se pudo copiar la imagen', lamina: (int n, int total) => '${n} de ${total}', inicio: 'Mi año en dinero', anotaste: (int n) => '${_pl(n, 'movimiento anotado', 'movimientos anotados')}', masPeso: 'En lo que más se fue', deLoQueSalio: (String pct) => '${pct} de lo que salió', lugar: 'El lugar de siempre', veces: (int n) => _pl(n, 'vez', 'veces'), guardaste: 'Guardado de lo que entró', sinGuardar: 'Un año de gastos grandes', sinGuardarDetalle: 'También cuenta haberlo anotado.', mesTranquilo: 'El mes que más se guardó', dia: (String d) => 'El día de gastar: ${d}', logros: 'Lo que se logró', metas: (int n) => _pl(n, 'meta cumplida', 'metas cumplidas'), deudas: (int n) => _pl(n, 'deuda pagada', 'deudas pagadas'), fin: 'Así fue el año', guardado: 'Guardado', entro: 'Entró', salio: 'Salió'), mostrador: TextosExperienciasMostrador(titulo: 'El Mostrador', sub: 'Vende en dos toques, fía con orden y sabe qué te deja cada cosa.', pestanas: <String, String>{'vender': 'Vender', 'articulos': 'Artículos', 'ventas': 'Ventas', 'caja': 'Caja'}, aviso: 'Es una ayuda para tu día a día. No es facturación electrónica ni contabilidad legal.', negocio: 'Tu negocio', negocioNombre: 'Nombre del negocio', negocioContacto: 'Teléfono o dirección para el recibo', logo: 'Logo', foto: 'Foto', elegirImagen: 'Elegir imagen', quitarImagen: 'Quitar imagen', imagenFallo: 'Esa imagen no se pudo leer. Prueba con otra.', cuentaVentas: 'A qué cuenta entra lo que vendes', sinCuenta: 'A ninguna', guardado: 'Guardado', vacio: 'Pon lo primero que vendes', vacioDetalle: 'Con nombre y precio basta. Lo demás se añade cuando quieras.', nuevo: 'Nuevo artículo', editar: 'Editar artículo', buscar: 'Buscar un artículo', nadaEncontrado: 'Nada con ese nombre', nombre: 'Nombre', precio: 'Precio', costo: 'Lo que te cuesta', costoAyuda: 'Con el costo se sabe cuánto te deja. Es opcional.', contar: 'Contar cuántos quedan', hay: 'Cuántos hay ahora', avisar: 'Avisar cuando queden', quedan: (int n) => (n == 1 ? 'Queda 1' : 'Quedan ${n}'), agotado: 'Agotado', porAcabarse: 'Por acabarse', deja: (String monto) => 'Deja ${monto}', entrada: 'Entró mercancía', entradaCantidad: 'Cuántos entraron', entradaAyuda: 'Si se dañó o se perdió algo, escribe el número con un menos delante.', entradaCosto: 'Costo de cada uno', archivar: 'Quitar del mostrador', desarchivar: 'Volver a poner', archivados: 'Ver los que quitaste', suelto: 'Algo suelto', sueltoNombre: 'Qué es', agregar: 'Agregar', ticket: 'La venta', ticketVacio: 'Toca un artículo para empezar', uno: (String nombre) => 'Uno más de ${nombre}', menos: (String nombre) => 'Uno menos de ${nombre}', descuento: 'Descuento', total: 'Total', vaciar: 'Vaciar', comoPaga: 'Cómo paga', metodos: <String, String>{'cash': 'Efectivo', 'transfer': 'Transferencia', 'card': 'Tarjeta', 'credit': 'Fiado'}, recibido: 'Con cuánto paga', vueltas: (String monto) => 'Devuelve ${monto}', falta: (String monto) => 'Faltan ${monto}', quien: 'Quién se lo lleva', elegirQuien: 'Elegir persona', otraPersona: 'Persona nueva', cuotas: 'En cuántos pagos', cadaDias: 'Cada cuántos días', fiadoAyuda: 'Queda anotado en El Cuaderno, con sus pagos y su recibo.', cobrar: (String monto) => 'Cobrar ${monto}', fiar: (String monto) => 'Fiar ${monto}', vendido: 'Vendido', fiado: 'Anotado en El Cuaderno', otraVenta: 'Otra venta', recibo: 'Recibo', copiarImagen: 'Copiar como imagen', copiarTexto: 'Copiar como texto', copiado: 'Copiado: pégalo en el chat', copiarFallo: 'No se pudo copiar', reciboPara: (String nombre) => 'Para ${nombre}', reciboPie: 'Este recibo no es una factura electrónica.', gracias: 'Gracias por tu compra', periodo: 'Periodo', periodos: <String, String>{'hoy': 'Hoy', 'semana': '7 días', 'mes': 'Este mes'}, sinVentas: 'Sin ventas en este periodo', cuantas: (int n) => _pl(n, 'venta', 'ventas'), vendiste: 'Vendiste', ganaste: 'Te quedó', sinCosto: (int n) => 'Sin contar ${_pl(n, 'unidad', 'unidades')} que no ${n == 1 ? 'tiene' : 'tienen'} costo anotado.', loQueDeja: 'Lo que deja cada cosa', unidades: (int n) => _pl(n, 'unidad', 'unidades'), costoSinAnotar: 'Sin costo', anular: 'Anular', anulada: 'Anulada', anularPregunta: '¿Anular esta venta?', anularDetalle: 'Vuelve la mercancía y se quita el ingreso o lo fiado. Si ya te abonaron, borra primero los abonos en El Cuaderno.', cajaDe: 'Día', base: 'Con cuánto empezaste', debeHaber: 'Debe haber en la caja', contado: 'Cuánto hay al contar', cuadra: 'La caja cuadra', sobra: (String monto) => 'Sobran ${monto}', faltan: (String monto) => 'Faltan ${monto}', nota: 'Nota', cerrarCaja: 'Cerrar la caja', corregirCaja: 'Guardar el cambio', cajaCerrada: 'Caja cerrada'), rio: TextosExperienciasRio(titulo: 'El río del dinero', sub: 'Lo que entra corre por la pantalla y se reparte. El ancho es el monto.', ano: 'Año', todoElAno: 'Todo el año', mes: 'Mes que miras', reproducir: 'Ver el año mes a mes', pausar: 'Pausar', entraron: (String cuando, String monto) => 'En ${cuando} entraron ${monto}', seFue: (String rama, String pct) => 'Lo que más pesó fue ${rama}: el ${pct} de lo que salió.', quedo: (String monto) => 'Te quedaron ${monto}.', tomaste: (String monto) => 'Salió más de lo que entró: ${monto} vinieron de lo que tenías.', fuentes: 'De dónde viene', ramas: 'A dónde va', deudas: 'Deudas', sinCategoria: 'Sin categoría', resto: 'Lo demás', queda: 'Te quedó', ahorros: 'De lo que tenías', entrar: (String rama) => 'Entrar en ${rama}', cerrarRama: 'Volver al río', lugares: 'En qué se fue', deDonde: 'De dónde vino', veces: (int n) => _pl(n, 'vez', 'veces'), verMovimientos: 'Ver los movimientos', vacio: 'Aún no hay movimientos este año', vacioDetalle: 'En cuanto anotes lo que entra y lo que sale, el río empieza a correr.', mesVacio: 'Ese mes no entró ni salió nada.', tabla: 'El río, en cifras'), cierre: TextosExperienciasCierre(titulo: 'El cierre del mes', sub: 'Tres minutos para dejar el mes en orden. Puedes parar cuando quieras.', mes: 'Mes', pasos: 'Pasos', paso: (int n, int total) => 'Paso ${n} de ${total}', nombres: <String, String>{'summary': 'Cómo te fue', 'categories': 'Sin categoría', 'duplicates': 'Cobros repetidos', 'subscriptions': 'Suscripciones', 'pockets': 'Bolsillos', 'next': 'El mes que viene'}, listo: 'Listo', nadaPendiente: 'Nada pendiente aquí', anterior: 'Anterior', siguiente: 'Siguiente', masTarde: 'Seguir más tarde', cerrar: 'Cerrar el mes', reabrir: 'Volver a abrirlo', cerradoTitulo: (String mes) => '${mes}, cerrado', cerradoDetalle: 'Si anotas algo más de ese mes, sigue contando. Cerrarlo no bloquea nada.', vacio: 'Este mes aún no tiene movimientos', vacioDetalle: 'Vuelve cuando hayas anotado algo.', entraron: 'Entraron', salieron: 'Salieron', quedaron: 'Te quedaron', faltaron: 'Salieron de lo que tenías', masQueAntes: (String monto) => 'Gastaste ${monto} más que el mes anterior.', menosQueAntes: (String monto) => 'Gastaste ${monto} menos que el mes anterior.', igualQueAntes: 'Gastaste lo mismo que el mes anterior.', verRio: 'Ver a dónde se fue', sinCategoriaDetalle: 'Dile qué es cada uno. Los del mismo lugar van juntos.', juntos: (int n) => '${n} movimientos', sinNombre: 'Sin descripción', sugerida: (String nombre) => 'Es ${nombre}', otraCategoria: 'Elegir categoría', repetidosDetalle: 'Dos cargos iguales, en el mismo lugar y casi el mismo día.', estaBien: 'Son dos compras', quitarUno: 'Quitar el repetido', quitarPregunta: '¿Quitar el movimiento repetido?', quitarDetalle: (String nombre, String monto, String fecha) => 'Se borra ${nombre} por ${monto} del ${fecha}. El otro se queda.', suscripcionesDetalle: 'Este mes cobraron algo distinto de lo que tenías anotado.', subio: (String antes, String ahora) => 'Subió de ${antes} a ${ahora}', bajo: (String antes, String ahora) => 'Bajó de ${antes} a ${ahora}', actualizar: 'Anotar el precio nuevo', soloEstaVez: 'Fue solo esta vez', parecenSuscripcion: 'Esto parece una suscripción', cadaMes: (String monto) => '${monto} cada mes', seguirla: 'Llevarla en Suscripciones', bolsillosDetalle: 'Cuánto querías gastar en cada uno y cuánto fue.', deMeta: (String gastado, String meta) => '${gastado} de ${meta}', sinMeta: (String gastado) => '${gastado}, sin tope', quedan: (String monto) => 'Quedan ${monto} en el bolsillo', enRojo: (String monto) => 'Le faltan ${monto}', cubrir: 'Cubrir con lo que está libre', sinBolsillos: 'No usas bolsillos', sinBolsillosDetalle: 'Sirven para apartar el dinero de cada cosa antes de gastarlo.', irBolsillos: 'Ver los bolsillos', loQueViene: (String mes) => 'Lo que ya tiene fecha en ${mes}', sinFecha: 'Todavía no hay cobros ni pagos con fecha.', esperas: (String monto) => 'En un mes normal ganas ${monto}.', comprometido: (String monto) => 'Ya hay ${monto} comprometidos.', libre: (String monto) => 'Tienes ${monto} sin asignar', repartir: 'Repartirlo entre los bolsillos', repartoAsi: 'Quedaría así', sinReglas: 'Para repartir de un toque, pon tus reglas en Bolsillos.', repartido: 'Repartido', verFuturo: 'Ver los próximos 60 días'), futuro: TextosExperienciasFuturo(titulo: 'Tu futuro', sub: 'Tu historia sigue hacia adelante. Suelta una decisión y mira qué cambia.', vista: 'Cuánto tiempo ver', vistas: <String, String>{'cerca': '60 días', 'm12': '1 año', 'm36': '3 años', 'm60': '5 años', 'm120': '10 años'}, hoy: 'Hoy', cargando: 'Leyendo tu historia…', sinHistoria: 'Aún no hay un mes completo de movimientos', sinHistoriaDetalle: 'Escribe lo que ganas y lo que gastas en un mes normal y la línea empieza ya. Cuando haya historia, se llenará sola.', pocaHistoria: 'Con un solo mes completo, esto es muy aproximado. Mejora con cada mes que registres.', escribirSupuestos: 'Escribir los supuestos', resumen: (String mes, String monto) => 'En ${mes} tendrías alrededor de ${monto}', entre: (String bajo, String alto) => 'Lo más probable, entre ${bajo} y ${alto}.', diferenciaMas: (String monto) => '${monto} más que si nada cambia', diferenciaMenos: (String monto) => '${monto} menos que si nada cambia', diferenciaIgual: 'Lo mismo que si nada cambia', faltaria: (String mes, String monto) => 'En ${mes} te faltaría dinero: llegarías a ${monto}.', masJusto: (String mes, String monto) => 'El mes más justo sería ${mes}, con ${monto}.', estimacion: 'Es una cuenta con tus propios datos, en dinero de hoy. No es una promesa ni un consejo.', grafica: 'La línea de tu dinero, de tu historia al futuro', mirar: 'Mes que miras', leyenda: <String, String>{'pasado': 'Tu historia', 'elegido': 'Este futuro', 'otro': 'El otro futuro', 'igual': 'Si nada cambia', 'franja': 'Lo más probable'}, globo: <String, String>{'aMano': 'A mano', 'rango': 'Entre', 'deuda': 'Deudas', 'entra': 'Entra', 'sale': 'Sale'}, sinDinero: 'Por debajo de cero', plan: 'Futuro', planes: <String, String>{'1': 'Futuro A', '2': 'Futuro B'}, comparar: 'Comparar los dos', copiarAlOtro: 'Copiar al otro futuro', soltar: 'Suelta una decisión sobre la línea', soltarAyuda: 'Arrástrala al mes que quieras, o tócala para ponerla dentro de seis meses.', soltarAqui: (String mes) => 'Soltar en ${mes}', lleno: 'Este futuro ya tiene doce decisiones. Quita una para añadir otra.', plantillas: <String, String>{'car': 'Comprar carro', 'home': 'Comprar casa', 'job': 'Cambiar de trabajo', 'pause': 'Quedarme sin ingreso', 'child': 'Tener un hijo', 'study': 'Estudiar', 'trip': 'Un viaje', 'cut': 'Gastar menos', 'prepay': 'Abonar a una deuda', 'buy': 'Otra compra', 'other': 'Otro gasto'}, decisiones: 'Decisiones', sinDecisiones: 'Todavía no has cambiado nada', sinDecisionesDetalle: 'La línea sigue como van tus últimos meses.', ejemplo: 'Son cifras de ejemplo, sacadas de lo que ganas. Cámbialas por las tuyas.', activa: 'Tenerla en cuenta', quitar: 'Quitar', quitada: 'Decisión quitada', deshacer: 'Deshacer', volver: 'Volver a las decisiones', nombre: 'Nombre (opcional)', empieza: 'Empieza', antes: 'Un mes antes', despues: 'Un mes después', dentroDe: (int n) => n < 12 ? 'dentro de ${_pl(n, 'mes', 'meses')}' : n % 12 == 0 ? 'dentro de ${_pl(n ~/ 12, 'año', 'años')}' : 'dentro de ${_pl(n ~/ 12, 'año', 'años')} y ${_pl(n % 12, 'mes', 'meses')}', marcador: (String nombre) => '${nombre}: mover en el tiempo', precio: 'Precio', inicial: 'Cuota inicial', deContado: 'De contado', tasa: 'Tasa efectiva anual (%)', plazo: 'Plazo (meses)', cuota: (String monto, int meses) => 'Cuota de ${monto} durante ${_pl(meses, 'mes', 'meses')}', mantener: 'Lo que cuesta mantenerlo al mes', ingresoNuevo: 'Lo que ganarías al mes', duracion: 'Cuántos meses', paraSiempre: 'Cuántos meses (0, para siempre)', parte: 'Qué parte seguirías recibiendo (%)', unico: 'Una sola vez', alMes: 'Cada mes', recorte: 'Cuánto menos al mes', deuda: 'Qué deuda', sinDeudas: 'No tienes deudas abiertas a las que abonar.', abonoUnico: 'Un abono de una vez', abonoMensual: 'Un poco más cada mes', resumenDecision: TextosExperienciasFuturoResumenDecision(compra: (String precio) => precio, trabajo: (String monto) => '${monto} al mes', pausa: (int meses, String parte) => '${_pl(meses, 'mes', 'meses')}, recibiendo ${parte}', mensual: (String monto) => '${monto} al mes', unico: (String monto) => '${monto} una vez', menos: (String monto) => '${monto} menos al mes'), supuestos: 'Supuestos', supuestosSub: 'Cambia lo que no se parezca a tu vida.', supuestosDe: (int n) => n == 1 ? 'Salen de tu último mes completo.' : 'Salen de tus últimos ${n} meses completos.', supuestosResumen: (String entra, String sale) => 'Entran ${entra} y salen ${sale} al mes', ingreso: 'Lo que ganas al mes', gasto: 'Lo que gastas al mes, sin cuotas de deudas', variacion: 'Cuánto varía un mes de otro', rendimiento: 'Lo que rinde tu dinero al año (%)', tuHistoria: (String monto) => 'Tu historia dice ${monto}', volverHistoria: 'Usar mi historia', enDineroDeHoy: 'Todo va en dinero de hoy: sin inflación ni aumentos de sueldo.', cuotasAparte: (String monto) => 'Las cuotas de tus deudas (${monto} al mes) van aparte y se acaban cuando se pagan.', hitos: 'Lo que pasa en el camino', hito: TextosExperienciasFuturoHito(deudaPagada: (String nombre) => 'Terminas de pagar ${nombre}', sinDeudas: 'Te quedas sin deudas', faltaDinero: 'Se te acaba el dinero', seRecupera: 'Vuelves a tener dinero'), noBajan: (String nombre) => 'La cuota de ${nombre} no alcanza a cubrir los intereses: a este paso no se termina de pagar.', intereses: (String monto) => 'Intereses que pagarías en este tiempo: ${monto}', monedasSinTasa: (String lista) => 'Lo que tienes en ${lista} no está sumado: falta su tasa de cambio.', tabla: 'La línea, mes a mes', cerca: TextosExperienciasFuturoCerca(corto: (String dia, String monto) => 'El ${dia} te quedarías corto por ${monto}', porque: (String lista) => 'Pesan ${lista}.', alcanza: 'Te alcanza para los próximos 60 días', masJusto: (String dia, String monto) => 'El día más justo es el ${dia}, con ${monto}.', ingreso: 'Tu ingreso', diario: (String monto) => 'Cuenta ${monto} al día en gastos corrientes, como en tus últimos meses.', eventos: 'Lo que entra y lo que sale', sinEventos: 'No hay cobros ni pagos con fecha en estos días.', grafica: 'Tu dinero disponible, día a día', diaQueMiras: 'Día que miras', quedan: (String monto) => 'Quedan ${monto}')));

final TextosExperiencias experienciasEn = TextosExperiencias(metas: TextosExperienciasMetas(ilustracion: 'Illustration', ilustracionAyuda: 'It fills with color as you save.', foto: 'Your own photo', ninguna: 'No illustration', escenas: <String, String>{'travel': 'Trip', 'home': 'Home', 'car': 'Car', 'study': 'Studies', 'tech': 'Tech', 'family': 'Family', 'rainy': 'Rainy day', 'business': 'Business'}), ano: TextosExperienciasAno(ver: 'Watch as a story', cerrar: 'Close the story', anterior: 'Previous', siguiente: 'Next', pausar: 'Pause', seguir: 'Continue', conMontos: 'Show amounts', copiar: 'Copy image', copiada: 'Image copied: paste it anywhere', copiarFallo: 'Could not copy the image', lamina: (int n, int total) => '${n} of ${total}', inicio: 'My year in money', anotaste: (int n) => '${_pl(n, 'entry written down', 'entries written down')}', masPeso: 'Where most of it went', deLoQueSalio: (String pct) => '${pct} of what went out', lugar: 'The usual place', veces: (int n) => _pl(n, 'time', 'times'), guardaste: 'Saved from what came in', sinGuardar: 'A year of big expenses', sinGuardarDetalle: 'Writing it down counts too.', mesTranquilo: 'The best month for saving', dia: (String d) => 'Spending day: ${d}', logros: 'What got done', metas: (int n) => _pl(n, 'goal reached', 'goals reached'), deudas: (int n) => _pl(n, 'debt paid off', 'debts paid off'), fin: 'That was the year', guardado: 'Saved', entro: 'In', salio: 'Out'), mostrador: TextosExperienciasMostrador(titulo: 'The Counter', sub: 'Sell in two taps, keep tabs in order and know what each thing earns you.', pestanas: <String, String>{'vender': 'Sell', 'articulos': 'Items', 'ventas': 'Sales', 'caja': 'Till'}, aviso: 'A hand with your day to day. It is not electronic invoicing or legal accounting.', negocio: 'Your business', negocioNombre: 'Business name', negocioContacto: 'Phone or address for the receipt', logo: 'Logo', foto: 'Photo', elegirImagen: 'Choose image', quitarImagen: 'Remove image', imagenFallo: 'That image could not be read. Try another one.', cuentaVentas: 'Which account your sales go to', sinCuenta: 'None', guardado: 'Saved', vacio: 'Add the first thing you sell', vacioDetalle: 'A name and a price are enough. Add the rest whenever you like.', nuevo: 'New item', editar: 'Edit item', buscar: 'Search for an item', nadaEncontrado: 'Nothing with that name', nombre: 'Name', precio: 'Price', costo: 'What it costs you', costoAyuda: 'With the cost you can see what it earns you. It is optional.', contar: 'Count how many are left', hay: 'How many there are now', avisar: 'Warn me when there are', quedan: (int n) => '${n} left', agotado: 'Sold out', porAcabarse: 'Running low', deja: (String monto) => 'Earns ${monto}', entrada: 'Stock came in', entradaCantidad: 'How many came in', entradaAyuda: 'If something broke or got lost, type the number with a minus in front.', entradaCosto: 'Cost of each one', archivar: 'Take off the counter', desarchivar: 'Put it back', archivados: 'Show the ones you took off', suelto: 'Something else', sueltoNombre: 'What is it', agregar: 'Add', ticket: 'The sale', ticketVacio: 'Tap an item to start', uno: (String nombre) => 'One more ${nombre}', menos: (String nombre) => 'One less ${nombre}', descuento: 'Discount', total: 'Total', vaciar: 'Clear', comoPaga: 'How they pay', metodos: <String, String>{'cash': 'Cash', 'transfer': 'Transfer', 'card': 'Card', 'credit': 'On credit'}, recibido: 'How much they hand you', vueltas: (String monto) => 'Give back ${monto}', falta: (String monto) => '${monto} short', quien: 'Who is taking it', elegirQuien: 'Choose a person', otraPersona: 'New person', cuotas: 'In how many payments', cadaDias: 'Every how many days', fiadoAyuda: 'It is written down in The Notebook, with its payments and receipt.', cobrar: (String monto) => 'Charge ${monto}', fiar: (String monto) => 'Put ${monto} on credit', vendido: 'Sold', fiado: 'Written down in The Notebook', otraVenta: 'Another sale', recibo: 'Receipt', copiarImagen: 'Copy as image', copiarTexto: 'Copy as text', copiado: 'Copied: paste it in the chat', copiarFallo: 'Could not copy', reciboPara: (String nombre) => 'For ${nombre}', reciboPie: 'This receipt is not an electronic invoice.', gracias: 'Thank you for your purchase', periodo: 'Period', periodos: <String, String>{'hoy': 'Today', 'semana': '7 days', 'mes': 'This month'}, sinVentas: 'No sales in this period', cuantas: (int n) => _pl(n, 'sale', 'sales'), vendiste: 'You sold', ganaste: 'You kept', sinCosto: (int n) => 'Not counting ${_pl(n, 'unit', 'units')} with no cost written down.', loQueDeja: 'What each thing earns', unidades: (int n) => _pl(n, 'unit', 'units'), costoSinAnotar: 'No cost', anular: 'Void', anulada: 'Voided', anularPregunta: 'Void this sale?', anularDetalle: 'The stock comes back and the income or credit is removed. If you already got payments, delete them first in The Notebook.', cajaDe: 'Day', base: 'What you started with', debeHaber: 'There should be in the till', contado: 'What you counted', cuadra: 'The till matches', sobra: (String monto) => '${monto} over', faltan: (String monto) => '${monto} short', nota: 'Note', cerrarCaja: 'Close the till', corregirCaja: 'Save the change', cajaCerrada: 'Till closed'), rio: TextosExperienciasRio(titulo: 'The money river', sub: 'What comes in runs across the screen and splits. The width is the amount.', ano: 'Year', todoElAno: 'The whole year', mes: 'Month you are looking at', reproducir: 'Watch the year month by month', pausar: 'Pause', entraron: (String cuando, String monto) => '${monto} came in during ${cuando}', seFue: (String rama, String pct) => 'What weighed most was ${rama}: ${pct} of what went out.', quedo: (String monto) => 'You kept ${monto}.', tomaste: (String monto) => 'More went out than came in: ${monto} came from what you already had.', fuentes: 'Where it comes from', ramas: 'Where it goes', deudas: 'Debts', sinCategoria: 'No category', resto: 'Everything else', queda: 'You kept', ahorros: 'From what you had', entrar: (String rama) => 'Open ${rama}', cerrarRama: 'Back to the river', lugares: 'Where it went', deDonde: 'Where it came from', veces: (int n) => _pl(n, 'time', 'times'), verMovimientos: 'See the transactions', vacio: 'No transactions this year yet', vacioDetalle: 'As soon as you record what comes in and goes out, the river starts to flow.', mesVacio: 'Nothing came in or went out that month.', tabla: 'The river, in figures'), cierre: TextosExperienciasCierre(titulo: 'Month close', sub: 'Three minutes to leave the month in order. Stop whenever you like.', mes: 'Month', pasos: 'Steps', paso: (int n, int total) => 'Step ${n} of ${total}', nombres: <String, String>{'summary': 'How it went', 'categories': 'No category', 'duplicates': 'Repeated charges', 'subscriptions': 'Subscriptions', 'pockets': 'Envelopes', 'next': 'Next month'}, listo: 'Done', nadaPendiente: 'Nothing pending here', anterior: 'Back', siguiente: 'Next', masTarde: 'Continue later', cerrar: 'Close the month', reabrir: 'Open it again', cerradoTitulo: (String mes) => '${mes}, closed', cerradoDetalle: 'If you record something else from that month, it still counts. Closing locks nothing.', vacio: 'This month has no transactions yet', vacioDetalle: 'Come back once you have recorded something.', entraron: 'Came in', salieron: 'Went out', quedaron: 'You kept', faltaron: 'Came from what you had', masQueAntes: (String monto) => 'You spent ${monto} more than the month before.', menosQueAntes: (String monto) => 'You spent ${monto} less than the month before.', igualQueAntes: 'You spent the same as the month before.', verRio: 'See where it went', sinCategoriaDetalle: 'Say what each one is. Those from the same place go together.', juntos: (int n) => '${n} transactions', sinNombre: 'No description', sugerida: (String nombre) => 'It’s ${nombre}', otraCategoria: 'Choose category', repetidosDetalle: 'Two identical charges, at the same place and almost the same day.', estaBien: 'They are two purchases', quitarUno: 'Remove the repeated one', quitarPregunta: 'Remove the repeated transaction?', quitarDetalle: (String nombre, String monto, String fecha) => '${nombre} for ${monto} on ${fecha} is deleted. The other one stays.', suscripcionesDetalle: 'This month they charged something different from what you had on record.', subio: (String antes, String ahora) => 'Went up from ${antes} to ${ahora}', bajo: (String antes, String ahora) => 'Went down from ${antes} to ${ahora}', actualizar: 'Record the new price', soloEstaVez: 'It was just this time', parecenSuscripcion: 'This looks like a subscription', cadaMes: (String monto) => '${monto} every month', seguirla: 'Track it in Subscriptions', bolsillosDetalle: 'How much you wanted to spend in each one and how much it was.', deMeta: (String gastado, String meta) => '${gastado} of ${meta}', sinMeta: (String gastado) => '${gastado}, no limit', quedan: (String monto) => '${monto} left in the envelope', enRojo: (String monto) => 'It is ${monto} short', cubrir: 'Cover it with what is free', sinBolsillos: 'You don’t use envelopes', sinBolsillosDetalle: 'They set money aside for each thing before you spend it.', irBolsillos: 'See the envelopes', loQueViene: (String mes) => 'Already dated in ${mes}', sinFecha: 'There are no dated charges or payments yet.', esperas: (String monto) => 'In a normal month you earn ${monto}.', comprometido: (String monto) => '${monto} is already committed.', libre: (String monto) => 'You have ${monto} unassigned', repartir: 'Split it among the envelopes', repartoAsi: 'It would look like this', sinReglas: 'To split it with one tap, set your rules in Envelopes.', repartido: 'Split', verFuturo: 'See the next 60 days'), futuro: TextosExperienciasFuturo(titulo: 'Your future', sub: 'Your history keeps going. Drop a decision on it and see what changes.', vista: 'How far to look', vistas: <String, String>{'cerca': '60 days', 'm12': '1 year', 'm36': '3 years', 'm60': '5 years', 'm120': '10 years'}, hoy: 'Today', cargando: 'Reading your history…', sinHistoria: 'There isn’t a full month of transactions yet', sinHistoriaDetalle: 'Enter what you earn and spend in a normal month and the line starts right away. Once there is history, it fills in by itself.', pocaHistoria: 'With a single full month, this is very rough. It improves with every month you record.', escribirSupuestos: 'Enter the assumptions', resumen: (String mes, String monto) => 'In ${mes} you would have about ${monto}', entre: (String bajo, String alto) => 'Most likely between ${bajo} and ${alto}.', diferenciaMas: (String monto) => '${monto} more than if nothing changes', diferenciaMenos: (String monto) => '${monto} less than if nothing changes', diferenciaIgual: 'The same as if nothing changes', faltaria: (String mes, String monto) => 'In ${mes} you would run short: you would reach ${monto}.', masJusto: (String mes, String monto) => 'The tightest month would be ${mes}, with ${monto}.', estimacion: 'This is arithmetic on your own data, in today’s money. It is not a promise or advice.', grafica: 'The line of your money, from your history to the future', mirar: 'Month you are looking at', leyenda: <String, String>{'pasado': 'Your history', 'elegido': 'This future', 'otro': 'The other future', 'igual': 'If nothing changes', 'franja': 'Most likely'}, globo: <String, String>{'aMano': 'On hand', 'rango': 'Between', 'deuda': 'Debts', 'entra': 'In', 'sale': 'Out'}, sinDinero: 'Below zero', plan: 'Future', planes: <String, String>{'1': 'Future A', '2': 'Future B'}, comparar: 'Compare both', copiarAlOtro: 'Copy to the other future', soltar: 'Drop a decision on the line', soltarAyuda: 'Drag it to the month you want, or tap it to place it six months from now.', soltarAqui: (String mes) => 'Drop in ${mes}', lleno: 'This future already has twelve decisions. Remove one to add another.', plantillas: <String, String>{'car': 'Buy a car', 'home': 'Buy a home', 'job': 'Change jobs', 'pause': 'Lose my income', 'child': 'Have a child', 'study': 'Study', 'trip': 'A trip', 'cut': 'Spend less', 'prepay': 'Pay down a debt', 'buy': 'Another purchase', 'other': 'Another expense'}, decisiones: 'Decisions', sinDecisiones: 'You haven’t changed anything yet', sinDecisionesDetalle: 'The line follows your recent months.', ejemplo: 'These are sample figures based on what you earn. Replace them with yours.', activa: 'Take it into account', quitar: 'Remove', quitada: 'Decision removed', deshacer: 'Undo', volver: 'Back to the decisions', nombre: 'Name (optional)', empieza: 'Starts', antes: 'One month earlier', despues: 'One month later', dentroDe: (int n) => n < 12 ? 'in ${_pl(n, 'month', 'months')}' : n % 12 == 0 ? 'in ${_pl(n ~/ 12, 'year', 'years')}' : 'in ${_pl(n ~/ 12, 'year', 'years')} and ${_pl(n % 12, 'month', 'months')}', marcador: (String nombre) => '${nombre}: move in time', precio: 'Price', inicial: 'Down payment', deContado: 'Paid in full', tasa: 'Effective annual rate (%)', plazo: 'Term (months)', cuota: (String monto, int meses) => '${monto} a month for ${_pl(meses, 'month', 'months')}', mantener: 'Monthly running cost', ingresoNuevo: 'What you would earn a month', duracion: 'How many months', paraSiempre: 'How many months (0 for good)', parte: 'Share you would still receive (%)', unico: 'One time', alMes: 'Every month', recorte: 'How much less a month', deuda: 'Which debt', sinDeudas: 'You have no open debts to pay down.', abonoUnico: 'A one-time payment', abonoMensual: 'A bit more every month', resumenDecision: TextosExperienciasFuturoResumenDecision(compra: (String precio) => precio, trabajo: (String monto) => '${monto} a month', pausa: (int meses, String parte) => '${_pl(meses, 'month', 'months')}, receiving ${parte}', mensual: (String monto) => '${monto} a month', unico: (String monto) => '${monto} once', menos: (String monto) => '${monto} less a month'), supuestos: 'Assumptions', supuestosSub: 'Change whatever doesn’t match your life.', supuestosDe: (int n) => n == 1 ? 'Taken from your last full month.' : 'Taken from your last ${n} full months.', supuestosResumen: (String entra, String sale) => '${entra} in and ${sale} out a month', ingreso: 'What you earn a month', gasto: 'What you spend a month, without debt payments', variacion: 'How much one month differs from another', rendimiento: 'What your money yields a year (%)', tuHistoria: (String monto) => 'Your history says ${monto}', volverHistoria: 'Use my history', enDineroDeHoy: 'Everything is in today’s money: no inflation, no raises.', cuotasAparte: (String monto) => 'Your debt payments (${monto} a month) are counted separately and stop once each debt is paid.', hitos: 'What happens along the way', hito: TextosExperienciasFuturoHito(deudaPagada: (String nombre) => 'You finish paying ${nombre}', sinDeudas: 'You become debt-free', faltaDinero: 'You run out of money', seRecupera: 'You have money again'), noBajan: (String nombre) => 'The payment on ${nombre} doesn’t cover its interest: at this pace it never gets paid off.', intereses: (String monto) => 'Interest you would pay in this time: ${monto}', monedasSinTasa: (String lista) => 'What you hold in ${lista} isn’t included: its exchange rate is missing.', tabla: 'The line, month by month', cerca: TextosExperienciasFuturoCerca(corto: (String dia, String monto) => 'On ${dia} you would be short by ${monto}', porque: (String lista) => 'What weighs most: ${lista}.', alcanza: 'You are covered for the next 60 days', masJusto: (String dia, String monto) => 'The tightest day is ${dia}, with ${monto}.', ingreso: 'Your income', diario: (String monto) => 'It counts ${monto} a day in everyday spending, as in your recent months.', eventos: 'What comes in and what goes out', sinEventos: 'There are no dated charges or payments in these days.', grafica: 'Your available money, day by day', diaQueMiras: 'Day you are looking at', quedan: (String monto) => '${monto} left')));

final TextosExperiencias experienciasPt = TextosExperiencias(metas: TextosExperienciasMetas(ilustracion: 'Ilustração', ilustracionAyuda: 'Vai ganhando cor conforme você guarda.', foto: 'Sua própria foto', ninguna: 'Sem ilustração', escenas: <String, String>{'travel': 'Viagem', 'home': 'Casa', 'car': 'Carro', 'study': 'Estudos', 'tech': 'Tecnologia', 'family': 'Família', 'rainy': 'Para imprevistos', 'business': 'Negócio'}), ano: TextosExperienciasAno(ver: 'Ver como história', cerrar: 'Fechar a história', anterior: 'Anterior', siguiente: 'Próximo', pausar: 'Pausar', seguir: 'Continuar', conMontos: 'Mostrar valores', copiar: 'Copiar imagem', copiada: 'Imagem copiada: cole onde quiser', copiarFallo: 'Não foi possível copiar a imagem', lamina: (int n, int total) => '${n} de ${total}', inicio: 'Meu ano em dinheiro', anotaste: (int n) => '${_pl(n, 'lançamento anotado', 'lançamentos anotados')}', masPeso: 'Para onde mais foi', deLoQueSalio: (String pct) => '${pct} do que saiu', lugar: 'O lugar de sempre', veces: (int n) => _pl(n, 'vez', 'vezes'), guardaste: 'Guardado do que entrou', sinGuardar: 'Um ano de gastos grandes', sinGuardarDetalle: 'Ter anotado também conta.', mesTranquilo: 'O mês em que mais se guardou', dia: (String d) => 'O dia de gastar: ${d}', logros: 'O que foi conquistado', metas: (int n) => _pl(n, 'meta alcançada', 'metas alcançadas'), deudas: (int n) => _pl(n, 'dívida quitada', 'dívidas quitadas'), fin: 'Assim foi o ano', guardado: 'Guardado', entro: 'Entrou', salio: 'Saiu'), mostrador: TextosExperienciasMostrador(titulo: 'O Balcão', sub: 'Venda em dois toques, venda fiado com ordem e saiba o que cada coisa rende.', pestanas: <String, String>{'vender': 'Vender', 'articulos': 'Itens', 'ventas': 'Vendas', 'caja': 'Caixa'}, aviso: 'É uma ajuda para o seu dia a dia. Não é nota fiscal eletrônica nem contabilidade legal.', negocio: 'Seu negócio', negocioNombre: 'Nome do negócio', negocioContacto: 'Telefone ou endereço para o recibo', logo: 'Logo', foto: 'Foto', elegirImagen: 'Escolher imagem', quitarImagen: 'Remover imagem', imagenFallo: 'Não foi possível ler essa imagem. Tente outra.', cuentaVentas: 'Em qual conta entra o que você vende', sinCuenta: 'Nenhuma', guardado: 'Salvo', vacio: 'Coloque a primeira coisa que você vende', vacioDetalle: 'Nome e preço bastam. O resto você adiciona quando quiser.', nuevo: 'Novo item', editar: 'Editar item', buscar: 'Buscar um item', nadaEncontrado: 'Nada com esse nome', nombre: 'Nome', precio: 'Preço', costo: 'Quanto custa para você', costoAyuda: 'Com o custo dá para saber quanto rende. É opcional.', contar: 'Contar quantos restam', hay: 'Quantos há agora', avisar: 'Avisar quando restarem', quedan: (int n) => (n == 1 ? 'Resta 1' : 'Restam ${n}'), agotado: 'Esgotado', porAcabarse: 'Acabando', deja: (String monto) => 'Rende ${monto}', entrada: 'Chegou mercadoria', entradaCantidad: 'Quantos chegaram', entradaAyuda: 'Se algo estragou ou se perdeu, escreva o número com um menos na frente.', entradaCosto: 'Custo de cada um', archivar: 'Tirar do balcão', desarchivar: 'Colocar de volta', archivados: 'Ver os que você tirou', suelto: 'Algo avulso', sueltoNombre: 'O que é', agregar: 'Adicionar', ticket: 'A venda', ticketVacio: 'Toque em um item para começar', uno: (String nombre) => 'Mais um de ${nombre}', menos: (String nombre) => 'Menos um de ${nombre}', descuento: 'Desconto', total: 'Total', vaciar: 'Esvaziar', comoPaga: 'Como paga', metodos: <String, String>{'cash': 'Dinheiro', 'transfer': 'Transferência', 'card': 'Cartão', 'credit': 'Fiado'}, recibido: 'Com quanto paga', vueltas: (String monto) => 'Troco: ${monto}', falta: (String monto) => 'Faltam ${monto}', quien: 'Quem está levando', elegirQuien: 'Escolher pessoa', otraPersona: 'Nova pessoa', cuotas: 'Em quantos pagamentos', cadaDias: 'A cada quantos dias', fiadoAyuda: 'Fica anotado em O Caderno, com os pagamentos e o recibo.', cobrar: (String monto) => 'Cobrar ${monto}', fiar: (String monto) => 'Vender fiado ${monto}', vendido: 'Vendido', fiado: 'Anotado em O Caderno', otraVenta: 'Outra venda', recibo: 'Recibo', copiarImagen: 'Copiar como imagem', copiarTexto: 'Copiar como texto', copiado: 'Copiado: cole na conversa', copiarFallo: 'Não foi possível copiar', reciboPara: (String nombre) => 'Para ${nombre}', reciboPie: 'Este recibo não é uma nota fiscal eletrônica.', gracias: 'Obrigado pela compra', periodo: 'Período', periodos: <String, String>{'hoy': 'Hoje', 'semana': '7 dias', 'mes': 'Este mês'}, sinVentas: 'Sem vendas neste período', cuantas: (int n) => _pl(n, 'venda', 'vendas'), vendiste: 'Você vendeu', ganaste: 'Sobrou para você', sinCosto: (int n) => 'Sem contar ${_pl(n, 'unidade', 'unidades')} sem custo anotado.', loQueDeja: 'O que cada coisa rende', unidades: (int n) => _pl(n, 'unidade', 'unidades'), costoSinAnotar: 'Sem custo', anular: 'Anular', anulada: 'Anulada', anularPregunta: 'Anular esta venda?', anularDetalle: 'A mercadoria volta e a receita ou o fiado é removido. Se você já recebeu pagamentos, apague-os primeiro em O Caderno.', cajaDe: 'Dia', base: 'Com quanto você começou', debeHaber: 'Deve haver no caixa', contado: 'Quanto há ao contar', cuadra: 'O caixa bate', sobra: (String monto) => 'Sobram ${monto}', faltan: (String monto) => 'Faltam ${monto}', nota: 'Nota', cerrarCaja: 'Fechar o caixa', corregirCaja: 'Salvar a mudança', cajaCerrada: 'Caixa fechado'), rio: TextosExperienciasRio(titulo: 'O rio do dinheiro', sub: 'O que entra corre pela tela e se divide. A largura é o valor.', ano: 'Ano', todoElAno: 'O ano todo', mes: 'Mês que você vê', reproducir: 'Ver o ano mês a mês', pausar: 'Pausar', entraron: (String cuando, String monto) => 'Em ${cuando} entraram ${monto}', seFue: (String rama, String pct) => 'O que mais pesou foi ${rama}: ${pct} do que saiu.', quedo: (String monto) => 'Sobraram ${monto}.', tomaste: (String monto) => 'Saiu mais do que entrou: ${monto} vieram do que você tinha.', fuentes: 'De onde vem', ramas: 'Para onde vai', deudas: 'Dívidas', sinCategoria: 'Sem categoria', resto: 'O restante', queda: 'Sobrou', ahorros: 'Do que você tinha', entrar: (String rama) => 'Entrar em ${rama}', cerrarRama: 'Voltar ao rio', lugares: 'Em que foi gasto', deDonde: 'De onde veio', veces: (int n) => _pl(n, 'vez', 'vezes'), verMovimientos: 'Ver os movimentos', vacio: 'Ainda não há movimentos neste ano', vacioDetalle: 'Assim que você anotar o que entra e o que sai, o rio começa a correr.', mesVacio: 'Nesse mês não entrou nem saiu nada.', tabla: 'O rio, em números'), cierre: TextosExperienciasCierre(titulo: 'O fechamento do mês', sub: 'Três minutos para deixar o mês em ordem. Pare quando quiser.', mes: 'Mês', pasos: 'Passos', paso: (int n, int total) => 'Passo ${n} de ${total}', nombres: <String, String>{'summary': 'Como foi', 'categories': 'Sem categoria', 'duplicates': 'Cobranças repetidas', 'subscriptions': 'Assinaturas', 'pockets': 'Envelopes', 'next': 'O próximo mês'}, listo: 'Pronto', nadaPendiente: 'Nada pendente aqui', anterior: 'Anterior', siguiente: 'Próximo', masTarde: 'Continuar depois', cerrar: 'Fechar o mês', reabrir: 'Abrir de novo', cerradoTitulo: (String mes) => '${mes}, fechado', cerradoDetalle: 'Se você anotar algo mais desse mês, continua contando. Fechar não bloqueia nada.', vacio: 'Este mês ainda não tem movimentos', vacioDetalle: 'Volte quando tiver anotado algo.', entraron: 'Entraram', salieron: 'Saíram', quedaron: 'Sobraram', faltaron: 'Saíram do que você tinha', masQueAntes: (String monto) => 'Você gastou ${monto} a mais que no mês anterior.', menosQueAntes: (String monto) => 'Você gastou ${monto} a menos que no mês anterior.', igualQueAntes: 'Você gastou o mesmo que no mês anterior.', verRio: 'Ver para onde foi', sinCategoriaDetalle: 'Diga o que é cada um. Os do mesmo lugar vão juntos.', juntos: (int n) => '${n} movimentos', sinNombre: 'Sem descrição', sugerida: (String nombre) => 'É ${nombre}', otraCategoria: 'Escolher categoria', repetidosDetalle: 'Duas cobranças iguais, no mesmo lugar e quase no mesmo dia.', estaBien: 'São duas compras', quitarUno: 'Remover a repetida', quitarPregunta: 'Remover o movimento repetido?', quitarDetalle: (String nombre, String monto, String fecha) => '${nombre} de ${monto} em ${fecha} é apagado. O outro fica.', suscripcionesDetalle: 'Neste mês cobraram algo diferente do que você tinha anotado.', subio: (String antes, String ahora) => 'Subiu de ${antes} para ${ahora}', bajo: (String antes, String ahora) => 'Baixou de ${antes} para ${ahora}', actualizar: 'Anotar o novo preço', soloEstaVez: 'Foi só desta vez', parecenSuscripcion: 'Isto parece uma assinatura', cadaMes: (String monto) => '${monto} todo mês', seguirla: 'Acompanhar em Assinaturas', bolsillosDetalle: 'Quanto você queria gastar em cada um e quanto foi.', deMeta: (String gastado, String meta) => '${gastado} de ${meta}', sinMeta: (String gastado) => '${gastado}, sem limite', quedan: (String monto) => 'Restam ${monto} no envelope', enRojo: (String monto) => 'Faltam ${monto}', cubrir: 'Cobrir com o que está livre', sinBolsillos: 'Você não usa envelopes', sinBolsillosDetalle: 'Servem para separar o dinheiro de cada coisa antes de gastar.', irBolsillos: 'Ver os envelopes', loQueViene: (String mes) => 'O que já tem data em ${mes}', sinFecha: 'Ainda não há cobranças nem pagamentos com data.', esperas: (String monto) => 'Em um mês normal você ganha ${monto}.', comprometido: (String monto) => 'Já há ${monto} comprometidos.', libre: (String monto) => 'Você tem ${monto} sem atribuir', repartir: 'Dividir entre os envelopes', repartoAsi: 'Ficaria assim', sinReglas: 'Para dividir com um toque, defina suas regras em Envelopes.', repartido: 'Dividido', verFuturo: 'Ver os próximos 60 dias'), futuro: TextosExperienciasFuturo(titulo: 'Seu futuro', sub: 'Sua história segue em frente. Solte uma decisão e veja o que muda.', vista: 'Quanto tempo ver', vistas: <String, String>{'cerca': '60 dias', 'm12': '1 ano', 'm36': '3 anos', 'm60': '5 anos', 'm120': '10 anos'}, hoy: 'Hoje', cargando: 'Lendo sua história…', sinHistoria: 'Ainda não há um mês completo de movimentos', sinHistoriaDetalle: 'Escreva o que você ganha e gasta em um mês normal e a linha já começa. Quando houver história, ela se preenche sozinha.', pocaHistoria: 'Com um único mês completo, isto é bem aproximado. Melhora a cada mês registrado.', escribirSupuestos: 'Escrever as premissas', resumen: (String mes, String monto) => 'Em ${mes} você teria cerca de ${monto}', entre: (String bajo, String alto) => 'O mais provável, entre ${bajo} e ${alto}.', diferenciaMas: (String monto) => '${monto} a mais do que se nada mudar', diferenciaMenos: (String monto) => '${monto} a menos do que se nada mudar', diferenciaIgual: 'O mesmo que se nada mudar', faltaria: (String mes, String monto) => 'Em ${mes} faltaria dinheiro: você chegaria a ${monto}.', masJusto: (String mes, String monto) => 'O mês mais apertado seria ${mes}, com ${monto}.', estimacion: 'É uma conta com os seus próprios dados, em dinheiro de hoje. Não é promessa nem conselho.', grafica: 'A linha do seu dinheiro, da sua história ao futuro', mirar: 'Mês que você vê', leyenda: <String, String>{'pasado': 'Sua história', 'elegido': 'Este futuro', 'otro': 'O outro futuro', 'igual': 'Se nada mudar', 'franja': 'O mais provável'}, globo: <String, String>{'aMano': 'Em mãos', 'rango': 'Entre', 'deuda': 'Dívidas', 'entra': 'Entra', 'sale': 'Sai'}, sinDinero: 'Abaixo de zero', plan: 'Futuro', planes: <String, String>{'1': 'Futuro A', '2': 'Futuro B'}, comparar: 'Comparar os dois', copiarAlOtro: 'Copiar para o outro futuro', soltar: 'Solte uma decisão sobre a linha', soltarAyuda: 'Arraste até o mês que quiser, ou toque para colocá-la daqui a seis meses.', soltarAqui: (String mes) => 'Soltar em ${mes}', lleno: 'Este futuro já tem doze decisões. Remova uma para adicionar outra.', plantillas: <String, String>{'car': 'Comprar um carro', 'home': 'Comprar uma casa', 'job': 'Mudar de trabalho', 'pause': 'Ficar sem renda', 'child': 'Ter um filho', 'study': 'Estudar', 'trip': 'Uma viagem', 'cut': 'Gastar menos', 'prepay': 'Amortizar uma dívida', 'buy': 'Outra compra', 'other': 'Outro gasto'}, decisiones: 'Decisões', sinDecisiones: 'Você ainda não mudou nada', sinDecisionesDetalle: 'A linha segue como vão os seus últimos meses.', ejemplo: 'São valores de exemplo, tirados do que você ganha. Troque pelos seus.', activa: 'Levar em conta', quitar: 'Remover', quitada: 'Decisão removida', deshacer: 'Desfazer', volver: 'Voltar às decisões', nombre: 'Nome (opcional)', empieza: 'Começa', antes: 'Um mês antes', despues: 'Um mês depois', dentroDe: (int n) => n < 12 ? 'daqui a ${_pl(n, 'mês', 'meses')}' : n % 12 == 0 ? 'daqui a ${_pl(n ~/ 12, 'ano', 'anos')}' : 'daqui a ${_pl(n ~/ 12, 'ano', 'anos')} e ${_pl(n % 12, 'mês', 'meses')}', marcador: (String nombre) => '${nombre}: mover no tempo', precio: 'Preço', inicial: 'Entrada', deContado: 'À vista', tasa: 'Taxa efetiva anual (%)', plazo: 'Prazo (meses)', cuota: (String monto, int meses) => 'Parcela de ${monto} durante ${_pl(meses, 'mês', 'meses')}', mantener: 'Quanto custa manter por mês', ingresoNuevo: 'Quanto você ganharia por mês', duracion: 'Quantos meses', paraSiempre: 'Quantos meses (0, para sempre)', parte: 'Que parte você continuaria recebendo (%)', unico: 'Uma única vez', alMes: 'Todo mês', recorte: 'Quanto a menos por mês', deuda: 'Qual dívida', sinDeudas: 'Você não tem dívidas abertas para amortizar.', abonoUnico: 'Um pagamento único', abonoMensual: 'Um pouco mais todo mês', resumenDecision: TextosExperienciasFuturoResumenDecision(compra: (String precio) => precio, trabajo: (String monto) => '${monto} por mês', pausa: (int meses, String parte) => '${_pl(meses, 'mês', 'meses')}, recebendo ${parte}', mensual: (String monto) => '${monto} por mês', unico: (String monto) => '${monto} uma vez', menos: (String monto) => '${monto} a menos por mês'), supuestos: 'Premissas', supuestosSub: 'Mude o que não se parecer com a sua vida.', supuestosDe: (int n) => n == 1 ? 'Vêm do seu último mês completo.' : 'Vêm dos seus últimos ${n} meses completos.', supuestosResumen: (String entra, String sale) => 'Entram ${entra} e saem ${sale} por mês', ingreso: 'O que você ganha por mês', gasto: 'O que você gasta por mês, sem parcelas de dívidas', variacion: 'Quanto um mês varia do outro', rendimiento: 'Quanto seu dinheiro rende por ano (%)', tuHistoria: (String monto) => 'Sua história diz ${monto}', volverHistoria: 'Usar minha história', enDineroDeHoy: 'Tudo está em dinheiro de hoje: sem inflação nem aumentos de salário.', cuotasAparte: (String monto) => 'As parcelas das suas dívidas (${monto} por mês) são contadas à parte e acabam quando são quitadas.', hitos: 'O que acontece no caminho', hito: TextosExperienciasFuturoHito(deudaPagada: (String nombre) => 'Você termina de pagar ${nombre}', sinDeudas: 'Você fica sem dívidas', faltaDinero: 'O dinheiro acaba', seRecupera: 'Você volta a ter dinheiro'), noBajan: (String nombre) => 'A parcela de ${nombre} não cobre os juros: nesse ritmo, a dívida não termina.', intereses: (String monto) => 'Juros que você pagaria nesse tempo: ${monto}', monedasSinTasa: (String lista) => 'O que você tem em ${lista} não está somado: falta a taxa de câmbio.', tabla: 'A linha, mês a mês', cerca: TextosExperienciasFuturoCerca(corto: (String dia, String monto) => 'Em ${dia} faltariam ${monto}', porque: (String lista) => 'O que mais pesa: ${lista}.', alcanza: 'O dinheiro dá para os próximos 60 dias', masJusto: (String dia, String monto) => 'O dia mais apertado é ${dia}, com ${monto}.', ingreso: 'Sua renda', diario: (String monto) => 'Conta ${monto} por dia em gastos do dia a dia, como nos seus últimos meses.', eventos: 'O que entra e o que sai', sinEventos: 'Não há cobranças nem pagamentos com data nesses dias.', grafica: 'Seu dinheiro disponível, dia a dia', diaQueMiras: 'Dia que você vê', quedan: (String monto) => 'Restam ${monto}')));
