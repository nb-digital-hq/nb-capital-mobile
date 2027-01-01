/// Etiquetas humanas y formato de los campos que aparecen en «Cambios en revisión».
///
/// Los nombres de columna del esquema compartido con el escritorio nunca se enseñan tal
/// cual: cada uno tiene su rótulo. Los campos técnicos no se muestran, porque no ayudan a
/// decidir qué versión conservar.
library;

import 'package:intl/intl.dart';

import '../dominio/dinero.dart';
import '../l10n/l10n.dart';

const Map<String, (String, String, String)> _rotulos = <String, (String, String, String)>{
  'achieved_at': ('Lograda el', 'Achieved on', 'Conquistada em'),
  'acquired_on': ('Adquirido el', 'Acquired on', 'Adquirido em'),
  'amount_minor': ('Monto', 'Amount', 'Valor'),
  'annual_rate_bp': ('Tasa efectiva anual', 'Annual effective rate', 'Taxa efetiva anual'),
  'archived': ('Archivado', 'Archived', 'Arquivado'),
  'as_of': ('Fecha de la tasa', 'Rate date', 'Data da taxa'),
  'auto_renew': ('Renovación automática', 'Automatic renewal', 'Renovação automática'),
  'balance_minor': ('Saldo', 'Balance', 'Saldo'),
  'barcode': ('Código de barras', 'Barcode', 'Código de barras'),
  'base': ('Moneda base', 'Base currency', 'Moeda base'),
  'base_currency': ('Moneda principal', 'Main currency', 'Moeda principal'),
  'bought_at': ('Comprado el', 'Bought on', 'Comprado em'),
  'brand': ('Marca', 'Brand', 'Marca'),
  'cadence': ('Ritmo de aportes', 'Contribution cadence', 'Ritmo de aportes'),
  'cancelled_on': ('Cancelada el', 'Cancelled on', 'Cancelada em'),
  'closed_at': ('Cerrado el', 'Closed on', 'Fechado em'),
  'contact': ('Contacto', 'Contact', 'Contato'),
  'cost_minor': ('Lo que cuesta', 'Cost', 'Custo'),
  'counted_minor': ('Contado en la caja', 'Counted in the till', 'Contado no caixa'),
  'country_code': ('País', 'Country', 'País'),
  'credit_limit_minor': ('Cupo', 'Credit limit', 'Limite'),
  'currency': ('Moneda', 'Currency', 'Moeda'),
  'cycle': ('Ciclo de cobro', 'Billing cycle', 'Ciclo de cobrança'),
  'day': ('Día', 'Day', 'Dia'),
  'deadline_on': ('Fecha límite', 'Deadline', 'Prazo'),
  'description': ('Descripción', 'Description', 'Descrição'),
  'discarded_at': ('Descartado el', 'Discarded on', 'Descartado em'),
  'discount_minor': ('Descuento', 'Discount', 'Desconto'),
  'discreet_notifications': ('Avisos discretos', 'Discreet notifications', 'Avisos discretos'),
  'done_at': ('Hecho el', 'Done on', 'Feito em'),
  'down_minor': ('Cuota inicial', 'Down payment', 'Entrada'),
  'due_day': ('Día de pago', 'Payment day', 'Dia de vencimento'),
  'due_on': ('Vence el', 'Due on', 'Vence em'),
  'emergency_months_goal': (
    'Meses de fondo de emergencia',
    'Emergency fund months',
    'Meses de reserva de emergência',
  ),
  'enabled': ('Se tiene en cuenta', 'Taken into account', 'Levada em conta'),
  'expected_minor': ('Debía haber en la caja', 'Expected in the till', 'Esperado no caixa'),
  'expense_minor': ('Gasto al mes', 'Monthly spending', 'Gasto por mês'),
  'extra_minor': ('Abono extra a capital', 'Extra toward principal', 'Amortização extra'),
  'fee_minor': ('Comisión', 'Fee', 'Taxa'),
  'frequency_days': ('Cada cuántos días', 'Every how many days', 'A cada quantos dias'),
  'handling_fee_minor': ('Cuota de manejo', 'Card fee', 'Anuidade'),
  'icon': ('Icono', 'Icon', 'Ícone'),
  'include_in_net_worth': ('En el patrimonio', 'In net worth', 'No patrimônio'),
  'income_minor': ('Ingreso al mes', 'Monthly income', 'Renda por mês'),
  'installments': ('Cuotas', 'Installments', 'Parcelas'),
  'institution': ('Entidad', 'Institution', 'Instituição'),
  'interest_bp': ('Interés', 'Interest', 'Juros'),
  'interest_minor': ('Intereses', 'Interest', 'Juros'),
  'is_me': ('Eres tú', 'It is you', 'É você'),
  'kind': ('Tipo', 'Type', 'Tipo'),
  'last_four': ('Últimos cuatro dígitos', 'Last four digits', 'Últimos quatro dígitos'),
  'last_price_at': ('Precio del', 'Price as of', 'Preço de'),
  'last_price_e8': ('Último precio', 'Last price', 'Último preço'),
  'lender': ('Acreedor', 'Lender', 'Credor'),
  'logo': ('Logo', 'Logo', 'Logo'),
  'low_stock': ('Avisar cuando queden', 'Notify when left', 'Avisar quando restarem'),
  'merchant': ('Comercio', 'Merchant', 'Estabelecimento'),
  'method': ('Cómo pagó', 'Payment method', 'Forma de pagamento'),
  'min_payment_minor': ('Cuota mínima', 'Minimum payment', 'Parcela mínima'),
  'mode': ('Modo', 'Mode', 'Modo'),
  'month': ('Mes', 'Month', 'Mês'),
  'monthly_minor': ('Al mes', 'Per month', 'Por mês'),
  'monthly_target_minor': ('Asignación mensual', 'Monthly allocation', 'Valor mensal'),
  'months': ('Meses', 'Months', 'Meses'),
  'name': ('Nombre', 'Name', 'Nome'),
  'need_level': ('Necesidad', 'Need', 'Necessidade'),
  'next_charge_on': ('Próximo cobro', 'Next charge', 'Próxima cobrança'),
  'note': ('Nota', 'Note', 'Nota'),
  'notes': ('Notas', 'Notes', 'Notas'),
  'observed_on': ('Fecha del precio', 'Price date', 'Data do preço'),
  'occurred_on': ('Fecha', 'Date', 'Data'),
  'once_minor': ('De una vez', 'One-time', 'De uma vez'),
  'opened_on': ('Apertura', 'Opened', 'Aplicação'),
  'opening_balance_minor': ('Saldo inicial', 'Opening balance', 'Saldo inicial'),
  'opening_minor': ('Con cuánto empezó la caja', 'Till opening amount', 'Valor inicial do caixa'),
  'paid_on': ('Pagado el', 'Paid on', 'Pago em'),
  'pending': ('Pendiente en el banco', 'Pending at the bank', 'Pendente no banco'),
  'phone': ('Teléfono', 'Phone', 'Telefone'),
  'photo': ('Foto', 'Photo', 'Foto'),
  'plan': ('Futuro A o B', 'Future A or B', 'Futuro A ou B'),
  'price_e8': ('Precio', 'Price', 'Preço'),
  'price_minor': ('Precio', 'Price', 'Preço'),
  'principal_minor': ('Capital', 'Principal', 'Capital'),
  'priority': ('Prioridad', 'Priority', 'Prioridade'),
  'quantity': ('Cantidad', 'Quantity', 'Quantidade'),
  'quantity_e8': ('Cantidad', 'Quantity', 'Quantidade'),
  'quote_online': ('Precio en línea', 'Online price', 'Preço on-line'),
  'rate': ('Tasa', 'Rate', 'Taxa'),
  'reason': ('Motivo', 'Reason', 'Motivo'),
  'remind_days_before': ('Avisar días antes', 'Notify days before', 'Avisar dias antes'),
  'rented': ('En arriendo', 'Rented out', 'Alugado'),
  'reviewed_on': ('Revisado el', 'Reviewed on', 'Revisado em'),
  'rollover': ('Acumula lo que sobra', 'Rolls over', 'Acumula o que sobra'),
  'scene': ('Ilustración', 'Illustration', 'Ilustração'),
  'share_bp': ('Parte del ingreso', 'Share of income', 'Parte da renda'),
  'share_minor': ('Parte', 'Share', 'Parte'),
  'side': ('Operación', 'Trade', 'Operação'),
  'sold_at': ('Vendido el', 'Sold on', 'Vendido em'),
  'source': ('Origen', 'Source', 'Origem'),
  'split_mode': ('Reparto', 'Split', 'Divisão'),
  'start_on': ('Inicio', 'Start', 'Início'),
  'started_on': ('Inicio', 'Start', 'Início'),
  'starts_on': ('Empieza', 'Starts', 'Começa'),
  'statement_day': ('Día de corte', 'Statement day', 'Dia de fechamento'),
  'steps': ('Pasos vistos', 'Steps done', 'Passos vistos'),
  'store': ('Tienda', 'Store', 'Loja'),
  'story': ('Por qué importa', 'Why it matters', 'Por que importa'),
  'symbol': ('Símbolo', 'Symbol', 'Código'),
  'target_minor': ('Objetivo', 'Target', 'Objetivo'),
  'template': ('Qué decisión es', 'Kind of decision', 'Tipo de decisão'),
  'term_days': ('Plazo (días)', 'Term (days)', 'Prazo (dias)'),
  'term_months': ('Plazo (meses)', 'Term (months)', 'Prazo (meses)'),
  'title': ('Título', 'Title', 'Título'),
  'total_minor': ('Total', 'Total', 'Total'),
  'tracks_stock': ('Cuenta existencias', 'Tracks stock', 'Controla estoque'),
  'trial_ends_on': ('Fin de la prueba', 'Trial ends', 'Fim do teste'),
  'unit': ('Unidad', 'Unit', 'Unidade'),
  'unit_cost_minor': ('Costo de cada uno', 'Unit cost', 'Custo de cada um'),
  'unit_price_minor': ('Precio de cada uno', 'Unit price', 'Preço de cada um'),
  'value': ('Valor', 'Value', 'Valor'),
  'value_minor': ('Valor', 'Value', 'Valor'),
  'variation_minor': ('Cuánto varía un mes', 'Monthly variation', 'Variação de um mês'),
  'voided_at': ('Anulada el', 'Voided on', 'Anulada em'),
  'wanted_by': ('Para cuándo', 'By when', 'Para quando'),
  'withholding_bp': ('Retención', 'Withholding', 'Imposto retido'),
  'yield_bp': ('Rendimiento al año', 'Yearly return', 'Rendimento ao ano'),
};

