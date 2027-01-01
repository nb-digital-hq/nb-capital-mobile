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

final TextosCapital textosEs = TextosCapital(monedas: <String, String>{'COP': 'Peso colombiano', 'USD': 'Dólar estadounidense', 'EUR': 'Euro', 'MXN': 'Peso mexicano', 'BRL': 'Real brasileño', 'ARS': 'Peso argentino', 'CLP': 'Peso chileno', 'PEN': 'Sol peruano', 'UYU': 'Peso uruguayo', 'GTQ': 'Quetzal', 'CRC': 'Colón costarricense', 'DOP': 'Peso dominicano'}, comun: TextosCapitalComun(nuevo: 'Nuevo', monto: 'Monto', moneda: 'Moneda', fecha: 'Fecha', nombre: 'Nombre', notas: 'Notas', nota: 'Nota', descripcion: 'Descripción', cuenta: 'Cuenta', categoria: 'Categoría', bolsillo: 'Bolsillo', ninguno: 'Ninguno', ninguna: 'Ninguna', sinCategoria: 'Sin categoría', tasaEa: 'Tasa efectiva anual (%)', dia: 'Día', meses: (int n) => (n == 1 ? '1 mes' : '${n} meses'), dias: (int n) => (n == 1 ? '1 día' : '${n} días'), enDias: (int n) => (n == 0 ? 'hoy' : n == 1 ? 'mañana' : 'en ${n} días'), haceDias: (int n) => (n == 1 ? 'hace 1 día' : 'hace ${n} días'), total: 'Total', saldo: 'Saldo', pagado: 'Pagado', pendiente: 'Pendiente', guardar: 'Guardar', crear: 'Crear', editar: 'Editar', eliminar: 'Eliminar', archivar: 'Archivar', desarchivar: 'Recuperar', compartir: 'Copiar para compartir', copiado: 'Copiado. Ya puedes pegarlo en un mensaje.', acciones: 'Acciones', verTodo: 'Ver todo', calcular: 'Calcular', actualizar: 'Actualizar', enLinea: 'Actualizar en línea', actualizadas: (int n) => (n == 1 ? '1 actualizada.' : '${n} actualizadas.'), sinTasa: (String monedas) => 'Sin tasa de cambio para ${monedas}: no suman al total.', faltaTasa: 'Falta la tasa de cambio para saber cuánto llevas.', obligatorio: 'Obligatorio', ea: 'EA', subir: 'Subir', bajar: 'Bajar'), perfil: TextosCapitalPerfil(pestanas: <String, String>{'dinero': 'Tu dinero', 'categorias': 'Categorías'}, paisMoneda: 'País y moneda', monedaAyuda: 'La moneda principal suma el patrimonio y el panel. Las cuentas en otras monedas se convierten con las tasas del laboratorio.', colchon: 'Meses de gastos en el fondo de emergencia', colchonAyuda: 'La meta del bolsillo de emergencia: tus gastos de un mes por esta cantidad.', discretos: 'Avisos discretos', discretosAyuda: 'Las notificaciones no muestran montos ni nombres, solo que hay algo pendiente.', categoriasSub: 'Las categorías ordenan tus movimientos. Las de fábrica se pueden renombrar pero no borrar.', nuevaCategoria: 'Nueva categoría', editarCategoria: 'Editar categoría', icono: 'Icono', tiposCategoria: <String, String>{'expense': 'Gastos', 'income': 'Ingresos'}, archivadas: 'Archivadas'), ajustes: TextosCapitalAjustes(horaResumen: 'Hora del resumen de vencimientos', diasAntes: 'Avisar con cuántos días de antelación', queAvisar: 'De qué avisar', temas: <String, String>{'suscripciones': 'Cobros de suscripciones', 'pruebasGratis': 'Fin de pruebas gratis', 'tarjetas': 'Corte y pago de tarjetas', 'deudas': 'Cuotas de deudas', 'cuaderno': 'Cuotas por cobrar en El Cuaderno', 'cdts': 'Vencimiento de CDT'}, servicios: <String, String>{'cotizaciones': 'Precios de acciones y ETF', 'cripto': 'Precios de criptomonedas', 'tasasDeCambio': 'Tasas de cambio'}, posponer: 'Silenciar avisos 1 hora', serviciosAyuda: 'Solo se consultan precios públicos cuando tú lo pides, sin enviar tus cantidades ni credenciales de ningún bróker.'), bienvenida: TextosCapitalBienvenida(pasoDe: (int paso, int total) => 'Paso ${paso} de ${total}', sobreTi: 'Sobre ti', sobreTiSub: 'Tu nombre, tu moneda y tu país. Todo se queda en este equipo.', nombre: 'Tu nombre', moneda: 'Moneda principal', pais: 'País', nomina: 'Cuándo te pagan', nominaSub: 'Los días del mes en que recibes ingresos. Con ellos se reparte la nómina y se calculan los compromisos hasta el próximo pago.', diasDePago: 'Días de pago', agregarDia: 'Añadir día', quitarDia: (int d) => 'Quitar el día ${d}', cuentas: 'Tus cuentas', cuentasSub: 'Con cuánto empiezas en cada una. Puedes añadir más después, también tarjetas de crédito.', agregarCuenta: 'Añadir cuenta', quitarCuenta: 'Quitar esta cuenta', efectivo: 'Efectivo', cuentaBancaria: 'Cuenta bancaria', empezar: 'Empezar', empezarSub: 'Tres pasos cortos: tú, cuándo te pagan y tus cuentas.', telefono: 'Traer del teléfono', telefonoSub: 'Tus cuentas y movimientos de NB Capital Mobile, por tu propia red.', copia: 'Restaurar una copia', copiaSub: 'Todo lo que guardaste en otro equipo, tal como estaba.', atras: 'Atrás', siguiente: 'Siguiente', crear: 'Empezar a usar NB Capital'), paises: <String, String>{'CO': 'Colombia', 'MX': 'México', 'AR': 'Argentina', 'CL': 'Chile', 'PE': 'Perú', 'EC': 'Ecuador', 'UY': 'Uruguay', 'BR': 'Brasil', 'ES': 'España', 'US': 'Estados Unidos', 'GT': 'Guatemala', 'CR': 'Costa Rica', 'DO': 'República Dominicana', 'PA': 'Panamá', 'VE': 'Venezuela', 'BO': 'Bolivia', 'PY': 'Paraguay', 'ZZ': 'Otro'}, panel: TextosCapitalPanel(saludoManana: 'Buenos días', saludoTarde: 'Buenas tardes', saludoNoche: 'Buenas noches', sub: 'Tu dinero de un vistazo.', patrimonio: 'Patrimonio neto', activos: 'Lo que tienes', pasivos: 'Lo que debes', flujoMes: 'Este mes', ingresos: 'Ingresos', gastos: 'Gastos', ahorro: 'Ahorro', porAsignar: 'Por asignar a bolsillos', asignar: 'Repartir', colchon: 'Colchón de emergencia', colchonMeses: (String m) => '${m} ${m == '1' ? 'mes' : 'meses'} de gastos', colchonMeta: (int m) => 'Meta: ${_pl(m, 'mes', 'meses')}', otrasCategorias: (int n, String m) => '${n == 1 ? 'Otra categoría' : 'Otras ${n} categorías'}: ${m}', porCategoria: 'En qué se va el dinero este mes', sinGastos: 'Todavía no hay gastos este mes.', tendencia: 'Últimos meses', vencimientos: 'Lo que viene', sinVencimientos: 'Nada vence en las próximas dos semanas.', hallazgos: 'Hallazgos', sinHallazgos: 'No hay nada raro en tus movimientos recientes.', verMovimientos: 'Ver esos movimientos', revisarCargos: 'Revisar los dos cargos', fuga: (String comercio, int veces) => 'Fuga invisible: ${comercio}, ${veces} veces en tres meses', fugaAnual: (String monto) => 'Al año serían ${monto}', duplicado: (String comercio) => 'Posible cobro duplicado en ${comercio}', duplicadoDetalle: (String monto, String fecha) => 'Dos cargos de ${monto} cerca del ${fecha}', inflacion: (String categoria) => 'Tu inflación personal en ${categoria}', inflacionDetalle: (String pct) => 'Gastas ${pct} más que hace un año en el mismo periodo', primerMovimiento: 'Registra tu primer movimiento', primerMovimientoSub: 'O importa el extracto de tu banco: NB Capital lo lee en este equipo y no lo envía a ninguna parte.', inflacionTitulo: 'Tu inflación personal', inflacionSub: 'Lo que gastas por categoría en los últimos 3 meses frente a los mismos meses del año pasado.', agenda: 'Próximos 45 días', verAgenda: 'Ver los próximos 45 días', tasaAhorro: 'Tasa de ahorro', ahorrado: 'ahorrado', composicion: 'Lo que tienes frente a lo que debes', atajos: 'Atajos', simular: 'Simular un crédito'), vencimientos: <String, String>{'suscripcion': 'Cobro de suscripción', 'pruebaGratis': 'Termina la prueba gratis', 'corteTarjeta': 'Corte de tarjeta', 'pagoTarjeta': 'Pago de tarjeta', 'cuotaDeuda': 'Cuota de deuda', 'cobroCuaderno': 'Cuota por cobrar', 'vencimientoCdt': 'Vence el CDT'}, movimientos: TextosCapitalMovimientos(titulo: 'Movimientos', sub: 'Todo lo que entra y sale, de todas tus cuentas.', nuevo: 'Nuevo movimiento', editar: 'Editar movimiento', tipo: 'Tipo', desde: 'Desde', hasta: 'Hasta', importar: 'Importar extracto', factura: 'Leer factura electrónica', buscar: 'Buscar por descripción o comercio', todas: 'Todas', todos: 'Todos', todasCategorias: 'Todas', tipos: <String, String>{'income': 'Ingreso', 'expense': 'Gasto', 'transfer': 'Transferencia', 'adjustment': 'Ajuste'}, comercio: 'Comercio', hacia: 'Hacia la cuenta', cuotas: 'Cuotas', pendienteCheck: 'Todavía no se refleja en el banco', otraMoneda: (String moneda) => 'Aquí solo aparecen tus cuentas en ${moneda}. Para cambiar de moneda, registra un ajuste en cada cuenta: lo que sale de una y lo que llega a la otra.', sinDestino: (String moneda) => 'No tienes otra cuenta en ${moneda} a la que transferir.', elegirDestino: 'Elige la cuenta que recibe el dinero.', masCategorias: 'Más categorías', menosCategorias: 'Menos categorías', masDetalles: 'Más detalles', vacio: 'No hay movimientos con estos filtros.', vacioTodo: 'Todavía no hay movimientos.', vacioTodoTexto: 'Registra el primero o importa el extracto de tu banco: se lee en este equipo.', seleccionados: (int n) => (n == 1 ? '1 seleccionado' : '${n} seleccionados'), recategorizar: 'Cambiar categoría', borrarSeleccion: 'Eliminar seleccionados', borrarMensaje: (int n) => n == 1 ? 'Se elimina este movimiento.' : 'Se eliminan ${n} movimientos.', origen: <String, String>{'manual': 'Manual', 'import': 'Extracto', 'receipt': 'Recibo', 'qr_dian': 'Factura electrónica', 'voice': 'Voz', 'hub': 'NB Hub'}, mas: 'Cargar más', porCategoria: 'Por categoría en este periodo', deTotal: (int n, int total) => '${n} de ${total}'), importar: TextosCapitalImportar(claveTitulo: 'Este extracto pide una clave', claveTexto: 'Muchos bancos usan tu número de documento. Solo se usa para abrirlo ahora y no se guarda.', clave: 'Clave del archivo', claveMal: 'Esa clave no abre este archivo.', abrir: 'Abrir extracto', invertirTodo: 'Invertir todos los signos', sinMovimientos: 'No se encontró ningún movimiento en ese archivo. Prueba con el CSV u OFX que ofrece tu banco.', titulo: 'Importar extracto', sub: 'CSV, OFX o PDF de tu banco. Se lee en este equipo; el archivo no sale de él.', cuenta: 'Cuenta del extracto', elegir: 'Elegir archivo', dialogo: 'Elegir el extracto del banco', vista: (int n, String archivo) => '${_pl(n, 'movimiento', 'movimientos')} en ${archivo}', ignoradas: (int n) => n == 1 ? '1 línea no se pudo leer.' : '${n} líneas no se pudieron leer.', anotada: (String d) => 'Ya lo tienes: ${d}', yaEstaba: 'Ya importado', invertir: 'Invertir signo', todas: 'Marcar todas', ninguna: 'Desmarcar todas', confirmar: (int n) => n == 0 ? 'Nada que importar' : n == 1 ? 'Importar 1 movimiento' : 'Importar ${n} movimientos', hecho: (int n) => n == 1 ? 'Se importó 1 movimiento.' : 'Se importaron ${n} movimientos.', descartar: 'Descartar'), factura: TextosCapitalFactura(titulo: 'Factura electrónica', sub: 'Elige la foto del código QR de la factura, el ticket en PDF o texto, o pega su texto. Se lee aquí, sin conexión.', foto: 'Elegir foto del QR', dialogo: 'Elegir la foto del código QR', texto: 'Texto del QR o del ticket', leer: 'Leer texto', noLeida: 'No se encontró una factura en ese código.', numero: 'Número', emisor: 'NIT del emisor', iva: 'IVA', usar: 'Registrar como gasto', ticket: 'Elegir ticket (PDF o texto)', dialogoTicket: 'Elegir el ticket de compra', comercio: 'Comercio'), cuentas: TextosCapitalCuentas(titulo: 'Cuentas y productos', sub: 'Cuentas, tarjetas de crédito y CDT.', pestanas: <String, String>{'cuentas': 'Cuentas', 'tarjetas': 'Tarjetas de crédito', 'cdts': 'CDT'}, nueva: 'Nueva cuenta', editar: 'Editar cuenta', tipos: <String, String>{'cash': 'Efectivo', 'bank': 'Cuenta bancaria', 'savings': 'Ahorros', 'credit_card': 'Tarjeta de crédito', 'digital_wallet': 'Billetera digital', 'investment': 'Inversión', 'loan': 'Préstamo'}, entidad: 'Entidad', saldoInicial: 'Saldo inicial', cupo: 'Cupo', diaCorte: 'Día de corte', diaPago: 'Día de pago', cuotaManejo: 'Cuota de manejo mensual', ultimosCuatro: 'Últimos cuatro dígitos', enPatrimonio: 'Cuenta en el patrimonio neto', archivadas: 'Mostrar archivadas', vacio: 'Todavía no hay cuentas.', borrarMensaje: 'Solo se puede eliminar una cuenta sin movimientos. Si tiene, archívala.'), tarjetas: TextosCapitalTarjetas(vacio: 'Añade una cuenta de tipo tarjeta de crédito para ver sus pronósticos.', deuda: 'Deuda', uso: 'Uso del cupo', proximoCorte: 'Próximo corte', proximoPago: 'Fecha límite de pago', diaOptimo: 'Mejor día para comprar', diaOptimoSub: 'Lo que compres ese día tiene el mayor plazo hasta el pago.', graciaHoy: (int n) => 'Si compras hoy, pagas en ${_pl(n, 'día', 'días')}', manejoAnual: 'Cuota de manejo al año', simulador: 'Cuotas o contado', simuladorSub: 'Lo que cuesta de verdad diferir una compra.', compra: 'Valor de la compra', numeroCuotas: 'Número de cuotas', cuotaMensual: 'Cuota mensual', totalPagado: 'Total pagado', intereses: 'Intereses', avance: 'Adelantos en efectivo', avanceSub: 'Un adelanto causa intereses desde el primer día y suele cobrar una comisión por retiro.', montoAvance: 'Valor del adelanto', comision: 'Comisión por retiro', sobrecosto: (String pct) => 'Pagas un ${pct} más de lo que recibes.'), cdts: TextosCapitalCdts(nuevo: 'Nuevo CDT', vacio: 'Sin CDT registrados.', entidad: 'Entidad', capital: 'Capital', plazo: 'Plazo (días)', retencion: 'Retención en la fuente (%)', apertura: 'Apertura', vence: 'Vence', renovacion: 'Renovación automática', bruto: 'Rendimiento bruto', retenido: 'Retención', neto: 'Rendimiento neto', cerrar: 'Marcar como cobrado', reabrir: 'Reabrir', cerrado: 'Cobrado'), bolsillos: TextosCapitalBolsillos(titulo: 'Bolsillos', sub: 'Cada peso con un trabajo. Lo que entra se reparte; lo que sale, sale de un bolsillo.', nuevo: 'Nuevo bolsillo', editar: 'Editar bolsillo', tipos: <String, String>{'spending': 'Gasto del mes', 'savings': 'Ahorro', 'emergency': 'Emergencias', 'goal': 'Meta'}, metaMensual: 'Asignación mensual', acumula: 'Lo que sobra pasa al mes siguiente', disponible: 'Disponible', gastadoMes: 'Gastado este mes', promedio: 'Promedio de 3 meses', porAsignar: 'Por asignar', porAsignarSub: 'Dinero de tus cuentas que todavía no está en ningún bolsillo.', mover: 'Mover dinero', desde: 'Desde', hacia: 'Hacia', sinAsignar: 'Sin asignar', reparto: 'Repartir nómina', repartoSub: 'Escribe lo que recibiste: se reparte con tus reglas en un clic.', recibido: 'Monto recibido', vistaPrevia: 'Así quedaría', repartir: 'Repartir ahora', reglas: 'Reglas de reparto', reglasSub: 'Primero los montos fijos, después los porcentajes y, al final, lo que sobre.', modos: <String, String>{'fixed': 'Monto fijo', 'percent': 'Porcentaje', 'remainder': 'Lo que sobre'}, valor: 'Valor', agregarRegla: 'Añadir regla', sugerencias: 'Sugerencias de reasignación', sugerencia: (String nombre, String actual, String sugerida) => '${nombre}: asignas ${actual} y gastas en promedio ${sugerida}.', aplicar: 'Aplicar', vacio: 'Crea tu primer bolsillo: mercado, transporte, ahorro…'), metas: TextosCapitalMetas(titulo: 'Metas y deseos', sub: 'Tu tablero de sueños y el semáforo de lo que quieres comprar.', pestanas: <String, String>{'tablero': 'Tablero de metas', 'deseos': 'Semáforo de deseos'}, nueva: 'Nueva meta', editar: 'Editar meta', titulo_: 'Qué quieres lograr', historia: 'Por qué te importa', objetivo: 'Cuánto necesitas', ahorrado: 'Ahorrado', fechaLimite: 'Para cuándo', ritmo: 'Aportes', ritmos: <String, String>{'weekly': 'Semanales', 'monthly': 'Mensuales'}, aporte: (String monto, String ritmo) => 'Aporta ${monto} ${ritmo}', ritmoTexto: <String, String>{'weekly': 'cada semana', 'monthly': 'cada mes'}, imagen: 'Poner imagen', dialogoImagen: 'Elegir la imagen de la meta', lograda: 'Lograda', marcarLograda: 'Marcar como lograda', hitos: 'Hitos', nuevoHito: 'Nuevo hito', vacio: 'Tu tablero está vacío. Pon aquí lo que sueñas: un viaje, una casa, tu libertad.', mover: 'Arrastra las metas para ordenar tu tablero.', moverConTeclado: 'Mueve con las flechas'), deseos: TextosCapitalDeseos(nuevo: 'Nuevo deseo', editar: 'Editar deseo', titulo: 'Qué quieres comprar', precio: 'Precio', prioridad: 'Prioridad', nivel: 'Lo necesitas o lo quieres', niveles: <String, String>{'need': 'Lo necesito', 'want': 'Lo quiero'}, paraCuando: 'Para cuándo', luces: <String, String>{'verde': 'Puedes comprarlo sin tocar tus compromisos', 'amarillo': 'Puedes, pero ajustando', 'rojo': 'Todavía no', 'sinTasa': 'Falta la tasa de cambio para compararlo con tu dinero'}, mesesPara: (int n) => (n <= 1 ? 'Lo tendrías el próximo mes' : 'Lo tendrías en ${n} meses'), comprado: 'Lo compré', descartado: 'Ya no lo quiero', vacio: 'Anota lo que quieres comprar y el semáforo te dirá si es buen momento.', explicacion: 'El semáforo mira tu dinero libre después de compromisos hasta el próximo pago y tu colchón de emergencia.'), deudas: TextosCapitalDeudas(titulo: 'Deudas', sub: 'Lo que debes, cuánto te cuesta y el camino más corto para salir.', nueva: 'Nueva deuda', editar: 'Editar deuda', tipos: <String, String>{'credit_card': 'Tarjeta de crédito', 'loan': 'Crédito de libre inversión', 'personal': 'Préstamo personal', 'mortgage': 'Hipotecario', 'vehicle': 'Vehículo', 'student': 'Educativo'}, acreedor: 'Acreedor', capitalInicial: 'Monto original', saldoActual: 'Saldo actual', cuotaMinima: 'Cuota mínima', plazo: 'Plazo (meses)', inicio: 'Inicio', abonar: 'Registrar pago', extra: 'Del pago, abono extra a capital', desdeCuenta: 'Pagado desde', avance: (String pct) => '${pct} pagado', interesesPagados: 'Intereses pagados', vacio: 'Sin deudas registradas. Si las tienes, anótalas para ver cómo salir más rápido.', estrategia: 'Descompresor de deudas', estrategiaSub: 'Cuánto puedes destinar cada mes y en qué orden pagar.', presupuesto: 'Presupuesto mensual para deudas', bolaDeNieve: 'Bola de nieve', bolaDeNieveSub: 'Primero la más pequeña: victorias rápidas.', avalancha: 'Avalancha', avalanchaSub: 'Primero la más cara: menos intereses.', libreEn: (String meses) => 'Libre de deudas en ${meses}', interesesTotales: 'Intereses totales', noAlcanza: 'Ese presupuesto no cubre los intereses: las deudas crecerían.', orden: 'Orden de pago', liquidadaEn: (int mes) => 'Liquidada en el mes ${mes}', comparar: (int meses, String monto) => 'La avalancha termina ${meses == 0 ? 'al mismo tiempo' : '${_pl(meses, 'mes', 'meses')} antes'} y ahorra ${monto} frente a la bola de nieve.', impacto: 'Impacto de un abono extra', extraMensual: 'Abono extra cada mes', ahorras: (int meses, String monto) => 'Terminas ${_pl(meses, 'mes', 'meses')} antes y ahorras ${monto} en intereses.', cerrada: 'Pagada', ultimoPago: (String fecha) => 'Último pago: ${fecha}', deshacer: 'Deshacer el último pago', deshacerMensaje: 'El saldo de la deuda vuelve a como estaba antes de ese pago y se elimina el gasto que creó en tu cuenta.'), inversiones: TextosCapitalInversiones(titulo: 'Inversiones y activos', sub: 'Tu portafolio, tus propiedades y lo que rentan.', pestanas: <String, String>{'portafolio': 'Portafolio', 'activos': 'Activos y arriendos'}, nueva: 'Nueva inversión', editar: 'Editar inversión', simbolo: 'Símbolo', tipos: <String, String>{'stock': 'Acción', 'etf': 'ETF', 'crypto': 'Cripto', 'fund': 'Fondo', 'other': 'Otro'}, cotizacionEnLinea: 'Actualizar su precio en línea', cotizacionEnLineaSub: 'Solo el símbolo viaja a la fuente pública de precios. Nunca credenciales.', operar: 'Registrar operación', lados: <String, String>{'buy': 'Compra', 'sell': 'Venta', 'dividend': 'Dividendo', 'fee': 'Comisión'}, cantidad: 'Cantidad', precio: 'Precio', comision: 'Comisión', precioManual: 'Fijar precio actual', posicion: 'Posición', costoPromedio: 'Costo promedio', costoTotal: 'Costo total', valorActual: 'Valor actual', noRealizada: 'Ganancia no realizada', realizada: 'Ganancia realizada', dividendos: 'Dividendos', peso: 'Peso en el portafolio', precioDel: (String fecha) => 'Precio del ${fecha}', sinPrecio: 'Sin precio actual', operaciones: 'Operaciones', vacio: 'Registra tus acciones, ETF o cripto para ver costo promedio y ganancias.', ningunaEnLinea: 'No se actualizó ningún precio: solo se consultan las inversiones que tienen activada la actualización en línea.', actualizarPrecios: 'Actualizar precios en línea'), activos: TextosCapitalActivos(nuevo: 'Nuevo activo', editar: 'Editar activo', tipos: <String, String>{'property': 'Inmueble', 'vehicle': 'Vehículo', 'equipment': 'Equipo', 'other': 'Otro'}, valor: 'Valor estimado', adquirido: 'Adquirido', enArriendo: 'En arriendo', registrar: 'Registrar ingreso o gasto', registros: <String, String>{'income': 'Arriendo o ingreso', 'maintenance': 'Mantenimiento', 'tax': 'Impuesto', 'insurance': 'Seguro', 'fee': 'Administración', 'other': 'Otro'}, ingresos12: 'Ingresos 12 meses', egresos12: 'Gastos 12 meses', rentabilidad: 'Rentabilidad neta anual', vacio: 'Sin activos registrados.'), cuaderno: TextosCapitalCuaderno(titulo: 'El Cuaderno', sub: 'Préstamos y ventas a cuotas: a quién, cuánto, cuándo te pagan.', clientes: 'Clientes', nuevoCliente: 'Nuevo cliente', editarCliente: 'Editar cliente', telefono: 'Teléfono', nuevoAcuerdo: 'Nuevo préstamo o venta', tipos: <String, String>{'loan': 'Préstamo', 'sale': 'Venta a cuotas'}, queFue: 'Qué fue', valor: 'Valor', interes: 'Interés total (%)', cuotas: 'Número de cuotas', cadaDias: 'Cada cuántos días', primeraCuota: 'Fecha de inicio', aCobrar: 'A cobrar', abonar: 'Registrar abono', abonos: 'Abonos', calendario: 'Calendario de cuotas', cuota: (int n) => 'Cuota ${n}', vencidas: (int n) => (n == 1 ? '1 cuota vencida' : '${n} cuotas vencidas'), alDia: 'Al día', saldado: 'Saldado', reciboPdf: 'Recibo en PDF', reciboDialogo: 'Guardar el recibo', reciboImagen: 'Copiar recibo como imagen', imagenCopiada: 'Imagen copiada. Pégala en el chat del cliente.', imagenFallo: 'No se pudo copiar la imagen en este equipo. Usa el PDF.', reciboTexto: 'Copiar recibo como texto', vencida: 'Vencida', archivados: 'Ver archivados', reciboNombre: (String cliente) => 'Recibo ${cliente}.pdf', reciboGuardado: 'Recibo guardado.', totalPorCobrar: 'Total por cobrar', vacio: 'Anota a quién le prestas o le vendes a cuotas y deja de llevar la cuenta de memoria.', sinAcuerdos: 'Este cliente no tiene préstamos ni ventas.', elige: 'Elige un cliente para ver sus cuentas.', imagen: <String, String>{'de': 'De', 'para': 'Para', 'generado': 'Generado con NB Capital'}), grupos: TextosCapitalGrupos(titulo: 'Gastos compartidos', sub: 'Viajes, salidas y convivencia: quién pagó qué y quién le debe a quién.', nuevo: 'Nuevo grupo', tipos: <String, String>{'trip': 'Viaje', 'outing': 'Salida', 'home': 'Convivencia'}, integrantes: 'Integrantes', integrantesAyuda: 'Uno por línea. Tú ya estás incluido.', agregarIntegrante: 'Añadir integrante', yo: 'Tú', gasto: 'Nuevo gasto', pago: 'Pagó', reparto: 'Cómo se reparte', iguales: 'En partes iguales', exactos: 'Montos exactos', entre: 'Entre', faltan: (String monto) => 'Faltan ${monto} por repartir', sobran: (String monto) => 'Sobran ${monto}', pagado: 'Pagó', leToca: 'Le toca', saldo: 'Saldo', paraSaldar: 'Para quedar a paz y salvo', transferencia: (String de, String para) => '${de} le paga a ${para}', teTocaRecibir: (String de) => '${de} te paga', teTocaPagar: (String para) => 'Le pagas a ${para}', enPaz: 'Todos están a paz y salvo.', cerrar: 'Cerrar grupo', reabrir: 'Reabrir', cerrado: 'Cerrado', gastos: 'Gastos', vacio: 'Crea un grupo para tu próximo viaje o salida.'), suscripciones: TextosCapitalSuscripciones(titulo: 'Suscripciones y mercado', sub: 'El radar de lo que se cobra solo y el comparador del supermercado.', pestanas: <String, String>{'radar': 'Radar de suscripciones', 'mercado': 'Comparador del mercado'}, nueva: 'Nueva suscripción', editar: 'Editar suscripción', ciclos: <String, String>{'weekly': 'Semanal', 'monthly': 'Mensual', 'quarterly': 'Trimestral', 'semiannual': 'Semestral', 'yearly': 'Anual'}, proximoCobro: 'Próximo cobro', finPrueba: 'Fin de la prueba gratis', avisar: 'Avisar días antes', alAno: 'Al año', totalAnual: 'Gastas al año en suscripciones', cobrar: 'Registrar el cobro', cancelar: 'Marcar cancelada', reactivar: 'Reactivar', cancelada: 'Cancelada', prueba: 'Prueba gratis', detectadas: 'Posibles suscripciones', detectadasSub: 'Cobros que se repiten en tus movimientos y aún no están en el radar.', veces: (int n) => '${n} cobros', agregar: 'Añadir al radar', vacio: 'Sin suscripciones. Anótalas para que ningún cobro te sorprenda.'), mercado: TextosCapitalMercado(buscar: 'Buscar producto', nuevoPrecio: 'Anotar precio', producto: 'Producto', marca: 'Marca', unidad: 'Unidad', unidades: <String, String>{'g': 'Gramos', 'ml': 'Mililitros', 'unit': 'Unidades'}, unidadCorta: <String, String>{'g': 'g', 'ml': 'ml', 'unit': 'u'}, tienda: 'Tienda', cantidad: 'Cantidad en el empaque', codigo: 'Código de barras', mejor: 'Más barato por unidad', porUnidad: (String precio, String unidad) => '${precio} por ${unidad}', porCien: (String precio, String unidad) => '${precio} por 100 ${unidad}', variacion: (String pct) => 'Variación desde el primer precio: ${pct}', historial: 'Historial de precios', vacio: 'Anota precios cuando compras y compara por unidad entre tiendas.'), laboratorio: TextosCapitalLaboratorio(plazoResultado: 'Plazo', titulo: 'Laboratorio financiero', sub: 'Calculadoras para decidir con números.', pestanas: <String, String>{'amortizacion': 'Amortización', 'compuesto': 'Interés compuesto', 'abono': 'Abono a capital', 'cdt': 'CDT', 'divisas': 'Conversor de monedas'}, capital: 'Capital', plazo: 'Plazo (meses)', extraMensual: 'Abono extra mensual', cuota: 'Cuota', saldoPorAno: 'Lo que falta por pagar cada año', totalIntereses: 'Total intereses', mes: 'Mes', interes: 'Interés', abonoCapital: 'Capital', saldo: 'Saldo', inicial: 'Monto inicial', aporte: 'Aporte mensual', anos: 'Años', final_: 'Valor final', aportado: 'Aportado', rendimiento: 'Rendimiento', saldoActual: 'Saldo actual', mesesRestantes: 'Meses restantes', abono: 'Abono único', reducirPlazo: 'Si reduces el plazo', reducirCuota: 'Si reduces la cuota', mesesMenos: (int antes, int despues) => 'De ${antes} a ${_pl(despues, 'mes', 'meses')}', ahorro: (String monto) => 'Ahorras ${monto} en intereses', cuotaNueva: (String monto) => 'Nueva cuota: ${monto}', dias: 'Plazo (días)', rendimientoBruto: 'Rendimiento bruto', de: 'De', a: 'A', resultado: 'Resultado', sinTasa: 'No hay tasa entre estas monedas. Escríbela o actualízala en línea.', tasas: 'Tasas de cambio', tasa: (String moneda, String base) => '1 ${moneda} en ${base}', fijar: 'Guardar tasa', origen: <String, String>{'manual': 'Manual', 'online': 'En línea'}), wrapped: TextosCapitalWrapped(titulo: 'Tu año en dinero', sub: 'Tu resumen, disponible todo el año.', ano: 'Año', ganaste: 'Ganaste', gastaste: 'Gastaste', ahorraste: (String pct) => 'Ahorraste el ${pct} de lo que ganaste', movimientos: (int n) => _pl(n, 'movimiento registrado', 'movimientos registrados'), topCategorias: 'Donde más gastaste', topComercios: 'Tus lugares de siempre', vecesComercio: (int n) => (n == 1 ? '1 vez' : '${n} veces'), mesMasCaro: 'Tu mes más caro', mesMasAhorrador: 'Tu mes más ahorrador', metas: (int n) => (n == 1 ? 'Lograste 1 meta' : 'Lograste ${n} metas'), deudas: (int n) => (n == 1 ? 'Liquidaste 1 deuda' : 'Liquidaste ${n} deudas'), intereses: 'Pagaste en intereses', suscripciones: 'Tus suscripciones cuestan al año', diaFavorito: 'El día que más gastas', diasSemana: <String>['domingo', 'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado'], vacio: 'No hay movimientos ese año.'));

