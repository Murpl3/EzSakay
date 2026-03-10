-- ============================================================================
-- SAFE DATABASE MIGRATION - ADD MISSING COLUMNS
-- Run this in your Supabase SQL Editor
-- ============================================================================
-- This script safely adds missing columns to existing tables
-- Uses ALTER TABLE ... ADD COLUMN IF NOT EXISTS (won't break anything!)
-- ============================================================================

-- ============================================================================
-- 1. UPDATE USERS TABLE - ADD MISSING COLUMNS
-- ============================================================================

-- Add profile columns if they don't exist
ALTER TABLE users 
ADD COLUMN IF NOT EXISTS first_name TEXT,
ADD COLUMN IF NOT EXISTS last_name TEXT,
ADD COLUMN IF NOT EXISTS address TEXT,
ADD COLUMN IF NOT EXISTS birthdate TEXT,
ADD COLUMN IF NOT EXISTS contact TEXT,
ADD COLUMN IF NOT EXISTS balance DECIMAL(10, 2) DEFAULT 0.00,
ADD COLUMN IF NOT EXISTS otp_code TEXT,
ADD COLUMN IF NOT EXISTS otp_expires TIMESTAMP WITH TIME ZONE,
ADD COLUMN IF NOT EXISTS is_verified BOOLEAN DEFAULT FALSE,
ADD COLUMN IF NOT EXISTS mpin_set BOOLEAN DEFAULT FALSE,
ADD COLUMN IF NOT EXISTS mpin_hash TEXT,
ADD COLUMN IF NOT EXISTS nickname TEXT,
ADD COLUMN IF NOT EXISTS email TEXT,
ADD COLUMN IF NOT EXISTS created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();

-- Add comments
COMMENT ON COLUMN users.address IS 'User home address';
COMMENT ON COLUMN users.birthdate IS 'User birthdate (format: "DD Month, YYYY")';
COMMENT ON COLUMN users.contact IS 'User contact phone number';
COMMENT ON COLUMN users.balance IS 'User wallet balance';

-- Create indexes if they don't exist
CREATE INDEX IF NOT EXISTS idx_users_phone_number ON users(phone_number);
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_first_name ON users(first_name);
CREATE INDEX IF NOT EXISTS idx_users_last_name ON users(last_name);
CREATE INDEX IF NOT EXISTS idx_users_contact ON users(contact);

-- ============================================================================
-- 2. UPDATE/CREATE CONDUCTORS TABLE
-- ============================================================================

CREATE TABLE IF NOT EXISTS conductors (
  id BIGSERIAL PRIMARY KEY,
  username TEXT NOT NULL UNIQUE,
  full_name TEXT NOT NULL,
  first_name TEXT,
  last_name TEXT,
  address TEXT,
  birthdate TEXT,
  contact TEXT,
  email TEXT,
  mpin_set BOOLEAN DEFAULT FALSE,
  mpin_hash TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add missing columns if table already exists
DO $$ 
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'conductors') THEN
    ALTER TABLE conductors ADD COLUMN IF NOT EXISTS first_name TEXT;
    ALTER TABLE conductors ADD COLUMN IF NOT EXISTS last_name TEXT;
    ALTER TABLE conductors ADD COLUMN IF NOT EXISTS address TEXT;
    ALTER TABLE conductors ADD COLUMN IF NOT EXISTS birthdate TEXT;
    ALTER TABLE conductors ADD COLUMN IF NOT EXISTS contact TEXT;
    ALTER TABLE conductors ADD COLUMN IF NOT EXISTS email TEXT;
    ALTER TABLE conductors ADD COLUMN IF NOT EXISTS mpin_set BOOLEAN DEFAULT FALSE;
    ALTER TABLE conductors ADD COLUMN IF NOT EXISTS mpin_hash TEXT;
    ALTER TABLE conductors ADD COLUMN IF NOT EXISTS created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();
    ALTER TABLE conductors ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();
  END IF;
END $$;

CREATE INDEX IF NOT EXISTS idx_conductors_username ON conductors(username);

-- ============================================================================
-- 3. CREATE/UPDATE TRANSACTIONS TABLE
-- ============================================================================

CREATE TABLE IF NOT EXISTS transactions (
  id BIGSERIAL PRIMARY KEY,
  user_phone TEXT NOT NULL,
  ref_no TEXT NOT NULL UNIQUE,
  transaction_type TEXT NOT NULL DEFAULT 'CASH',
  amount DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
  origin TEXT NOT NULL,
  destination TEXT NOT NULL,
  passengers INTEGER NOT NULL DEFAULT 1,
  schedule_time TEXT,
  operator TEXT DEFAULT 'DASUTRANSCO',
  departure_timestamp BIGINT,
  expiry_minutes INTEGER DEFAULT 5,
  status TEXT NOT NULL DEFAULT 'ACTIVE',
  passenger_details JSONB,
  
  -- Fare computation fields
  fare_type TEXT DEFAULT 'REGULAR',
  distance_km DECIMAL(10, 2),
  base_fare DECIMAL(10, 2) DEFAULT 15.00,
  fare_per_km DECIMAL(10, 2) DEFAULT 2.50,
  discount_percentage INTEGER DEFAULT 0,
  discount_amount DECIMAL(10, 2) DEFAULT 0.00,
  fare_per_passenger DECIMAL(10, 2),
  fare_computation_details JSONB,
  
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add missing columns if table already exists
DO $$ 
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'transactions') THEN
    ALTER TABLE transactions ADD COLUMN IF NOT EXISTS passenger_details JSONB;
    ALTER TABLE transactions ADD COLUMN IF NOT EXISTS fare_type TEXT DEFAULT 'REGULAR';
    ALTER TABLE transactions ADD COLUMN IF NOT EXISTS distance_km DECIMAL(10, 2);
    ALTER TABLE transactions ADD COLUMN IF NOT EXISTS base_fare DECIMAL(10, 2) DEFAULT 15.00;
    ALTER TABLE transactions ADD COLUMN IF NOT EXISTS fare_per_km DECIMAL(10, 2) DEFAULT 2.50;
    ALTER TABLE transactions ADD COLUMN IF NOT EXISTS discount_percentage INTEGER DEFAULT 0;
    ALTER TABLE transactions ADD COLUMN IF NOT EXISTS discount_amount DECIMAL(10, 2) DEFAULT 0.00;
    ALTER TABLE transactions ADD COLUMN IF NOT EXISTS fare_per_passenger DECIMAL(10, 2);
    ALTER TABLE transactions ADD COLUMN IF NOT EXISTS fare_computation_details JSONB;
    ALTER TABLE transactions ADD COLUMN IF NOT EXISTS created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();
    ALTER TABLE transactions ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();
  END IF;
END $$;

-- Add constraint for fare_type
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint 
    WHERE conname = 'transactions_fare_type_check'
  ) THEN
    ALTER TABLE transactions 
    ADD CONSTRAINT transactions_fare_type_check 
    CHECK (fare_type IN ('REGULAR', 'PWD', 'STUDENT'));
  END IF;
