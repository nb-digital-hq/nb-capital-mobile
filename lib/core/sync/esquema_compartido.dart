// Generado por scripts/generar-sincronizacion.mjs de NB Capital. No se edita a mano.
// ignore_for_file: lines_longer_than_80_chars

/// Tablas de datos del esquema 1, las mismas que en el escritorio (ADR-004).
const String esquemaInicial = r'''
CREATE TABLE "user_profiles" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "base_currency" TEXT NOT NULL DEFAULT 'COP', "country_code" TEXT NOT NULL DEFAULT 'CO', "payday_days_json" TEXT NOT NULL DEFAULT '[]', "emergency_months_goal" INTEGER NOT NULL DEFAULT 3, "avatar_path" TEXT NULL, "theme_mode" TEXT NOT NULL DEFAULT 'capital_boveda_esmeralda', "discreet_notifications" INTEGER NOT NULL DEFAULT 0 CHECK ("discreet_notifications" IN (0, 1)), "created_at" TEXT NOT NULL DEFAULT (CURRENT_TIMESTAMP));
CREATE TABLE "accounts" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "kind" TEXT NOT NULL, "institution" TEXT NULL, "currency" TEXT NOT NULL, "opening_balance_minor" INTEGER NOT NULL DEFAULT 0, "credit_limit_minor" INTEGER NULL, "statement_day" INTEGER NULL, "due_day" INTEGER NULL, "annual_rate_bp" INTEGER NULL, "handling_fee_minor" INTEGER NULL, "last_four" TEXT NULL, "include_in_net_worth" INTEGER NOT NULL DEFAULT 1 CHECK ("include_in_net_worth" IN (0, 1)), "archived" INTEGER NOT NULL DEFAULT 0 CHECK ("archived" IN (0, 1)), "sort_order" INTEGER NOT NULL DEFAULT 0, "created_at" TEXT NOT NULL DEFAULT (CURRENT_TIMESTAMP));
CREATE TABLE "categories" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "kind" TEXT NOT NULL, "parent_id" INTEGER NULL REFERENCES categories (id) ON DELETE SET NULL, "icon" TEXT NOT NULL DEFAULT 'otros', "system_key" TEXT NULL, "archived" INTEGER NOT NULL DEFAULT 0 CHECK ("archived" IN (0, 1)));
CREATE TABLE "pockets" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "kind" TEXT NOT NULL DEFAULT 'spending', "monthly_target_minor" INTEGER NOT NULL DEFAULT 0, "balance_minor" INTEGER NOT NULL DEFAULT 0, "icon" TEXT NOT NULL DEFAULT 'bolsillo', "rollover" INTEGER NOT NULL DEFAULT 1 CHECK ("rollover" IN (0, 1)), "archived" INTEGER NOT NULL DEFAULT 0 CHECK ("archived" IN (0, 1)), "sort_order" INTEGER NOT NULL DEFAULT 0, "created_at" TEXT NOT NULL DEFAULT (CURRENT_TIMESTAMP));
CREATE TABLE "payroll_rules" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "pocket_id" INTEGER NOT NULL REFERENCES pockets (id) ON DELETE CASCADE, "mode" TEXT NOT NULL, "value" INTEGER NOT NULL, "sort_order" INTEGER NOT NULL DEFAULT 0);
CREATE TABLE "import_batches" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "file_name" TEXT NOT NULL, "format" TEXT NOT NULL, "account_id" INTEGER NULL REFERENCES accounts (id) ON DELETE SET NULL, "rows_total" INTEGER NOT NULL DEFAULT 0, "rows_imported" INTEGER NOT NULL DEFAULT 0, "rows_duplicated" INTEGER NOT NULL DEFAULT 0, "imported_at" TEXT NOT NULL DEFAULT (CURRENT_TIMESTAMP));
CREATE TABLE "transactions" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "account_id" INTEGER NOT NULL REFERENCES accounts (id) ON DELETE CASCADE, "kind" TEXT NOT NULL, "amount_minor" INTEGER NOT NULL, "currency" TEXT NOT NULL, "occurred_on" TEXT NOT NULL, "description" TEXT NOT NULL DEFAULT '', "merchant" TEXT NULL, "category_id" INTEGER NULL REFERENCES categories (id) ON DELETE SET NULL, "pocket_id" INTEGER NULL REFERENCES pockets (id) ON DELETE SET NULL, "counter_account_id" INTEGER NULL REFERENCES accounts (id) ON DELETE SET NULL, "transfer_group" TEXT NULL, "installments" INTEGER NOT NULL DEFAULT 1, "source" TEXT NOT NULL DEFAULT 'manual', "import_batch_id" INTEGER NULL REFERENCES import_batches (id) ON DELETE SET NULL, "fingerprint" TEXT NULL, "tax_document_id" TEXT NULL, "notes" TEXT NULL, "pending" INTEGER NOT NULL DEFAULT 0 CHECK ("pending" IN (0, 1)), "created_at" TEXT NOT NULL DEFAULT (CURRENT_TIMESTAMP));
CREATE TABLE "pocket_movements" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "pocket_id" INTEGER NOT NULL REFERENCES pockets (id) ON DELETE CASCADE, "amount_minor" INTEGER NOT NULL, "occurred_on" TEXT NOT NULL, "reason" TEXT NOT NULL, "transaction_id" INTEGER NULL REFERENCES transactions (id) ON DELETE SET NULL, "note" TEXT NULL);
CREATE TABLE "goals" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "title" TEXT NOT NULL, "story" TEXT NULL, "image_path" TEXT NULL, "target_minor" INTEGER NOT NULL, "currency" TEXT NOT NULL, "deadline_on" TEXT NULL, "pocket_id" INTEGER NULL REFERENCES pockets (id) ON DELETE SET NULL, "cadence" TEXT NOT NULL DEFAULT 'monthly', "board_x" REAL NOT NULL DEFAULT 0.0, "board_y" REAL NOT NULL DEFAULT 0.0, "achieved_at" TEXT NULL, "archived" INTEGER NOT NULL DEFAULT 0 CHECK ("archived" IN (0, 1)), "created_at" TEXT NOT NULL DEFAULT (CURRENT_TIMESTAMP));
CREATE TABLE "goal_milestones" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "goal_id" INTEGER NOT NULL REFERENCES goals (id) ON DELETE CASCADE, "title" TEXT NOT NULL, "amount_minor" INTEGER NOT NULL DEFAULT 0, "due_on" TEXT NULL, "done_at" TEXT NULL);
CREATE TABLE "wishes" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "title" TEXT NOT NULL, "price_minor" INTEGER NOT NULL, "currency" TEXT NOT NULL, "priority" INTEGER NOT NULL DEFAULT 2, "need_level" TEXT NOT NULL DEFAULT 'want', "pocket_id" INTEGER NULL REFERENCES pockets (id) ON DELETE SET NULL, "wanted_by" TEXT NULL, "bought_at" TEXT NULL, "discarded_at" TEXT NULL, "created_at" TEXT NOT NULL DEFAULT (CURRENT_TIMESTAMP));
CREATE TABLE "debts" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "lender" TEXT NULL, "kind" TEXT NOT NULL, "principal_minor" INTEGER NOT NULL, "balance_minor" INTEGER NOT NULL, "currency" TEXT NOT NULL, "annual_rate_bp" INTEGER NOT NULL DEFAULT 0, "min_payment_minor" INTEGER NOT NULL DEFAULT 0, "due_day" INTEGER NULL, "term_months" INTEGER NULL, "started_on" TEXT NOT NULL, "account_id" INTEGER NULL REFERENCES accounts (id) ON DELETE SET NULL, "closed_at" TEXT NULL, "created_at" TEXT NOT NULL DEFAULT (CURRENT_TIMESTAMP));
CREATE TABLE "debt_payments" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "debt_id" INTEGER NOT NULL REFERENCES debts (id) ON DELETE CASCADE, "amount_minor" INTEGER NOT NULL, "extra_minor" INTEGER NOT NULL DEFAULT 0, "interest_minor" INTEGER NOT NULL DEFAULT 0, "paid_on" TEXT NOT NULL, "transaction_id" INTEGER NULL REFERENCES transactions (id) ON DELETE SET NULL);
CREATE TABLE "term_deposits" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "institution" TEXT NOT NULL, "principal_minor" INTEGER NOT NULL, "currency" TEXT NOT NULL, "annual_rate_bp" INTEGER NOT NULL, "term_days" INTEGER NOT NULL, "withholding_bp" INTEGER NOT NULL DEFAULT 400, "opened_on" TEXT NOT NULL, "auto_renew" INTEGER NOT NULL DEFAULT 0 CHECK ("auto_renew" IN (0, 1)), "closed_at" TEXT NULL, "created_at" TEXT NOT NULL DEFAULT (CURRENT_TIMESTAMP));
CREATE TABLE "investments" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "symbol" TEXT NOT NULL, "name" TEXT NOT NULL, "kind" TEXT NOT NULL, "currency" TEXT NOT NULL, "last_price" REAL NULL, "last_price_at" TEXT NULL, "quote_online" INTEGER NOT NULL DEFAULT 0 CHECK ("quote_online" IN (0, 1)), "archived" INTEGER NOT NULL DEFAULT 0 CHECK ("archived" IN (0, 1)), "created_at" TEXT NOT NULL DEFAULT (CURRENT_TIMESTAMP));
CREATE TABLE "investment_trades" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "investment_id" INTEGER NOT NULL REFERENCES investments (id) ON DELETE CASCADE, "side" TEXT NOT NULL, "quantity" REAL NOT NULL, "price" REAL NOT NULL, "fee" REAL NOT NULL DEFAULT 0.0, "occurred_on" TEXT NOT NULL, "note" TEXT NULL);
CREATE TABLE "assets" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "kind" TEXT NOT NULL, "value_minor" INTEGER NOT NULL, "currency" TEXT NOT NULL, "acquired_on" TEXT NULL, "notes" TEXT NULL, "rented" INTEGER NOT NULL DEFAULT 0 CHECK ("rented" IN (0, 1)), "archived" INTEGER NOT NULL DEFAULT 0 CHECK ("archived" IN (0, 1)), "created_at" TEXT NOT NULL DEFAULT (CURRENT_TIMESTAMP));
CREATE TABLE "asset_entries" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "asset_id" INTEGER NOT NULL REFERENCES assets (id) ON DELETE CASCADE, "kind" TEXT NOT NULL, "amount_minor" INTEGER NOT NULL, "occurred_on" TEXT NOT NULL, "note" TEXT NULL);
CREATE TABLE "notebook_clients" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "phone" TEXT NULL, "notes" TEXT NULL, "archived" INTEGER NOT NULL DEFAULT 0 CHECK ("archived" IN (0, 1)), "created_at" TEXT NOT NULL DEFAULT (CURRENT_TIMESTAMP));
CREATE TABLE "notebook_deals" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "client_id" INTEGER NOT NULL REFERENCES notebook_clients (id) ON DELETE CASCADE, "kind" TEXT NOT NULL, "description" TEXT NOT NULL, "total_minor" INTEGER NOT NULL, "currency" TEXT NOT NULL, "interest_bp" INTEGER NOT NULL DEFAULT 0, "installments" INTEGER NOT NULL DEFAULT 1, "frequency_days" INTEGER NOT NULL DEFAULT 30, "start_on" TEXT NOT NULL, "closed_at" TEXT NULL, "created_at" TEXT NOT NULL DEFAULT (CURRENT_TIMESTAMP));
CREATE TABLE "notebook_payments" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "deal_id" INTEGER NOT NULL REFERENCES notebook_deals (id) ON DELETE CASCADE, "amount_minor" INTEGER NOT NULL, "paid_on" TEXT NOT NULL, "note" TEXT NULL);
CREATE TABLE "split_groups" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "currency" TEXT NOT NULL, "kind" TEXT NOT NULL DEFAULT 'trip', "closed_at" TEXT NULL, "created_at" TEXT NOT NULL DEFAULT (CURRENT_TIMESTAMP));
CREATE TABLE "split_members" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "group_id" INTEGER NOT NULL REFERENCES split_groups (id) ON DELETE CASCADE, "name" TEXT NOT NULL, "is_me" INTEGER NOT NULL DEFAULT 0 CHECK ("is_me" IN (0, 1)));
CREATE TABLE "split_expenses" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "group_id" INTEGER NOT NULL REFERENCES split_groups (id) ON DELETE CASCADE, "payer_id" INTEGER NOT NULL REFERENCES split_members (id) ON DELETE CASCADE, "description" TEXT NOT NULL, "amount_minor" INTEGER NOT NULL, "occurred_on" TEXT NOT NULL, "split_mode" TEXT NOT NULL DEFAULT 'equal');
CREATE TABLE "split_shares" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "expense_id" INTEGER NOT NULL REFERENCES split_expenses (id) ON DELETE CASCADE, "member_id" INTEGER NOT NULL REFERENCES split_members (id) ON DELETE CASCADE, "share_minor" INTEGER NOT NULL);
CREATE TABLE "subscriptions" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "amount_minor" INTEGER NOT NULL, "currency" TEXT NOT NULL, "cycle" TEXT NOT NULL, "next_charge_on" TEXT NOT NULL, "trial_ends_on" TEXT NULL, "account_id" INTEGER NULL REFERENCES accounts (id) ON DELETE SET NULL, "category_id" INTEGER NULL REFERENCES categories (id) ON DELETE SET NULL, "remind_days_before" INTEGER NOT NULL DEFAULT 3, "cancelled_on" TEXT NULL, "created_at" TEXT NOT NULL DEFAULT (CURRENT_TIMESTAMP));
CREATE TABLE "products" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "brand" TEXT NULL, "unit" TEXT NOT NULL, "barcode" TEXT NULL, "created_at" TEXT NOT NULL DEFAULT (CURRENT_TIMESTAMP));
CREATE TABLE "price_observations" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "product_id" INTEGER NOT NULL REFERENCES products (id) ON DELETE CASCADE, "store" TEXT NOT NULL, "price_minor" INTEGER NOT NULL, "currency" TEXT NOT NULL, "quantity" REAL NOT NULL, "observed_on" TEXT NOT NULL, "source" TEXT NOT NULL DEFAULT 'manual');
CREATE TABLE "exchange_rates" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "currency" TEXT NOT NULL, "base" TEXT NOT NULL, "rate" REAL NOT NULL, "as_of" TEXT NOT NULL, "source" TEXT NOT NULL DEFAULT 'manual');

CREATE INDEX idx_transactions_account_date ON transactions (account_id, occurred_on DESC);
CREATE INDEX idx_transactions_date ON transactions (occurred_on DESC);
CREATE INDEX idx_transactions_category ON transactions (category_id);
CREATE UNIQUE INDEX idx_transactions_fingerprint ON transactions (account_id, fingerprint) WHERE fingerprint IS NOT NULL;
CREATE INDEX idx_pocket_movements_pocket ON pocket_movements (pocket_id, occurred_on);
CREATE INDEX idx_debt_payments_debt ON debt_payments (debt_id, paid_on);
CREATE INDEX idx_investment_trades_inv ON investment_trades (investment_id, occurred_on);
CREATE INDEX idx_notebook_payments_deal ON notebook_payments (deal_id, paid_on);
CREATE INDEX idx_price_observations_product ON price_observations (product_id, observed_on DESC);
CREATE UNIQUE INDEX idx_exchange_rates_unique ON exchange_rates (currency, base, as_of);

''';

