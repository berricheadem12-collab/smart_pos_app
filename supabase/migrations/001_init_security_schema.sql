-- -----------------------------------------------------
-- Initial security schema for smart_pos_app (Supabase)
-- -----------------------------------------------------

-- Row-level security is enabled per-table via explicit ENABLE ROW LEVEL SECURITY
-- (no global database setting); each table defines its own policies.

-- -----------------------------------------------------
-- Table: tenants
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS tenants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- RLS: tenants are scoped to the authenticated user’s organization
ALTER TABLE tenants ENABLE ROW LEVEL SECURITY;

-- Policy: users can read their own tenant row (key is id)
CREATE POLICY tenant_select_policy ON tenants
    FOR SELECT USING (
        id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid
        OR auth.uid() IN (SELECT id FROM users WHERE role = 'super_admin')
    );

-- -----------------------------------------------------
-- Table: users
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    email TEXT UNIQUE NOT NULL,
    password_hash TEXT NOT NULL, -- Argon2id or bcrypt hash
    role TEXT NOT NULL CHECK (role IN ('super_admin','admin','staff','viewer')),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- RLS: users are scoped to their tenant
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- Policy: users can select only rows in their tenant
CREATE POLICY user_select_policy ON users
    FOR SELECT USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);
-- INSERT is allowed only for super_admin via admin channel; others blocked
CREATE POLICY user_insert_policy ON users
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM users AS admin
            WHERE admin.id = auth.uid()
            AND admin.role = 'super_admin'
        )
    );
-- UPDATE allowed only for super_admin or the own row when tenant matches
CREATE POLICY user_update_policy ON users
    FOR UPDATE USING (
        (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid
         AND (auth.uid() IN (
             SELECT id FROM users WHERE role = 'super_admin'
         )
         OR auth.uid() = id))
    );
-- DELETE only for super_admin via protected admin function
CREATE POLICY user_delete_policy ON users
    FOR DELETE USING (
        EXISTS (
            SELECT 1 FROM users AS admin
            WHERE admin.id = auth.uid()
            AND admin.role = 'super_admin'
        )
    );

-- -----------------------------------------------------
-- Table: devices
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS devices (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    device_token_hash BYTEA NOT NULL,
    platform TEXT NOT NULL CHECK (platform IN ('android','ios','windows')),
    is_blocked BOOLEAN DEFAULT false,
    revoked_at TIMESTAMP WITH TIME ZONE,
    last_sync_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- RLS: devices scoped to tenant
ALTER TABLE devices ENABLE ROW LEVEL SECURITY;

-- Policy: select devices in own tenant
CREATE POLICY device_select_policy ON devices
    FOR SELECT USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);
-- Insert only by authenticated user belonging to same tenant
CREATE POLICY device_insert_policy ON devices
    FOR INSERT WITH CHECK (
        tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid
    );
-- Update allowed only for super_admin or to set is_blocked/revoked_at via protected admin path (tenant must match)
CREATE POLICY device_update_policy ON devices
    FOR UPDATE USING (
        tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid
        AND (auth.uid() IN (
            SELECT id FROM users WHERE role = 'super_admin'
        )
        OR current_setting('app.is_admin_action', true) = 'true')
    );
-- Delete only by super_admin via protected admin function
CREATE POLICY device_delete_policy ON devices
    FOR DELETE USING (
        EXISTS (
            SELECT 1 FROM users AS admin
            WHERE admin.id = auth.uid()
            AND admin.role = 'super_admin'
        )
    );

-- -----------------------------------------------------
-- Table: products
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    sku TEXT,
    -- Unique constraint on sku within the same tenant; NULLs are allowed multiple times
    CONSTRAINT uq_tenant_sku UNIQUE (tenant_id, sku),
    price_cents INTEGER NOT NULL DEFAULT 0,
    stock INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- RLS: products scoped to tenant
ALTER TABLE products ENABLE ROW LEVEL SECURITY;

-- Policy: select products in own tenant
CREATE POLICY product_select_policy ON products
    FOR SELECT USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);
-- Insert only by super_admin or when tenant matches
CREATE POLICY product_insert_policy ON products
    FOR INSERT WITH CHECK (
        tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid
        AND auth.uid() IN (
            SELECT id FROM users WHERE role = 'super_admin'
        )
    );
