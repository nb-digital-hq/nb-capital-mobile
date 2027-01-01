import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import '../shared/utils/current_date_provider.dart';
import 'database/app_database.dart';
import 'dominio/activos.dart';
import 'dominio/agenda.dart';
import 'dominio/bolsillos.dart';
import 'dominio/categorias.dart';
import 'dominio/cierre.dart';
import 'dominio/cuaderno.dart';
import 'dominio/cuentas.dart';
import 'dominio/deseos.dart';
import 'dominio/deudas.dart';
import 'dominio/dinero.dart';
import 'dominio/fechas.dart';
import 'dominio/grupos.dart';
import 'dominio/inversiones.dart';
import 'dominio/mercado.dart';
import 'dominio/metas.dart';
import 'dominio/mostrador.dart';
import 'dominio/movimientos.dart';
import 'dominio/panel.dart';
import 'dominio/partida_futuro.dart';
import 'dominio/productos.dart';
import 'dominio/rio.dart';
import 'dominio/suscripciones.dart';
import 'dominio/tasas.dart';

/// Lo que leen las pantallas. Cada lista se vuelve a calcular cuando cambia algo de la base
/// (también al sincronizar) o al pasar la medianoche.

/// Un número nuevo por cada cambio en los datos de la persona. Las preferencias de la
/// interfaz no cuentan: recordar un desplazamiento no recalcula el panel.
final StreamProvider<int> cambiosProvider = StreamProvider<int>((Ref ref) {
  final AppDatabase db = ref.watch(appDatabaseProvider);
  int n = 0;
  return db
      .tableUpdates(
        TableUpdateQuery.onAllTables(
          db.allTables.where(
            (TableInfo<Table, Object?> t) => t.actualTableName != db.uiPreferences.actualTableName,
          ),
        ),
      )
      .map((_) => ++n);
});

/// El perfil, con las cifras ya puestas en la costumbre de su país.
final StreamProvider<UserProfile?> perfilProvider = StreamProvider<UserProfile?>((Ref ref) {
  final AppDatabase db = ref.watch(appDatabaseProvider);
  return (db.select(db.userProfiles)
        ..orderBy([(UserProfiles t) => OrderingTerm.asc(t.id)])
        ..limit(1))
      .watchSingleOrNull()
      .map((UserProfile? p) {
        if (p != null) fijarFormato(pais: p.countryCode, moneda: p.baseCurrency);
        return p;
      });
});

FutureProvider<T> _lista<T>(Future<T> Function(AppDatabase db) leer) =>
    FutureProvider.autoDispose<T>((Ref ref) {
      ref
        ..watch(cambiosProvider)
        ..watch(currentDateProvider);
      return leer(ref.watch(appDatabaseProvider));
    });

final FutureProvider<ResumenPanel> panelProvider = _lista((AppDatabase db) => db.panel());
final FutureProvider<List<Vencimiento>> agendaProvider = _lista(
  (AppDatabase db) => db.proximosVencimientos(hoy(), 45),
);
final FutureProvider<List<CuentaConSaldo>> cuentasProvider = _lista(
  (AppDatabase db) => db.cuentas(conArchivadas: true),
);
final FutureProvider<List<CategoriaConUso>> categoriasProvider = _lista(
  (AppDatabase db) => db.categorias(),
);
final FutureProvider<List<BolsilloConUso>> bolsillosProvider = _lista(
  (AppDatabase db) => db.bolsillos(),
);
final FutureProvider<int> porAsignarProvider = _lista((AppDatabase db) => db.porAsignar());
final FutureProvider<List<Regla>> reglasProvider = _lista((AppDatabase db) => db.reglasDeNomina());
final FutureProvider<List<SugerenciaBolsillo>> sugerenciasProvider = _lista(
  (AppDatabase db) => db.sugerenciasDeBolsillos(),
);
final FutureProvider<List<EstadoTarjeta>> tarjetasProvider = _lista(
  (AppDatabase db) => db.tarjetas(),
);
final FutureProvider<List<CdtConRendimiento>> cdtsProvider = _lista((AppDatabase db) => db.cdts());
final FutureProvider<List<MetaConAvance>> metasProvider = _lista((AppDatabase db) => db.metas());
final FutureProvider<List<DeseoConLuz>> deseosProvider = _lista((AppDatabase db) => db.deseos());
final FutureProvider<List<DeudaConAvance>> deudasProvider = _lista((AppDatabase db) => db.deudas());
final FutureProvider<List<InversionConPosicion>> inversionesProvider = _lista(
  (AppDatabase db) => db.inversiones(),
);
final FutureProvider<List<ActivoConRenta>> activosProvider = _lista(
  (AppDatabase db) => db.activos(),
);
final FutureProvider<List<ClienteConSaldo>> clientesProvider = _lista(
  (AppDatabase db) => db.clientes(),
);
final FutureProvider<List<AcuerdoConAbonos>> acuerdosProvider = _lista(
  (AppDatabase db) => db.acuerdos(),
);
final FutureProvider<List<GrupoConCuentas>> gruposProvider = _lista(
  (AppDatabase db) => db.grupos(),
);
final FutureProvider<List<SuscripcionConCosto>> suscripcionesProvider = _lista(
  (AppDatabase db) => db.suscripciones(),
);
final FutureProvider<List<Candidata>> candidatasProvider = _lista(
  (AppDatabase db) => db.candidatasASuscripcion(),
);
final FutureProvider<List<ProductoConPrecios>> productosProvider = _lista(
  (AppDatabase db) => db.productos(),
);
final FutureProvider<List<Tasa>> tasasProvider = _lista((AppDatabase db) => db.tasas());