const (String, String, String) _otro = ('Otro dato', 'Other detail', 'Outro dado');
const (String, String, String) _si = ('Sí', 'Yes', 'Sim');
const (String, String, String) _no = ('No', 'No', 'Não');

String _de((String, String, String) t, String idioma) => switch (idioma) {
  'en' => t.$2,
  'pt' => t.$3,
  _ => t.$1,
};

const Set<String> _tecnicos = <String>{
  'id',
  'created_at',
  'updated_at',
  'sort_order',
  'fingerprint',
  'transfer_group',
  'board_x',
  'board_y',
  'image_path',
  'avatar_path',
  'theme_mode',
};

/// Campos internos que no ayudan a decidir: no se enseñan.
bool esCampoTecnico(String campo) =>
    _tecnicos.contains(campo) || RegExp(r'_(id|json|bitmask|key)$').hasMatch(campo);

/// El rótulo traducido de un campo; nunca el nombre de la columna.
String rotuloDeCampo(String campo, String idioma) => _de(_rotulos[campo] ?? _otro, idioma);

final RegExp _booleano = RegExp(
  r'^(is_me|archived|auto_renew|include_in_net_worth|discreet_notifications|pending|quote_online|rented|rollover|enabled|tracks_stock)$',
);
final RegExp _fechaIso = RegExp(r'^\d{4}-\d{2}-\d{2}(T[\d:.]+ ?(Z|[+-]\d{2}:?\d{2})?)?$');