-- Update only by super_admin or when tenant matches (via admin channel)
CREATE POLICY product_update_policy ON products
    FOR UPDATE USING (
        tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid
        AND auth.uid() IN (
            SELECT id FROM users WHERE role = 'super_admin'
        )
    );
-- Delete only by super_admin
CREATE POLICY product_delete_policy ON products
    FOR DELETE USING (
        auth.uid() IN (
            SELECT id FROM users WHERE role = 'super_admin'
        )
    );

-- -----------------------------------------------------
-- Table: inventory_movements
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS inventory_movements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    product_id UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
    movement_type TEXT NOT NULL CHECK (movement_type IN ('in','out','adjust')),
    quantity INTEGER NOT NULL,
    reason TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    created_by UUID REFERENCES users(id) ON DELETE SET NULL
);

-- RLS: inventory movements scoped to tenant
ALTER TABLE inventory_movements ENABLE ROW LEVEL SECURITY;

-- Policy: select movements in own tenant
CREATE POLICY inventory_select_policy ON inventory_movements
    FOR SELECT USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);
-- Insert only by super_admin or via approved app flow
CREATE POLICY inventory_insert_policy ON inventory_movements
    FOR INSERT WITH CHECK (
        tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid
        AND auth.uid() IN (
            SELECT id FROM users WHERE role IN ('super_admin','staff')
        )
    );
-- Update only by super_admin
CREATE POLICY inventory_update_policy ON inventory_movements
    FOR UPDATE USING (
        auth.uid() IN (
            SELECT id FROM users WHERE role = 'super_admin'
        )
    );
-- Delete only by super_admin
CREATE POLICY inventory_delete_policy ON inventory_movements
    FOR DELETE USING (
        auth.uid() IN (
            SELECT id FROM users WHERE role = 'super_admin'
        )
    );

-- -----------------------------------------------------
-- Table: invoices
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS invoices (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open','paid','cancelled','refunded')),
    subtotal_cents INTEGER NOT NULL DEFAULT 0,
    tax_cents INTEGER NOT NULL DEFAULT 0,
    total_cents INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- RLS: invoices scoped to tenant
ALTER TABLE invoices ENABLE ROW LEVEL SECURITY;

-- Policy: select invoices in own tenant
CREATE POLICY invoice_select_policy ON invoices
    FOR SELECT USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);
-- Insert only by super_admin or via app flow (user_id may be set)
CREATE POLICY invoice_insert_policy ON invoices
    FOR INSERT WITH CHECK (
        tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid
    );
-- Update only by super_admin
CREATE POLICY invoice_update_policy ON invoices
    FOR UPDATE USING (
        auth.uid() IN (
            SELECT id FROM users WHERE role = 'super_admin'
        )
    );
-- Delete only by super_admin
CREATE POLICY invoice_delete_policy ON invoices
    FOR DELETE USING (
        auth.uid() IN (
            SELECT id FROM users WHERE role = 'super_admin'
        )
    );

-- -----------------------------------------------------
-- Table: audit_logs
-- -----------------------------------------------------
-- Immutable log of all data changes; INSERT is driven by SECURITY DEFINER triggers.
-- UPDATE and DELETE are blocked globally.
CREATE TABLE IF NOT EXISTS audit_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    action TEXT NOT NULL CHECK (action IN ('INSERT','UPDATE','DELETE','LOGIN','LOGOUT','DEVICE_REGISTER','DEVICE_UNREGISTER')),
    target_table TEXT NOT NULL,
    target_id UUID,
    old_values JSONB,
    new_values JSONB,
    device_id UUID,
    ip_address INET,
    entry_hash BYTEA,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- RLS: audit_logs are read‑only for all roles
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;

-- Policy: select audit entries in own tenant (or super_admin via protected channel)
CREATE POLICY audit_log_select_policy ON audit_logs
    FOR SELECT USING (
        tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid
        OR auth.uid() IN (
            SELECT id FROM users WHERE role = 'super_admin'
        )
    );
-- Block any UPDATE on audit_logs
CREATE POLICY audit_logs_no_update ON audit_logs
    FOR UPDATE
    USING (false);
-- Block any DELETE on audit_logs
CREATE POLICY audit_logs_no_delete ON audit_logs
    FOR DELETE
    USING (false);

-- -----------------------------------------------------
-- Helper: set_config for current tenant (set by auth middleware at login)
-- -----------------------------------------------------
-- Example: SELECT set_config('app.current_tenant_id', 'some-tenant-uuid', false);
-- This value is read by the RLS policies above via current_setting.