/// Los movimientos de un filtro, hasta [limite] filas.
typedef PedidoMovimientos = ({FiltroMovimientos filtro, int limite});

final movimientosProvider = FutureProvider.autoDispose.family<PaginaMovimientos, PedidoMovimientos>(
  (Ref ref, PedidoMovimientos p) {
    ref
      ..watch(cambiosProvider)
      ..watch(currentDateProvider);
    return ref.watch(appDatabaseProvider).movimientos(p.filtro, limite: p.limite);
  },
);

final tuAnoProvider = FutureProvider.autoDispose.family<TuAno, int>((Ref ref, int ano) {
  ref.watch(cambiosProvider);
  return ref.watch(appDatabaseProvider).tuAno(ano);
});

final FutureProvider<PartidaFuturo> partidaProvider = _lista(
  (AppDatabase db) => db.partidaDelFuturo(),
);
final FutureProvider<List<DecisionFutura>> decisionesProvider = _lista(
  (AppDatabase db) => db.decisionesFuturas(),
);
final FutureProvider<Negocio?> negocioProvider = _lista((AppDatabase db) => db.negocio());
final FutureProvider<List<Articulo>> articulosProvider = _lista((AppDatabase db) => db.articulos());

/// Lo que depende de un año, un mes o un periodo, calculado de nuevo con cada cambio.
FutureProviderFamily<T, P> _familia<T, P>(Future<T> Function(AppDatabase db, P p) leer) =>
    FutureProvider.autoDispose.family<T, P>((Ref ref, P p) {
      ref
        ..watch(cambiosProvider)
        ..watch(currentDateProvider);
      return leer(ref.watch(appDatabaseProvider), p);
    });

final FutureProviderFamily<Rio, int> rioProvider = _familia(
  (AppDatabase db, int ano) => db.rio(ano),
);

typedef TramoDeRama = ({String rama, String desde, String hasta});
final FutureProviderFamily<List<LugarDeRama>, TramoDeRama> lugaresDeRamaProvider = _familia(
  (AppDatabase db, TramoDeRama t) => db.lugaresDeRama(t.rama, t.desde, t.hasta),
);

/// `null` es el mes que toca cerrar.
final FutureProviderFamily<Cierre, String?> cierreProvider = _familia(
  (AppDatabase db, String? mes) => db.cierre(mes),
);

typedef PeriodoDeVentas = ({String desde, String hasta});
final FutureProviderFamily<List<Venta>, PeriodoDeVentas> ventasProvider = _familia(
  (AppDatabase db, PeriodoDeVentas p) => db.ventas(p.desde, p.hasta),
);
final FutureProviderFamily<ResumenDeVentas, PeriodoDeVentas> resumenDeVentasProvider = _familia(
  (AppDatabase db, PeriodoDeVentas p) => db.resumenDeVentas(p.desde, p.hasta),
);
final FutureProviderFamily<Caja, String> cajaProvider = _familia(
  (AppDatabase db, String dia) => db.caja(dia),
);
