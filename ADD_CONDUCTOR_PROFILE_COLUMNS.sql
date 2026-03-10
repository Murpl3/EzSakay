-- Add profile columns to conductors table
-- Run this in your Supabase SQL Editor

-- Add profile columns if they don't exist
ALTER TABLE conductors 
ADD COLUMN IF NOT EXISTS address TEXT,
ADD COLUMN IF NOT EXISTS birthdate TEXT,
ADD COLUMN IF NOT EXISTS contact TEXT,
ADD COLUMN IF NOT EXISTS email TEXT,
ADD COLUMN IF NOT EXISTS last_name TEXT;

-- Add comments to document what these columns store
COMMENT ON COLUMN conductors.address IS 'Conductor home address';
COMMENT ON COLUMN conductors.birthdate IS 'Conductor birthdate (format: MM/DD/YYYY)';
COMMENT ON COLUMN conductors.contact IS 'Conductor contact phone number';
COMMENT ON COLUMN conductors.email IS 'Conductor email address';
COMMENT ON COLUMN conductors.last_name IS 'Conductor last name';

-- Verify the changes
SELECT column_name, data_type, is_nullable 
FROM information_schema.columns 
WHERE table_name = 'conductors' 
AND column_name IN ('address', 'birthdate', 'contact', 'email', 'last_name')
ORDER BY column_name;