-- -----------------------------------------------------
-- SECURITY DEFINER triggers to auto‑populate audit_logs on DML
-- -----------------------------------------------------

-- Trigger for products: AFTER INSERT, UPDATE, DELETE
CREATE OR REPLACE FUNCTION public.audit_products_trigger()
RETURNS TRIGGER AS $$
DECLARE
    v_user uuid := auth.uid();
    v_device_id uuid := NULL;
    v_ip_address text := NULL;
    v_entry_hash bytea := NULL;
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO audit_logs (tenant_id, user_id, action, target_table, target_id, new_values, device_id, ip_address, entry_hash)
        VALUES (
            NULLIF(current_setting('app.current_tenant_id', true), '')::uuid,
            v_user,
            'INSERT',
            'products',
            NEW.id,
            to_jsonb(NEW),
            v_device_id,
            v_ip_address,
            v_entry_hash
        );
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO audit_logs (tenant_id, user_id, action, target_table, target_id, old_values, new_values, device_id, ip_address, entry_hash)
        VALUES (
            NULLIF(current_setting('app.current_tenant_id', true), '')::uuid,
            v_user,
            'UPDATE',
            'products',
            NEW.id,
            to_jsonb(OLD),
            to_jsonb(NEW),
            v_device_id,
            v_ip_address,
            v_entry_hash
        );
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO audit_logs (tenant_id, user_id, action, target_table, target_id, old_values, device_id, ip_address, entry_hash)
        VALUES (
            NULLIF(current_setting('app.current_tenant_id', true), '')::uuid,
            v_user,
            'DELETE',
            'products',
            OLD.id,
            to_jsonb(OLD),
            NULL,
            NULL,
            NULL
        );
        RETURN OLD;
    END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER products_audit_trigger
AFTER INSERT OR UPDATE OR DELETE ON products
FOR EACH ROW EXECUTE FUNCTION public.audit_products_trigger();

-- Trigger for invoices: AFTER INSERT, UPDATE, DELETE
CREATE OR REPLACE FUNCTION public.audit_invoices_trigger()
RETURNS TRIGGER AS $$
DECLARE
    v_user uuid := auth.uid();
    v_device_id uuid := NULL;
    v_ip_address text := NULL;
    v_entry_hash bytea := NULL;
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO audit_logs (tenant_id, user_id, action, target_table, target_id, new_values, device_id, ip_address, entry_hash)
        VALUES (
            NULLIF(current_setting('app.current_tenant_id', true), '')::uuid,
            v_user,
            'INSERT',
            'invoices',
            NEW.id,
            to_jsonb(NEW),
            v_device_id,
            v_ip_address,
            v_entry_hash
        );
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO audit_logs (tenant_id, user_id, action, target_table, target_id, old_values, new_values, device_id, ip_address, entry_hash)
        VALUES (
            NULLIF(current_setting('app.current_tenant_id', true), '')::uuid,
            v_user,
            'UPDATE',
            'invoices',
            NEW.id,
            to_jsonb(OLD),
            to_jsonb(NEW),
            v_device_id,
            v_ip_address,
            v_entry_hash
        );
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO audit_logs (tenant_id, user_id, action, target_table, target_id, old_values, device_id, ip_address, entry_hash)
        VALUES (
            NULLIF(current_setting('app.current_tenant_id', true), '')::uuid,
            v_user,
            'DELETE',
            'invoices',
            OLD.id,
            to_jsonb(OLD),
            NULL,
            NULL,
            NULL
        );
        RETURN OLD;
    END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER invoices_audit_trigger
AFTER INSERT OR UPDATE OR DELETE ON invoices
FOR EACH ROW EXECUTE FUNCTION public.audit_invoices_trigger();

