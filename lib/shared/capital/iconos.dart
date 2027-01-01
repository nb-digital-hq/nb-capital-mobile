import 'package:material_ui/material_ui.dart';

import '../../core/dominio/agenda.dart';

/// Los iconos de categorías y bolsillos, con los mismos nombres que guarda el escritorio.
const Map<String, IconData> iconosCapital = <String, IconData>{
  'nomina': Icons.payments_outlined,
  'maletin': Icons.work_outline_rounded,
  'etiqueta': Icons.sell_outlined,
  'porcentaje': Icons.percent_rounded,
  'regalo': Icons.card_giftcard_rounded,
  'carrito': Icons.shopping_cart_outlined,
  'cubiertos': Icons.restaurant_rounded,
  'bombilla': Icons.lightbulb_outline_rounded,
  'senal': Icons.signal_cellular_alt_rounded,
  'bus': Icons.directions_bus_outlined,
  'carro': Icons.directions_car_outlined,
  'casa': Icons.home_outlined,
  'corazon': Icons.favorite_outline_rounded,
  'birrete': Icons.school_outlined,
  'camisa': Icons.checkroom_rounded,
  'boleto': Icons.confirmation_number_outlined,
  'huella': Icons.pets_rounded,
  'documento': Icons.description_outlined,
  'repetir': Icons.repeat_rounded,
  'moneda': Icons.monetization_on_outlined,
  'sobre': Icons.mail_outline_rounded,
  'billetera': Icons.account_balance_wallet_outlined,
  'metas': Icons.track_changes_rounded,
  'cuidado': Icons.monitor_heart_outlined,
  'banco': Icons.account_balance_outlined,
  'tarjeta': Icons.credit_card_rounded,
  'grupo': Icons.group_outlined,
  'otros': Icons.more_horiz_rounded,
};

/// Los que se pueden elegir, en el orden del escritorio.
final List<String> iconosElegibles = iconosCapital.keys
    .where((String k) => k != 'bombilla')
    .toList(growable: false);

/// El icono guardado; si esta versión no lo conoce, [alterno].
IconData iconoDe(String? nombre, {String alterno = 'otros'}) =>
    iconosCapital[nombre] ?? iconosCapital[alterno]!;

IconData iconoDeCuenta(String tipo) => switch (tipo) {
  'cash' => Icons.payments_outlined,
  'savings' => Icons.savings_outlined,
  'credit_card' => Icons.credit_card_rounded,
  'digital_wallet' => Icons.account_balance_wallet_outlined,
  'investment' => Icons.trending_up_rounded,
  'loan' => Icons.request_quote_outlined,
  _ => Icons.account_balance_outlined,
};

IconData iconoDeVencimiento(TipoVencimiento t) => switch (t) {
  TipoVencimiento.suscripcion => Icons.repeat_rounded,
  TipoVencimiento.pruebaGratis => Icons.hourglass_bottom_rounded,
  TipoVencimiento.corteTarjeta || TipoVencimiento.pagoTarjeta => Icons.credit_card_rounded,
  TipoVencimiento.cuotaDeuda => Icons.request_quote_outlined,
  TipoVencimiento.cobroCuaderno => Icons.menu_book_rounded,
  TipoVencimiento.vencimientoCdt => Icons.account_balance_outlined,
};

IconData iconoDeMovimiento(String tipo) => switch (tipo) {
  'income' => Icons.south_west_rounded,
  'transfer' => Icons.swap_horiz_rounded,
  'adjustment' => Icons.tune_rounded,
  _ => Icons.north_east_rounded,
};

/// El icono de una decisión de «Tu futuro».
IconData iconoDePlantilla(String id) => switch (id) {
  'car' => Icons.directions_car_outlined,
  'home' => Icons.home_outlined,
  'job' => Icons.work_outline_rounded,
  'pause' => Icons.pause_circle_outline_rounded,
  'child' => Icons.child_friendly_outlined,
  'study' => Icons.school_outlined,
  'trip' => Icons.flight_takeoff_rounded,
  'cut' => Icons.content_cut_rounded,
  'prepay' => Icons.request_quote_outlined,
  'buy' => Icons.shopping_cart_outlined,
  _ => Icons.receipt_long_outlined,
};
