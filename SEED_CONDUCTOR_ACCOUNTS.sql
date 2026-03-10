-- =========================================================
-- SEED CONDUCTOR ACCOUNTS FOR EZSAKAY
-- =========================================================
-- Run this SQL in Supabase SQL Editor to create the 
-- 10 pre-defined conductor accounts.
-- 
-- Login: username = password = conductor number (1-10)
-- Example: username "1", password "1", MPIN "111111"
-- 
-- Profile fields are empty - conductors fill them out
-- Each conductor has assigned Vehicle and Driver numbers
-- =========================================================

-- First, ensure the conductors table exists with the right structure
CREATE TABLE IF NOT EXISTS conductors (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    full_name VARCHAR(100) DEFAULT '',
    first_name VARCHAR(50) DEFAULT '',
    last_name VARCHAR(50) DEFAULT '',
    vehicle_no INTEGER NOT NULL,
    driver_no INTEGER NOT NULL,
    mpin VARCHAR(10) NOT NULL,
    mpin_set BOOLEAN DEFAULT TRUE,
    contact VARCHAR(20) DEFAULT '',
    email VARCHAR(100) DEFAULT '',
    address TEXT DEFAULT '',
    birthdate VARCHAR(20) DEFAULT '',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Clear existing conductor data (optional - comment out if you want to keep existing)
-- TRUNCATE TABLE conductors RESTART IDENTITY CASCADE;

-- Insert the 10 pre-defined conductor accounts
-- Each conductor is assigned to a unique vehicle and driver
-- Vehicle assignments: [5, 3, 8, 1, 10, 2, 7, 4, 9, 6]
-- Driver assignments: [3, 7, 1, 9, 4, 10, 2, 6, 8, 5]
INSERT INTO conductors (username, vehicle_no, driver_no, mpin, mpin_set, full_name, first_name, last_name, contact, email, address)
VALUES 
    ('1', 5, 3, '111111', true, '', '', '', '', '', ''),
    ('2', 3, 7, '222222', true, '', '', '', '', '', ''),
    ('3', 8, 1, '333333', true, '', '', '', '', '', ''),
    ('4', 1, 9, '444444', true, '', '', '', '', '', ''),
    ('5', 10, 4, '555555', true, '', '', '', '', '', ''),
    ('6', 2, 10, '666666', true, '', '', '', '', '', ''),
    ('7', 7, 2, '777777', true, '', '', '', '', '', ''),
    ('8', 4, 6, '888888', true, '', '', '', '', '', ''),
    ('9', 9, 8, '999999', true, '', '', '', '', '', ''),
    ('10', 6, 5, '101010', true, '', '', '', '', '', '')
ON CONFLICT (username) DO UPDATE SET
    vehicle_no = EXCLUDED.vehicle_no,
    driver_no = EXCLUDED.driver_no,
    mpin = EXCLUDED.mpin,
    mpin_set = EXCLUDED.mpin_set,
    updated_at = CURRENT_TIMESTAMP;

-- Verify the data
SELECT 
    username as "Conductor #",
    vehicle_no as "Vehicle #",
    driver_no as "Driver #",
    mpin as "MPIN",
    CASE WHEN full_name = '' THEN '(Empty - to fill)' ELSE full_name END as "Name"
FROM conductors
ORDER BY CAST(username AS INTEGER);

-- =========================================================
-- CONDUCTOR ACCOUNTS SUMMARY:
-- =========================================================
-- | # | Username | Password | Vehicle | Driver | MPIN   |
-- |---|----------|----------|---------|--------|--------|
-- | 1 | 1        | 1        | 5       | 3      | 111111 |
-- | 2 | 2        | 2        | 3       | 7      | 222222 |
-- | 3 | 3        | 3        | 8       | 1      | 333333 |
-- | 4 | 4        | 4        | 1       | 9      | 444444 |
-- | 5 | 5        | 5        | 10      | 4      | 555555 |
-- | 6 | 6        | 6        | 2       | 10     | 666666 |
-- | 7 | 7        | 7        | 7       | 2      | 777777 |
-- | 8 | 8        | 8        | 4       | 6      | 888888 |
-- | 9 | 9        | 9        | 9       | 8      | 999999 |
-- |10 | 10       | 10       | 6       | 5      | 101010 |
-- =========================================================
-- 
-- HOW TO LOGIN:
-- 1. Enter username (conductor number: 1-10)
-- 2. Enter password (same as username)
-- 3. Enter MPIN (e.g., conductor 1 = 111111)
-- 
-- After login, conductors should go to Profile Details
-- to fill out their personal information.
-- 
-- IMPORTANT: Conductors CANNOT create their own accounts!
-- =========================================================