/// Identidades, revisiones y diario: el esquema 2 (ADR-014).
const String esquemaSincronizacion = r'''
-- Generado por scripts/generar-sincronizacion.mjs. No se edita a mano.
-- Esquema 9 de NB Capital, idéntico en escritorio y Capital Mobile (ADR-014).
-- No modifica tablas del esquema 1: añade identidades estables, revisiones, diario de
-- cambios, recibos y conflictos. Los disparadores capturan cada escritura en su misma
-- transacción; al aplicar un cambio remoto el propietario marca sc_sync_control.

CREATE TABLE sc_sync_contexto (
    id INTEGER PRIMARY KEY CHECK (id = 1),
    epoca TEXT NOT NULL CHECK (length(epoca) = 32 AND epoca NOT GLOB '*[^0-9a-f]*')
);
INSERT INTO sc_sync_contexto (id, epoca) VALUES (1, lower(hex(randomblob(16))));
CREATE TABLE sc_sync_control (
    id INTEGER PRIMARY KEY CHECK (id = 1),
    aplicando INTEGER NOT NULL DEFAULT 0 CHECK (aplicando IN (0, 1)),
    origen TEXT NULL CHECK (origen IS NULL OR (length(origen) = 32 AND origen NOT GLOB '*[^0-9a-f]*')),
    registro TEXT NULL CHECK (registro IS NULL OR (length(registro) = 32 AND registro NOT GLOB '*[^0-9a-f]*'))
);
INSERT INTO sc_sync_control (id, aplicando, origen, registro) VALUES (1, 0, NULL, NULL);
CREATE TABLE sc_sync_revisiones (
    entidad TEXT NOT NULL CHECK (length(entidad) BETWEEN 1 AND 32),
    registro TEXT NOT NULL CHECK (length(registro) = 32 AND registro NOT GLOB '*[^0-9a-f]*'),
    revision INTEGER NOT NULL CHECK (typeof(revision) = 'integer' AND revision BETWEEN 1 AND 9007199254740991),
    PRIMARY KEY (entidad, registro)
);
CREATE TABLE sc_sync_identidades (
    tabla TEXT NOT NULL,
    clave TEXT NOT NULL,
    registro TEXT NOT NULL UNIQUE CHECK (length(registro) = 32 AND registro NOT GLOB '*[^0-9a-f]*'),
    compartida INTEGER NOT NULL DEFAULT 0 CHECK (compartida BETWEEN 0 AND 9007199254740991),
    eliminado INTEGER NOT NULL DEFAULT 0 CHECK (eliminado IN (0, 1)),
    en_conflicto INTEGER NOT NULL DEFAULT 0 CHECK (en_conflicto IN (0, 1)),
    PRIMARY KEY (tabla, clave)
);
CREATE TABLE sc_sync_diario (
    seq INTEGER PRIMARY KEY AUTOINCREMENT,
    registro TEXT NOT NULL UNIQUE REFERENCES sc_sync_identidades (registro) ON UPDATE CASCADE,
    origen TEXT NULL
);
CREATE TABLE sc_sync_recibos (
    nodo TEXT NOT NULL CHECK (length(nodo) = 32 AND nodo NOT GLOB '*[^0-9a-f]*'),
    operacion TEXT NOT NULL CHECK (length(operacion) = 32 AND operacion NOT GLOB '*[^0-9a-f]*'),
    epoca TEXT NOT NULL CHECK (length(epoca) = 32 AND epoca NOT GLOB '*[^0-9a-f]*'),
    huella BLOB NOT NULL CHECK (typeof(huella) = 'blob' AND length(huella) = 32),
    resultado TEXT NOT NULL CHECK (resultado IN ('aplicado', 'conflicto')),
    revision INTEGER NOT NULL CHECK (typeof(revision) = 'integer' AND revision BETWEEN 0 AND 9007199254740991),
    PRIMARY KEY (nodo, operacion)
);
CREATE TABLE sc_sync_conflictos (
    nodo TEXT NOT NULL,
    operacion TEXT NOT NULL,
    actual TEXT CHECK (actual IS NULL OR (json_valid(actual) AND json_type(actual) = 'object'
        AND length(CAST(actual AS BLOB)) <= 65536)),
    propuesta TEXT NOT NULL CHECK (json_valid(propuesta) AND json_type(propuesta) = 'object'
        AND length(CAST(propuesta AS BLOB)) <= 69632),
    PRIMARY KEY (nodo, operacion),
    FOREIGN KEY (nodo, operacion) REFERENCES sc_sync_recibos(nodo, operacion) ON DELETE RESTRICT
);
CREATE TABLE sc_sync_pares (
    nodo TEXT NOT NULL PRIMARY KEY CHECK (length(nodo) = 32 AND nodo NOT GLOB '*[^0-9a-f]*'),
    epoca TEXT NULL,
    cursor INTEGER NOT NULL DEFAULT 0 CHECK (cursor >= 0),
    ultima TEXT NULL
);

-- user_profiles (perfil)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'user_profiles', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "user_profiles";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'perfil', registro, 1 FROM sc_sync_identidades WHERE tabla = 'user_profiles';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "user_profiles" f JOIN sc_sync_identidades i
    ON i.tabla = 'user_profiles' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_user_profiles_ai AFTER INSERT ON "user_profiles" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('user_profiles', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'user_profiles' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'perfil', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'user_profiles' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'user_profiles' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'user_profiles' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_user_profiles_au AFTER UPDATE OF "name", "base_currency", "country_code", "payday_days_json", "emergency_months_goal" ON "user_profiles" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'user_profiles' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'perfil', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'user_profiles' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'user_profiles' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'user_profiles' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_user_profiles_ad AFTER DELETE ON "user_profiles" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'user_profiles' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'user_profiles' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'perfil', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'user_profiles' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'user_profiles' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'user_profiles' AND clave = CAST(OLD."id" AS TEXT);
END;

-- accounts (cuenta)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'accounts', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "accounts";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'cuenta', registro, 1 FROM sc_sync_identidades WHERE tabla = 'accounts';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "accounts" f JOIN sc_sync_identidades i
    ON i.tabla = 'accounts' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_accounts_ai AFTER INSERT ON "accounts" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('accounts', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'accounts' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'cuenta', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'accounts' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'accounts' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'accounts' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_accounts_au AFTER UPDATE OF "name", "kind", "institution", "currency", "opening_balance_minor", "credit_limit_minor", "statement_day", "due_day", "annual_rate_bp", "handling_fee_minor", "last_four", "include_in_net_worth", "archived", "sort_order" ON "accounts" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'accounts' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'cuenta', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'accounts' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'accounts' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'accounts' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_accounts_ad AFTER DELETE ON "accounts" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'accounts' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'accounts' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'cuenta', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'accounts' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'accounts' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'accounts' AND clave = CAST(OLD."id" AS TEXT);
END;

-- categories (categoria)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'categories', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "categories";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'categoria', registro, 1 FROM sc_sync_identidades WHERE tabla = 'categories';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "categories" f JOIN sc_sync_identidades i
    ON i.tabla = 'categories' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_categories_ai AFTER INSERT ON "categories" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('categories', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'categories' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'categoria', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'categories' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'categories' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'categories' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_categories_au AFTER UPDATE OF "name", "kind", "icon", "system_key", "archived" ON "categories" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'categories' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'categoria', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'categories' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'categories' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'categories' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_categories_ad AFTER DELETE ON "categories" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'categories' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'categories' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'categoria', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'categories' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'categories' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'categories' AND clave = CAST(OLD."id" AS TEXT);
END;

-- pockets (bolsillo)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'pockets', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "pockets";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'bolsillo', registro, 1 FROM sc_sync_identidades WHERE tabla = 'pockets';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "pockets" f JOIN sc_sync_identidades i
    ON i.tabla = 'pockets' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_pockets_ai AFTER INSERT ON "pockets" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('pockets', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'pockets' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'bolsillo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'pockets' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'pockets' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'pockets' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_pockets_au AFTER UPDATE OF "name", "kind", "monthly_target_minor", "icon", "rollover", "archived", "sort_order" ON "pockets" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'pockets' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'bolsillo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'pockets' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'pockets' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'pockets' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_pockets_ad AFTER DELETE ON "pockets" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'pockets' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'pockets' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'bolsillo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'pockets' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'pockets' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'pockets' AND clave = CAST(OLD."id" AS TEXT);
END;

-- payroll_rules (regla_nomina)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'payroll_rules', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "payroll_rules";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'regla_nomina', registro, 1 FROM sc_sync_identidades WHERE tabla = 'payroll_rules';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "payroll_rules" f JOIN sc_sync_identidades i
    ON i.tabla = 'payroll_rules' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_payroll_rules_ai AFTER INSERT ON "payroll_rules" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('payroll_rules', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'payroll_rules' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'regla_nomina', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'payroll_rules' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'payroll_rules' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'payroll_rules' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_payroll_rules_au AFTER UPDATE OF "pocket_id", "mode", "value", "sort_order" ON "payroll_rules" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'payroll_rules' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'regla_nomina', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'payroll_rules' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'payroll_rules' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'payroll_rules' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_payroll_rules_ad AFTER DELETE ON "payroll_rules" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'payroll_rules' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'payroll_rules' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'regla_nomina', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'payroll_rules' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'payroll_rules' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'payroll_rules' AND clave = CAST(OLD."id" AS TEXT);
END;

-- transactions (movimiento)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'transactions', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "transactions";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'movimiento', registro, 1 FROM sc_sync_identidades WHERE tabla = 'transactions';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "transactions" f JOIN sc_sync_identidades i
    ON i.tabla = 'transactions' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_transactions_ai AFTER INSERT ON "transactions" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('transactions', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'transactions' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'movimiento', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'transactions' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'transactions' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'transactions' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_transactions_au AFTER UPDATE OF "account_id", "kind", "amount_minor", "currency", "occurred_on", "description", "merchant", "category_id", "pocket_id", "counter_account_id", "transfer_group", "installments", "source", "fingerprint", "tax_document_id", "notes", "pending" ON "transactions" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'transactions' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'movimiento', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'transactions' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'transactions' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'transactions' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_transactions_ad AFTER DELETE ON "transactions" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'transactions' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'transactions' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'movimiento', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'transactions' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'transactions' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'transactions' AND clave = CAST(OLD."id" AS TEXT);
END;

-- pocket_movements (movimiento_bolsillo)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'pocket_movements', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "pocket_movements";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'movimiento_bolsillo', registro, 1 FROM sc_sync_identidades WHERE tabla = 'pocket_movements';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "pocket_movements" f JOIN sc_sync_identidades i
    ON i.tabla = 'pocket_movements' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_pocket_movements_ai AFTER INSERT ON "pocket_movements" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('pocket_movements', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'pocket_movements' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'movimiento_bolsillo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'pocket_movements' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'pocket_movements' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'pocket_movements' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_pocket_movements_au AFTER UPDATE OF "pocket_id", "amount_minor", "occurred_on", "reason", "transaction_id", "note" ON "pocket_movements" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'pocket_movements' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'movimiento_bolsillo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'pocket_movements' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'pocket_movements' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'pocket_movements' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_pocket_movements_ad AFTER DELETE ON "pocket_movements" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'pocket_movements' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'pocket_movements' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'movimiento_bolsillo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'pocket_movements' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'pocket_movements' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'pocket_movements' AND clave = CAST(OLD."id" AS TEXT);
END;

-- goals (meta)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'goals', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "goals";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'meta', registro, 1 FROM sc_sync_identidades WHERE tabla = 'goals';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "goals" f JOIN sc_sync_identidades i
    ON i.tabla = 'goals' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_goals_ai AFTER INSERT ON "goals" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('goals', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'goals' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'meta', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'goals' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'goals' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'goals' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_goals_au AFTER UPDATE OF "title", "story", "target_minor", "currency", "deadline_on", "pocket_id", "cadence", "achieved_at", "archived" ON "goals" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'goals' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'meta', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'goals' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'goals' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'goals' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_goals_ad AFTER DELETE ON "goals" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'goals' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'goals' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'meta', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'goals' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'goals' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'goals' AND clave = CAST(OLD."id" AS TEXT);
END;

-- goal_milestones (hito)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'goal_milestones', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "goal_milestones";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'hito', registro, 1 FROM sc_sync_identidades WHERE tabla = 'goal_milestones';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "goal_milestones" f JOIN sc_sync_identidades i
    ON i.tabla = 'goal_milestones' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_goal_milestones_ai AFTER INSERT ON "goal_milestones" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('goal_milestones', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'goal_milestones' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'hito', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'goal_milestones' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'goal_milestones' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'goal_milestones' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_goal_milestones_au AFTER UPDATE OF "goal_id", "title", "amount_minor", "due_on", "done_at" ON "goal_milestones" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'goal_milestones' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'hito', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'goal_milestones' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'goal_milestones' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'goal_milestones' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_goal_milestones_ad AFTER DELETE ON "goal_milestones" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'goal_milestones' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'goal_milestones' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'hito', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'goal_milestones' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'goal_milestones' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'goal_milestones' AND clave = CAST(OLD."id" AS TEXT);
END;

-- wishes (deseo)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'wishes', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "wishes";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'deseo', registro, 1 FROM sc_sync_identidades WHERE tabla = 'wishes';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "wishes" f JOIN sc_sync_identidades i
    ON i.tabla = 'wishes' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_wishes_ai AFTER INSERT ON "wishes" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('wishes', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'wishes' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'deseo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'wishes' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'wishes' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'wishes' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_wishes_au AFTER UPDATE OF "title", "price_minor", "currency", "priority", "need_level", "pocket_id", "wanted_by", "bought_at", "discarded_at" ON "wishes" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'wishes' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'deseo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'wishes' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'wishes' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'wishes' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_wishes_ad AFTER DELETE ON "wishes" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'wishes' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'wishes' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'deseo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'wishes' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'wishes' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'wishes' AND clave = CAST(OLD."id" AS TEXT);
END;

-- debts (deuda)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'debts', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "debts";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'deuda', registro, 1 FROM sc_sync_identidades WHERE tabla = 'debts';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "debts" f JOIN sc_sync_identidades i
    ON i.tabla = 'debts' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_debts_ai AFTER INSERT ON "debts" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('debts', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'debts' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'deuda', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'debts' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'debts' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'debts' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_debts_au AFTER UPDATE OF "name", "lender", "kind", "principal_minor", "balance_minor", "currency", "annual_rate_bp", "min_payment_minor", "due_day", "term_months", "started_on", "account_id", "closed_at" ON "debts" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'debts' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'deuda', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'debts' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'debts' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'debts' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_debts_ad AFTER DELETE ON "debts" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'debts' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'debts' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'deuda', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'debts' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'debts' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'debts' AND clave = CAST(OLD."id" AS TEXT);
END;

-- debt_payments (abono_deuda)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'debt_payments', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "debt_payments";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'abono_deuda', registro, 1 FROM sc_sync_identidades WHERE tabla = 'debt_payments';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "debt_payments" f JOIN sc_sync_identidades i
    ON i.tabla = 'debt_payments' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_debt_payments_ai AFTER INSERT ON "debt_payments" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('debt_payments', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'debt_payments' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'abono_deuda', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'debt_payments' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'debt_payments' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'debt_payments' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_debt_payments_au AFTER UPDATE OF "debt_id", "amount_minor", "extra_minor", "interest_minor", "paid_on", "transaction_id" ON "debt_payments" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'debt_payments' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'abono_deuda', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'debt_payments' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'debt_payments' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'debt_payments' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_debt_payments_ad AFTER DELETE ON "debt_payments" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'debt_payments' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'debt_payments' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'abono_deuda', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'debt_payments' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'debt_payments' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'debt_payments' AND clave = CAST(OLD."id" AS TEXT);
END;

-- term_deposits (cdt)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'term_deposits', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "term_deposits";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'cdt', registro, 1 FROM sc_sync_identidades WHERE tabla = 'term_deposits';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "term_deposits" f JOIN sc_sync_identidades i
    ON i.tabla = 'term_deposits' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_term_deposits_ai AFTER INSERT ON "term_deposits" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('term_deposits', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'term_deposits' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'cdt', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'term_deposits' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'term_deposits' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'term_deposits' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_term_deposits_au AFTER UPDATE OF "institution", "principal_minor", "currency", "annual_rate_bp", "term_days", "withholding_bp", "opened_on", "auto_renew", "closed_at" ON "term_deposits" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'term_deposits' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'cdt', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'term_deposits' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'term_deposits' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'term_deposits' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_term_deposits_ad AFTER DELETE ON "term_deposits" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'term_deposits' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'term_deposits' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'cdt', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'term_deposits' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'term_deposits' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'term_deposits' AND clave = CAST(OLD."id" AS TEXT);
END;

-- investments (inversion)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'investments', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "investments";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'inversion', registro, 1 FROM sc_sync_identidades WHERE tabla = 'investments';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "investments" f JOIN sc_sync_identidades i
    ON i.tabla = 'investments' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_investments_ai AFTER INSERT ON "investments" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('investments', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'investments' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'inversion', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'investments' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'investments' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'investments' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_investments_au AFTER UPDATE OF "symbol", "name", "kind", "currency", "last_price", "last_price_at", "quote_online", "archived" ON "investments" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'investments' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'inversion', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'investments' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'investments' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'investments' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_investments_ad AFTER DELETE ON "investments" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'investments' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'investments' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'inversion', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'investments' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'investments' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'investments' AND clave = CAST(OLD."id" AS TEXT);
END;

-- investment_trades (operacion_inversion)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'investment_trades', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "investment_trades";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'operacion_inversion', registro, 1 FROM sc_sync_identidades WHERE tabla = 'investment_trades';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "investment_trades" f JOIN sc_sync_identidades i
    ON i.tabla = 'investment_trades' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_investment_trades_ai AFTER INSERT ON "investment_trades" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('investment_trades', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'investment_trades' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'operacion_inversion', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'investment_trades' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'investment_trades' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'investment_trades' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_investment_trades_au AFTER UPDATE OF "investment_id", "side", "quantity", "price", "fee", "occurred_on", "note" ON "investment_trades" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'investment_trades' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'operacion_inversion', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'investment_trades' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'investment_trades' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'investment_trades' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_investment_trades_ad AFTER DELETE ON "investment_trades" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'investment_trades' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'investment_trades' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'operacion_inversion', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'investment_trades' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'investment_trades' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'investment_trades' AND clave = CAST(OLD."id" AS TEXT);
END;

-- assets (activo)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'assets', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "assets";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'activo', registro, 1 FROM sc_sync_identidades WHERE tabla = 'assets';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "assets" f JOIN sc_sync_identidades i
    ON i.tabla = 'assets' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_assets_ai AFTER INSERT ON "assets" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('assets', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'assets' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'activo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'assets' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'assets' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'assets' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_assets_au AFTER UPDATE OF "name", "kind", "value_minor", "currency", "acquired_on", "notes", "rented", "archived" ON "assets" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'assets' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'activo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'assets' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'assets' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'assets' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_assets_ad AFTER DELETE ON "assets" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'assets' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'assets' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'activo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'assets' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'assets' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'assets' AND clave = CAST(OLD."id" AS TEXT);
END;

-- asset_entries (registro_activo)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'asset_entries', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "asset_entries";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'registro_activo', registro, 1 FROM sc_sync_identidades WHERE tabla = 'asset_entries';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "asset_entries" f JOIN sc_sync_identidades i
    ON i.tabla = 'asset_entries' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_asset_entries_ai AFTER INSERT ON "asset_entries" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('asset_entries', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'asset_entries' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'registro_activo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'asset_entries' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'asset_entries' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'asset_entries' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_asset_entries_au AFTER UPDATE OF "asset_id", "kind", "amount_minor", "occurred_on", "note" ON "asset_entries" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'asset_entries' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'registro_activo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'asset_entries' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'asset_entries' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'asset_entries' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_asset_entries_ad AFTER DELETE ON "asset_entries" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'asset_entries' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'asset_entries' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'registro_activo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'asset_entries' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'asset_entries' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'asset_entries' AND clave = CAST(OLD."id" AS TEXT);
END;

-- notebook_clients (cliente)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'notebook_clients', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "notebook_clients";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'cliente', registro, 1 FROM sc_sync_identidades WHERE tabla = 'notebook_clients';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "notebook_clients" f JOIN sc_sync_identidades i
    ON i.tabla = 'notebook_clients' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_notebook_clients_ai AFTER INSERT ON "notebook_clients" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('notebook_clients', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'notebook_clients' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'cliente', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'notebook_clients' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'notebook_clients' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'notebook_clients' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_notebook_clients_au AFTER UPDATE OF "name", "phone", "notes", "archived" ON "notebook_clients" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'notebook_clients' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'cliente', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'notebook_clients' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'notebook_clients' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'notebook_clients' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_notebook_clients_ad AFTER DELETE ON "notebook_clients" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'notebook_clients' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'notebook_clients' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'cliente', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'notebook_clients' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'notebook_clients' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'notebook_clients' AND clave = CAST(OLD."id" AS TEXT);
END;

-- notebook_deals (acuerdo)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'notebook_deals', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "notebook_deals";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'acuerdo', registro, 1 FROM sc_sync_identidades WHERE tabla = 'notebook_deals';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "notebook_deals" f JOIN sc_sync_identidades i
    ON i.tabla = 'notebook_deals' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_notebook_deals_ai AFTER INSERT ON "notebook_deals" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('notebook_deals', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'notebook_deals' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'acuerdo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'notebook_deals' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'notebook_deals' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'notebook_deals' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_notebook_deals_au AFTER UPDATE OF "client_id", "kind", "description", "total_minor", "currency", "interest_bp", "installments", "frequency_days", "start_on", "closed_at" ON "notebook_deals" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'notebook_deals' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'acuerdo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'notebook_deals' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'notebook_deals' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'notebook_deals' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_notebook_deals_ad AFTER DELETE ON "notebook_deals" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'notebook_deals' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'notebook_deals' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'acuerdo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'notebook_deals' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'notebook_deals' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'notebook_deals' AND clave = CAST(OLD."id" AS TEXT);
END;

-- notebook_payments (abono)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'notebook_payments', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "notebook_payments";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'abono', registro, 1 FROM sc_sync_identidades WHERE tabla = 'notebook_payments';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "notebook_payments" f JOIN sc_sync_identidades i
    ON i.tabla = 'notebook_payments' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_notebook_payments_ai AFTER INSERT ON "notebook_payments" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('notebook_payments', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'notebook_payments' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'abono', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'notebook_payments' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'notebook_payments' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'notebook_payments' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_notebook_payments_au AFTER UPDATE OF "deal_id", "amount_minor", "paid_on", "note" ON "notebook_payments" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'notebook_payments' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'abono', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'notebook_payments' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'notebook_payments' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'notebook_payments' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_notebook_payments_ad AFTER DELETE ON "notebook_payments" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'notebook_payments' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'notebook_payments' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'abono', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'notebook_payments' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'notebook_payments' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'notebook_payments' AND clave = CAST(OLD."id" AS TEXT);
END;

-- split_groups (grupo)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'split_groups', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "split_groups";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'grupo', registro, 1 FROM sc_sync_identidades WHERE tabla = 'split_groups';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "split_groups" f JOIN sc_sync_identidades i
    ON i.tabla = 'split_groups' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_split_groups_ai AFTER INSERT ON "split_groups" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('split_groups', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'split_groups' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'grupo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'split_groups' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'split_groups' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'split_groups' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_split_groups_au AFTER UPDATE OF "name", "currency", "kind", "closed_at" ON "split_groups" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'split_groups' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'grupo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'split_groups' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'split_groups' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'split_groups' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_split_groups_ad AFTER DELETE ON "split_groups" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'split_groups' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'split_groups' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'grupo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'split_groups' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'split_groups' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'split_groups' AND clave = CAST(OLD."id" AS TEXT);
END;

-- split_members (integrante)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'split_members', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "split_members";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'integrante', registro, 1 FROM sc_sync_identidades WHERE tabla = 'split_members';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "split_members" f JOIN sc_sync_identidades i
    ON i.tabla = 'split_members' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_split_members_ai AFTER INSERT ON "split_members" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('split_members', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'split_members' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'integrante', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'split_members' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'split_members' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'split_members' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_split_members_au AFTER UPDATE OF "group_id", "name", "is_me" ON "split_members" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'split_members' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'integrante', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'split_members' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'split_members' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'split_members' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_split_members_ad AFTER DELETE ON "split_members" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'split_members' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'split_members' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'integrante', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'split_members' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'split_members' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'split_members' AND clave = CAST(OLD."id" AS TEXT);
END;

-- split_expenses (gasto_grupal)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'split_expenses', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "split_expenses";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'gasto_grupal', registro, 1 FROM sc_sync_identidades WHERE tabla = 'split_expenses';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "split_expenses" f JOIN sc_sync_identidades i
    ON i.tabla = 'split_expenses' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_split_expenses_ai AFTER INSERT ON "split_expenses" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('split_expenses', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'split_expenses' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'gasto_grupal', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'split_expenses' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'split_expenses' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'split_expenses' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_split_expenses_au AFTER UPDATE OF "group_id", "payer_id", "description", "amount_minor", "occurred_on", "split_mode" ON "split_expenses" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'split_expenses' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'gasto_grupal', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'split_expenses' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'split_expenses' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'split_expenses' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_split_expenses_ad AFTER DELETE ON "split_expenses" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'split_expenses' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'split_expenses' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'gasto_grupal', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'split_expenses' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'split_expenses' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'split_expenses' AND clave = CAST(OLD."id" AS TEXT);
END;

-- split_shares (parte)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'split_shares', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "split_shares";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'parte', registro, 1 FROM sc_sync_identidades WHERE tabla = 'split_shares';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "split_shares" f JOIN sc_sync_identidades i
    ON i.tabla = 'split_shares' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_split_shares_ai AFTER INSERT ON "split_shares" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('split_shares', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'split_shares' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'parte', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'split_shares' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'split_shares' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'split_shares' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_split_shares_au AFTER UPDATE OF "expense_id", "member_id", "share_minor" ON "split_shares" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'split_shares' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'parte', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'split_shares' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'split_shares' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'split_shares' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_split_shares_ad AFTER DELETE ON "split_shares" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'split_shares' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'split_shares' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'parte', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'split_shares' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'split_shares' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'split_shares' AND clave = CAST(OLD."id" AS TEXT);
END;

-- subscriptions (suscripcion)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'subscriptions', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "subscriptions";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'suscripcion', registro, 1 FROM sc_sync_identidades WHERE tabla = 'subscriptions';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "subscriptions" f JOIN sc_sync_identidades i
    ON i.tabla = 'subscriptions' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_subscriptions_ai AFTER INSERT ON "subscriptions" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('subscriptions', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'subscriptions' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'suscripcion', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'subscriptions' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'subscriptions' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'subscriptions' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_subscriptions_au AFTER UPDATE OF "name", "amount_minor", "currency", "cycle", "next_charge_on", "trial_ends_on", "account_id", "category_id", "remind_days_before", "cancelled_on" ON "subscriptions" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'subscriptions' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'suscripcion', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'subscriptions' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'subscriptions' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'subscriptions' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_subscriptions_ad AFTER DELETE ON "subscriptions" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'subscriptions' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'subscriptions' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'suscripcion', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'subscriptions' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'subscriptions' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'subscriptions' AND clave = CAST(OLD."id" AS TEXT);
END;

-- products (producto)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'products', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "products";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'producto', registro, 1 FROM sc_sync_identidades WHERE tabla = 'products';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "products" f JOIN sc_sync_identidades i
    ON i.tabla = 'products' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_products_ai AFTER INSERT ON "products" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('products', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'products' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'producto', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'products' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'products' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'products' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_products_au AFTER UPDATE OF "name", "brand", "unit", "barcode" ON "products" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'products' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'producto', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'products' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'products' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'products' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_products_ad AFTER DELETE ON "products" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'products' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'products' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'producto', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'products' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'products' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'products' AND clave = CAST(OLD."id" AS TEXT);
END;

-- price_observations (precio)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'price_observations', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "price_observations";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'precio', registro, 1 FROM sc_sync_identidades WHERE tabla = 'price_observations';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "price_observations" f JOIN sc_sync_identidades i
    ON i.tabla = 'price_observations' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_price_observations_ai AFTER INSERT ON "price_observations" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('price_observations', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'price_observations' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'precio', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'price_observations' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'price_observations' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'price_observations' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_price_observations_au AFTER UPDATE OF "product_id", "store", "price_minor", "currency", "quantity", "observed_on", "source" ON "price_observations" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'price_observations' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'precio', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'price_observations' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'price_observations' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'price_observations' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_price_observations_ad AFTER DELETE ON "price_observations" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'price_observations' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'price_observations' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'precio', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'price_observations' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'price_observations' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'price_observations' AND clave = CAST(OLD."id" AS TEXT);
END;

-- exchange_rates (tasa)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'exchange_rates', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "exchange_rates";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'tasa', registro, 1 FROM sc_sync_identidades WHERE tabla = 'exchange_rates';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "exchange_rates" f JOIN sc_sync_identidades i
    ON i.tabla = 'exchange_rates' AND i.clave = CAST(f."id" AS TEXT);
CREATE TRIGGER sc_sync_exchange_rates_ai AFTER INSERT ON "exchange_rates" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('exchange_rates', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'exchange_rates' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'tasa', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'exchange_rates' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'exchange_rates' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'exchange_rates' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_exchange_rates_au AFTER UPDATE OF "currency", "base", "rate", "as_of", "source" ON "exchange_rates" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'exchange_rates' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'tasa', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'exchange_rates' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'exchange_rates' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'exchange_rates' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_exchange_rates_ad AFTER DELETE ON "exchange_rates" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'exchange_rates' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'exchange_rates' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'tasa', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'exchange_rates' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'exchange_rates' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'exchange_rates' AND clave = CAST(OLD."id" AS TEXT);
END;
''';

