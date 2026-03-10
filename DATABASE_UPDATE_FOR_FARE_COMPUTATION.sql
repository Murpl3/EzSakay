-- ============================================================================
-- DATABASE UPDATE FOR AUTOMATIC FARE COMPUTATION FEATURE
-- Run this in your Supabase SQL Editor
-- ============================================================================
-- This adds support for the new automatic fare computation feature
-- that computes fares based on passengers, distance, and fare type
-- ============================================================================

-- ============================================================================
-- 1. ADD FARE COMPUTATION COLUMNS TO TRANSACTIONS TABLE
-- ============================================================================

-- Add columns for fare computation details
ALTER TABLE transactions 
ADD COLUMN IF NOT EXISTS fare_type TEXT DEFAULT 'REGULAR',
ADD COLUMN IF NOT EXISTS distance_km DECIMAL(10, 2),
ADD COLUMN IF NOT EXISTS base_fare DECIMAL(10, 2) DEFAULT 15.00,
ADD COLUMN IF NOT EXISTS fare_per_km DECIMAL(10, 2) DEFAULT 2.50,
ADD COLUMN IF NOT EXISTS discount_percentage INTEGER DEFAULT 0,
ADD COLUMN IF NOT EXISTS discount_amount DECIMAL(10, 2) DEFAULT 0.00,
ADD COLUMN IF NOT EXISTS fare_per_passenger DECIMAL(10, 2),
ADD COLUMN IF NOT EXISTS fare_computation_details JSONB;

-- Add comments to document the columns
COMMENT ON COLUMN transactions.fare_type IS 'Type of fare applied: REGULAR, PWD, or STUDENT';
COMMENT ON COLUMN transactions.distance_km IS 'Estimated distance in kilometers for the trip';
COMMENT ON COLUMN transactions.base_fare IS 'Base fare at time of booking (₱15.00 default)';
COMMENT ON COLUMN transactions.fare_per_km IS 'Per-kilometer rate at time of booking (₱2.50 default)';
COMMENT ON COLUMN transactions.discount_percentage IS 'Discount percentage applied (0%, 20% for PWD/Student)';
COMMENT ON COLUMN transactions.discount_amount IS 'Actual discount amount deducted from fare';
COMMENT ON COLUMN transactions.fare_per_passenger IS 'Computed fare per passenger after discount';
COMMENT ON COLUMN transactions.fare_computation_details IS 'JSON object containing full fare computation breakdown';

-- Create indexes for faster queries
CREATE INDEX IF NOT EXISTS idx_transactions_fare_type ON transactions(fare_type);
CREATE INDEX IF NOT EXISTS idx_transactions_distance_km ON transactions(distance_km);

-- ============================================================================
-- 2. ADD CONSTRAINTS FOR FARE TYPE
-- ============================================================================

-- Add check constraint to ensure fare_type is valid
ALTER TABLE transactions 
DROP CONSTRAINT IF EXISTS transactions_fare_type_check;

ALTER TABLE transactions 
ADD CONSTRAINT transactions_fare_type_check 
CHECK (fare_type IN ('REGULAR', 'PWD', 'STUDENT'));

-- ============================================================================
-- 3. VERIFY THE CHANGES
-- ============================================================================

-- Show all fare-related columns
SELECT 
    column_name, 
    data_type, 
    column_default,
    is_nullable 
FROM information_schema.columns 
WHERE table_name = 'transactions' 
AND column_name IN (
    'fare_type', 
    'distance_km', 
    'base_fare', 
    'fare_per_km',
    'discount_percentage',
    'discount_amount',
    'fare_per_passenger',
    'fare_computation_details'
)
ORDER BY column_name;

-- ============================================================================
-- 4. EXAMPLE: INSERT TRANSACTION WITH FARE COMPUTATION
-- ============================================================================

-- Example of how to insert a transaction with fare computation
-- (This is just for reference - don't run this as it will insert test data)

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
    -- NEW FARE COMPUTATION FIELDS
    fare_type,
    distance_km,
    base_fare,
    fare_per_km,
    discount_percentage,
    discount_amount,
    fare_per_passenger,
    fare_computation_details
) VALUES (
    '+639123456789',
    'abc12345',
    'WALLET',
    90.00,
    'Digos City Public Terminal',
    'Bansalan Terminal',
    3,
    '10:00 AM',
    'DASUTRANSCO',
    EXTRACT(EPOCH FROM NOW()) * 1000,
    5,
    'ACTIVE',
    -- FARE COMPUTATION VALUES
    'STUDENT',                          -- 20% student discount
    10,                                 -- 10 km distance
    15.00,                              -- ₱15 base fare
    2.50,                               -- ₱2.50 per km
    20,                                 -- 20% discount
    10.00,                              -- ₱10 discount amount
    30.00,                              -- ₱30 per passenger (after discount)
    '{"calculation": "Base: ₱15 + (10km × ₱2.50) = ₱40.00, Discount: -20% = -₱10.00, Per passenger: ₱30.00, Total: ₱30.00 × 3 passengers = ₱90.00"}'::jsonb
);
*/

-- ============================================================================
-- 5. EXAMPLE: QUERY TRANSACTIONS WITH FARE BREAKDOWN
-- ============================================================================

-- Query to see fare computation details for all transactions
-- (Run this to verify your transactions have fare data)

SELECT 
    ref_no,
    origin,
    destination,
    passengers,
    fare_type,
    distance_km,
    fare_per_passenger,
    amount as total_fare,
    discount_percentage,
    discount_amount,
    fare_computation_details->>'calculation' as fare_breakdown
FROM transactions
WHERE fare_type IS NOT NULL
ORDER BY created_at DESC
LIMIT 10;

-- ============================================================================
-- 6. OPTIONAL: UPDATE EXISTING TRANSACTIONS WITH DEFAULT VALUES
-- ============================================================================

-- If you have existing transactions, you can update them with default values
-- This is OPTIONAL - only run if you want to populate existing records

/*
UPDATE transactions
SET 
    fare_type = 'REGULAR',
    distance_km = 5.0,
    base_fare = 15.00,
    fare_per_km = 2.50,
    discount_percentage = 0,
    discount_amount = 0.00,
    fare_per_passenger = amount / GREATEST(passengers, 1),
    fare_computation_details = jsonb_build_object(
        'calculation', 'Legacy transaction - fare computed automatically',
        'legacy', true
    )
WHERE fare_type IS NULL;
*/

-- ============================================================================
-- SCRIPT COMPLETE
-- ============================================================================

SELECT 
    '✅ Database updated successfully!' as status,
    'Fare computation columns added to transactions table' as message,
    'Your app can now store detailed fare breakdowns!' as note;