final TextosCapital textosEn = TextosCapital(monedas: <String, String>{'COP': 'Colombian peso', 'USD': 'US dollar', 'EUR': 'Euro', 'MXN': 'Mexican peso', 'BRL': 'Brazilian real', 'ARS': 'Argentine peso', 'CLP': 'Chilean peso', 'PEN': 'Peruvian sol', 'UYU': 'Uruguayan peso', 'GTQ': 'Quetzal', 'CRC': 'Costa Rican colón', 'DOP': 'Dominican peso'}, comun: TextosCapitalComun(nuevo: 'New', monto: 'Amount', moneda: 'Currency', fecha: 'Date', nombre: 'Name', notas: 'Notes', nota: 'Note', descripcion: 'Description', cuenta: 'Account', categoria: 'Category', bolsillo: 'Envelope', ninguno: 'None', ninguna: 'None', sinCategoria: 'Uncategorized', tasaEa: 'Annual effective rate (%)', dia: 'Day', meses: (int n) => (n == 1 ? '1 month' : '${n} months'), dias: (int n) => (n == 1 ? '1 day' : '${n} days'), enDias: (int n) => (n == 0 ? 'today' : n == 1 ? 'tomorrow' : 'in ${n} days'), haceDias: (int n) => (n == 1 ? '1 day ago' : '${n} days ago'), total: 'Total', saldo: 'Balance', pagado: 'Paid', pendiente: 'Pending', guardar: 'Save', crear: 'Create', editar: 'Edit', eliminar: 'Delete', archivar: 'Archive', desarchivar: 'Restore', compartir: 'Copy to share', copiado: 'Copied. You can paste it in a message.', acciones: 'Actions', verTodo: 'See all', calcular: 'Calculate', actualizar: 'Update', enLinea: 'Update online', actualizadas: (int n) => (n == 1 ? '1 updated.' : '${n} updated.'), sinTasa: (String monedas) => 'No exchange rate for ${monedas}: not included in the total.', faltaTasa: 'The exchange rate is missing, so your progress is unknown.', obligatorio: 'Required', ea: 'APR', subir: 'Move up', bajar: 'Move down'), perfil: TextosCapitalPerfil(pestanas: <String, String>{'dinero': 'Your money', 'categorias': 'Categories'}, paisMoneda: 'Country and currency', monedaAyuda: 'Your main currency adds up your net worth and dashboard. Accounts in other currencies are converted with the rates in the lab.', colchon: 'Months of expenses in your emergency fund', colchonAyuda: 'The target of your emergency envelope: one month of expenses times this number.', discretos: 'Discreet notifications', discretosAyuda: 'Notifications show no amounts or names, only that something is due.', categoriasSub: 'Categories organize your transactions. Built-in ones can be renamed but not deleted.', nuevaCategoria: 'New category', editarCategoria: 'Edit category', icono: 'Icon', tiposCategoria: <String, String>{'expense': 'Expenses', 'income': 'Income'}, archivadas: 'Archived'), ajustes: TextosCapitalAjustes(horaResumen: 'Time of the due-dates summary', diasAntes: 'How many days in advance to notify', queAvisar: 'What to notify about', temas: <String, String>{'suscripciones': 'Subscription charges', 'pruebasGratis': 'Free trials ending', 'tarjetas': 'Card statement and payment dates', 'deudas': 'Debt payments', 'cuaderno': 'Payments due in The Notebook', 'cdts': 'Term deposits maturing'}, servicios: <String, String>{'cotizaciones': 'Stock and ETF prices', 'cripto': 'Crypto prices', 'tasasDeCambio': 'Exchange rates'}, posponer: 'Mute notifications for 1 hour', serviciosAyuda: 'Public prices are only fetched when you ask, without sending your amounts or any broker credentials.'), bienvenida: TextosCapitalBienvenida(pasoDe: (int paso, int total) => 'Step ${paso} of ${total}', sobreTi: 'About you', sobreTiSub: 'Your name, currency and country. Everything stays on this computer.', nombre: 'Your name', moneda: 'Main currency', pais: 'Country', nomina: 'When you get paid', nominaSub: 'The days of the month you receive income. They are used to split your paycheck and to work out what is due before the next payday.', diasDePago: 'Paydays', agregarDia: 'Add day', quitarDia: (int d) => 'Remove day ${d}', cuentas: 'Your accounts', cuentasSub: 'How much you start with in each. You can add more later, including credit cards.', agregarCuenta: 'Add account', quitarCuenta: 'Remove this account', efectivo: 'Cash', cuentaBancaria: 'Bank account', empezar: 'Get started', empezarSub: 'Three short steps: you, your paydays and your accounts.', telefono: 'Bring from phone', telefonoSub: 'Your accounts and transactions from NB Capital Mobile, over your own network.', copia: 'Restore a backup', copiaSub: 'Everything you saved on another computer, just as it was.', atras: 'Back', siguiente: 'Next', crear: 'Start using NB Capital'), paises: <String, String>{'CO': 'Colombia', 'MX': 'Mexico', 'AR': 'Argentina', 'CL': 'Chile', 'PE': 'Peru', 'EC': 'Ecuador', 'UY': 'Uruguay', 'BR': 'Brazil', 'ES': 'Spain', 'US': 'United States', 'GT': 'Guatemala', 'CR': 'Costa Rica', 'DO': 'Dominican Republic', 'PA': 'Panama', 'VE': 'Venezuela', 'BO': 'Bolivia', 'PY': 'Paraguay', 'ZZ': 'Other'}, panel: TextosCapitalPanel(saludoManana: 'Good morning', saludoTarde: 'Good afternoon', saludoNoche: 'Good evening', sub: 'Your money at a glance.', patrimonio: 'Net worth', activos: 'What you own', pasivos: 'What you owe', flujoMes: 'This month', ingresos: 'Income', gastos: 'Expenses', ahorro: 'Savings', porAsignar: 'To assign to envelopes', asignar: 'Split', colchon: 'Emergency fund', colchonMeses: (String m) => '${m} ${m == '1' ? 'month' : 'months'} of expenses', colchonMeta: (int m) => 'Target: ${_pl(m, 'month', 'months')}', otrasCategorias: (int n, String m) => '${n == 1 ? 'One more category' : '${n} more categories'}: ${m}', porCategoria: 'Where your money goes this month', sinGastos: 'No expenses this month yet.', tendencia: 'Recent months', vencimientos: 'Coming up', sinVencimientos: 'Nothing is due in the next two weeks.', hallazgos: 'Findings', sinHallazgos: 'Nothing unusual in your recent transactions.', verMovimientos: 'See those transactions', revisarCargos: 'Review both charges', fuga: (String comercio, int veces) => 'Hidden leak: ${comercio}, ${veces} times in three months', fugaAnual: (String monto) => 'That is ${monto} a year', duplicado: (String comercio) => 'Possible duplicate charge at ${comercio}', duplicadoDetalle: (String monto, String fecha) => 'Two charges of ${monto} around ${fecha}', inflacion: (String categoria) => 'Your personal inflation in ${categoria}', inflacionDetalle: (String pct) => 'You spend ${pct} more than a year ago in the same period', primerMovimiento: 'Record your first transaction', primerMovimientoSub: 'Or import your bank statement: NB Capital reads it on this computer and never sends it anywhere.', inflacionTitulo: 'Your personal inflation', inflacionSub: 'What you spend per category in the last 3 months versus the same months last year.', agenda: 'Next 45 days', verAgenda: 'See the next 45 days', tasaAhorro: 'Savings rate', ahorrado: 'saved', composicion: 'What you own against what you owe', atajos: 'Shortcuts', simular: 'Simulate a loan'), vencimientos: <String, String>{'suscripcion': 'Subscription charge', 'pruebaGratis': 'Free trial ends', 'corteTarjeta': 'Card statement date', 'pagoTarjeta': 'Card payment', 'cuotaDeuda': 'Debt payment', 'cobroCuaderno': 'Payment to collect', 'vencimientoCdt': 'Term deposit matures'}, movimientos: TextosCapitalMovimientos(titulo: 'Transactions', sub: 'Everything that comes in and goes out, from all your accounts.', nuevo: 'New transaction', editar: 'Edit transaction', tipo: 'Type', desde: 'From', hasta: 'To', importar: 'Import statement', factura: 'Read e-invoice', buscar: 'Search by description or merchant', todas: 'All', todos: 'All', todasCategorias: 'All', tipos: <String, String>{'income': 'Income', 'expense': 'Expense', 'transfer': 'Transfer', 'adjustment': 'Adjustment'}, comercio: 'Merchant', hacia: 'To account', cuotas: 'Installments', pendienteCheck: 'Not yet reflected at the bank', otraMoneda: (String moneda) => 'Only your ${moneda} accounts appear here. To exchange money, record an adjustment in each account: what leaves one and what reaches the other.', sinDestino: (String moneda) => 'You have no other ${moneda} account to transfer to.', elegirDestino: 'Choose the account that receives the money.', masCategorias: 'More categories', menosCategorias: 'Fewer categories', masDetalles: 'More details', vacio: 'No transactions match these filters.', vacioTodo: 'No transactions yet.', vacioTodoTexto: 'Add the first one or import your bank statement: it is read on this device.', seleccionados: (int n) => (n == 1 ? '1 selected' : '${n} selected'), recategorizar: 'Change category', borrarSeleccion: 'Delete selected', borrarMensaje: (int n) => n == 1 ? 'This transaction will be deleted.' : '${n} transactions will be deleted.', origen: <String, String>{'manual': 'Manual', 'import': 'Statement', 'receipt': 'Receipt', 'qr_dian': 'E-invoice', 'voice': 'Voice', 'hub': 'NB Hub'}, mas: 'Load more', porCategoria: 'By category in this period', deTotal: (int n, int total) => '${n} of ${total}'), importar: TextosCapitalImportar(claveTitulo: 'This statement asks for a password', claveTexto: 'Many banks use your ID number. It is only used to open the file now and is not saved.', clave: 'File password', claveMal: 'That password does not open this file.', abrir: 'Open statement', invertirTodo: 'Flip every sign', sinMovimientos: 'No transactions were found in that file. Try the CSV or OFX your bank offers.', titulo: 'Import statement', sub: 'CSV, OFX or PDF from your bank. It is read on this computer; the file never leaves it.', cuenta: 'Statement account', elegir: 'Choose file', dialogo: 'Choose the bank statement', vista: (int n, String archivo) => '${_pl(n, 'transaction', 'transactions')} in ${archivo}', ignoradas: (int n) => n == 1 ? '1 line could not be read.' : '${n} lines could not be read.', anotada: (String d) => 'You already have it: ${d}', yaEstaba: 'Already imported', invertir: 'Flip sign', todas: 'Select all', ninguna: 'Select none', confirmar: (int n) => n == 0 ? 'Nothing to import' : n == 1 ? 'Import 1 transaction' : 'Import ${n} transactions', hecho: (int n) => (n == 1 ? '1 transaction imported.' : '${n} transactions imported.'), descartar: 'Discard'), factura: TextosCapitalFactura(titulo: 'E-invoice', sub: 'Choose a photo of the invoice QR code, the receipt as PDF or text, or paste its text. It is read here, offline.', foto: 'Choose QR photo', dialogo: 'Choose the QR code photo', texto: 'QR or receipt text', leer: 'Read text', noLeida: 'No invoice was found in that code.', numero: 'Number', emisor: 'Issuer tax ID', iva: 'VAT', usar: 'Record as expense', ticket: 'Choose receipt (PDF or text)', dialogoTicket: 'Choose the purchase receipt', comercio: 'Merchant'), cuentas: TextosCapitalCuentas(titulo: 'Accounts and products', sub: 'Accounts, credit cards and term deposits.', pestanas: <String, String>{'cuentas': 'Accounts', 'tarjetas': 'Credit cards', 'cdts': 'Term deposits'}, nueva: 'New account', editar: 'Edit account', tipos: <String, String>{'cash': 'Cash', 'bank': 'Bank account', 'savings': 'Savings', 'credit_card': 'Credit card', 'digital_wallet': 'Digital wallet', 'investment': 'Investment', 'loan': 'Loan'}, entidad: 'Institution', saldoInicial: 'Opening balance', cupo: 'Credit limit', diaCorte: 'Statement day', diaPago: 'Payment day', cuotaManejo: 'Monthly card fee', ultimosCuatro: 'Last four digits', enPatrimonio: 'Count in net worth', archivadas: 'Show archived', vacio: 'No accounts yet.', borrarMensaje: 'Only an account without transactions can be deleted. If it has any, archive it.'), tarjetas: TextosCapitalTarjetas(vacio: 'Add a credit card account to see its forecasts.', deuda: 'Balance owed', uso: 'Credit used', proximoCorte: 'Next statement', proximoPago: 'Payment due', diaOptimo: 'Best day to buy', diaOptimoSub: 'Purchases on that day get the longest time until payment.', graciaHoy: (int n) => 'Buy today and you pay in ${_pl(n, 'day', 'days')}', manejoAnual: 'Card fee per year', simulador: 'Installments or cash', simuladorSub: 'What deferring a purchase really costs.', compra: 'Purchase amount', numeroCuotas: 'Number of installments', cuotaMensual: 'Monthly payment', totalPagado: 'Total paid', intereses: 'Interest', avance: 'Cash advances', avanceSub: 'A cash advance accrues interest from day one and usually carries a withdrawal fee.', montoAvance: 'Advance amount', comision: 'Withdrawal fee', sobrecosto: (String pct) => 'You pay ${pct} more than you receive.'), cdts: TextosCapitalCdts(nuevo: 'New term deposit', vacio: 'No term deposits recorded.', entidad: 'Institution', capital: 'Principal', plazo: 'Term (days)', retencion: 'Withholding tax (%)', apertura: 'Opened', vence: 'Matures', renovacion: 'Automatic renewal', bruto: 'Gross return', retenido: 'Withholding', neto: 'Net return', cerrar: 'Mark as collected', reabrir: 'Reopen', cerrado: 'Collected'), bolsillos: TextosCapitalBolsillos(titulo: 'Envelopes', sub: 'Every peso with a job. What comes in is split; what goes out comes from an envelope.', nuevo: 'New envelope', editar: 'Edit envelope', tipos: <String, String>{'spending': 'Monthly spending', 'savings': 'Savings', 'emergency': 'Emergencies', 'goal': 'Goal'}, metaMensual: 'Monthly allocation', acumula: 'Leftovers roll over to next month', disponible: 'Available', gastadoMes: 'Spent this month', promedio: '3-month average', porAsignar: 'To assign', porAsignarSub: 'Money in your accounts that is not in any envelope yet.', mover: 'Move money', desde: 'From', hacia: 'To', sinAsignar: 'Unassigned', reparto: 'Split paycheck', repartoSub: 'Enter what you received: it is split with your rules in one click.', recibido: 'Amount received', vistaPrevia: 'This is how it would look', repartir: 'Split now', reglas: 'Split rules', reglasSub: 'Fixed amounts first, then percentages and, last, whatever is left.', modos: <String, String>{'fixed': 'Fixed amount', 'percent': 'Percentage', 'remainder': 'Whatever is left'}, valor: 'Value', agregarRegla: 'Add rule', sugerencias: 'Reallocation suggestions', sugerencia: (String nombre, String actual, String sugerida) => '${nombre}: you allocate ${actual} and spend ${sugerida} on average.', aplicar: 'Apply', vacio: 'Create your first envelope: groceries, transport, savings…'), metas: TextosCapitalMetas(titulo: 'Goals and wishes', sub: 'Your dream board and the traffic light for what you want to buy.', pestanas: <String, String>{'tablero': 'Goal board', 'deseos': 'Wish traffic light'}, nueva: 'New goal', editar: 'Edit goal', titulo_: 'What you want to achieve', historia: 'Why it matters to you', objetivo: 'How much you need', ahorrado: 'Saved', fechaLimite: 'By when', ritmo: 'Contributions', ritmos: <String, String>{'weekly': 'Weekly', 'monthly': 'Monthly'}, aporte: (String monto, String ritmo) => 'Put in ${monto} ${ritmo}', ritmoTexto: <String, String>{'weekly': 'every week', 'monthly': 'every month'}, imagen: 'Set image', dialogoImagen: 'Choose the goal image', lograda: 'Achieved', marcarLograda: 'Mark as achieved', hitos: 'Milestones', nuevoHito: 'New milestone', vacio: 'Your board is empty. Put your dreams here: a trip, a home, your freedom.', mover: 'Drag goals to arrange your board.', moverConTeclado: 'Move with the arrow keys'), deseos: TextosCapitalDeseos(nuevo: 'New wish', editar: 'Edit wish', titulo: 'What you want to buy', precio: 'Price', prioridad: 'Priority', nivel: 'Need it or want it', niveles: <String, String>{'need': 'I need it', 'want': 'I want it'}, paraCuando: 'By when', luces: <String, String>{'verde': 'You can buy it without touching your commitments', 'amarillo': 'You can, with some adjustments', 'rojo': 'Not yet', 'sinTasa': 'The exchange rate is missing, so it cannot be compared with your money'}, mesesPara: (int n) => n <= 1 ? 'You could have it next month' : 'You could have it in ${n} months', comprado: 'I bought it', descartado: 'I no longer want it', vacio: 'Write down what you want to buy and the traffic light will tell you if it is a good time.', explicacion: 'The traffic light looks at your free money after commitments until the next payday and at your emergency fund.'), deudas: TextosCapitalDeudas(titulo: 'Debts', sub: 'What you owe, what it costs and the shortest way out.', nueva: 'New debt', editar: 'Edit debt', tipos: <String, String>{'credit_card': 'Credit card', 'loan': 'Personal loan', 'personal': 'Private loan', 'mortgage': 'Mortgage', 'vehicle': 'Car loan', 'student': 'Student loan'}, acreedor: 'Lender', capitalInicial: 'Original amount', saldoActual: 'Current balance', cuotaMinima: 'Minimum payment', plazo: 'Term (months)', inicio: 'Start', abonar: 'Record payment', extra: 'Of the payment, extra toward principal', desdeCuenta: 'Paid from', avance: (String pct) => '${pct} paid', interesesPagados: 'Interest paid', vacio: 'No debts recorded. If you have any, add them to see how to get out faster.', estrategia: 'Debt decompressor', estrategiaSub: 'How much you can put in each month and in which order to pay.', presupuesto: 'Monthly budget for debts', bolaDeNieve: 'Snowball', bolaDeNieveSub: 'Smallest first: quick wins.', avalancha: 'Avalanche', avalanchaSub: 'Most expensive first: less interest.', libreEn: (String meses) => 'Debt-free in ${meses}', interesesTotales: 'Total interest', noAlcanza: 'That budget does not cover the interest: your debts would grow.', orden: 'Payment order', liquidadaEn: (int mes) => 'Paid off in month ${mes}', comparar: (int meses, String monto) => 'The avalanche finishes ${meses == 0 ? 'at the same time' : '${_pl(meses, 'month', 'months')} earlier'} and saves ${monto} compared with the snowball.', impacto: 'Impact of an extra payment', extraMensual: 'Extra payment each month', ahorras: (int meses, String monto) => 'You finish ${_pl(meses, 'month', 'months')} earlier and save ${monto} in interest.', cerrada: 'Paid off', ultimoPago: (String fecha) => 'Last payment: ${fecha}', deshacer: 'Undo the last payment', deshacerMensaje: 'The debt balance goes back to what it was before that payment, and the expense it created in your account is deleted.'), inversiones: TextosCapitalInversiones(titulo: 'Investments and assets', sub: 'Your portfolio, your properties and what they earn.', pestanas: <String, String>{'portafolio': 'Portfolio', 'activos': 'Assets and rentals'}, nueva: 'New investment', editar: 'Edit investment', simbolo: 'Symbol', tipos: <String, String>{'stock': 'Stock', 'etf': 'ETF', 'crypto': 'Crypto', 'fund': 'Fund', 'other': 'Other'}, cotizacionEnLinea: 'Update its price online', cotizacionEnLineaSub: 'Only the symbol goes to the public price source. Never credentials.', operar: 'Record trade', lados: <String, String>{'buy': 'Buy', 'sell': 'Sell', 'dividend': 'Dividend', 'fee': 'Fee'}, cantidad: 'Quantity', precio: 'Price', comision: 'Fee', precioManual: 'Set current price', posicion: 'Position', costoPromedio: 'Average cost', costoTotal: 'Total cost', valorActual: 'Current value', noRealizada: 'Unrealized gain', realizada: 'Realized gain', dividendos: 'Dividends', peso: 'Portfolio weight', precioDel: (String fecha) => 'Price as of ${fecha}', sinPrecio: 'No current price', operaciones: 'Trades', vacio: 'Record your stocks, ETFs or crypto to see average cost and gains.', ningunaEnLinea: 'No prices were updated: only investments with online updates turned on are checked.', actualizarPrecios: 'Update prices online'), activos: TextosCapitalActivos(nuevo: 'New asset', editar: 'Edit asset', tipos: <String, String>{'property': 'Property', 'vehicle': 'Vehicle', 'equipment': 'Equipment', 'other': 'Other'}, valor: 'Estimated value', adquirido: 'Acquired', enArriendo: 'Rented out', registrar: 'Record income or expense', registros: <String, String>{'income': 'Rent or income', 'maintenance': 'Maintenance', 'tax': 'Tax', 'insurance': 'Insurance', 'fee': 'HOA fees', 'other': 'Other'}, ingresos12: 'Income, 12 months', egresos12: 'Expenses, 12 months', rentabilidad: 'Net annual yield', vacio: 'No assets recorded.'), cuaderno: TextosCapitalCuaderno(titulo: 'The Notebook', sub: 'Loans and installment sales: to whom, how much, when they pay you.', clientes: 'Clients', nuevoCliente: 'New client', editarCliente: 'Edit client', telefono: 'Phone', nuevoAcuerdo: 'New loan or sale', tipos: <String, String>{'loan': 'Loan', 'sale': 'Installment sale'}, queFue: 'What it was', valor: 'Amount', interes: 'Total interest (%)', cuotas: 'Number of installments', cadaDias: 'Every how many days', primeraCuota: 'Start date', aCobrar: 'To collect', abonar: 'Record payment', abonos: 'Payments', calendario: 'Installment schedule', cuota: (int n) => 'Installment ${n}', vencidas: (int n) => (n == 1 ? '1 installment overdue' : '${n} installments overdue'), alDia: 'Up to date', saldado: 'Settled', reciboPdf: 'PDF receipt', reciboDialogo: 'Save the receipt', reciboImagen: 'Copy receipt as image', imagenCopiada: 'Image copied. Paste it in the client chat.', imagenFallo: 'The image could not be copied on this computer. Use the PDF.', reciboTexto: 'Copy receipt as text', vencida: 'Overdue', archivados: 'Show archived', reciboNombre: (String cliente) => 'Receipt ${cliente}.pdf', reciboGuardado: 'Receipt saved.', totalPorCobrar: 'Total to collect', vacio: 'Write down who you lend to or sell to in installments and stop keeping track from memory.', sinAcuerdos: 'This client has no loans or sales.', elige: 'Choose a client to see their accounts.', imagen: <String, String>{'de': 'From', 'para': 'To', 'generado': 'Made with NB Capital'}), grupos: TextosCapitalGrupos(titulo: 'Shared expenses', sub: 'Trips, outings and shared homes: who paid what and who owes whom.', nuevo: 'New group', tipos: <String, String>{'trip': 'Trip', 'outing': 'Outing', 'home': 'Shared home'}, integrantes: 'Members', integrantesAyuda: 'One per line. You are already included.', agregarIntegrante: 'Add member', yo: 'You', gasto: 'New expense', pago: 'Paid by', reparto: 'How it is split', iguales: 'Equally', exactos: 'Exact amounts', entre: 'Between', faltan: (String monto) => '${monto} left to split', sobran: (String monto) => 'Over by ${monto}', pagado: 'Paid', leToca: 'Share', saldo: 'Balance', paraSaldar: 'To settle up', transferencia: (String de, String para) => '${de} pays ${para}', teTocaRecibir: (String de) => '${de} pays you', teTocaPagar: (String para) => 'You pay ${para}', enPaz: 'Everyone is settled up.', cerrar: 'Close group', reabrir: 'Reopen', cerrado: 'Closed', gastos: 'Expenses', vacio: 'Create a group for your next trip or outing.'), suscripciones: TextosCapitalSuscripciones(titulo: 'Subscriptions & groceries', sub: 'The radar for what charges itself and the grocery comparison.', pestanas: <String, String>{'radar': 'Subscription radar', 'mercado': 'Grocery comparison'}, nueva: 'New subscription', editar: 'Edit subscription', ciclos: <String, String>{'weekly': 'Weekly', 'monthly': 'Monthly', 'quarterly': 'Quarterly', 'semiannual': 'Every six months', 'yearly': 'Yearly'}, proximoCobro: 'Next charge', finPrueba: 'Free trial ends', avisar: 'Notify days before', alAno: 'Per year', totalAnual: 'You spend per year on subscriptions', cobrar: 'Record the charge', cancelar: 'Mark as cancelled', reactivar: 'Reactivate', cancelada: 'Cancelled', prueba: 'Free trial', detectadas: 'Possible subscriptions', detectadasSub: 'Charges that repeat in your transactions and are not on the radar yet.', veces: (int n) => '${n} charges', agregar: 'Add to radar', vacio: 'No subscriptions. Add them so no charge takes you by surprise.'), mercado: TextosCapitalMercado(buscar: 'Search product', nuevoPrecio: 'Record price', producto: 'Product', marca: 'Brand', unidad: 'Unit', unidades: <String, String>{'g': 'Grams', 'ml': 'Milliliters', 'unit': 'Units'}, unidadCorta: <String, String>{'g': 'g', 'ml': 'ml', 'unit': 'u'}, tienda: 'Store', cantidad: 'Quantity in the package', codigo: 'Barcode', mejor: 'Cheapest per unit', porUnidad: (String precio, String unidad) => '${precio} per ${unidad}', porCien: (String precio, String unidad) => '${precio} per 100 ${unidad}', variacion: (String pct) => 'Change since the first price: ${pct}', historial: 'Price history', vacio: 'Record prices when you shop and compare per unit across stores.'), laboratorio: TextosCapitalLaboratorio(plazoResultado: 'Term', titulo: 'Financial lab', sub: 'Calculators to decide with numbers.', pestanas: <String, String>{'amortizacion': 'Amortization', 'compuesto': 'Compound interest', 'abono': 'Extra principal', 'cdt': 'Term deposit', 'divisas': 'Currency converter'}, capital: 'Principal', plazo: 'Term (months)', extraMensual: 'Extra monthly payment', cuota: 'Payment', saldoPorAno: 'Left to pay each year', totalIntereses: 'Total interest', mes: 'Month', interes: 'Interest', abonoCapital: 'Principal', saldo: 'Balance', inicial: 'Initial amount', aporte: 'Monthly contribution', anos: 'Years', final_: 'Final value', aportado: 'Contributed', rendimiento: 'Return', saldoActual: 'Current balance', mesesRestantes: 'Months left', abono: 'One-off payment', reducirPlazo: 'If you shorten the term', reducirCuota: 'If you lower the payment', mesesMenos: (int antes, int despues) => 'From ${antes} to ${_pl(despues, 'month', 'months')}', ahorro: (String monto) => 'You save ${monto} in interest', cuotaNueva: (String monto) => 'New payment: ${monto}', dias: 'Term (days)', rendimientoBruto: 'Gross return', de: 'From', a: 'To', resultado: 'Result', sinTasa: 'There is no rate between these currencies. Enter it or update it online.', tasas: 'Exchange rates', tasa: (String moneda, String base) => '1 ${moneda} in ${base}', fijar: 'Save rate', origen: <String, String>{'manual': 'Manual', 'online': 'Online'}), wrapped: TextosCapitalWrapped(titulo: 'Your year in money', sub: 'Your summary, available all year round.', ano: 'Year', ganaste: 'You earned', gastaste: 'You spent', ahorraste: (String pct) => 'You saved ${pct} of what you earned', movimientos: (int n) => '${_pl(n, 'transaction', 'transactions')} recorded', topCategorias: 'Where you spent the most', topComercios: 'Your usual places', vecesComercio: (int n) => (n == 1 ? 'once' : '${n} times'), mesMasCaro: 'Your most expensive month', mesMasAhorrador: 'Your best saving month', metas: (int n) => (n == 1 ? 'You achieved 1 goal' : 'You achieved ${n} goals'), deudas: (int n) => (n == 1 ? 'You paid off 1 debt' : 'You paid off ${n} debts'), intereses: 'You paid in interest', suscripciones: 'Your subscriptions cost per year', diaFavorito: 'The day you spend the most', diasSemana: <String>['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'], vacio: 'No transactions that year.'));