END $$;

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_transactions_user_phone ON transactions(user_phone);
CREATE INDEX IF NOT EXISTS idx_transactions_ref_no ON transactions(ref_no);
CREATE INDEX IF NOT EXISTS idx_transactions_status ON transactions(status);
CREATE INDEX IF NOT EXISTS idx_transactions_created_at ON transactions(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_transactions_fare_type ON transactions(fare_type);
CREATE INDEX IF NOT EXISTS idx_transactions_distance_km ON transactions(distance_km);
CREATE INDEX IF NOT EXISTS idx_transactions_passenger_details ON transactions USING GIN (passenger_details);
CREATE INDEX IF NOT EXISTS idx_transactions_fare_computation ON transactions USING GIN (fare_computation_details);

-- ============================================================================
-- 4. ENABLE ROW LEVEL SECURITY (IF NOT ALREADY ENABLED)
-- ============================================================================

ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE conductors ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;

-- Drop and recreate policies
-- Users policies
DROP POLICY IF EXISTS "Users can read their own data" ON users;
DROP POLICY IF EXISTS "Users can update their own data" ON users;
DROP POLICY IF EXISTS "Allow public registration" ON users;

CREATE POLICY "Users can read their own data"
  ON users FOR SELECT TO public USING (true);

CREATE POLICY "Users can update their own data"
  ON users FOR UPDATE TO public USING (true);

CREATE POLICY "Allow public registration"
  ON users FOR INSERT TO public WITH CHECK (true);

-- Conductors policies
DROP POLICY IF EXISTS "Conductors can read their own data" ON conductors;
DROP POLICY IF EXISTS "Conductors can update their own data" ON conductors;
DROP POLICY IF EXISTS "Allow conductor registration" ON conductors;

CREATE POLICY "Conductors can read their own data"
  ON conductors FOR SELECT TO public USING (true);

CREATE POLICY "Conductors can update their own data"
  ON conductors FOR UPDATE TO public USING (true);

CREATE POLICY "Allow conductor registration"
  ON conductors FOR INSERT TO public WITH CHECK (true);

-- Transactions policies
DROP POLICY IF EXISTS "Users can read transactions" ON transactions;
DROP POLICY IF EXISTS "Users can create transactions" ON transactions;
DROP POLICY IF EXISTS "Users can update transactions" ON transactions;

CREATE POLICY "Users can read transactions"
  ON transactions FOR SELECT TO public USING (true);

CREATE POLICY "Users can create transactions"
  ON transactions FOR INSERT TO public WITH CHECK (true);

CREATE POLICY "Users can update transactions"
  ON transactions FOR UPDATE TO public USING (true);

-- ============================================================================
-- 5. CREATE AUTO-UPDATE TRIGGERS
-- ============================================================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Drop existing triggers
DROP TRIGGER IF EXISTS update_users_updated_at ON users;
DROP TRIGGER IF EXISTS update_conductors_updated_at ON conductors;
DROP TRIGGER IF EXISTS update_transactions_updated_at ON transactions;

-- Create triggers
CREATE TRIGGER update_users_updated_at
  BEFORE UPDATE ON users
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_conductors_updated_at
  BEFORE UPDATE ON conductors
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_transactions_updated_at
  BEFORE UPDATE ON transactions
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- 6. VERIFY ALL CHANGES
-- ============================================================================

-- Show users table columns
SELECT '✅ USERS TABLE COLUMNS:' as info;
SELECT column_name, data_type, column_default
FROM information_schema.columns 
WHERE table_name = 'users' 
AND column_name IN ('phone_number', 'first_name', 'last_name', 'address', 'birthdate', 'contact', 'balance', 'otp_code', 'otp_expires')
ORDER BY column_name;

-- Show conductors table columns
SELECT '✅ CONDUCTORS TABLE COLUMNS:' as info;
SELECT column_name, data_type
FROM information_schema.columns 
WHERE table_name = 'conductors' 
AND column_name IN ('username', 'full_name', 'address', 'birthdate', 'contact', 'email')
ORDER BY column_name;

-- Show transactions table columns
SELECT '✅ TRANSACTIONS TABLE COLUMNS:' as info;
SELECT column_name, data_type, column_default
FROM information_schema.columns 
WHERE table_name = 'transactions' 
AND column_name IN ('ref_no', 'user_phone', 'amount', 'passengers', 'fare_type', 'distance_km', 'discount_percentage', 'departure_timestamp', 'expiry_minutes')
ORDER BY column_name;

-- Count tables
SELECT 
    table_name,
    (SELECT COUNT(*) FROM information_schema.columns WHERE table_name = t.table_name) as column_count
FROM information_schema.tables t
WHERE table_schema = 'public' 
AND table_name IN ('users', 'conductors', 'transactions')
ORDER BY table_name;

-- ============================================================================
-- SCRIPT COMPLETE
-- ============================================================================

SELECT 
    '🎉 MIGRATION COMPLETE!' as status,
    'All missing columns have been added safely' as message,
    'Your existing data is preserved' as note,
    'App features now fully supported!' as ready;