/// Los códigos que guarda la base (`expense`, `monthly`…), con el nombre que se ve en la app.
String? _codigo(String campo, String valor, TextosCapital t, TextosExperiencias x) {
  final List<Map<String, String>> grupos = switch (campo) {
    'kind' => <Map<String, String>>[
      t.movimientos.tipos,
      t.cuentas.tipos,
      t.bolsillos.tipos,
      t.deudas.tipos,
      t.inversiones.tipos,
      t.activos.tipos,
      t.cuaderno.tipos,
      t.grupos.tipos,
      <String, String>{...x.futuro.plantillas, 'purchase': x.futuro.plantillas['buy']!},
    ],
    'template' => <Map<String, String>>[x.futuro.plantillas],
    'scene' => <Map<String, String>>[x.metas.escenas],
    'method' => <Map<String, String>>[x.mostrador.metodos],
    'plan' => <Map<String, String>>[x.futuro.planes],
    'mode' => <Map<String, String>>[t.bolsillos.modos],
    'cycle' => <Map<String, String>>[t.suscripciones.ciclos],
    'side' => <Map<String, String>>[t.inversiones.lados],
    'need_level' => <Map<String, String>>[t.deseos.niveles],
    'country_code' => <Map<String, String>>[t.paises],
    'source' => <Map<String, String>>[t.movimientos.origen, t.laboratorio.origen],
    'split_mode' => <Map<String, String>>[
      <String, String>{'equal': t.grupos.iguales, 'exact': t.grupos.exactos},
    ],
    _ => const <Map<String, String>>[],
  };
  for (final Map<String, String> g in grupos) {
    if (g.containsKey(valor)) return g[valor];
  }
  return null;
}