/// Identidades nuevas para una base del esquema 1 restaurada.
const String reconstruirSincronizacionV1 = r'''
-- Generado por scripts/generar-sincronizacion.mjs. No se edita a mano.
-- Asigna identidades nuevas a una base del esquema 1 restaurada o migrada al 2.

-- user_profiles (perfil)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'user_profiles', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "user_profiles";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'perfil', registro, 1 FROM sc_sync_identidades WHERE tabla = 'user_profiles';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "user_profiles" f JOIN sc_sync_identidades i
    ON i.tabla = 'user_profiles' AND i.clave = CAST(f."id" AS TEXT);

-- accounts (cuenta)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'accounts', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "accounts";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'cuenta', registro, 1 FROM sc_sync_identidades WHERE tabla = 'accounts';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "accounts" f JOIN sc_sync_identidades i
    ON i.tabla = 'accounts' AND i.clave = CAST(f."id" AS TEXT);

-- categories (categoria)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'categories', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "categories";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'categoria', registro, 1 FROM sc_sync_identidades WHERE tabla = 'categories';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "categories" f JOIN sc_sync_identidades i
    ON i.tabla = 'categories' AND i.clave = CAST(f."id" AS TEXT);

-- pockets (bolsillo)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'pockets', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "pockets";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'bolsillo', registro, 1 FROM sc_sync_identidades WHERE tabla = 'pockets';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "pockets" f JOIN sc_sync_identidades i
    ON i.tabla = 'pockets' AND i.clave = CAST(f."id" AS TEXT);

-- payroll_rules (regla_nomina)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'payroll_rules', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "payroll_rules";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'regla_nomina', registro, 1 FROM sc_sync_identidades WHERE tabla = 'payroll_rules';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "payroll_rules" f JOIN sc_sync_identidades i
    ON i.tabla = 'payroll_rules' AND i.clave = CAST(f."id" AS TEXT);

-- transactions (movimiento)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'transactions', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "transactions";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'movimiento', registro, 1 FROM sc_sync_identidades WHERE tabla = 'transactions';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "transactions" f JOIN sc_sync_identidades i
    ON i.tabla = 'transactions' AND i.clave = CAST(f."id" AS TEXT);

-- pocket_movements (movimiento_bolsillo)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'pocket_movements', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "pocket_movements";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'movimiento_bolsillo', registro, 1 FROM sc_sync_identidades WHERE tabla = 'pocket_movements';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "pocket_movements" f JOIN sc_sync_identidades i
    ON i.tabla = 'pocket_movements' AND i.clave = CAST(f."id" AS TEXT);

-- goals (meta)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'goals', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "goals";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'meta', registro, 1 FROM sc_sync_identidades WHERE tabla = 'goals';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "goals" f JOIN sc_sync_identidades i
    ON i.tabla = 'goals' AND i.clave = CAST(f."id" AS TEXT);

-- goal_milestones (hito)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'goal_milestones', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "goal_milestones";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'hito', registro, 1 FROM sc_sync_identidades WHERE tabla = 'goal_milestones';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "goal_milestones" f JOIN sc_sync_identidades i
    ON i.tabla = 'goal_milestones' AND i.clave = CAST(f."id" AS TEXT);

-- wishes (deseo)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'wishes', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "wishes";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'deseo', registro, 1 FROM sc_sync_identidades WHERE tabla = 'wishes';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "wishes" f JOIN sc_sync_identidades i
    ON i.tabla = 'wishes' AND i.clave = CAST(f."id" AS TEXT);

-- debts (deuda)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'debts', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "debts";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'deuda', registro, 1 FROM sc_sync_identidades WHERE tabla = 'debts';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "debts" f JOIN sc_sync_identidades i
    ON i.tabla = 'debts' AND i.clave = CAST(f."id" AS TEXT);

-- debt_payments (abono_deuda)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'debt_payments', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "debt_payments";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'abono_deuda', registro, 1 FROM sc_sync_identidades WHERE tabla = 'debt_payments';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "debt_payments" f JOIN sc_sync_identidades i
    ON i.tabla = 'debt_payments' AND i.clave = CAST(f."id" AS TEXT);

-- term_deposits (cdt)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'term_deposits', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "term_deposits";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'cdt', registro, 1 FROM sc_sync_identidades WHERE tabla = 'term_deposits';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "term_deposits" f JOIN sc_sync_identidades i
    ON i.tabla = 'term_deposits' AND i.clave = CAST(f."id" AS TEXT);

-- investments (inversion)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'investments', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "investments";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'inversion', registro, 1 FROM sc_sync_identidades WHERE tabla = 'investments';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "investments" f JOIN sc_sync_identidades i
    ON i.tabla = 'investments' AND i.clave = CAST(f."id" AS TEXT);

-- investment_trades (operacion_inversion)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'investment_trades', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "investment_trades";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'operacion_inversion', registro, 1 FROM sc_sync_identidades WHERE tabla = 'investment_trades';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "investment_trades" f JOIN sc_sync_identidades i
    ON i.tabla = 'investment_trades' AND i.clave = CAST(f."id" AS TEXT);

-- assets (activo)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'assets', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "assets";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'activo', registro, 1 FROM sc_sync_identidades WHERE tabla = 'assets';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "assets" f JOIN sc_sync_identidades i
    ON i.tabla = 'assets' AND i.clave = CAST(f."id" AS TEXT);

-- asset_entries (registro_activo)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'asset_entries', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "asset_entries";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'registro_activo', registro, 1 FROM sc_sync_identidades WHERE tabla = 'asset_entries';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "asset_entries" f JOIN sc_sync_identidades i
    ON i.tabla = 'asset_entries' AND i.clave = CAST(f."id" AS TEXT);

-- notebook_clients (cliente)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'notebook_clients', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "notebook_clients";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'cliente', registro, 1 FROM sc_sync_identidades WHERE tabla = 'notebook_clients';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "notebook_clients" f JOIN sc_sync_identidades i
    ON i.tabla = 'notebook_clients' AND i.clave = CAST(f."id" AS TEXT);

-- notebook_deals (acuerdo)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'notebook_deals', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "notebook_deals";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'acuerdo', registro, 1 FROM sc_sync_identidades WHERE tabla = 'notebook_deals';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "notebook_deals" f JOIN sc_sync_identidades i
    ON i.tabla = 'notebook_deals' AND i.clave = CAST(f."id" AS TEXT);

-- notebook_payments (abono)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'notebook_payments', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "notebook_payments";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'abono', registro, 1 FROM sc_sync_identidades WHERE tabla = 'notebook_payments';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "notebook_payments" f JOIN sc_sync_identidades i
    ON i.tabla = 'notebook_payments' AND i.clave = CAST(f."id" AS TEXT);

-- split_groups (grupo)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'split_groups', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "split_groups";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'grupo', registro, 1 FROM sc_sync_identidades WHERE tabla = 'split_groups';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "split_groups" f JOIN sc_sync_identidades i
    ON i.tabla = 'split_groups' AND i.clave = CAST(f."id" AS TEXT);

-- split_members (integrante)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'split_members', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "split_members";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'integrante', registro, 1 FROM sc_sync_identidades WHERE tabla = 'split_members';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "split_members" f JOIN sc_sync_identidades i
    ON i.tabla = 'split_members' AND i.clave = CAST(f."id" AS TEXT);

-- split_expenses (gasto_grupal)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'split_expenses', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "split_expenses";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'gasto_grupal', registro, 1 FROM sc_sync_identidades WHERE tabla = 'split_expenses';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "split_expenses" f JOIN sc_sync_identidades i
    ON i.tabla = 'split_expenses' AND i.clave = CAST(f."id" AS TEXT);

-- split_shares (parte)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'split_shares', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "split_shares";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'parte', registro, 1 FROM sc_sync_identidades WHERE tabla = 'split_shares';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "split_shares" f JOIN sc_sync_identidades i
    ON i.tabla = 'split_shares' AND i.clave = CAST(f."id" AS TEXT);

-- subscriptions (suscripcion)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'subscriptions', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "subscriptions";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'suscripcion', registro, 1 FROM sc_sync_identidades WHERE tabla = 'subscriptions';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "subscriptions" f JOIN sc_sync_identidades i
    ON i.tabla = 'subscriptions' AND i.clave = CAST(f."id" AS TEXT);

-- products (producto)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'products', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "products";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'producto', registro, 1 FROM sc_sync_identidades WHERE tabla = 'products';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "products" f JOIN sc_sync_identidades i
    ON i.tabla = 'products' AND i.clave = CAST(f."id" AS TEXT);

-- price_observations (precio)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'price_observations', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "price_observations";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'precio', registro, 1 FROM sc_sync_identidades WHERE tabla = 'price_observations';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "price_observations" f JOIN sc_sync_identidades i
    ON i.tabla = 'price_observations' AND i.clave = CAST(f."id" AS TEXT);

-- exchange_rates (tasa)
INSERT INTO sc_sync_identidades (tabla, clave, registro)
    SELECT 'exchange_rates', CAST("id" AS TEXT), lower(hex(randomblob(16))) FROM "exchange_rates";
INSERT INTO sc_sync_revisiones (entidad, registro, revision)
    SELECT 'tasa', registro, 1 FROM sc_sync_identidades WHERE tabla = 'exchange_rates';
INSERT INTO sc_sync_diario (registro)
    SELECT i.registro FROM "exchange_rates" f JOIN sc_sync_identidades i
    ON i.tabla = 'exchange_rates' AND i.clave = CAST(f."id" AS TEXT);
''';