final TextosCapital textosPt = TextosCapital(monedas: <String, String>{'COP': 'Peso colombiano', 'USD': 'Dólar americano', 'EUR': 'Euro', 'MXN': 'Peso mexicano', 'BRL': 'Real brasileiro', 'ARS': 'Peso argentino', 'CLP': 'Peso chileno', 'PEN': 'Sol peruano', 'UYU': 'Peso uruguaio', 'GTQ': 'Quetzal', 'CRC': 'Colón costarriquenho', 'DOP': 'Peso dominicano'}, comun: TextosCapitalComun(nuevo: 'Novo', monto: 'Valor', moneda: 'Moeda', fecha: 'Data', nombre: 'Nome', notas: 'Notas', nota: 'Nota', descripcion: 'Descrição', cuenta: 'Conta', categoria: 'Categoria', bolsillo: 'Envelope', ninguno: 'Nenhum', ninguna: 'Nenhuma', sinCategoria: 'Sem categoria', tasaEa: 'Taxa efetiva anual (%)', dia: 'Dia', meses: (int n) => (n == 1 ? '1 mês' : '${n} meses'), dias: (int n) => (n == 1 ? '1 dia' : '${n} dias'), enDias: (int n) => (n == 0 ? 'hoje' : n == 1 ? 'amanhã' : 'em ${n} dias'), haceDias: (int n) => (n == 1 ? 'há 1 dia' : 'há ${n} dias'), total: 'Total', saldo: 'Saldo', pagado: 'Pago', pendiente: 'Pendente', guardar: 'Salvar', crear: 'Criar', editar: 'Editar', eliminar: 'Excluir', archivar: 'Arquivar', desarchivar: 'Recuperar', compartir: 'Copiar para compartilhar', copiado: 'Copiado. Já pode colar em uma mensagem.', acciones: 'Ações', verTodo: 'Ver tudo', calcular: 'Calcular', actualizar: 'Atualizar', enLinea: 'Atualizar on-line', actualizadas: (int n) => (n == 1 ? '1 atualizada.' : '${n} atualizadas.'), sinTasa: (String monedas) => 'Sem taxa de câmbio para ${monedas}: não entram no total.', faltaTasa: 'Falta a taxa de câmbio para saber quanto você já tem.', obligatorio: 'Obrigatório', ea: 'a.a.', subir: 'Subir', bajar: 'Descer'), perfil: TextosCapitalPerfil(pestanas: <String, String>{'dinero': 'Seu dinheiro', 'categorias': 'Categorias'}, paisMoneda: 'País e moeda', monedaAyuda: 'A moeda principal soma o patrimônio e o painel. Contas em outras moedas são convertidas com as taxas do laboratório.', colchon: 'Meses de gastos na reserva de emergência', colchonAyuda: 'A meta do envelope de emergência: seus gastos de um mês vezes este número.', discretos: 'Avisos discretos', discretosAyuda: 'As notificações não mostram valores nem nomes, só que há algo pendente.', categoriasSub: 'As categorias organizam suas movimentações. As de fábrica podem ser renomeadas, mas não excluídas.', nuevaCategoria: 'Nova categoria', editarCategoria: 'Editar categoria', icono: 'Ícone', tiposCategoria: <String, String>{'expense': 'Gastos', 'income': 'Receitas'}, archivadas: 'Arquivadas'), ajustes: TextosCapitalAjustes(horaResumen: 'Horário do resumo de vencimentos', diasAntes: 'Avisar com quantos dias de antecedência', queAvisar: 'Do que avisar', temas: <String, String>{'suscripciones': 'Cobranças de assinaturas', 'pruebasGratis': 'Fim de testes grátis', 'tarjetas': 'Fechamento e pagamento de cartões', 'deudas': 'Parcelas de dívidas', 'cuaderno': 'Parcelas a receber no Caderno', 'cdts': 'Vencimento de CDB'}, servicios: <String, String>{'cotizaciones': 'Preços de ações e ETF', 'cripto': 'Preços de criptomoedas', 'tasasDeCambio': 'Taxas de câmbio'}, posponer: 'Silenciar avisos por 1 hora', serviciosAyuda: 'Só se consultam preços públicos quando você pede, sem enviar seus valores nem credenciais de nenhuma corretora.'), bienvenida: TextosCapitalBienvenida(pasoDe: (int paso, int total) => 'Passo ${paso} de ${total}', sobreTi: 'Sobre você', sobreTiSub: 'Seu nome, sua moeda e seu país. Tudo fica neste computador.', nombre: 'Seu nome', moneda: 'Moeda principal', pais: 'País', nomina: 'Quando você recebe', nominaSub: 'Os dias do mês em que você recebe. Com eles o salário é distribuído e os compromissos até o próximo pagamento são calculados.', diasDePago: 'Dias de pagamento', agregarDia: 'Adicionar dia', quitarDia: (int d) => 'Remover o dia ${d}', cuentas: 'Suas contas', cuentasSub: 'Com quanto você começa em cada uma. Pode adicionar mais depois, inclusive cartões de crédito.', agregarCuenta: 'Adicionar conta', quitarCuenta: 'Remover esta conta', efectivo: 'Dinheiro', cuentaBancaria: 'Conta bancária', empezar: 'Começar', empezarSub: 'Três passos curtos: você, quando recebe e suas contas.', telefono: 'Trazer do celular', telefonoSub: 'Suas contas e transações do NB Capital Mobile, pela sua própria rede.', copia: 'Restaurar um backup', copiaSub: 'Tudo o que você salvou em outro computador, exatamente como estava.', atras: 'Voltar', siguiente: 'Avançar', crear: 'Começar a usar o NB Capital'), paises: <String, String>{'CO': 'Colômbia', 'MX': 'México', 'AR': 'Argentina', 'CL': 'Chile', 'PE': 'Peru', 'EC': 'Equador', 'UY': 'Uruguai', 'BR': 'Brasil', 'ES': 'Espanha', 'US': 'Estados Unidos', 'GT': 'Guatemala', 'CR': 'Costa Rica', 'DO': 'República Dominicana', 'PA': 'Panamá', 'VE': 'Venezuela', 'BO': 'Bolívia', 'PY': 'Paraguai', 'ZZ': 'Outro'}, panel: TextosCapitalPanel(saludoManana: 'Bom dia', saludoTarde: 'Boa tarde', saludoNoche: 'Boa noite', sub: 'Seu dinheiro num relance.', patrimonio: 'Patrimônio líquido', activos: 'O que você tem', pasivos: 'O que você deve', flujoMes: 'Este mês', ingresos: 'Receitas', gastos: 'Gastos', ahorro: 'Poupança', porAsignar: 'A distribuir nos envelopes', asignar: 'Distribuir', colchon: 'Reserva de emergência', colchonMeses: (String m) => '${m} ${m == '1' ? 'mês' : 'meses'} de gastos', colchonMeta: (int m) => 'Meta: ${_pl(m, 'mês', 'meses')}', otrasCategorias: (int n, String m) => '${n == 1 ? 'Outra categoria' : 'Outras ${n} categorias'}: ${m}', porCategoria: 'Para onde vai o dinheiro este mês', sinGastos: 'Ainda não há gastos este mês.', tendencia: 'Últimos meses', vencimientos: 'O que vem por aí', sinVencimientos: 'Nada vence nas próximas duas semanas.', hallazgos: 'Descobertas', sinHallazgos: 'Nada estranho nas suas movimentações recentes.', verMovimientos: 'Ver essas transações', revisarCargos: 'Revisar as duas cobranças', fuga: (String comercio, int veces) => 'Vazamento invisível: ${comercio}, ${veces} vezes em três meses', fugaAnual: (String monto) => 'No ano seriam ${monto}', duplicado: (String comercio) => 'Possível cobrança duplicada em ${comercio}', duplicadoDetalle: (String monto, String fecha) => 'Duas cobranças de ${monto} perto de ${fecha}', inflacion: (String categoria) => 'Sua inflação pessoal em ${categoria}', inflacionDetalle: (String pct) => 'Você gasta ${pct} a mais que há um ano no mesmo período', primerMovimiento: 'Registre sua primeira movimentação', primerMovimientoSub: 'Ou importe o extrato do seu banco: o NB Capital o lê neste computador e não o envia a lugar nenhum.', inflacionTitulo: 'Sua inflação pessoal', inflacionSub: 'O que você gasta por categoria nos últimos 3 meses frente aos mesmos meses do ano passado.', agenda: 'Próximos 45 dias', verAgenda: 'Ver os próximos 45 dias', tasaAhorro: 'Taxa de poupança', ahorrado: 'poupado', composicion: 'O que você tem frente ao que deve', atajos: 'Atalhos', simular: 'Simular um crédito'), vencimientos: <String, String>{'suscripcion': 'Cobrança de assinatura', 'pruebaGratis': 'Termina o teste grátis', 'corteTarjeta': 'Fechamento do cartão', 'pagoTarjeta': 'Pagamento do cartão', 'cuotaDeuda': 'Parcela de dívida', 'cobroCuaderno': 'Parcela a receber', 'vencimientoCdt': 'Vence o CDB'}, movimientos: TextosCapitalMovimientos(titulo: 'Movimentações', sub: 'Tudo o que entra e sai, de todas as suas contas.', nuevo: 'Nova movimentação', editar: 'Editar movimentação', tipo: 'Tipo', desde: 'De', hasta: 'Até', importar: 'Importar extrato', factura: 'Ler nota fiscal eletrônica', buscar: 'Buscar por descrição ou estabelecimento', todas: 'Todas', todos: 'Todos', todasCategorias: 'Todas', tipos: <String, String>{'income': 'Receita', 'expense': 'Gasto', 'transfer': 'Transferência', 'adjustment': 'Ajuste'}, comercio: 'Estabelecimento', hacia: 'Para a conta', cuotas: 'Parcelas', pendienteCheck: 'Ainda não aparece no banco', otraMoneda: (String moneda) => 'Aqui aparecem só as suas contas em ${moneda}. Para trocar de moeda, registre um ajuste em cada conta: o que sai de uma e o que chega à outra.', sinDestino: (String moneda) => 'Você não tem outra conta em ${moneda} para transferir.', elegirDestino: 'Escolha a conta que recebe o dinheiro.', masCategorias: 'Mais categorias', menosCategorias: 'Menos categorias', masDetalles: 'Mais detalhes', vacio: 'Não há movimentações com estes filtros.', vacioTodo: 'Ainda não há movimentações.', vacioTodoTexto: 'Registre a primeira ou importe o extrato do seu banco: ele é lido neste dispositivo.', seleccionados: (int n) => (n == 1 ? '1 selecionada' : '${n} selecionadas'), recategorizar: 'Mudar categoria', borrarSeleccion: 'Excluir selecionadas', borrarMensaje: (int n) => n == 1 ? 'Esta movimentação será excluída.' : '${n} movimentações serão excluídas.', origen: <String, String>{'manual': 'Manual', 'import': 'Extrato', 'receipt': 'Recibo', 'qr_dian': 'Nota eletrônica', 'voice': 'Voz', 'hub': 'NB Hub'}, mas: 'Carregar mais', porCategoria: 'Por categoria neste período', deTotal: (int n, int total) => '${n} de ${total}'), importar: TextosCapitalImportar(claveTitulo: 'Este extrato pede uma senha', claveTexto: 'Muitos bancos usam o número do seu documento. Ela só serve para abrir o arquivo agora e não é salva.', clave: 'Senha do arquivo', claveMal: 'Essa senha não abre este arquivo.', abrir: 'Abrir extrato', invertirTodo: 'Inverter todos os sinais', sinMovimientos: 'Nenhuma transação foi encontrada nesse arquivo. Tente o CSV ou OFX que seu banco oferece.', titulo: 'Importar extrato', sub: 'CSV, OFX ou PDF do seu banco. É lido neste computador; o arquivo não sai dele.', cuenta: 'Conta do extrato', elegir: 'Escolher arquivo', dialogo: 'Escolher o extrato do banco', vista: (int n, String archivo) => '${_pl(n, 'movimentação', 'movimentações')} em ${archivo}', ignoradas: (int n) => n == 1 ? '1 linha não pôde ser lida.' : '${n} linhas não puderam ser lidas.', anotada: (String d) => 'Você já tem: ${d}', yaEstaba: 'Já importada', invertir: 'Inverter sinal', todas: 'Marcar todas', ninguna: 'Desmarcar todas', confirmar: (int n) => n == 0 ? 'Nada para importar' : n == 1 ? 'Importar 1 movimentação' : 'Importar ${n} movimentações', hecho: (int n) => n == 1 ? '1 movimentação importada.' : '${n} movimentações importadas.', descartar: 'Descartar'), factura: TextosCapitalFactura(titulo: 'Nota fiscal eletrônica', sub: 'Escolha a foto do QR code da nota, o cupom em PDF ou texto, ou cole o texto. É lido aqui, sem conexão.', foto: 'Escolher foto do QR', dialogo: 'Escolher a foto do QR code', texto: 'Texto do QR ou do cupom', leer: 'Ler texto', noLeida: 'Nenhuma nota foi encontrada nesse código.', numero: 'Número', emisor: 'CNPJ/NIT do emissor', iva: 'Imposto', usar: 'Registrar como gasto', ticket: 'Escolher cupom (PDF ou texto)', dialogoTicket: 'Escolher o cupom da compra', comercio: 'Estabelecimento'), cuentas: TextosCapitalCuentas(titulo: 'Contas e produtos', sub: 'Contas, cartões de crédito e CDB.', pestanas: <String, String>{'cuentas': 'Contas', 'tarjetas': 'Cartões de crédito', 'cdts': 'CDB'}, nueva: 'Nova conta', editar: 'Editar conta', tipos: <String, String>{'cash': 'Dinheiro', 'bank': 'Conta bancária', 'savings': 'Poupança', 'credit_card': 'Cartão de crédito', 'digital_wallet': 'Carteira digital', 'investment': 'Investimento', 'loan': 'Empréstimo'}, entidad: 'Instituição', saldoInicial: 'Saldo inicial', cupo: 'Limite', diaCorte: 'Dia de fechamento', diaPago: 'Dia de vencimento', cuotaManejo: 'Anuidade mensal', ultimosCuatro: 'Últimos quatro dígitos', enPatrimonio: 'Conta no patrimônio líquido', archivadas: 'Mostrar arquivadas', vacio: 'Ainda não há contas.', borrarMensaje: 'Só é possível excluir uma conta sem movimentações. Se tiver, arquive-a.'), tarjetas: TextosCapitalTarjetas(vacio: 'Adicione uma conta do tipo cartão de crédito para ver as previsões.', deuda: 'Fatura', uso: 'Uso do limite', proximoCorte: 'Próximo fechamento', proximoPago: 'Vencimento', diaOptimo: 'Melhor dia de compra', diaOptimoSub: 'O que você comprar nesse dia tem o maior prazo até o pagamento.', graciaHoy: (int n) => 'Se comprar hoje, paga em ${_pl(n, 'dia', 'dias')}', manejoAnual: 'Anuidade por ano', simulador: 'Parcelado ou à vista', simuladorSub: 'Quanto custa de verdade parcelar uma compra.', compra: 'Valor da compra', numeroCuotas: 'Número de parcelas', cuotaMensual: 'Parcela mensal', totalPagado: 'Total pago', intereses: 'Juros', avance: 'Saques em dinheiro', avanceSub: 'Um saque no crédito cobra juros desde o primeiro dia e costuma ter uma tarifa por saque.', montoAvance: 'Valor do saque', comision: 'Tarifa por saque', sobrecosto: (String pct) => 'Você paga ${pct} a mais do que recebe.'), cdts: TextosCapitalCdts(nuevo: 'Novo CDB', vacio: 'Nenhum CDB registrado.', entidad: 'Instituição', capital: 'Capital', plazo: 'Prazo (dias)', retencion: 'Imposto retido (%)', apertura: 'Aplicação', vence: 'Vence', renovacion: 'Renovação automática', bruto: 'Rendimento bruto', retenido: 'Imposto', neto: 'Rendimento líquido', cerrar: 'Marcar como resgatado', reabrir: 'Reabrir', cerrado: 'Resgatado'), bolsillos: TextosCapitalBolsillos(titulo: 'Envelopes', sub: 'Cada real com uma função. O que entra é distribuído; o que sai, sai de um envelope.', nuevo: 'Novo envelope', editar: 'Editar envelope', tipos: <String, String>{'spending': 'Gasto do mês', 'savings': 'Poupança', 'emergency': 'Emergências', 'goal': 'Meta'}, metaMensual: 'Valor mensal', acumula: 'O que sobra passa para o mês seguinte', disponible: 'Disponível', gastadoMes: 'Gasto este mês', promedio: 'Média de 3 meses', porAsignar: 'A distribuir', porAsignarSub: 'Dinheiro das suas contas que ainda não está em nenhum envelope.', mover: 'Mover dinheiro', desde: 'De', hacia: 'Para', sinAsignar: 'Sem envelope', reparto: 'Distribuir salário', repartoSub: 'Digite o que recebeu: é distribuído com suas regras em um clique.', recibido: 'Valor recebido', vistaPrevia: 'Ficaria assim', repartir: 'Distribuir agora', reglas: 'Regras de distribuição', reglasSub: 'Primeiro os valores fixos, depois as porcentagens e, por último, o que sobrar.', modos: <String, String>{'fixed': 'Valor fixo', 'percent': 'Porcentagem', 'remainder': 'O que sobrar'}, valor: 'Valor', agregarRegla: 'Adicionar regra', sugerencias: 'Sugestões de redistribuição', sugerencia: (String nombre, String actual, String sugerida) => '${nombre}: você reserva ${actual} e gasta em média ${sugerida}.', aplicar: 'Aplicar', vacio: 'Crie seu primeiro envelope: mercado, transporte, poupança…'), metas: TextosCapitalMetas(titulo: 'Metas e desejos', sub: 'Seu quadro de sonhos e o semáforo do que você quer comprar.', pestanas: <String, String>{'tablero': 'Quadro de metas', 'deseos': 'Semáforo de desejos'}, nueva: 'Nova meta', editar: 'Editar meta', titulo_: 'O que você quer conquistar', historia: 'Por que isso importa', objetivo: 'Quanto você precisa', ahorrado: 'Guardado', fechaLimite: 'Para quando', ritmo: 'Aportes', ritmos: <String, String>{'weekly': 'Semanais', 'monthly': 'Mensais'}, aporte: (String monto, String ritmo) => 'Aporte ${monto} ${ritmo}', ritmoTexto: <String, String>{'weekly': 'por semana', 'monthly': 'por mês'}, imagen: 'Pôr imagem', dialogoImagen: 'Escolher a imagem da meta', lograda: 'Conquistada', marcarLograda: 'Marcar como conquistada', hitos: 'Marcos', nuevoHito: 'Novo marco', vacio: 'Seu quadro está vazio. Coloque aqui o que você sonha: uma viagem, uma casa, sua liberdade.', mover: 'Arraste as metas para organizar seu quadro.', moverConTeclado: 'Mova com as setas'), deseos: TextosCapitalDeseos(nuevo: 'Novo desejo', editar: 'Editar desejo', titulo: 'O que você quer comprar', precio: 'Preço', prioridad: 'Prioridade', nivel: 'Precisa ou quer', niveles: <String, String>{'need': 'Eu preciso', 'want': 'Eu quero'}, paraCuando: 'Para quando', luces: <String, String>{'verde': 'Pode comprar sem mexer nos seus compromissos', 'amarillo': 'Pode, mas ajustando', 'rojo': 'Ainda não', 'sinTasa': 'Falta a taxa de câmbio para comparar com o seu dinheiro'}, mesesPara: (int n) => (n <= 1 ? 'Você teria no próximo mês' : 'Você teria em ${n} meses'), comprado: 'Comprei', descartado: 'Não quero mais', vacio: 'Anote o que quer comprar e o semáforo dirá se é um bom momento.', explicacion: 'O semáforo olha seu dinheiro livre depois dos compromissos até o próximo pagamento e sua reserva de emergência.'), deudas: TextosCapitalDeudas(titulo: 'Dívidas', sub: 'O que você deve, quanto custa e o caminho mais curto para sair.', nueva: 'Nova dívida', editar: 'Editar dívida', tipos: <String, String>{'credit_card': 'Cartão de crédito', 'loan': 'Crédito pessoal', 'personal': 'Empréstimo particular', 'mortgage': 'Financiamento imobiliário', 'vehicle': 'Financiamento de veículo', 'student': 'Crédito estudantil'}, acreedor: 'Credor', capitalInicial: 'Valor original', saldoActual: 'Saldo atual', cuotaMinima: 'Parcela mínima', plazo: 'Prazo (meses)', inicio: 'Início', abonar: 'Registrar pagamento', extra: 'Do pagamento, amortização extra', desdeCuenta: 'Pago com', avance: (String pct) => '${pct} pago', interesesPagados: 'Juros pagos', vacio: 'Nenhuma dívida registrada. Se tiver, anote para ver como sair mais rápido.', estrategia: 'Descompressor de dívidas', estrategiaSub: 'Quanto você pode destinar por mês e em que ordem pagar.', presupuesto: 'Orçamento mensal para dívidas', bolaDeNieve: 'Bola de neve', bolaDeNieveSub: 'Primeiro a menor: vitórias rápidas.', avalancha: 'Avalanche', avalanchaSub: 'Primeiro a mais cara: menos juros.', libreEn: (String meses) => 'Livre de dívidas em ${meses}', interesesTotales: 'Juros totais', noAlcanza: 'Esse orçamento não cobre os juros: as dívidas cresceriam.', orden: 'Ordem de pagamento', liquidadaEn: (int mes) => 'Quitada no mês ${mes}', comparar: (int meses, String monto) => 'A avalanche termina ${meses == 0 ? 'ao mesmo tempo' : '${_pl(meses, 'mês', 'meses')} antes'} e economiza ${monto} em relação à bola de neve.', impacto: 'Impacto de uma amortização extra', extraMensual: 'Amortização extra por mês', ahorras: (int meses, String monto) => 'Você termina ${_pl(meses, 'mês', 'meses')} antes e economiza ${monto} em juros.', cerrada: 'Quitada', ultimoPago: (String fecha) => 'Último pagamento: ${fecha}', deshacer: 'Desfazer o último pagamento', deshacerMensaje: 'O saldo da dívida volta a como estava antes desse pagamento e a despesa criada na sua conta é excluída.'), inversiones: TextosCapitalInversiones(titulo: 'Investimentos e bens', sub: 'Sua carteira, seus imóveis e quanto rendem.', pestanas: <String, String>{'portafolio': 'Carteira', 'activos': 'Bens e aluguéis'}, nueva: 'Novo investimento', editar: 'Editar investimento', simbolo: 'Código', tipos: <String, String>{'stock': 'Ação', 'etf': 'ETF', 'crypto': 'Cripto', 'fund': 'Fundo', 'other': 'Outro'}, cotizacionEnLinea: 'Atualizar o preço on-line', cotizacionEnLineaSub: 'Só o código vai para a fonte pública de preços. Nunca credenciais.', operar: 'Registrar operação', lados: <String, String>{'buy': 'Compra', 'sell': 'Venda', 'dividend': 'Dividendo', 'fee': 'Taxa'}, cantidad: 'Quantidade', precio: 'Preço', comision: 'Taxa', precioManual: 'Definir preço atual', posicion: 'Posição', costoPromedio: 'Preço médio', costoTotal: 'Custo total', valorActual: 'Valor atual', noRealizada: 'Ganho não realizado', realizada: 'Ganho realizado', dividendos: 'Dividendos', peso: 'Peso na carteira', precioDel: (String fecha) => 'Preço de ${fecha}', sinPrecio: 'Sem preço atual', operaciones: 'Operações', vacio: 'Registre suas ações, ETF ou cripto para ver preço médio e ganhos.', ningunaEnLinea: 'Nenhum preço foi atualizado: só são consultados os investimentos com a atualização on-line ativada.', actualizarPrecios: 'Atualizar preços on-line'), activos: TextosCapitalActivos(nuevo: 'Novo bem', editar: 'Editar bem', tipos: <String, String>{'property': 'Imóvel', 'vehicle': 'Veículo', 'equipment': 'Equipamento', 'other': 'Outro'}, valor: 'Valor estimado', adquirido: 'Adquirido', enArriendo: 'Alugado', registrar: 'Registrar receita ou despesa', registros: <String, String>{'income': 'Aluguel ou receita', 'maintenance': 'Manutenção', 'tax': 'Imposto', 'insurance': 'Seguro', 'fee': 'Condomínio', 'other': 'Outro'}, ingresos12: 'Receitas em 12 meses', egresos12: 'Despesas em 12 meses', rentabilidad: 'Rentabilidade líquida anual', vacio: 'Nenhum bem registrado.'), cuaderno: TextosCapitalCuaderno(titulo: 'O Caderno', sub: 'Empréstimos e vendas parceladas: para quem, quanto, quando pagam você.', clientes: 'Clientes', nuevoCliente: 'Novo cliente', editarCliente: 'Editar cliente', telefono: 'Telefone', nuevoAcuerdo: 'Novo empréstimo ou venda', tipos: <String, String>{'loan': 'Empréstimo', 'sale': 'Venda parcelada'}, queFue: 'O que foi', valor: 'Valor', interes: 'Juros totais (%)', cuotas: 'Número de parcelas', cadaDias: 'A cada quantos dias', primeraCuota: 'Data de início', aCobrar: 'A receber', abonar: 'Registrar pagamento', abonos: 'Pagamentos', calendario: 'Calendário de parcelas', cuota: (int n) => 'Parcela ${n}', vencidas: (int n) => (n == 1 ? '1 parcela vencida' : '${n} parcelas vencidas'), alDia: 'Em dia', saldado: 'Quitado', reciboPdf: 'Recibo em PDF', reciboDialogo: 'Salvar o recibo', reciboImagen: 'Copiar recibo como imagem', imagenCopiada: 'Imagem copiada. Cole no chat do cliente.', imagenFallo: 'Não foi possível copiar a imagem neste computador. Use o PDF.', reciboTexto: 'Copiar recibo como texto', vencida: 'Vencida', archivados: 'Ver arquivados', reciboNombre: (String cliente) => 'Recibo ${cliente}.pdf', reciboGuardado: 'Recibo salvo.', totalPorCobrar: 'Total a receber', vacio: 'Anote para quem você empresta ou vende parcelado e pare de guardar as contas de cabeça.', sinAcuerdos: 'Este cliente não tem empréstimos nem vendas.', elige: 'Escolha um cliente para ver as contas dele.', imagen: <String, String>{'de': 'De', 'para': 'Para', 'generado': 'Gerado com o NB Capital'}), grupos: TextosCapitalGrupos(titulo: 'Gastos compartilhados', sub: 'Viagens, saídas e convivência: quem pagou o quê e quem deve a quem.', nuevo: 'Novo grupo', tipos: <String, String>{'trip': 'Viagem', 'outing': 'Saída', 'home': 'Convivência'}, integrantes: 'Participantes', integrantesAyuda: 'Um por linha. Você já está incluído.', agregarIntegrante: 'Adicionar participante', yo: 'Você', gasto: 'Novo gasto', pago: 'Pagou', reparto: 'Como se divide', iguales: 'Em partes iguais', exactos: 'Valores exatos', entre: 'Entre', faltan: (String monto) => 'Faltam ${monto} para dividir', sobran: (String monto) => 'Sobram ${monto}', pagado: 'Pagou', leToca: 'Parte', saldo: 'Saldo', paraSaldar: 'Para acertar as contas', transferencia: (String de, String para) => '${de} paga a ${para}', teTocaRecibir: (String de) => '${de} te paga', teTocaPagar: (String para) => 'Você paga a ${para}', enPaz: 'Todos estão quites.', cerrar: 'Fechar grupo', reabrir: 'Reabrir', cerrado: 'Fechado', gastos: 'Gastos', vacio: 'Crie um grupo para sua próxima viagem ou saída.'), suscripciones: TextosCapitalSuscripciones(titulo: 'Assinaturas e mercado', sub: 'O radar do que é cobrado sozinho e o comparador do supermercado.', pestanas: <String, String>{'radar': 'Radar de assinaturas', 'mercado': 'Comparador do mercado'}, nueva: 'Nova assinatura', editar: 'Editar assinatura', ciclos: <String, String>{'weekly': 'Semanal', 'monthly': 'Mensal', 'quarterly': 'Trimestral', 'semiannual': 'Semestral', 'yearly': 'Anual'}, proximoCobro: 'Próxima cobrança', finPrueba: 'Fim do teste grátis', avisar: 'Avisar dias antes', alAno: 'Por ano', totalAnual: 'Você gasta por ano em assinaturas', cobrar: 'Registrar a cobrança', cancelar: 'Marcar como cancelada', reactivar: 'Reativar', cancelada: 'Cancelada', prueba: 'Teste grátis', detectadas: 'Possíveis assinaturas', detectadasSub: 'Cobranças que se repetem nas suas movimentações e ainda não estão no radar.', veces: (int n) => '${n} cobranças', agregar: 'Adicionar ao radar', vacio: 'Sem assinaturas. Anote-as para que nenhuma cobrança te surpreenda.'), mercado: TextosCapitalMercado(buscar: 'Buscar produto', nuevoPrecio: 'Anotar preço', producto: 'Produto', marca: 'Marca', unidad: 'Unidade', unidades: <String, String>{'g': 'Gramas', 'ml': 'Mililitros', 'unit': 'Unidades'}, unidadCorta: <String, String>{'g': 'g', 'ml': 'ml', 'unit': 'un'}, tienda: 'Loja', cantidad: 'Quantidade na embalagem', codigo: 'Código de barras', mejor: 'Mais barato por unidade', porUnidad: (String precio, String unidad) => '${precio} por ${unidad}', porCien: (String precio, String unidad) => '${precio} por 100 ${unidad}', variacion: (String pct) => 'Variação desde o primeiro preço: ${pct}', historial: 'Histórico de preços', vacio: 'Anote preços quando comprar e compare por unidade entre lojas.'), laboratorio: TextosCapitalLaboratorio(plazoResultado: 'Prazo', titulo: 'Laboratório financeiro', sub: 'Calculadoras para decidir com números.', pestanas: <String, String>{'amortizacion': 'Amortização', 'compuesto': 'Juros compostos', 'abono': 'Amortização extra', 'cdt': 'CDB', 'divisas': 'Conversor de moedas'}, capital: 'Capital', plazo: 'Prazo (meses)', extraMensual: 'Amortização extra mensal', cuota: 'Parcela', saldoPorAno: 'Quanto falta pagar a cada ano', totalIntereses: 'Total de juros', mes: 'Mês', interes: 'Juros', abonoCapital: 'Amortização', saldo: 'Saldo', inicial: 'Valor inicial', aporte: 'Aporte mensal', anos: 'Anos', final_: 'Valor final', aportado: 'Aportado', rendimiento: 'Rendimento', saldoActual: 'Saldo atual', mesesRestantes: 'Meses restantes', abono: 'Amortização única', reducirPlazo: 'Se reduzir o prazo', reducirCuota: 'Se reduzir a parcela', mesesMenos: (int antes, int despues) => 'De ${antes} para ${_pl(despues, 'mês', 'meses')}', ahorro: (String monto) => 'Você economiza ${monto} em juros', cuotaNueva: (String monto) => 'Nova parcela: ${monto}', dias: 'Prazo (dias)', rendimientoBruto: 'Rendimento bruto', de: 'De', a: 'Para', resultado: 'Resultado', sinTasa: 'Não há taxa entre estas moedas. Digite-a ou atualize on-line.', tasas: 'Taxas de câmbio', tasa: (String moneda, String base) => '1 ${moneda} em ${base}', fijar: 'Salvar taxa', origen: <String, String>{'manual': 'Manual', 'online': 'On-line'}), wrapped: TextosCapitalWrapped(titulo: 'Seu ano em dinheiro', sub: 'Seu resumo, disponível o ano todo.', ano: 'Ano', ganaste: 'Você ganhou', gastaste: 'Você gastou', ahorraste: (String pct) => 'Você guardou ${pct} do que ganhou', movimientos: (int n) => _pl(n, 'movimentação registrada', 'movimentações registradas'), topCategorias: 'Onde você mais gastou', topComercios: 'Seus lugares de sempre', vecesComercio: (int n) => (n == 1 ? '1 vez' : '${n} vezes'), mesMasCaro: 'Seu mês mais caro', mesMasAhorrador: 'Seu mês mais econômico', metas: (int n) => (n == 1 ? 'Você conquistou 1 meta' : 'Você conquistou ${n} metas'), deudas: (int n) => (n == 1 ? 'Você quitou 1 dívida' : 'Você quitou ${n} dívidas'), intereses: 'Você pagou em juros', suscripciones: 'Suas assinaturas custam por ano', diaFavorito: 'O dia em que você mais gasta', diasSemana: <String>['domingo', 'segunda-feira', 'terça-feira', 'quarta-feira', 'quinta-feira', 'sexta-feira', 'sábado'], vacio: 'Não há movimentações nesse ano.'));
