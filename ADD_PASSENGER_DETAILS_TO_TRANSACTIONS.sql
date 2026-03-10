-- Add passenger_details column to transactions table
-- Run this in your Supabase SQL Editor

-- Add the passenger_details column if it doesn't exist
ALTER TABLE transactions 
ADD COLUMN IF NOT EXISTS passenger_details JSONB;

-- Add a comment to document what this column stores
COMMENT ON COLUMN transactions.passenger_details IS 'Stores passenger contact information (firstName, lastName, mobileNumber, email) as JSON';

-- Optional: Create an index on passenger details for faster searching
CREATE INDEX IF NOT EXISTS idx_transactions_passenger_details 
ON transactions USING GIN (passenger_details);

-- Verify the change
SELECT column_name, data_type, is_nullable 
FROM information_schema.columns 
WHERE table_name = 'transactions' 
AND column_name = 'passenger_details';
