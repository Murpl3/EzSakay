-- ============================================================================
-- CREATE TRANSACTIONS TABLE - COMPLETE SETUP
-- Run this in your Supabase SQL Editor
-- ============================================================================
-- This creates the transactions table from scratch with ALL fields
-- including fare computation support
-- ============================================================================

-- ============================================================================
-- 1. DROP EXISTING TABLE (IF YOU WANT TO START FRESH)
-- ============================================================================
-- CAUTION: Uncomment only if you want to delete existing data!
-- DROP TABLE IF EXISTS transactions CASCADE;

-- ============================================================================
-- 2. CREATE TRANSACTIONS TABLE WITH ALL FIELDS
-- ============================================================================

CREATE TABLE IF NOT EXISTS transactions (
  -- Primary key
  id BIGSERIAL PRIMARY KEY,
  
  -- User identification
  user_phone TEXT NOT NULL,
  
  -- Transaction basics
  ref_no TEXT NOT NULL UNIQUE,
  transaction_type TEXT NOT NULL DEFAULT 'CASH',
  amount DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
  
  -- Trip details
  origin TEXT NOT NULL,
  destination TEXT NOT NULL,
  passengers INTEGER NOT NULL DEFAULT 1,
  schedule_time TEXT,
  operator TEXT DEFAULT 'DASUTRANSCO',
  
  -- Timing and expiration
  departure_timestamp BIGINT,
  expiry_minutes INTEGER DEFAULT 5,
  
  -- Status tracking
  status TEXT NOT NULL DEFAULT 'ACTIVE',
  
  -- Passenger details (JSON)
  passenger_details JSONB,
  
  -- FARE COMPUTATION FIELDS (NEW)
  fare_type TEXT DEFAULT 'REGULAR' CHECK (fare_type IN ('REGULAR', 'PWD', 'STUDENT')),
  distance_km DECIMAL(10, 2),
  base_fare DECIMAL(10, 2) DEFAULT 15.00,
  fare_per_km DECIMAL(10, 2) DEFAULT 2.50,
  discount_percentage INTEGER DEFAULT 0,
  discount_amount DECIMAL(10, 2) DEFAULT 0.00,
  fare_per_passenger DECIMAL(10, 2),
  fare_computation_details JSONB,
  
  -- Timestamps
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================================
-- 3. ADD COMMENTS TO DOCUMENT THE COLUMNS
-- ============================================================================

COMMENT ON TABLE transactions IS 'Stores all ticket bookings and transactions';
COMMENT ON COLUMN transactions.id IS 'Auto-incrementing primary key';
COMMENT ON COLUMN transactions.user_phone IS 'Phone number of the user who made the transaction';
COMMENT ON COLUMN transactions.ref_no IS 'Unique reference number for the transaction (8 characters)';
COMMENT ON COLUMN transactions.transaction_type IS 'Payment type: CASH, WALLET, or CASHLESS';
COMMENT ON COLUMN transactions.amount IS 'Total amount paid for the transaction';
COMMENT ON COLUMN transactions.origin IS 'Starting location of the trip';
COMMENT ON COLUMN transactions.destination IS 'Ending location of the trip';
COMMENT ON COLUMN transactions.passengers IS 'Number of passengers for this booking';
COMMENT ON COLUMN transactions.schedule_time IS 'Scheduled departure time (e.g., "10:00 AM")';
COMMENT ON COLUMN transactions.operator IS 'Bus operator name (default: DASUTRANSCO)';
COMMENT ON COLUMN transactions.departure_timestamp IS 'Unix timestamp (milliseconds) of scheduled departure';
COMMENT ON COLUMN transactions.expiry_minutes IS 'Minutes after departure before ticket expires (default: 5)';
COMMENT ON COLUMN transactions.status IS 'Transaction status: ACTIVE, EXPIRED, USED, REJECTED';
COMMENT ON COLUMN transactions.passenger_details IS 'JSON containing passenger contact info (firstName, lastName, email, phone)';
COMMENT ON COLUMN transactions.fare_type IS 'Type of fare: REGULAR (full price), PWD (20% off), or STUDENT (20% off)';
COMMENT ON COLUMN transactions.distance_km IS 'Estimated trip distance in kilometers';
COMMENT ON COLUMN transactions.base_fare IS 'Base fare at time of booking (currently ₱15.00)';
COMMENT ON COLUMN transactions.fare_per_km IS 'Per-kilometer rate at time of booking (currently ₱2.50)';
COMMENT ON COLUMN transactions.discount_percentage IS 'Percentage discount applied (0% for REGULAR, 20% for PWD/STUDENT)';
COMMENT ON COLUMN transactions.discount_amount IS 'Actual discount amount in pesos';
COMMENT ON COLUMN transactions.fare_per_passenger IS 'Computed fare per passenger after discount';
COMMENT ON COLUMN transactions.fare_computation_details IS 'JSON object with full fare breakdown for audit purposes';

-- ============================================================================
-- 4. CREATE INDEXES FOR BETTER PERFORMANCE
-- ============================================================================

CREATE INDEX IF NOT EXISTS idx_transactions_user_phone ON transactions(user_phone);
CREATE INDEX IF NOT EXISTS idx_transactions_ref_no ON transactions(ref_no);
CREATE INDEX IF NOT EXISTS idx_transactions_status ON transactions(status);
CREATE INDEX IF NOT EXISTS idx_transactions_created_at ON transactions(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_transactions_fare_type ON transactions(fare_type);
CREATE INDEX IF NOT EXISTS idx_transactions_distance_km ON transactions(distance_km);

-- GIN index for JSONB columns (faster JSON queries)
CREATE INDEX IF NOT EXISTS idx_transactions_passenger_details ON transactions USING GIN (passenger_details);
CREATE INDEX IF NOT EXISTS idx_transactions_fare_computation ON transactions USING GIN (fare_computation_details);

-- ============================================================================
-- 5. ENABLE ROW LEVEL SECURITY (RLS)
-- ============================================================================

ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if any
DROP POLICY IF EXISTS "Users can read their own transactions" ON transactions;
DROP POLICY IF EXISTS "Users can create transactions" ON transactions;
DROP POLICY IF EXISTS "Conductors can update transactions" ON transactions;
DROP POLICY IF EXISTS "Allow public read for active transactions" ON transactions;

-- Policy: Users can read their own transactions
CREATE POLICY "Users can read their own transactions"
  ON transactions FOR SELECT
  TO public
  USING (true); -- Allow all for now (you can restrict to user_phone later)

-- Policy: Anyone can create transactions
CREATE POLICY "Users can create transactions"
  ON transactions FOR INSERT
  TO public
  WITH CHECK (true);

-- Policy: Anyone can update transactions (for conductor acceptance)
CREATE POLICY "Conductors can update transactions"
  ON transactions FOR UPDATE
  TO public
  USING (true);

-- ============================================================================
-- 6. CREATE FUNCTION TO AUTO-UPDATE updated_at
-- ============================================================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Drop trigger if exists
DROP TRIGGER IF EXISTS update_transactions_updated_at ON transactions;

-- Create trigger
CREATE TRIGGER update_transactions_updated_at
  BEFORE UPDATE ON transactions
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- 7. VERIFY THE TABLE STRUCTURE
-- ============================================================================

-- Show all columns
SELECT 
    column_name, 
    data_type,
    column_default,
    is_nullable 
FROM information_schema.columns 
WHERE table_name = 'transactions'
ORDER BY ordinal_position;

-- Show all indexes
SELECT 
    indexname,
    indexdef
FROM pg_indexes
WHERE tablename = 'transactions'
ORDER BY indexname;

-- ============================================================================
-- 8. INSERT SAMPLE TRANSACTION (FOR TESTING)
-- ============================================================================

-- This is just an example - don't run if you don't want test data!
/*
INSERT INTO transactions (
    user_phone,
    ref_no,
    transaction_type,
    amount,
    origin,
    destination,
    passengers,
    schedule_time,
    operator,
    departure_timestamp,
    expiry_minutes,
    status,
    fare_type,
    distance_km,
    base_fare,
    fare_per_km,
    discount_percentage,
    discount_amount,
    fare_per_passenger,
    passenger_details,
    fare_computation_details
) VALUES (
    '+639123456789',
    'test1234',
    'WALLET',
    90.00,
    'Digos City Public Terminal',
    'Bansalan Terminal',
    3,
    '10:00 AM',
    'DASUTRANSCO',
    EXTRACT(EPOCH FROM (NOW() + INTERVAL '1 hour')) * 1000,
    5,
    'ACTIVE',
    'STUDENT',
    10.0,
    15.00,
    2.50,
    20,
    10.00,
    30.00,
    '{"firstName": "Juan", "lastName": "Dela Cruz", "email": "juan@test.com", "mobileNumber": "+639123456789"}'::jsonb,
    '{"calculation": "Base: ₱15 + (10km × ₱2.50) = ₱40.00\\nDiscount: -20% = -₱10.00\\nPer passenger: ₱30.00\\nTotal: 3 × ₱30.00 = ₱90.00", "breakdown": {"base": 15.00, "distance_charge": 25.00, "subtotal": 40.00, "discount": 10.00, "fare_per_passenger": 30.00, "total_passengers": 3, "total": 90.00}}'::jsonb
);
*/

-- ============================================================================
-- 9. QUERY TO TEST THE TABLE
-- ============================================================================

-- Count transactions
SELECT 'Total transactions:' as info, COUNT(*) as count FROM transactions;

-- Show recent transactions with fare details
SELECT 
    ref_no,
    origin,
    destination,
    passengers,
    fare_type,
    distance_km,
    fare_per_passenger,
    amount as total_fare,
    discount_percentage || '%' as discount,
    status,
    created_at
FROM transactions
ORDER BY created_at DESC
LIMIT 5;

-- ============================================================================
-- SCRIPT COMPLETE
-- ============================================================================

SELECT 
    '✅ Transactions table created successfully!' as status,
    'Table includes all fields for fare computation' as message,
    'Your app can now save complete ticket details!' as note;
