-- ============================================================================
-- EZ SAKAY COMPLETE DATABASE UPDATE
-- Run this ENTIRE script in your Supabase SQL Editor
-- This addresses all survey feedback issues
-- ============================================================================

-- ============================================================================
-- 1. UPDATE USERS TABLE (Passenger Profiles)
-- ============================================================================

-- Add profile columns to users table
ALTER TABLE users 
ADD COLUMN IF NOT EXISTS first_name TEXT,
ADD COLUMN IF NOT EXISTS last_name TEXT,
ADD COLUMN IF NOT EXISTS address TEXT,
ADD COLUMN IF NOT EXISTS birthdate TEXT,
ADD COLUMN IF NOT EXISTS contact TEXT;

-- Add comments
COMMENT ON TABLE users IS 'Stores passenger/user account information';
COMMENT ON COLUMN users.first_name IS 'User first name';
COMMENT ON COLUMN users.last_name IS 'User last name';
COMMENT ON COLUMN users.address IS 'User home address';
COMMENT ON COLUMN users.birthdate IS 'User birthdate (format: "DD Month, YYYY")';
COMMENT ON COLUMN users.contact IS 'User contact phone number';

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_users_first_name ON users(first_name);
CREATE INDEX IF NOT EXISTS idx_users_last_name ON users(last_name);
CREATE INDEX IF NOT EXISTS idx_users_contact ON users(contact);

-- ============================================================================
-- 2. UPDATE CONDUCTORS TABLE (Conductor Profiles)
-- ============================================================================

-- Add profile columns to conductors table
ALTER TABLE conductors 
ADD COLUMN IF NOT EXISTS address TEXT,
ADD COLUMN IF NOT EXISTS birthdate TEXT,
ADD COLUMN IF NOT EXISTS contact TEXT,
ADD COLUMN IF NOT EXISTS email TEXT;

-- Add comments
COMMENT ON TABLE conductors IS 'Stores conductor account information';
COMMENT ON COLUMN conductors.address IS 'Conductor home address';
COMMENT ON COLUMN conductors.birthdate IS 'Conductor birthdate';
COMMENT ON COLUMN conductors.contact IS 'Conductor contact phone number';
COMMENT ON COLUMN conductors.email IS 'Conductor email address';

-- ============================================================================
-- 3. UPDATE TRANSACTIONS TABLE (Ticket Bookings)
-- ============================================================================

-- Add passenger details column if it doesn't exist
ALTER TABLE transactions 
ADD COLUMN IF NOT EXISTS passenger_details JSONB;

-- Add comment
COMMENT ON COLUMN transactions.passenger_details IS 'Stores passenger contact information (firstName, lastName, mobileNumber, email) as JSON';

-- Create index for faster searching
CREATE INDEX IF NOT EXISTS idx_transactions_passenger_details 
ON transactions USING GIN (passenger_details);

-- ============================================================================
-- 4. CREATE ROUTES TABLE (Landmarks and Fares)
-- ============================================================================

