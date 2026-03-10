-- Create routes table to store landmark and fare information
-- Run this in your Supabase SQL Editor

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

-- Create index for faster lookups
CREATE INDEX IF NOT EXISTS idx_routes_landmark_id ON routes(landmark_id);
CREATE INDEX IF NOT EXISTS idx_routes_landmark_name ON routes(landmark_name);

-- Insert all route data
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

-- Enable RLS (Row Level Security)
ALTER TABLE routes ENABLE ROW LEVEL SECURITY;

-- Create policy to allow everyone to read routes (public data)
CREATE POLICY "Allow public read access to routes"
  ON routes FOR SELECT
  TO public
  USING (true);

-- Create policy to allow authenticated users to update routes (admin only)
CREATE POLICY "Allow authenticated users to update routes"
  ON routes FOR ALL
  TO authenticated
  USING (true)
  WITH CHECK (true);

-- Verify the data
SELECT landmark_id, landmark_name, distance_km, fare 
FROM routes 
ORDER BY landmark_id;