-- Trigger for devices: AFTER INSERT, UPDATE, DELETE
-- device_id column uses COALESCE(NEW.id, OLD.id) to capture the device id
-- regardless of operation type (INSERT has NEW.id, DELETE has OLD.id, UPDATE keeps the latest).
CREATE OR REPLACE FUNCTION public.audit_devices_trigger()
RETURNS TRIGGER AS $$
DECLARE
    v_user uuid := auth.uid();
    v_device_id uuid := COALESCE(NEW.id, OLD.id);
    v_ip_address text := NULL;
    v_entry_hash bytea := NULL;
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO audit_logs (tenant_id, user_id, action, target_table, target_id, new_values, device_id, ip_address, entry_hash)
        VALUES (
            NULLIF(current_setting('app.current_tenant_id', true), '')::uuid,
            v_user,
            'INSERT',
            'devices',
            NEW.id,
            to_jsonb(NEW),
            v_device_id,
            v_ip_address,
            v_entry_hash
        );
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO audit_logs (tenant_id, user_id, action, target_table, target_id, old_values, new_values, device_id, ip_address, entry_hash)
        VALUES (
            NULLIF(current_setting('app.current_tenant_id', true), '')::uuid,
            v_user,
            'UPDATE',
            'devices',
            NEW.id,
            to_jsonb(OLD),
            to_jsonb(NEW),
            v_device_id,
            v_ip_address,
            v_entry_hash
        );
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO audit_logs (tenant_id, user_id, action, target_table, target_id, old_values, device_id, ip_address, entry_hash)
        VALUES (
            NULLIF(current_setting('app.current_tenant_id', true), '')::uuid,
            v_user,
            'DELETE',
            'devices',
            OLD.id,
            to_jsonb(OLD),
            v_device_id,
            NULL,
            NULL
        );
        RETURN OLD;
    END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER devices_audit_trigger
AFTER INSERT OR UPDATE OR DELETE ON devices
FOR EACH ROW EXECUTE FUNCTION public.audit_devices_trigger();

-- -----------------------------------------------------
-- Table: invoice_items (new)
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS invoice_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    invoice_id UUID NOT NULL REFERENCES invoices(id) ON DELETE CASCADE,
    product_id UUID REFERENCES products(id) ON DELETE SET NULL,
    barcode TEXT, -- scanned barcode value
    quantity INTEGER NOT NULL DEFAULT 1,
    unit_price_cents INTEGER NOT NULL DEFAULT 0,
    line_total_cents INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- RLS: invoice_items scoped to tenant via invoice tenant_id
ALTER TABLE invoice_items ENABLE ROW LEVEL SECURITY;

-- Policy: select items belonging to invoices in own tenant
CREATE POLICY invoice_item_select_policy ON invoice_items
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM invoices i
            WHERE i.id = invoice_id
            AND i.tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid
        )
    );
-- Insert only by super_admin or via app flow
CREATE POLICY invoice_item_insert_policy ON invoice_items
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM invoices i
            WHERE i.id = invoice_id
            AND i.tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid
        )
    );
-- Update only by super_admin
CREATE POLICY invoice_item_update_policy ON invoice_items
    FOR UPDATE USING (
        auth.uid() IN (
            SELECT id FROM users WHERE role = 'super_admin'
        )
    );
-- Delete only by super_admin
CREATE POLICY invoice_item_delete_policy ON invoice_items
    FOR DELETE USING (
        auth.uid() IN (
            SELECT id FROM users WHERE role = 'super_admin'
        )
    );

-- -----------------------------------------------------
-- Indexes for performance (tenant_id fields used in RLS filters)
-- -----------------------------------------------------
-- Note: tenants.id is already PRIMARY KEY; no extra index needed.
CREATE INDEX IF NOT EXISTS idx_users_tenant_id ON users(tenant_id);
CREATE INDEX IF NOT EXISTS idx_devices_tenant_id ON devices(tenant_id);
CREATE INDEX IF NOT EXISTS idx_products_tenant_id ON products(tenant_id);
CREATE INDEX IF NOT EXISTS idx_inventory_movements_tenant_id ON inventory_movements(tenant_id);
CREATE INDEX IF NOT EXISTS idx_invoices_tenant_id ON invoices(tenant_id);
CREATE INDEX IF NOT EXISTS idx_audit_logs_tenant_id ON audit_logs(tenant_id);
CREATE INDEX IF NOT EXISTS idx_invoice_items_invoice_id ON invoice_items(invoice_id);

-- -----------------------------------------------------
-- Helper function: check if current user is super_admin
-- Used to simplify RLS policies and avoid repetition.
CREATE OR REPLACE FUNCTION public.is_super_admin()
RETURNS BOOLEAN AS $$
BEGIN
    RETURN auth.uid() IN (SELECT id FROM users WHERE role = 'super_admin');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- -----------------------------------------------------
-- End of migration 001_init_security_schema.sql
-- -----------------------------------------------------