/// Un valor tal como lo leería una persona: fechas, sí/no, montos y tasas.
String valorDeCampo(String campo, Object? valor, String idioma) {
  if (valor == null || valor == '') return '—';
  if (valor is bool) return _de(valor ? _si : _no, idioma);
  final String texto = '$valor';
  // Una foto es un texto larguísimo que no le dice nada a nadie.
  if (texto.startsWith('data:image/')) return _de(_si, idioma);
  if (campo == 'steps') {
    final Map<String, String> pasos = experienciasDe(idioma).cierre.nombres;
    return texto.split(',').map((String p) => pasos[p] ?? p).join(', ');
  }
  final String? nombre = _codigo(campo, texto, textosDe(idioma), experienciasDe(idioma));
  if (nombre != null) return nombre;
  if (_booleano.hasMatch(campo) && (texto == '1' || texto == '0')) {
    return _de(texto == '1' ? _si : _no, idioma);
  }
  if (RegExp(r'^\d{4}-\d{2}$').hasMatch(texto)) {
    return DateFormat.yMMMM(idioma).format(DateTime.parse('$texto-01'));
  }
  if (_fechaIso.hasMatch(texto)) {
    // Con su zona al lado ya es la hora de quien lo anotó; en hora universal se pasa a la de aquí.
    final DateTime? f = DateTime.tryParse(
      texto.length > 19 && !texto.endsWith('Z') ? texto.substring(0, 19) : texto,
    )?.toLocal();
    if (f != null) {
      final DateFormat formato = DateFormat.yMMMd(idioma);
      return (texto.length > 10 ? formato.add_Hm() : formato).format(f);
    }
  }
  final num? numero = valor is num ? valor : num.tryParse(texto);
  if (numero == null) return texto;
  String cifra(num n, [int decimales = 2]) =>
      (NumberFormat.decimalPattern(idioma)..maximumFractionDigits = decimales).format(n);
  if (campo.endsWith('_minor')) return cifra(numero / 100);
  if (campo.endsWith('_bp')) return enPorciento(cifra(numero / 100), idioma);
  if (campo.endsWith('_e8')) return cifra(numero / 100000000, 8);
  // Un entero sin unidad puede ser un teléfono o los últimos dígitos de una tarjeta.
  return texto.contains('.') ? cifra(numero) : texto;
}

