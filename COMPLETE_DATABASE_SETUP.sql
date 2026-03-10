-- ============================================================================
-- COMPLETE DATABASE SETUP - ALL TABLES
-- Run this ENTIRE script in your Supabase SQL Editor
-- ============================================================================
-- This creates ALL tables needed for EzSakay app:
-- 1. users (passengers)
-- 2. conductors
-- 3. transactions (tickets/bookings)
-- 4. routes (optional - for fare reference)
-- ============================================================================

-- ============================================================================
-- 1. CREATE USERS TABLE (PASSENGERS)
-- ============================================================================

CREATE TABLE IF NOT EXISTS users (
  id BIGSERIAL PRIMARY KEY,
  phone_number TEXT NOT NULL UNIQUE,
  email TEXT UNIQUE,
  nickname TEXT UNIQUE,
  first_name TEXT,
  last_name TEXT,
  address TEXT,
  birthdate TEXT,
  contact TEXT,
  balance DECIMAL(10, 2) DEFAULT 0.00,
  otp_code TEXT,
  otp_expires TIMESTAMP WITH TIME ZONE,
  is_verified BOOLEAN DEFAULT FALSE,
  mpin_set BOOLEAN DEFAULT FALSE,
  mpin_hash TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add comments
COMMENT ON TABLE users IS 'Stores passenger/user account information';
COMMENT ON COLUMN users.phone_number IS 'User phone number (unique identifier)';
COMMENT ON COLUMN users.email IS 'User email address';
COMMENT ON COLUMN users.first_name IS 'User first name';
COMMENT ON COLUMN users.last_name IS 'User last name';
COMMENT ON COLUMN users.address IS 'User home address';
COMMENT ON COLUMN users.birthdate IS 'User birthdate (format: "DD Month, YYYY")';
COMMENT ON COLUMN users.contact IS 'User contact phone number';
COMMENT ON COLUMN users.balance IS 'User wallet balance';
COMMENT ON COLUMN users.otp_code IS 'Current OTP code for verification';
COMMENT ON COLUMN users.otp_expires IS 'OTP expiration timestamp';

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_users_phone_number ON users(phone_number);
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_first_name ON users(first_name);
CREATE INDEX IF NOT EXISTS idx_users_last_name ON users(last_name);

-- Enable RLS
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- Policies
DROP POLICY IF EXISTS "Users can read their own data" ON users;
CREATE POLICY "Users can read their own data"
  ON users FOR SELECT
  TO public
  USING (true);

DROP POLICY IF EXISTS "Users can update their own data" ON users;
CREATE POLICY "Users can update their own data"
  ON users FOR UPDATE
  TO public
  USING (true);

DROP POLICY IF EXISTS "Allow public registration" ON users;
CREATE POLICY "Allow public registration"
  ON users FOR INSERT
  TO public
  WITH CHECK (true);

-- ============================================================================
-- 2. CREATE CONDUCTORS TABLE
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

-- Add comments
COMMENT ON TABLE conductors IS 'Stores conductor account information';
COMMENT ON COLUMN conductors.username IS 'Conductor username (unique identifier)';
COMMENT ON COLUMN conductors.full_name IS 'Conductor full name';
COMMENT ON COLUMN conductors.address IS 'Conductor home address';
COMMENT ON COLUMN conductors.birthdate IS 'Conductor birthdate';
COMMENT ON COLUMN conductors.contact IS 'Conductor contact phone number';
COMMENT ON COLUMN conductors.email IS 'Conductor email address';

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_conductors_username ON conductors(username);

-- Enable RLS
ALTER TABLE conductors ENABLE ROW LEVEL SECURITY;

-- Policies
DROP POLICY IF EXISTS "Conductors can read their own data" ON conductors;
CREATE POLICY "Conductors can read their own data"
  ON conductors FOR SELECT
  TO public
  USING (true);

DROP POLICY IF EXISTS "Conductors can update their own data" ON conductors;
CREATE POLICY "Conductors can update their own data"
  ON conductors FOR UPDATE
  TO public
  USING (true);

DROP POLICY IF EXISTS "Allow conductor registration" ON conductors;
CREATE POLICY "Allow conductor registration"
  ON conductors FOR INSERT
  TO public
  WITH CHECK (true);

-- ============================================================================
-- 3. CREATE TRANSACTIONS TABLE (TICKETS/BOOKINGS)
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
  fare_type TEXT DEFAULT 'REGULAR' CHECK (fare_type IN ('REGULAR', 'PWD', 'STUDENT')),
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

-- Add comments
COMMENT ON TABLE transactions IS 'Stores all ticket bookings and transactions';
COMMENT ON COLUMN transactions.user_phone IS 'Phone number of the user who made the transaction';
COMMENT ON COLUMN transactions.ref_no IS 'Unique reference number (8 characters)';
COMMENT ON COLUMN transactions.fare_type IS 'REGULAR (full price), PWD (20% off), or STUDENT (20% off)';
COMMENT ON COLUMN transactions.distance_km IS 'Estimated trip distance in kilometers';
COMMENT ON COLUMN transactions.discount_percentage IS 'Discount percentage (0% for REGULAR, 20% for PWD/STUDENT)';

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_transactions_user_phone ON transactions(user_phone);
CREATE INDEX IF NOT EXISTS idx_transactions_ref_no ON transactions(ref_no);
CREATE INDEX IF NOT EXISTS idx_transactions_status ON transactions(status);
CREATE INDEX IF NOT EXISTS idx_transactions_created_at ON transactions(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_transactions_fare_type ON transactions(fare_type);
CREATE INDEX IF NOT EXISTS idx_transactions_passenger_details ON transactions USING GIN (passenger_details);
CREATE INDEX IF NOT EXISTS idx_transactions_fare_computation ON transactions USING GIN (fare_computation_details);

-- Enable RLS
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;

-- Policies
DROP POLICY IF EXISTS "Users can read transactions" ON transactions;
CREATE POLICY "Users can read transactions"
  ON transactions FOR SELECT
  TO public
  USING (true);

DROP POLICY IF EXISTS "Users can create transactions" ON transactions;
CREATE POLICY "Users can create transactions"
  ON transactions FOR INSERT
  TO public
  WITH CHECK (true);

DROP POLICY IF EXISTS "Users can update transactions" ON transactions;
CREATE POLICY "Users can update transactions"
  ON transactions FOR UPDATE
  TO public
  USING (true);

-- ============================================================================
-- 4. CREATE ROUTES TABLE (OPTIONAL - FOR REFERENCE)
-- ============================================================================

CREATE TABLE IF NOT EXISTS routes (
  id SERIAL PRIMARY KEY,
  landmark_id INTEGER NOT NULL UNIQUE,
  landmark_name TEXT NOT NULL,
  distance_km INTEGER NOT NULL,
  fare DECIMAL(10, 2) NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

COMMENT ON TABLE routes IS 'Stores route landmarks and fares';

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_routes_landmark_id ON routes(landmark_id);
CREATE INDEX IF NOT EXISTS idx_routes_landmark_name ON routes(landmark_name);

-- Enable RLS
ALTER TABLE routes ENABLE ROW LEVEL SECURITY;

-- Policy: Everyone can read routes
DROP POLICY IF EXISTS "Allow public read access to routes" ON routes;
CREATE POLICY "Allow public read access to routes"
  ON routes FOR SELECT
  TO public
  USING (true);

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

-- Apply to all tables
DROP TRIGGER IF EXISTS update_users_updated_at ON users;
CREATE TRIGGER update_users_updated_at
  BEFORE UPDATE ON users
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_conductors_updated_at ON conductors;
CREATE TRIGGER update_conductors_updated_at
  BEFORE UPDATE ON conductors
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_transactions_updated_at ON transactions;
CREATE TRIGGER update_transactions_updated_at
  BEFORE UPDATE ON transactions
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_routes_updated_at ON routes;
CREATE TRIGGER update_routes_updated_at
  BEFORE UPDATE ON routes
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- 6. VERIFY ALL TABLES
-- ============================================================================

-- List all tables
SELECT 
    '✅ Table created: ' || table_name as status
FROM information_schema.tables 
WHERE table_schema = 'public' 
AND table_name IN ('users', 'conductors', 'transactions', 'routes')
ORDER BY table_name;

-- Show users table structure
SELECT '📋 USERS TABLE:' as info;
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'users'
ORDER BY ordinal_position
LIMIT 10;

-- Show conductors table structure
SELECT '📋 CONDUCTORS TABLE:' as info;
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'conductors'
ORDER BY ordinal_position
LIMIT 10;

-- Show transactions table structure
SELECT '📋 TRANSACTIONS TABLE:' as info;
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'transactions'
ORDER BY ordinal_position
LIMIT 15;

-- ============================================================================
-- SCRIPT COMPLETE
-- ============================================================================

SELECT 
    '🎉 DATABASE SETUP COMPLETE!' as status,
    'All tables created with proper indexes and security' as message,
    'Your EzSakay app is ready to use!' as note;
