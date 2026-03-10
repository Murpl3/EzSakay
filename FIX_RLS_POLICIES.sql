-- ============================================
-- Fix Supabase Row Level Security (RLS) Policies
-- ============================================
-- If accounts aren't being created, RLS might be blocking writes
-- Run these commands in Supabase SQL Editor

-- Step 1: Disable RLS temporarily (EASIEST - for development)
ALTER TABLE users DISABLE ROW LEVEL SECURITY;

-- OR Step 2: Enable RLS but add policies (BETTER - for production)

-- First, enable RLS
-- ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- Then add policies to allow anonymous access
-- CREATE POLICY "Allow anonymous inserts" ON users
-- FOR INSERT TO anon
-- WITH CHECK (true);

-- CREATE POLICY "Allow anonymous selects" ON users
-- FOR SELECT TO anon
-- USING (true);

-- CREATE POLICY "Allow anonymous updates" ON users
-- FOR UPDATE TO anon
-- USING (true);

-- Step 3: Verify RLS status
SELECT tablename, rowsecurity 
FROM pg_tables 
WHERE schemaname = 'public' 
AND tablename = 'users';

-- If rowsecurity is false, RLS is disabled (good for now)
-- If rowsecurity is true, you need the policies above