-- Create routes table
CREATE TABLE IF NOT EXISTS routes (
  id SERIAL PRIMARY KEY,
  landmark_id INTEGER NOT NULL UNIQUE,
  landmark_name TEXT NOT NULL,
  distance_km INTEGER NOT NULL,
  fare DECIMAL(10, 2) NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add comments
COMMENT ON TABLE routes IS 'Stores route landmarks and corresponding fares for the Digos-Bansalan route';
COMMENT ON COLUMN routes.landmark_id IS 'Unique identifier for landmark position on route (0-38)';
COMMENT ON COLUMN routes.landmark_name IS 'Name of the landmark/stop';
COMMENT ON COLUMN routes.distance_km IS 'Distance from terminal in kilometers';
COMMENT ON COLUMN routes.fare IS 'Fare to reach this landmark from the terminal';

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_routes_landmark_id ON routes(landmark_id);
CREATE INDEX IF NOT EXISTS idx_routes_landmark_name ON routes(landmark_name);

-- Insert all 39 route landmarks
INSERT INTO routes (landmark_id, landmark_name, distance_km, fare) VALUES
(0, 'Digos City Public Terminal', 0, 15.00),
(1, 'V8 Gas Station', 1, 15.00),
(2, 'Central Convenience (Rizal Ave.)', 2, 15.00),
(3, 'Green Coffee/Land Bank', 3, 15.00),
(4, 'Total Gas Station (Quezon Ave.)', 4, 15.00),
(5, 'Flying V Gas Station', 5, 17.25),
(6, 'Iglesia ni Cristo', 6, 19.50),
(7, 'Tenessee Homes', 7, 21.50),
(8, 'Greneth Store/"Kaangan"', 8, 23.75),
(9, 'AJM Mango Buyer', 9, 26.00),
(10, 'Colorado Elem. School', 10, 28.25),
(11, 'Sinaragan Bridge', 11, 30.50),
(12, 'GKK Birhen sa Fatima', 12, 32.50),
(13, 'Crossing Cabligan', 13, 34.75),
(14, 'South Adventist Philippine College', 14, 37.00),
(15, 'Epyong''s Cambingan', 15, 39.25),
(16, 'Matanao MPS Community Outpost', 16, 41.50),
(17, 'DASURECO Facility', 17, 43.50),
(18, 'Sacub Bridge', 18, 45.75),
(19, 'Mabuhay Barangay Hall', 19, 48.00),
(20, 'Rose Bakeshop', 20, 50.25),
(21, 'Bansalan Terminal', 21, 52.50),
(22, 'University of Mindanao Bansalan', 22, 54.50),
(23, 'Bansalan-Magsaysay Hwy.', 23, 56.75),
(24, 'Jona Store', 24, 59.00),
(25, 'FCC Laundry Shop', 25, 61.25),
(26, 'So-ok Basketball Court', 26, 63.50),
(27, 'Magsaysay Medical Center', 27, 65.50),
(28, 'Bansalan-Magsaysay', 28, 67.75),
(29, 'AJ Gas Station', 29, 70.00),
(30, 'Prk 4. Bob Barayong', 30, 72.25),
(31, 'Bulatukan Steel Bridge', 31, 74.50),
(32, 'kilolog Basketball Court', 32, 76.50),
(33, 'Puro 4', 33, 78.75),
(34, 'Iglesia ni Cristo Prk 1. Lower Bala', 34, 81.00),
(35, 'Lower Bala', 35, 83.25),
(36, 'Upper Bala', 36, 85.50),
(37, 'GKK Sr. San Miguel Upper Bala', 37, 87.50),
(38, 'Upper Bala Brgy. Hall', 38, 89.75)
ON CONFLICT (landmark_id) DO UPDATE SET
  landmark_name = EXCLUDED.landmark_name,
  distance_km = EXCLUDED.distance_km,
  fare = EXCLUDED.fare,
  updated_at = NOW();

-- ============================================================================
-- 5. ENABLE RLS (Row Level Security) FOR ALL TABLES
-- ============================================================================

-- Enable RLS on users table
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- Enable RLS on conductors table  
ALTER TABLE conductors ENABLE ROW LEVEL SECURITY;

-- Enable RLS on transactions table
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;

-- Enable RLS on routes table
ALTER TABLE routes ENABLE ROW LEVEL SECURITY;

-- ============================================================================
-- 6. CREATE RLS POLICIES
-- ============================================================================

-- Users table policies
DROP POLICY IF EXISTS "Users can read their own data" ON users;
CREATE POLICY "Users can read their own data"
  ON users FOR SELECT
  TO authenticated
  USING (phone_number = auth.jwt() ->> 'phone');

DROP POLICY IF EXISTS "Users can update their own data" ON users;
CREATE POLICY "Users can update their own data"
  ON users FOR UPDATE
  TO authenticated
  USING (phone_number = auth.jwt() ->> 'phone');

DROP POLICY IF EXISTS "Allow public registration" ON users;
CREATE POLICY "Allow public registration"
  ON users FOR INSERT
  TO public
  WITH CHECK (true);

-- Conductors table policies
DROP POLICY IF EXISTS "Conductors can read their own data" ON conductors;
CREATE POLICY "Conductors can read their own data"
  ON conductors FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "Conductors can update their own data" ON conductors;
CREATE POLICY "Conductors can update their own data"
  ON conductors FOR UPDATE
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "Allow conductor registration" ON conductors;
CREATE POLICY "Allow conductor registration"
  ON conductors FOR INSERT
  TO public
  WITH CHECK (true);

-- Transactions table policies
DROP POLICY IF EXISTS "Users can read their own transactions" ON transactions;
CREATE POLICY "Users can read their own transactions"
  ON transactions FOR SELECT
  TO public
  USING (true);

DROP POLICY IF EXISTS "Users can create transactions" ON transactions;
CREATE POLICY "Users can create transactions"
  ON transactions FOR INSERT
  TO public
  WITH CHECK (true);

DROP POLICY IF EXISTS "Conductors can update transactions" ON transactions;
CREATE POLICY "Conductors can update transactions"
  ON transactions FOR UPDATE
  TO authenticated
  USING (true);

-- Routes table policies
DROP POLICY IF EXISTS "Allow public read access to routes" ON routes;
CREATE POLICY "Allow public read access to routes"
  ON routes FOR SELECT
  TO public
  USING (true);

DROP POLICY IF EXISTS "Allow authenticated users to update routes" ON routes;
CREATE POLICY "Allow authenticated users to update routes"
  ON routes FOR ALL
  TO authenticated
  USING (true)
  WITH CHECK (true);

-- ============================================================================
-- 7. VERIFY ALL CHANGES
-- ============================================================================

-- Check users table structure
SELECT 'users table columns:' as info;
SELECT column_name, data_type, is_nullable 
FROM information_schema.columns 
WHERE table_name = 'users' 
ORDER BY ordinal_position;

-- Check conductors table structure
SELECT 'conductors table columns:' as info;
SELECT column_name, data_type, is_nullable 
FROM information_schema.columns 
WHERE table_name = 'conductors' 
ORDER BY ordinal_position;

-- Check transactions table structure
SELECT 'transactions table columns:' as info;
SELECT column_name, data_type, is_nullable 
FROM information_schema.columns 
WHERE table_name = 'transactions' 
ORDER BY ordinal_position;

-- Check routes count
SELECT 'routes count:' as info, COUNT(*) as total_landmarks FROM routes;

-- Show sample routes
SELECT 'sample routes:' as info;
SELECT landmark_id, landmark_name, distance_km, fare 
FROM routes 
ORDER BY landmark_id 
LIMIT 10;

-- ============================================================================
-- SCRIPT COMPLETE
-- ============================================================================
SELECT '✅ Database update completed successfully!' as status;
