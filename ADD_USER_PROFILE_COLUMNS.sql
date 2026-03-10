-- Add profile columns to users table
-- Run this in your Supabase SQL Editor

-- Add profile columns if they don't exist
ALTER TABLE users 
ADD COLUMN IF NOT EXISTS address TEXT,
ADD COLUMN IF NOT EXISTS birthdate TEXT,
ADD COLUMN IF NOT EXISTS contact TEXT;

-- Add comments to document what these columns store
COMMENT ON COLUMN users.address IS 'User home address';
COMMENT ON COLUMN users.birthdate IS 'User birthdate (format: "DD Month, YYYY")';
COMMENT ON COLUMN users.contact IS 'User contact phone number (can be same as phone_number)';

-- Create index for faster lookups on contact
CREATE INDEX IF NOT EXISTS idx_users_contact ON users(contact);

-- Verify the changes
SELECT column_name, data_type, is_nullable 
FROM information_schema.columns 
WHERE table_name = 'users' 
AND column_name IN ('address', 'birthdate', 'contact', 'first_name', 'last_name')
ORDER BY column_name;

-- Show sample data
SELECT phone_number, first_name, last_name, address, birthdate, contact 
FROM users 
LIMIT 5;
