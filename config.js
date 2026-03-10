// API Base URL Configuration
// For EAS builds (APK/AAB), this MUST be a public URL (HTTPS recommended)
// Environment variable takes precedence (set in eas.json for builds)

// Priority: EXPO_PUBLIC_API_URL env var > production URL > local dev URL
const getApiBaseUrl = () => {
  // Check for environment variable (set in eas.json for builds)
  // This will be used in EAS builds (APK/AAB)
  if (process.env.EXPO_PUBLIC_API_URL) {
    return process.env.EXPO_PUBLIC_API_URL;
  }
  
  // For production/deployed backend URL
  // ⚠️ IMPORTANT: Update this with your actual production backend URL before building APK
  // Examples:
  // - Deployed backend: "https://api.ezsakay.com"
  // - Ngrok tunnel: "https://your-ngrok-url.ngrok-free.dev"
  // - Other hosting: "https://your-backend-url.com"
  const PRODUCTION_URL = "https://considerate-overappreciatively-melodee.ngrok-free.dev";
  
  // For local development with Expo Go, use your computer's local IP
  // Find it by running: ipconfig (Windows) or ifconfig (Mac/Linux)
  const LOCAL_DEV_URL = "http://192.168.41.109:8000";
  
  // Default to production URL for safety (works in EAS builds)
  // Change to LOCAL_DEV_URL if testing locally with Expo Go
  // In EAS builds, EXPO_PUBLIC_API_URL from eas.json will override this
  return PRODUCTION_URL;
  
  // Uncomment below for local development with Expo Go:
  // return LOCAL_DEV_URL;
};

export const API_BASE_URL = getApiBaseUrl();

// Supabase Configuration
export const SUPABASE_URL = "https://vsevigwdjpdgqwsogenv.supabase.co";
export const SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZzZXZpZ3dkanBkZ3F3c29nZW52Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQxMzA1NTQsImV4cCI6MjA3OTcwNjU1NH0.wIxQCtuSNssz5i6QuppjwwEBlaUzCqkw7XCJrNxW5Kw";