/// Columnas, referencias y claves naturales de cada tabla compartida.
const String adaptadoresSincronizacionV1 = r'''
{
  "version": 1,
  "contrato": 2,
  "tablas": [
    {
      "tabla": "user_profiles",
      "entidad": "perfil",
      "clave": "id",
      "unico": true,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "name",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "base_currency",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "country_code",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "payday_days_json",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "emergency_months_goal",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        }
      ],
      "referencias": {},
      "natural": [
        {
          "columnas": [],
          "excepto": {}
        }
      ],
      "desde": 1
    },
    {
      "tabla": "accounts",
      "entidad": "cuenta",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "name",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "kind",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "institution",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "currency",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "opening_balance_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "credit_limit_minor",
          "tipo": "entero",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "statement_day",
          "tipo": "entero",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "due_day",
          "tipo": "entero",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "annual_rate_bp",
          "tipo": "entero",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "handling_fee_minor",
          "tipo": "entero",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "last_four",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "include_in_net_worth",
          "tipo": "booleano",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "archived",
          "tipo": "booleano",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "sort_order",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        }
      ],
      "referencias": {},
      "natural": [
        {
          "columnas": [
            "name",
            "kind",
            "currency"
          ],
          "excepto": {}
        }
      ],
      "desde": 1
    },
    {
      "tabla": "categories",
      "entidad": "categoria",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "name",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "kind",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "icon",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "system_key",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "archived",
          "tipo": "booleano",
          "nulo": false,
          "desde": 1
        }
      ],
      "referencias": {},
      "natural": [
        {
          "columnas": [
            "system_key"
          ],
          "excepto": {}
        },
        {
          "columnas": [
            "name",
            "kind"
          ],
          "excepto": {}
        }
      ],
      "desde": 1
    },
    {
      "tabla": "pockets",
      "entidad": "bolsillo",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "name",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "kind",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "monthly_target_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "icon",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "rollover",
          "tipo": "booleano",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "archived",
          "tipo": "booleano",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "sort_order",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        }
      ],
      "referencias": {},
      "natural": [
        {
          "columnas": [
            "name"
          ],
          "excepto": {}
        }
      ],
      "desde": 1
    },
    {
      "tabla": "payroll_rules",
      "entidad": "regla_nomina",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "pocket_id",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "mode",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "value",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "sort_order",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        }
      ],
      "referencias": {
        "pocket_id": "pockets"
      },
      "natural": [],
      "desde": 1
    },
    {
      "tabla": "transactions",
      "entidad": "movimiento",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "account_id",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "kind",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "amount_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "currency",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "occurred_on",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "description",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "merchant",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "category_id",
          "tipo": "entero",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "pocket_id",
          "tipo": "entero",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "counter_account_id",
          "tipo": "entero",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "transfer_group",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "installments",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "source",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "fingerprint",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "tax_document_id",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "notes",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "pending",
          "tipo": "booleano",
          "nulo": false,
          "desde": 1
        }
      ],
      "referencias": {
        "account_id": "accounts",
        "category_id": "categories",
        "pocket_id": "pockets",
        "counter_account_id": "accounts"
      },
      "natural": [
        {
          "excepto": {
            "fingerprint": null
          },
          "columnas": [
            "account_id",
            "fingerprint"
          ]
        }
      ],
      "desde": 1
    },
    {
      "tabla": "pocket_movements",
      "entidad": "movimiento_bolsillo",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "pocket_id",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "amount_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "occurred_on",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "reason",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "transaction_id",
          "tipo": "entero",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "note",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        }
      ],
      "referencias": {
        "pocket_id": "pockets",
        "transaction_id": "transactions"
      },
      "natural": [],
      "desde": 1
    },
    {
      "tabla": "goals",
      "entidad": "meta",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "title",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "story",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "target_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "currency",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "deadline_on",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "pocket_id",
          "tipo": "entero",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "cadence",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "achieved_at",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "archived",
          "tipo": "booleano",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "photo",
          "tipo": "texto",
          "nulo": true,
          "desde": 2
        },
        {
          "nombre": "scene",
          "tipo": "texto",
          "nulo": true,
          "desde": 2
        }
      ],
      "referencias": {
        "pocket_id": "pockets"
      },
      "natural": [],
      "desde": 1
    },
    {
      "tabla": "goal_milestones",
      "entidad": "hito",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "goal_id",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "title",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "amount_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "due_on",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "done_at",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        }
      ],
      "referencias": {
        "goal_id": "goals"
      },
      "natural": [],
      "desde": 1
    },
    {
      "tabla": "wishes",
      "entidad": "deseo",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "title",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "price_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "currency",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "priority",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "need_level",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "pocket_id",
          "tipo": "entero",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "wanted_by",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "bought_at",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "discarded_at",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        }
      ],
      "referencias": {
        "pocket_id": "pockets"
      },
      "natural": [],
      "desde": 1
    },
    {
      "tabla": "debts",
      "entidad": "deuda",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "name",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "lender",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "kind",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "principal_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "balance_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "currency",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "annual_rate_bp",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "min_payment_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "due_day",
          "tipo": "entero",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "term_months",
          "tipo": "entero",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "started_on",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "account_id",
          "tipo": "entero",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "closed_at",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        }
      ],
      "referencias": {
        "account_id": "accounts"
      },
      "natural": [],
      "desde": 1
    },
    {
      "tabla": "debt_payments",
      "entidad": "abono_deuda",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "debt_id",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "amount_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "extra_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "interest_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "paid_on",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "transaction_id",
          "tipo": "entero",
          "nulo": true,
          "desde": 1
        }
      ],
      "referencias": {
        "debt_id": "debts",
        "transaction_id": "transactions"
      },
      "natural": [],
      "desde": 1
    },
    {
      "tabla": "term_deposits",
      "entidad": "cdt",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "institution",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "principal_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "currency",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "annual_rate_bp",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "term_days",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "withholding_bp",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "opened_on",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "auto_renew",
          "tipo": "booleano",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "closed_at",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        }
      ],
      "referencias": {},
      "natural": [],
      "desde": 1
    },
    {
      "tabla": "investments",
      "entidad": "inversion",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "symbol",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "name",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "kind",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "currency",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "last_price_at",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "quote_online",
          "tipo": "booleano",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "archived",
          "tipo": "booleano",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "last_price_e8",
          "tipo": "entero",
          "nulo": true,
          "desde": 1
        }
      ],
      "referencias": {},
      "natural": [
        {
          "columnas": [
            "symbol",
            "kind"
          ],
          "excepto": {}
        }
      ],
      "desde": 1
    },
    {
      "tabla": "investment_trades",
      "entidad": "operacion_inversion",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "investment_id",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "side",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "occurred_on",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "note",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "quantity_e8",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "price_e8",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "fee_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        }
      ],
      "referencias": {
        "investment_id": "investments"
      },
      "natural": [],
      "desde": 1
    },
    {
      "tabla": "assets",
      "entidad": "activo",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "name",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "kind",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "value_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "currency",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "acquired_on",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "notes",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "rented",
          "tipo": "booleano",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "archived",
          "tipo": "booleano",
          "nulo": false,
          "desde": 1
        }
      ],
      "referencias": {},
      "natural": [],
      "desde": 1
    },
    {
      "tabla": "asset_entries",
      "entidad": "registro_activo",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "asset_id",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "kind",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "amount_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "occurred_on",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "note",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        }
      ],
      "referencias": {
        "asset_id": "assets"
      },
      "natural": [],
      "desde": 1
    },
    {
      "tabla": "notebook_clients",
      "entidad": "cliente",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "name",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "phone",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "notes",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "archived",
          "tipo": "booleano",
          "nulo": false,
          "desde": 1
        }
      ],
      "referencias": {},
      "natural": [],
      "desde": 1
    },
    {
      "tabla": "notebook_deals",
      "entidad": "acuerdo",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "client_id",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "kind",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "description",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "total_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "currency",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "interest_bp",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "installments",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "frequency_days",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "start_on",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "closed_at",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        }
      ],
      "referencias": {
        "client_id": "notebook_clients"
      },
      "natural": [],
      "desde": 1
    },
    {
      "tabla": "notebook_payments",
      "entidad": "abono",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "deal_id",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "amount_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "paid_on",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "note",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        }
      ],
      "referencias": {
        "deal_id": "notebook_deals"
      },
      "natural": [],
      "desde": 1
    },
    {
      "tabla": "split_groups",
      "entidad": "grupo",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "name",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "currency",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "kind",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "closed_at",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        }
      ],
      "referencias": {},
      "natural": [],
      "desde": 1
    },
    {
      "tabla": "split_members",
      "entidad": "integrante",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "group_id",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "name",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "is_me",
          "tipo": "booleano",
          "nulo": false,
          "desde": 1
        }
      ],
      "referencias": {
        "group_id": "split_groups"
      },
      "natural": [],
      "desde": 1
    },
    {
      "tabla": "split_expenses",
      "entidad": "gasto_grupal",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "group_id",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "payer_id",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "description",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "amount_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "occurred_on",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "split_mode",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        }
      ],
      "referencias": {
        "group_id": "split_groups",
        "payer_id": "split_members"
      },
      "natural": [],
      "desde": 1
    },
    {
      "tabla": "split_shares",
      "entidad": "parte",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "expense_id",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "member_id",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "share_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        }
      ],
      "referencias": {
        "expense_id": "split_expenses",
        "member_id": "split_members"
      },
      "natural": [],
      "desde": 1
    },
    {
      "tabla": "subscriptions",
      "entidad": "suscripcion",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "name",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "amount_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "currency",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "cycle",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "next_charge_on",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "trial_ends_on",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "account_id",
          "tipo": "entero",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "category_id",
          "tipo": "entero",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "remind_days_before",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "cancelled_on",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        }
      ],
      "referencias": {
        "account_id": "accounts",
        "category_id": "categories"
      },
      "natural": [],
      "desde": 1
    },
    {
      "tabla": "products",
      "entidad": "producto",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "name",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "brand",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        },
        {
          "nombre": "unit",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "barcode",
          "tipo": "texto",
          "nulo": true,
          "desde": 1
        }
      ],
      "referencias": {},
      "natural": [
        {
          "columnas": [
            "barcode"
          ],
          "excepto": {}
        },
        {
          "columnas": [
            "name",
            "brand",
            "unit"
          ],
          "excepto": {}
        }
      ],
      "desde": 1
    },
    {
      "tabla": "price_observations",
      "entidad": "precio",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "product_id",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "store",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "price_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "currency",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "quantity",
          "tipo": "real",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "observed_on",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "source",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        }
      ],
      "referencias": {
        "product_id": "products"
      },
      "natural": [],
      "desde": 1
    },
    {
      "tabla": "exchange_rates",
      "entidad": "tasa",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "currency",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "base",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "rate",
          "tipo": "real",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "as_of",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        },
        {
          "nombre": "source",
          "tipo": "texto",
          "nulo": false,
          "desde": 1
        }
      ],
      "referencias": {},
      "natural": [
        {
          "columnas": [
            "currency",
            "base",
            "as_of"
          ],
          "excepto": {}
        }
      ],
      "desde": 1
    },
    {
      "tabla": "future_decisions",
      "entidad": "decision_futura",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "plan",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "kind",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "template",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "title",
          "tipo": "texto",
          "nulo": true,
          "desde": 2
        },
        {
          "nombre": "currency",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "starts_on",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "months",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "price_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "down_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "annual_rate_bp",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "monthly_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "once_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "income_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "share_bp",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "debt_id",
          "tipo": "entero",
          "nulo": true,
          "desde": 2
        },
        {
          "nombre": "enabled",
          "tipo": "booleano",
          "nulo": false,
          "desde": 2
        }
      ],
      "referencias": {
        "debt_id": "debts"
      },
      "natural": [],
      "desde": 2
    },
    {
      "tabla": "future_assumptions",
      "entidad": "supuestos_futuro",
      "clave": "id",
      "unico": true,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "currency",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "income_minor",
          "tipo": "entero",
          "nulo": true,
          "desde": 2
        },
        {
          "nombre": "expense_minor",
          "tipo": "entero",
          "nulo": true,
          "desde": 2
        },
        {
          "nombre": "variation_minor",
          "tipo": "entero",
          "nulo": true,
          "desde": 2
        },
        {
          "nombre": "yield_bp",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        }
      ],
      "referencias": {},
      "natural": [
        {
          "columnas": [],
          "excepto": {}
        }
      ],
      "desde": 2
    },
    {
      "tabla": "month_closes",
      "entidad": "cierre_mes",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "month",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "steps",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "closed_at",
          "tipo": "texto",
          "nulo": true,
          "desde": 2
        }
      ],
      "referencias": {},
      "natural": [
        {
          "columnas": [
            "month"
          ],
          "excepto": {}
        }
      ],
      "desde": 2
    },
    {
      "tabla": "finding_reviews",
      "entidad": "aviso_revisado",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "fingerprint",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "reviewed_on",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        }
      ],
      "referencias": {},
      "natural": [
        {
          "columnas": [
            "fingerprint"
          ],
          "excepto": {}
        }
      ],
      "desde": 2
    },
    {
      "tabla": "shop_profiles",
      "entidad": "negocio",
      "clave": "id",
      "unico": true,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "name",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "contact",
          "tipo": "texto",
          "nulo": true,
          "desde": 2
        },
        {
          "nombre": "logo",
          "tipo": "texto",
          "nulo": true,
          "desde": 2
        },
        {
          "nombre": "currency",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "account_id",
          "tipo": "entero",
          "nulo": true,
          "desde": 2
        }
      ],
      "referencias": {
        "account_id": "accounts"
      },
      "natural": [
        {
          "columnas": [],
          "excepto": {}
        }
      ],
      "desde": 2
    },
    {
      "tabla": "shop_products",
      "entidad": "articulo",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "name",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "price_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "cost_minor",
          "tipo": "entero",
          "nulo": true,
          "desde": 2
        },
        {
          "nombre": "currency",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "tracks_stock",
          "tipo": "booleano",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "low_stock",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "photo",
          "tipo": "texto",
          "nulo": true,
          "desde": 2
        },
        {
          "nombre": "icon",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "sort_order",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "archived",
          "tipo": "booleano",
          "nulo": false,
          "desde": 2
        }
      ],
      "referencias": {},
      "natural": [
        {
          "columnas": [
            "name",
            "currency"
          ],
          "excepto": {}
        }
      ],
      "desde": 2
    },
    {
      "tabla": "shop_stock_entries",
      "entidad": "entrada_mercancia",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "product_id",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "quantity",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "unit_cost_minor",
          "tipo": "entero",
          "nulo": true,
          "desde": 2
        },
        {
          "nombre": "occurred_on",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "note",
          "tipo": "texto",
          "nulo": true,
          "desde": 2
        }
      ],
      "referencias": {
        "product_id": "shop_products"
      },
      "natural": [],
      "desde": 2
    },
    {
      "tabla": "shop_sales",
      "entidad": "venta",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "sold_at",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "currency",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "total_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "discount_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "method",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "client_id",
          "tipo": "entero",
          "nulo": true,
          "desde": 2
        },
        {
          "nombre": "deal_id",
          "tipo": "entero",
          "nulo": true,
          "desde": 2
        },
        {
          "nombre": "transaction_id",
          "tipo": "entero",
          "nulo": true,
          "desde": 2
        },
        {
          "nombre": "note",
          "tipo": "texto",
          "nulo": true,
          "desde": 2
        },
        {
          "nombre": "voided_at",
          "tipo": "texto",
          "nulo": true,
          "desde": 2
        }
      ],
      "referencias": {
        "client_id": "notebook_clients",
        "deal_id": "notebook_deals",
        "transaction_id": "transactions"
      },
      "natural": [],
      "desde": 2
    },
    {
      "tabla": "shop_sale_items",
      "entidad": "articulo_vendido",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "sale_id",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "product_id",
          "tipo": "entero",
          "nulo": true,
          "desde": 2
        },
        {
          "nombre": "name",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "quantity",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "unit_price_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "unit_cost_minor",
          "tipo": "entero",
          "nulo": true,
          "desde": 2
        }
      ],
      "referencias": {
        "sale_id": "shop_sales",
        "product_id": "shop_products"
      },
      "natural": [],
      "desde": 2
    },
    {
      "tabla": "shop_day_closes",
      "entidad": "caja_dia",
      "clave": "id",
      "unico": false,
      "publicar_si": null,
      "columnas": [
        {
          "nombre": "day",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "currency",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "opening_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "expected_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "counted_minor",
          "tipo": "entero",
          "nulo": false,
          "desde": 2
        },
        {
          "nombre": "note",
          "tipo": "texto",
          "nulo": true,
          "desde": 2
        },
        {
          "nombre": "closed_at",
          "tipo": "texto",
          "nulo": false,
          "desde": 2
        }
      ],
      "referencias": {},
      "natural": [
        {
          "columnas": [
            "day"
          ],
          "excepto": {}
        }
      ],
      "desde": 2
    }
  ]
}
''';

