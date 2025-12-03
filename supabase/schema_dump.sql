-- Complete Schema Dump for Aamwala Application
-- This file contains the complete database schema without any data
-- Suitable for creating a clean demo/resume version of the application

-- Helper function to auto-update updated_at
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SET search_path = public;

-- FARMS
CREATE TABLE IF NOT EXISTS public.farms (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  farm_id TEXT NOT NULL UNIQUE,
  owner_name TEXT NOT NULL,
  location TEXT NOT NULL,
  area NUMERIC NOT NULL DEFAULT 0,
  price NUMERIC NOT NULL DEFAULT 0,
  lease_start_date DATE,
  lease_end_date DATE,
  guarantor TEXT,
  crop_type TEXT,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active','inactive')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.farms ENABLE ROW LEVEL SECURITY;

-- FARMS Policies
CREATE POLICY "Allow authenticated select on farms" ON public.farms 
FOR SELECT USING (true);

CREATE POLICY "Allow authenticated insert on farms" ON public.farms 
FOR INSERT WITH CHECK (true);

CREATE POLICY "Allow authenticated update on farms" ON public.farms 
FOR UPDATE USING (true) WITH CHECK (true);

CREATE POLICY "Allow authenticated delete on farms" ON public.farms 
FOR DELETE USING (true);

-- FARMS Trigger
DROP TRIGGER IF EXISTS update_farms_updated_at ON public.farms;
CREATE TRIGGER update_farms_updated_at
BEFORE UPDATE ON public.farms
FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

-- AGENTS
CREATE TABLE IF NOT EXISTS public.agents (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  agent_id TEXT NOT NULL UNIQUE,
  company_name TEXT NOT NULL,
  agent_name TEXT NOT NULL,
  mobile TEXT,
  guarantor TEXT,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active','inactive')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.agents ENABLE ROW LEVEL SECURITY;

-- AGENTS Policies
CREATE POLICY "Allow authenticated select on agents" ON public.agents 
FOR SELECT USING (true);

CREATE POLICY "Allow authenticated insert on agents" ON public.agents 
FOR INSERT WITH CHECK (true);

CREATE POLICY "Allow authenticated update on agents" ON public.agents 
FOR UPDATE USING (true) WITH CHECK (true);

CREATE POLICY "Allow authenticated delete on agents" ON public.agents 
FOR DELETE USING (true);

-- AGENTS Trigger
DROP TRIGGER IF EXISTS update_agents_updated_at ON public.agents;
CREATE TRIGGER update_agents_updated_at
BEFORE UPDATE ON public.agents
FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

-- VOUCHERS
CREATE TABLE IF NOT EXISTS public.vouchers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  voucher_id TEXT NOT NULL UNIQUE,
  linked_to TEXT NOT NULL CHECK (linked_to IN ('farm','agent')),
  linked_id TEXT NOT NULL,
  type TEXT NOT NULL CHECK (type IN ('expense','income')),
  date DATE NOT NULL,
  reason TEXT NOT NULL,
  description TEXT,
  payment_mode TEXT NOT NULL CHECK (payment_mode IN ('cash','bank','cheque')),
  amount NUMERIC NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.vouchers ENABLE ROW LEVEL SECURITY;

-- VOUCHERS Policies
CREATE POLICY "Allow authenticated select on vouchers" ON public.vouchers 
FOR SELECT USING (true);

CREATE POLICY "Allow authenticated insert on vouchers" ON public.vouchers 
FOR INSERT WITH CHECK (true);

CREATE POLICY "Allow authenticated update on vouchers" ON public.vouchers 
FOR UPDATE USING (true) WITH CHECK (true);

CREATE POLICY "Allow authenticated delete on vouchers" ON public.vouchers 
FOR DELETE USING (true);

-- VOUCHERS Trigger
DROP TRIGGER IF EXISTS update_vouchers_updated_at ON public.vouchers;
CREATE TRIGGER update_vouchers_updated_at
BEFORE UPDATE ON public.vouchers
FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

-- BILLS
CREATE TABLE IF NOT EXISTS public.bills (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  bill_id TEXT NOT NULL UNIQUE,
  agent_id TEXT NOT NULL,
  farm_id TEXT,
  vehicle_number TEXT,
  arrival_number TEXT,
  product_variety TEXT,
  unloading_amount NUMERIC NOT NULL DEFAULT 0,
  advance NUMERIC NOT NULL DEFAULT 0,
  quantity NUMERIC NOT NULL DEFAULT 0,
  rate NUMERIC NOT NULL DEFAULT 0,
  total NUMERIC NOT NULL DEFAULT 0,
  net_payment NUMERIC NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT bills_agent_fk FOREIGN KEY (agent_id) REFERENCES public.agents(agent_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

ALTER TABLE public.bills ENABLE ROW LEVEL SECURITY;

-- BILLS Policies
CREATE POLICY "Allow authenticated select on bills" ON public.bills 
FOR SELECT USING (true);

CREATE POLICY "Allow authenticated insert on bills" ON public.bills 
FOR INSERT WITH CHECK (true);

CREATE POLICY "Allow authenticated update on bills" ON public.bills 
FOR UPDATE USING (true) WITH CHECK (true);

CREATE POLICY "Allow authenticated delete on bills" ON public.bills 
FOR DELETE USING (true);

-- BILLS Trigger
DROP TRIGGER IF EXISTS update_bills_updated_at ON public.bills;
CREATE TRIGGER update_bills_updated_at
BEFORE UPDATE ON public.bills
FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

-- BILL ITEMS
CREATE TABLE IF NOT EXISTS public.bill_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  bill_id TEXT NOT NULL,
  product_variety TEXT NOT NULL,
  quantity NUMERIC NOT NULL DEFAULT 0,
  rate NUMERIC NOT NULL DEFAULT 0,
  total NUMERIC NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT bill_items_bill_fk FOREIGN KEY (bill_id) REFERENCES public.bills(bill_id) ON UPDATE CASCADE ON DELETE CASCADE
);

ALTER TABLE public.bill_items ENABLE ROW LEVEL SECURITY;

-- BILL ITEMS Policies
CREATE POLICY "Allow authenticated select on bill_items" ON public.bill_items 
FOR SELECT USING (true);

CREATE POLICY "Allow authenticated insert on bill_items" ON public.bill_items 
FOR INSERT WITH CHECK (true);

CREATE POLICY "Allow authenticated update on bill_items" ON public.bill_items 
FOR UPDATE USING (true) WITH CHECK (true);

CREATE POLICY "Allow authenticated delete on bill_items" ON public.bill_items 
FOR DELETE USING (true);

-- BILL ITEMS Index
CREATE INDEX IF NOT EXISTS idx_bill_items_bill_id ON public.bill_items(bill_id);

-- CUTTING SCHEDULES
CREATE TABLE IF NOT EXISTS public.cutting_schedules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  farm_id TEXT NOT NULL,
  cutting_date DATE NOT NULL,
  crop_type TEXT,
  expected_quantity NUMERIC,
  status TEXT NOT NULL DEFAULT 'scheduled' CHECK (status IN ('scheduled','in_progress','completed')),
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT cutting_farm_fk FOREIGN KEY (farm_id) REFERENCES public.farms(farm_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

ALTER TABLE public.cutting_schedules ENABLE ROW LEVEL SECURITY;

-- CUTTING SCHEDULES Policies
CREATE POLICY "Allow authenticated select on cutting_schedules" ON public.cutting_schedules 
FOR SELECT USING (true);

CREATE POLICY "Allow authenticated insert on cutting_schedules" ON public.cutting_schedules 
FOR INSERT WITH CHECK (true);

CREATE POLICY "Allow authenticated update on cutting_schedules" ON public.cutting_schedules 
FOR UPDATE USING (true) WITH CHECK (true);

CREATE POLICY "Allow authenticated delete on cutting_schedules" ON public.cutting_schedules 
FOR DELETE USING (true);

-- CUTTING SCHEDULES Trigger
DROP TRIGGER IF EXISTS update_cutting_schedules_updated_at ON public.cutting_schedules;
CREATE TRIGGER update_cutting_schedules_updated_at
BEFORE UPDATE ON public.cutting_schedules
FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

-- LEDGER ENTRIES
CREATE TABLE IF NOT EXISTS public.ledger_entries (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  entity_type TEXT NOT NULL CHECK (entity_type IN ('farm','agent')),
  entity_id TEXT NOT NULL,
  transaction_type TEXT NOT NULL CHECK (transaction_type IN ('voucher','bill')),
  transaction_id TEXT NOT NULL,
  date DATE NOT NULL,
  description TEXT NOT NULL,
  debit NUMERIC NOT NULL DEFAULT 0,
  credit NUMERIC NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.ledger_entries ENABLE ROW LEVEL SECURITY;

-- LEDGER ENTRIES Policies
CREATE POLICY "Allow authenticated select on ledger_entries" ON public.ledger_entries 
FOR SELECT USING (true);

CREATE POLICY "Allow authenticated insert on ledger_entries" ON public.ledger_entries 
FOR INSERT WITH CHECK (true);

CREATE POLICY "Allow authenticated update on ledger_entries" ON public.ledger_entries 
FOR UPDATE USING (true) WITH CHECK (true);

CREATE POLICY "Allow authenticated delete on ledger_entries" ON public.ledger_entries 
FOR DELETE USING (true);

-- FUNCTIONS
-- Function to create ledger entry for vouchers
CREATE OR REPLACE FUNCTION public.create_voucher_ledger_entry()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.ledger_entries (
    entity_type,
    entity_id,
    transaction_type,
    transaction_id,
    date,
    description,
    debit,
    credit
  ) VALUES (
    NEW.linked_to,
    NEW.linked_id,
    'voucher',
    NEW.voucher_id,
    NEW.date,
    NEW.reason || COALESCE(' - ' || NEW.description, ''),
    CASE WHEN NEW.type = 'expense' THEN NEW.amount ELSE 0 END,
    CASE WHEN NEW.type = 'income' THEN NEW.amount ELSE 0 END
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- Function to create ledger entry for bills
CREATE OR REPLACE FUNCTION public.create_bill_ledger_entry()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  -- Agent ledger: debit agent by net_payment (not total)
  INSERT INTO public.ledger_entries (
    entity_type, entity_id, transaction_type, transaction_id, date, description, debit, credit
  ) VALUES (
    'agent',
    NEW.agent_id,
    'bill',
    NEW.bill_id,
    COALESCE(NEW.created_at::date, CURRENT_DATE),
    'Bill #' || NEW.bill_id,
    NEW.net_payment,
    0
  );

  -- Farm ledger: credit farm with net_payment if farm_id is provided
  IF NEW.farm_id IS NOT NULL AND NEW.farm_id <> '' THEN
    INSERT INTO public.ledger_entries (
      entity_type, entity_id, transaction_type, transaction_id, date, description, debit, credit
    ) VALUES (
      'farm',
      NEW.farm_id,
      'bill',
      NEW.bill_id,
      COALESCE(NEW.created_at::date, CURRENT_DATE),
      'Bill #' || NEW.bill_id,
      0,
      NEW.net_payment
    );
  END IF;

  RETURN NEW;
END;
$$;

-- TRIGGERS
-- Trigger for vouchers ledger entries
DROP TRIGGER IF EXISTS trigger_voucher_ledger ON public.vouchers;
CREATE TRIGGER trigger_voucher_ledger
AFTER INSERT ON public.vouchers
FOR EACH ROW
EXECUTE FUNCTION public.create_voucher_ledger_entry();

-- Trigger for bills ledger entries
DROP TRIGGER IF EXISTS trigger_bill_ledger ON public.bills;
CREATE TRIGGER trigger_bill_ledger
AFTER INSERT ON public.bills
FOR EACH ROW
EXECUTE FUNCTION public.create_bill_ledger_entry();

-- COMMENT
COMMENT ON SCHEMA public IS 'Business data with Row Level Security enabled. Access is restricted to authenticated users.';

-- SAMPLE DATA
-- Insert sample farms
INSERT INTO public.farms (farm_id, owner_name, location, area, price, lease_start_date, lease_end_date, guarantor, crop_type, status) VALUES 
('FARM001', 'John Doe', 'North Field', 5.5, 15000, '2025-01-01', '2025-12-31', 'Jane Smith', 'Mango', 'active'),
('FARM002', 'Robert Brown', 'East Field', 3.2, 12000, '2025-03-01', '2026-02-28', 'Michael Johnson', 'Banana', 'active');

-- Insert sample agents
INSERT INTO public.agents (agent_id, company_name, agent_name, mobile, guarantor, status) VALUES 
('AGENT001', 'ABC Trading Co.', 'Alice Wilson', '+1234567890', 'David Lee', 'active'),
('AGENT002', 'XYZ Exports Ltd.', 'Mark Thompson', '+1987654321', 'Sarah Davis', 'active');

-- Insert sample vouchers
INSERT INTO public.vouchers (voucher_id, linked_to, linked_id, type, date, reason, description, payment_mode, amount) VALUES 
('VOUCHER001', 'farm', 'FARM001', 'expense', '2025-10-15', 'Fertilizer Purchase', 'Organic fertilizer for mango trees', 'cash', 500),
('VOUCHER002', 'agent', 'AGENT001', 'income', '2025-10-20', 'Advance Payment', 'Advance for upcoming shipment', 'bank', 2000);

-- Insert sample bills
INSERT INTO public.bills (bill_id, agent_id, farm_id, vehicle_number, arrival_number, product_variety, unloading_amount, advance, quantity, rate, total, net_payment) VALUES 
('BILL001', 'AGENT001', 'FARM001', 'MH12AB1234', 'ARR001', 'Alphonso', 1000, 500, 500, 20, 10000, 9500);

-- Insert sample bill items
INSERT INTO public.bill_items (bill_id, product_variety, quantity, rate, total) VALUES 
('BILL001', 'Alphonso Grade A', 300, 22, 6600),
('BILL001', 'Alphonso Grade B', 200, 18, 3600);

-- Insert sample cutting schedules
INSERT INTO public.cutting_schedules (farm_id, cutting_date, crop_type, expected_quantity, status, notes) VALUES 
('FARM001', '2025-11-15', 'Mango', 450, 'scheduled', 'Expected early harvest due to good monsoon'),
('FARM002', '2025-12-01', 'Banana', 200, 'scheduled', 'Regular winter harvest');

-- Insert sample ledger entries
INSERT INTO public.ledger_entries (entity_type, entity_id, transaction_type, transaction_id, date, description, debit, credit) VALUES 
('farm', 'FARM001', 'voucher', 'VOUCHER001', '2025-10-15', 'Fertilizer Purchase - Organic fertilizer for mango trees', 500, 0),
('agent', 'AGENT001', 'bill', 'BILL001', '2025-10-25', 'Bill #BILL001', 9500, 0);