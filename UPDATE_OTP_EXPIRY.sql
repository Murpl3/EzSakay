-- ============================================
-- Update OTP Expiration to July 1, 2026 12:41 PM
-- ============================================
-- Run this in Supabase SQL Editor to set OTP expiration far in the future
-- Replace 'your@email.com' with your actual email

UPDATE users 
SET otp_expires = '2026-07-01 12:41:00'::timestamp
WHERE email = 'your@email.com';

-- Or update all users' OTP expiration:
-- UPDATE users 
-- SET otp_expires = '2026-07-01 12:41:00'::timestamp
-- WHERE otp_code IS NOT NULL;

-- Verify the update:
SELECT email, otp_code, otp_expires 
FROM users 
WHERE email = 'your@email.com';