/// Migraciones del escritorio posteriores a la 2, en orden (la 3 primero): el
/// teléfono las aplica igual para que una copia se lea en los dos.
const List<String> migracionesPosterioresSincronizacion = [
  r'''
-- Esquema 3: las inversiones dejan los números de coma flotante (ADR-012).
--
-- Antes, el último precio, el precio y la comisión de cada operación eran REAL, y la
-- cantidad también. Ahora:
--   * `last_price_e8`, `price_e8` y `quantity_e8`: enteros con ocho decimales fijos
--     (la unidad × 10^8), la precisión habitual de las criptomonedas, que valen
--     fracciones de centavo;
--   * `fee_minor`: la comisión en centésimas, como todo monto de NB Capital.
-- En un dividendo o una comisión suelta, `price_e8` sigue siendo el monto total.
--
-- Los disparadores de sincronización que nombran columnas se quitan antes y se
-- rehacen con los nombres nuevos: SQLite no deja borrar una columna que un
-- disparador menciona, y la conversión no es un cambio de la persona, así que no
-- debe marcarse como pendiente de enviar.

DROP TRIGGER sc_sync_investments_au;
DROP TRIGGER sc_sync_investment_trades_au;

ALTER TABLE "investments" ADD COLUMN "last_price_e8" INTEGER NULL;
UPDATE "investments"
    SET "last_price_e8" = CAST(ROUND("last_price" * 100000000) AS INTEGER)
    WHERE "last_price" IS NOT NULL;
ALTER TABLE "investments" DROP COLUMN "last_price";

ALTER TABLE "investment_trades" ADD COLUMN "quantity_e8" INTEGER NOT NULL DEFAULT 0;
ALTER TABLE "investment_trades" ADD COLUMN "price_e8" INTEGER NOT NULL DEFAULT 0;
ALTER TABLE "investment_trades" ADD COLUMN "fee_minor" INTEGER NOT NULL DEFAULT 0;
UPDATE "investment_trades" SET
    "quantity_e8" = CAST(ROUND("quantity" * 100000000) AS INTEGER),
    "price_e8" = CAST(ROUND("price" * 100000000) AS INTEGER),
    "fee_minor" = CAST(ROUND("fee" * 100) AS INTEGER);
ALTER TABLE "investment_trades" DROP COLUMN "quantity";
ALTER TABLE "investment_trades" DROP COLUMN "price";
ALTER TABLE "investment_trades" DROP COLUMN "fee";

CREATE TRIGGER sc_sync_investments_au AFTER UPDATE OF "symbol", "name", "kind", "currency", "last_price_at", "quote_online", "archived", "last_price_e8" ON "investments" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'investments' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'inversion', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'investments' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'investments' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'investments' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_investment_trades_au AFTER UPDATE OF "investment_id", "side", "occurred_on", "note", "quantity_e8", "price_e8", "fee_minor" ON "investment_trades" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'investment_trades' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'operacion_inversion', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'investment_trades' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'investment_trades' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'investment_trades' AND clave = CAST(NEW."id" AS TEXT);
END;
''',
  r'''
-- Esquema 4: lo que guardan las experiencias de la 1.1.0 (ADR-018).
--
--   * «Tu futuro»: las decisiones que se sueltan sobre la línea y los supuestos cambiados.
--     Una decisión guarda su mes en el calendario, no «dentro de seis meses»: al pasar el
--     tiempo se acerca, no se corre.
--   * «El cierre del mes»: qué pasos se dieron de cada mes y qué avisos ya se revisaron.
--   * «El Mostrador»: el negocio, el catálogo, las entradas de mercancía, las ventas y la
--     caja de cada día. Las existencias no se guardan: se suman (entradas menos ventas), y
--     así vender a la vez en el teléfono y en el PC no pierde ninguna.
--   * Metas: una miniatura que viaja al otro equipo; la imagen grande sigue siendo local.
--
-- Cada tabla va en una línea porque así las lee `scripts/generar-sincronizacion.mjs`, que
-- escribe todo lo que hay después de la marca del final.

CREATE TABLE "future_decisions" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "plan" INTEGER NOT NULL DEFAULT 1, "kind" TEXT NOT NULL CHECK ("kind" IN ('purchase', 'job', 'pause', 'expense', 'cut', 'prepay')), "template" TEXT NOT NULL DEFAULT 'other', "title" TEXT NULL, "currency" TEXT NOT NULL, "starts_on" TEXT NOT NULL, "months" INTEGER NOT NULL DEFAULT 0, "price_minor" INTEGER NOT NULL DEFAULT 0, "down_minor" INTEGER NOT NULL DEFAULT 0, "annual_rate_bp" INTEGER NOT NULL DEFAULT 0, "monthly_minor" INTEGER NOT NULL DEFAULT 0, "once_minor" INTEGER NOT NULL DEFAULT 0, "income_minor" INTEGER NOT NULL DEFAULT 0, "share_bp" INTEGER NOT NULL DEFAULT 0, "debt_id" INTEGER NULL REFERENCES debts (id) ON DELETE CASCADE, "enabled" INTEGER NOT NULL DEFAULT 1 CHECK ("enabled" IN (0, 1)), "created_at" TEXT NOT NULL DEFAULT (CURRENT_TIMESTAMP));
CREATE TABLE "future_assumptions" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "currency" TEXT NOT NULL, "income_minor" INTEGER NULL, "expense_minor" INTEGER NULL, "variation_minor" INTEGER NULL, "yield_bp" INTEGER NOT NULL DEFAULT 0);
CREATE TABLE "month_closes" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "month" TEXT NOT NULL UNIQUE, "steps" TEXT NOT NULL DEFAULT '', "closed_at" TEXT NULL);
CREATE TABLE "finding_reviews" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "fingerprint" TEXT NOT NULL UNIQUE, "reviewed_on" TEXT NOT NULL);
CREATE TABLE "shop_profiles" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "contact" TEXT NULL, "logo" TEXT NULL, "currency" TEXT NOT NULL, "account_id" INTEGER NULL REFERENCES accounts (id) ON DELETE SET NULL);
CREATE TABLE "shop_products" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "price_minor" INTEGER NOT NULL, "cost_minor" INTEGER NULL, "currency" TEXT NOT NULL, "tracks_stock" INTEGER NOT NULL DEFAULT 0 CHECK ("tracks_stock" IN (0, 1)), "low_stock" INTEGER NOT NULL DEFAULT 0, "photo" TEXT NULL, "icon" TEXT NOT NULL DEFAULT 'etiqueta', "sort_order" INTEGER NOT NULL DEFAULT 0, "archived" INTEGER NOT NULL DEFAULT 0 CHECK ("archived" IN (0, 1)), "created_at" TEXT NOT NULL DEFAULT (CURRENT_TIMESTAMP));
CREATE TABLE "shop_stock_entries" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "product_id" INTEGER NOT NULL REFERENCES shop_products (id) ON DELETE CASCADE, "quantity" INTEGER NOT NULL, "unit_cost_minor" INTEGER NULL, "occurred_on" TEXT NOT NULL, "note" TEXT NULL);
CREATE TABLE "shop_sales" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "sold_at" TEXT NOT NULL, "currency" TEXT NOT NULL, "total_minor" INTEGER NOT NULL, "discount_minor" INTEGER NOT NULL DEFAULT 0, "method" TEXT NOT NULL CHECK ("method" IN ('cash', 'transfer', 'card', 'credit')), "client_id" INTEGER NULL REFERENCES notebook_clients (id) ON DELETE SET NULL, "deal_id" INTEGER NULL REFERENCES notebook_deals (id) ON DELETE SET NULL, "transaction_id" INTEGER NULL REFERENCES transactions (id) ON DELETE SET NULL, "note" TEXT NULL, "voided_at" TEXT NULL);
CREATE TABLE "shop_sale_items" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "sale_id" INTEGER NOT NULL REFERENCES shop_sales (id) ON DELETE CASCADE, "product_id" INTEGER NULL REFERENCES shop_products (id) ON DELETE SET NULL, "name" TEXT NOT NULL, "quantity" INTEGER NOT NULL, "unit_price_minor" INTEGER NOT NULL, "unit_cost_minor" INTEGER NULL);
CREATE TABLE "shop_day_closes" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "day" TEXT NOT NULL UNIQUE, "currency" TEXT NOT NULL, "opening_minor" INTEGER NOT NULL DEFAULT 0, "expected_minor" INTEGER NOT NULL, "counted_minor" INTEGER NOT NULL, "note" TEXT NULL, "closed_at" TEXT NOT NULL);

CREATE INDEX idx_shop_stock_product ON shop_stock_entries (product_id);
CREATE INDEX idx_shop_sales_day ON shop_sales (sold_at DESC);
CREATE INDEX idx_shop_items_sale ON shop_sale_items (sale_id);
CREATE INDEX idx_shop_items_product ON shop_sale_items (product_id);

ALTER TABLE "goals" ADD COLUMN "photo" TEXT NULL;
ALTER TABLE "goals" ADD COLUMN "scene" TEXT NULL;

-- == Sincronización: lo que sigue lo escribe scripts/generar-sincronizacion.mjs ==

DROP TRIGGER sc_sync_goals_au;
CREATE TRIGGER sc_sync_goals_au AFTER UPDATE OF "title", "story", "target_minor", "currency", "deadline_on", "pocket_id", "cadence", "achieved_at", "archived", "photo", "scene" ON "goals" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'goals' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'meta', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'goals' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'goals' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'goals' AND clave = CAST(NEW."id" AS TEXT);
END;

-- future_decisions (decision_futura)
CREATE TRIGGER sc_sync_future_decisions_ai AFTER INSERT ON "future_decisions" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('future_decisions', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'future_decisions' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'decision_futura', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'future_decisions' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'future_decisions' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'future_decisions' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_future_decisions_au AFTER UPDATE OF "plan", "kind", "template", "title", "currency", "starts_on", "months", "price_minor", "down_minor", "annual_rate_bp", "monthly_minor", "once_minor", "income_minor", "share_bp", "debt_id", "enabled" ON "future_decisions" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'future_decisions' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'decision_futura', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'future_decisions' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'future_decisions' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'future_decisions' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_future_decisions_ad AFTER DELETE ON "future_decisions" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'future_decisions' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'future_decisions' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'decision_futura', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'future_decisions' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'future_decisions' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'future_decisions' AND clave = CAST(OLD."id" AS TEXT);
END;

-- future_assumptions (supuestos_futuro)
CREATE TRIGGER sc_sync_future_assumptions_ai AFTER INSERT ON "future_assumptions" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('future_assumptions', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'future_assumptions' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'supuestos_futuro', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'future_assumptions' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'future_assumptions' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'future_assumptions' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_future_assumptions_au AFTER UPDATE OF "currency", "income_minor", "expense_minor", "variation_minor", "yield_bp" ON "future_assumptions" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'future_assumptions' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'supuestos_futuro', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'future_assumptions' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'future_assumptions' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'future_assumptions' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_future_assumptions_ad AFTER DELETE ON "future_assumptions" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'future_assumptions' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'future_assumptions' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'supuestos_futuro', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'future_assumptions' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'future_assumptions' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'future_assumptions' AND clave = CAST(OLD."id" AS TEXT);
END;

-- month_closes (cierre_mes)
CREATE TRIGGER sc_sync_month_closes_ai AFTER INSERT ON "month_closes" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('month_closes', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'month_closes' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'cierre_mes', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'month_closes' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'month_closes' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'month_closes' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_month_closes_au AFTER UPDATE OF "month", "steps", "closed_at" ON "month_closes" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'month_closes' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'cierre_mes', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'month_closes' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'month_closes' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'month_closes' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_month_closes_ad AFTER DELETE ON "month_closes" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'month_closes' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'month_closes' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'cierre_mes', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'month_closes' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'month_closes' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'month_closes' AND clave = CAST(OLD."id" AS TEXT);
END;

-- finding_reviews (aviso_revisado)
CREATE TRIGGER sc_sync_finding_reviews_ai AFTER INSERT ON "finding_reviews" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('finding_reviews', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'finding_reviews' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'aviso_revisado', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'finding_reviews' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'finding_reviews' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'finding_reviews' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_finding_reviews_au AFTER UPDATE OF "fingerprint", "reviewed_on" ON "finding_reviews" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'finding_reviews' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'aviso_revisado', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'finding_reviews' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'finding_reviews' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'finding_reviews' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_finding_reviews_ad AFTER DELETE ON "finding_reviews" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'finding_reviews' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'finding_reviews' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'aviso_revisado', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'finding_reviews' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'finding_reviews' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'finding_reviews' AND clave = CAST(OLD."id" AS TEXT);
END;

-- shop_profiles (negocio)
CREATE TRIGGER sc_sync_shop_profiles_ai AFTER INSERT ON "shop_profiles" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('shop_profiles', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'shop_profiles' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'negocio', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'shop_profiles' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'shop_profiles' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'shop_profiles' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_shop_profiles_au AFTER UPDATE OF "name", "contact", "logo", "currency", "account_id" ON "shop_profiles" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'shop_profiles' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'negocio', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'shop_profiles' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'shop_profiles' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'shop_profiles' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_shop_profiles_ad AFTER DELETE ON "shop_profiles" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'shop_profiles' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'shop_profiles' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'negocio', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'shop_profiles' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'shop_profiles' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'shop_profiles' AND clave = CAST(OLD."id" AS TEXT);
END;

-- shop_products (articulo)
CREATE TRIGGER sc_sync_shop_products_ai AFTER INSERT ON "shop_products" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('shop_products', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'shop_products' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'articulo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'shop_products' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'shop_products' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'shop_products' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_shop_products_au AFTER UPDATE OF "name", "price_minor", "cost_minor", "currency", "tracks_stock", "low_stock", "photo", "icon", "sort_order", "archived" ON "shop_products" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'shop_products' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'articulo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'shop_products' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'shop_products' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'shop_products' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_shop_products_ad AFTER DELETE ON "shop_products" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'shop_products' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'shop_products' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'articulo', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'shop_products' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'shop_products' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'shop_products' AND clave = CAST(OLD."id" AS TEXT);
END;

-- shop_stock_entries (entrada_mercancia)
CREATE TRIGGER sc_sync_shop_stock_entries_ai AFTER INSERT ON "shop_stock_entries" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('shop_stock_entries', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'shop_stock_entries' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'entrada_mercancia', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'shop_stock_entries' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'shop_stock_entries' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'shop_stock_entries' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_shop_stock_entries_au AFTER UPDATE OF "product_id", "quantity", "unit_cost_minor", "occurred_on", "note" ON "shop_stock_entries" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'shop_stock_entries' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'entrada_mercancia', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'shop_stock_entries' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'shop_stock_entries' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'shop_stock_entries' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_shop_stock_entries_ad AFTER DELETE ON "shop_stock_entries" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'shop_stock_entries' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'shop_stock_entries' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'entrada_mercancia', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'shop_stock_entries' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'shop_stock_entries' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'shop_stock_entries' AND clave = CAST(OLD."id" AS TEXT);
END;

-- shop_sales (venta)
CREATE TRIGGER sc_sync_shop_sales_ai AFTER INSERT ON "shop_sales" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('shop_sales', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'shop_sales' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'venta', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'shop_sales' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'shop_sales' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'shop_sales' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_shop_sales_au AFTER UPDATE OF "sold_at", "currency", "total_minor", "discount_minor", "method", "client_id", "deal_id", "transaction_id", "note", "voided_at" ON "shop_sales" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'shop_sales' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'venta', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'shop_sales' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'shop_sales' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'shop_sales' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_shop_sales_ad AFTER DELETE ON "shop_sales" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'shop_sales' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'shop_sales' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'venta', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'shop_sales' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'shop_sales' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'shop_sales' AND clave = CAST(OLD."id" AS TEXT);
END;

-- shop_sale_items (articulo_vendido)
CREATE TRIGGER sc_sync_shop_sale_items_ai AFTER INSERT ON "shop_sale_items" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('shop_sale_items', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'shop_sale_items' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'articulo_vendido', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'shop_sale_items' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'shop_sale_items' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'shop_sale_items' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_shop_sale_items_au AFTER UPDATE OF "sale_id", "product_id", "name", "quantity", "unit_price_minor", "unit_cost_minor" ON "shop_sale_items" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'shop_sale_items' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'articulo_vendido', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'shop_sale_items' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'shop_sale_items' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'shop_sale_items' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_shop_sale_items_ad AFTER DELETE ON "shop_sale_items" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'shop_sale_items' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'shop_sale_items' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'articulo_vendido', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'shop_sale_items' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'shop_sale_items' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'shop_sale_items' AND clave = CAST(OLD."id" AS TEXT);
END;

-- shop_day_closes (caja_dia)
CREATE TRIGGER sc_sync_shop_day_closes_ai AFTER INSERT ON "shop_day_closes" BEGIN
    INSERT INTO sc_sync_identidades (tabla, clave, registro)
        VALUES ('shop_day_closes', CAST(NEW."id" AS TEXT),
            coalesce((SELECT registro FROM sc_sync_control WHERE id = 1), lower(hex(randomblob(16)))))
        ON CONFLICT (tabla, clave) DO UPDATE SET eliminado = 0;
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'shop_day_closes' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'caja_dia', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'shop_day_closes' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'shop_day_closes' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'shop_day_closes' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_shop_day_closes_au AFTER UPDATE OF "day", "currency", "opening_minor", "expected_minor", "counted_minor", "note", "closed_at" ON "shop_day_closes" BEGIN
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'shop_day_closes' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'caja_dia', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'shop_day_closes' AND clave = CAST(NEW."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'shop_day_closes' AND clave = CAST(NEW."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'shop_day_closes' AND clave = CAST(NEW."id" AS TEXT);
END;
CREATE TRIGGER sc_sync_shop_day_closes_ad AFTER DELETE ON "shop_day_closes" BEGIN
    UPDATE sc_sync_identidades SET eliminado = 1 WHERE tabla = 'shop_day_closes' AND clave = CAST(OLD."id" AS TEXT);
    UPDATE sc_sync_identidades SET en_conflicto = 0
        WHERE tabla = 'shop_day_closes' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0;
    INSERT INTO sc_sync_revisiones (entidad, registro, revision)
        SELECT 'caja_dia', registro, compartida + 1 FROM sc_sync_identidades
        WHERE tabla = 'shop_day_closes' AND clave = CAST(OLD."id" AS TEXT) AND (SELECT aplicando FROM sc_sync_control WHERE id = 1) = 0
        ON CONFLICT (entidad, registro) DO UPDATE SET revision = excluded.revision;
    DELETE FROM sc_sync_diario WHERE registro = (SELECT registro FROM sc_sync_identidades WHERE tabla = 'shop_day_closes' AND clave = CAST(OLD."id" AS TEXT));
    INSERT INTO sc_sync_diario (registro, origen)
        SELECT registro, (SELECT origen FROM sc_sync_control WHERE id = 1) FROM sc_sync_identidades
        WHERE tabla = 'shop_day_closes' AND clave = CAST(OLD."id" AS TEXT);
END;
''',
];