const Map<String, (String, String, String)> _entidades = <String, (String, String, String)>{
  'perfil': ('Perfil', 'Profile', 'Perfil'),
  'cuenta': ('Cuenta', 'Account', 'Conta'),
  'categoria': ('Categoría', 'Category', 'Categoria'),
  'bolsillo': ('Bolsillo', 'Envelope', 'Envelope'),
  'regla_nomina': ('Regla de reparto', 'Split rule', 'Regra de distribuição'),
  'movimiento': ('Movimiento', 'Transaction', 'Movimentação'),
  'movimiento_bolsillo': (
    'Movimiento entre bolsillos',
    'Envelope transfer',
    'Movimentação entre envelopes',
  ),
  'meta': ('Meta', 'Goal', 'Meta'),
  'hito': ('Hito de una meta', 'Goal milestone', 'Marco de uma meta'),
  'deseo': ('Deseo', 'Wish', 'Desejo'),
  'deuda': ('Deuda', 'Debt', 'Dívida'),
  'abono_deuda': ('Pago de una deuda', 'Debt payment', 'Pagamento de dívida'),
  'cdt': ('CDT', 'Term deposit', 'CDB'),
  'inversion': ('Inversión', 'Investment', 'Investimento'),
  'operacion_inversion': ('Operación de inversión', 'Investment trade', 'Operação de investimento'),
  'activo': ('Activo', 'Asset', 'Bem'),
  'registro_activo': (
    'Ingreso o gasto de un activo',
    'Asset income or expense',
    'Receita ou despesa de um bem',
  ),
  'cliente': ('Cliente de El Cuaderno', 'Notebook client', 'Cliente do Caderno'),
  'acuerdo': ('Préstamo o venta', 'Loan or sale', 'Empréstimo ou venda'),
  'abono': ('Abono recibido', 'Payment received', 'Pagamento recebido'),
  'grupo': ('Grupo de gastos', 'Expense group', 'Grupo de gastos'),
  'integrante': ('Integrante de un grupo', 'Group member', 'Participante de um grupo'),
  'gasto_grupal': ('Gasto compartido', 'Shared expense', 'Gasto compartilhado'),
  'parte': ('Parte de un gasto', 'Expense share', 'Parte de um gasto'),
  'suscripcion': ('Suscripción', 'Subscription', 'Assinatura'),
  'producto': ('Producto del mercado', 'Market product', 'Produto do mercado'),
  'precio': ('Precio anotado', 'Recorded price', 'Preço anotado'),
  'tasa': ('Tasa de cambio', 'Exchange rate', 'Taxa de câmbio'),
  'decision_futura': ('Decisión de Tu futuro', 'Your future decision', 'Decisão de Seu futuro'),
  'supuestos_futuro': (
    'Supuestos de Tu futuro',
    'Your future assumptions',
    'Suposições de Seu futuro',
  ),
  'cierre_mes': ('Cierre del mes', 'Month close', 'Fechamento do mês'),
  'aviso_revisado': ('Aviso revisado', 'Reviewed notice', 'Aviso revisado'),
  'negocio': ('Tu negocio', 'Your business', 'Seu negócio'),
  'articulo': ('Artículo del Mostrador', 'Counter item', 'Item do Balcão'),
  'entrada_mercancia': ('Entrada de mercancía', 'Stock entry', 'Entrada de mercadoria'),
  'venta': ('Venta', 'Sale', 'Venda'),
  'articulo_vendido': ('Artículo vendido', 'Item sold', 'Item vendido'),
  'caja_dia': ('Caja del día', 'Day till', 'Caixa do dia'),
};

/// El nombre de lo que cambió (Perfil, Cuenta…), nunca la clave interna.
String rotuloDeEntidad(String entidad, String idioma) => _de(_entidades[entidad] ?? _otro, idioma);
