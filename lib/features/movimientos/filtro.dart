import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/dominio/categorias.dart';
import '../../core/dominio/cuentas.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/fechas.dart';
import '../../core/dominio/movimientos.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/iconos.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';

/// El filtro de Movimientos. Otras pantallas lo ponen antes de abrirla.
class FiltroController extends Notifier<FiltroMovimientos> {
  @override
  FiltroMovimientos build() => const FiltroMovimientos();

  void poner(FiltroMovimientos f) => state = f;
}

final NotifierProvider<FiltroController, FiltroMovimientos> filtroProvider =
    NotifierProvider<FiltroController, FiltroMovimientos>(FiltroController.new);

/// Todo un mes (`AAAA-MM`), de su primer a su último día.
FiltroMovimientos filtroDelMes(String mes, {int? categoria}) {
  final DateTime d = deClave('$mes-01')!;
  return FiltroMovimientos(
    categoria: categoria,
    desde: clave(d),
    hasta: clave(DateTime(d.year, d.month + 1, 0)),
  );
}

/// Un movimiento en una lista: categoría, cuenta y cifra con su signo.
class FilaMovimiento extends ConsumerWidget {
  const FilaMovimiento(
    this.m, {
    super.key,
    this.conFecha = true,
    this.alTocar,
    this.alMantener,
    this.marcada = false,
  });

  final Movimiento m;
  final bool conFecha;
  final VoidCallback? alTocar;
  final VoidCallback? alMantener;
  final bool marcada;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Categoria? cat = (ref.watch(categoriasProvider).value ?? const <CategoriaConUso>[])
        .where((CategoriaConUso c) => c.fila.id == m.categoryId)
        .firstOrNull
        ?.fila;
    final List<CuentaConSaldo> cuentas =
        ref.watch(cuentasProvider).value ?? const <CuentaConSaldo>[];
    String cuenta(int? id) =>
        cuentas.where((CuentaConSaldo c) => c.fila.id == id).firstOrNull?.fila.name ?? '';
    final String tipo = context.tc.movimientos.tipos[m.kind] ?? '';
    final String origen = m.counterAccountId == null
        ? cuenta(m.accountId)
        : '${cuenta(m.accountId)} → ${cuenta(m.counterAccountId)}';
    return FilaDinero(
      icono: cat == null ? iconoDeMovimiento(m.kind) : iconoDe(cat.icon),
      titulo: m.description.isNotEmpty ? m.description : (m.merchant ?? cat?.name ?? tipo),
      detalle: <String>[
        if (m.pending) context.tc.comun.pendiente,
        if (cat != null && cat.name != m.description) cat.name,
        origen,
      ].where((String s) => s.isNotEmpty).join(' · '),
      cifra: dinero(
        m.kind == 'expense' ? -m.amountMinor : m.amountMinor,
        m.currency,
        signo: m.kind == 'income',
      ),
      tonoCifra: m.kind == 'income' ? context.sc.success : null,
      detalleCifra: conFecha ? context.fechaCorta(m.occurredOn) : null,
      alTocar: alTocar ?? () => unawaited(context.push<void>('/nuevo?id=${m.id}')),
      alMantener: alMantener,
      marcada: marcada,
    );
  }
}
