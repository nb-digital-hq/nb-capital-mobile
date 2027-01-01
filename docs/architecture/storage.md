# Almacenamiento

> **Estado:** Implementado.

Un único archivo SQLite, `nb_capital.sqlite`, gestionado con Drift en el almacenamiento privado de la app.

## Esquema

`lib/core/database/tablas.drift` se genera desde el escritorio (`scripts/generar-sincronizacion.mjs` de NB Capital)
para que las dos bases tengan las mismas tablas, columnas y restricciones. No se edita a mano. El teléfono añade
`ui_preferences`, con sus ajustes propios.

| Área | Tablas |
|---|---|
| Perfil | `user_profiles`, `ui_preferences` |
| Día a día | `accounts`, `categories`, `transactions`, `import_batches`, `exchange_rates` |
| Bolsillos | `pockets`, `pocket_movements`, `payroll_rules` |
| Metas | `goals`, `goal_milestones`, `wishes` |
| Compromisos | `debts`, `debt_payments`, `term_deposits`, `subscriptions` |
| Cuaderno | `notebook_clients`, `notebook_deals`, `notebook_payments` |
| Patrimonio | `investments`, `investment_trades`, `assets`, `asset_entries` |
| Grupos | `split_groups`, `split_members`, `split_expenses`, `split_shares` |
| Mercado | `products`, `price_observations` |
| Tu futuro | `future_decisions`, `future_assumptions` |
| Cierre del mes | `month_closes`, `finding_reviews` |
| Mostrador | `shop_profiles`, `shop_products`, `shop_stock_entries`, `shop_sales`, `shop_sale_items`, `shop_day_closes` |

Fechas de calendario como `AAAA-MM-DD`, montos en centésimas, claves foráneas activas y modo WAL. Antes de una
migración se guarda un respaldo íntegro junto a la base.

Las fotos de una meta, un artículo o el logo del negocio se guardan reducidas dentro de su fila (menos de 48 KiB), para
que viajen con ella al PC.

## Copias

* **Exportar:** `VACUUM INTO` a un archivo temporal privado, que se comparte con el diálogo del sistema.
* **Restaurar:** se comprueban integridad, tablas y versión; una copia anterior se migra aparte; se guarda un respaldo
  del estado actual y después se copia todo en una transacción. Si algo falla, no cambia nada. El archivo elegido
  nunca se modifica.
* Las copias del escritorio se aceptan. No traen ajustes del teléfono, así que se conservan los que había. Si la
  copia señala una foto que no está en el teléfono, se conserva la actual.
* Una copia no contiene las credenciales del PC vinculado. Tras restaurar cambia la época de sincronización.
