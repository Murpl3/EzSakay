import React from 'react';
import { NavigationContainer } from '@react-navigation/native';
import { createNativeStackNavigator } from '@react-navigation/native-stack';
import { Platform, View, ActivityIndicator, StyleSheet } from 'react-native';
import { useFonts } from 'expo-font';
import { 
  Poppins_100Thin,
  Poppins_100Thin_Italic,
  Poppins_200ExtraLight,
  Poppins_200ExtraLight_Italic,
  Poppins_300Light,
  Poppins_300Light_Italic,
  Poppins_400Regular,
  Poppins_400Regular_Italic,
  Poppins_500Medium,
  Poppins_500Medium_Italic,
  Poppins_600SemiBold,
  Poppins_600SemiBold_Italic,
  Poppins_700Bold,
  Poppins_700Bold_Italic,
  Poppins_800ExtraBold,
  Poppins_800ExtraBold_Italic,
  Poppins_900Black,
  Poppins_900Black_Italic,
} from '@expo-google-fonts/poppins';
import {
  Rubik_300Light,
  Rubik_300Light_Italic,
  Rubik_400Regular,
  Rubik_400Regular_Italic,
  Rubik_500Medium,
  Rubik_500Medium_Italic,
  Rubik_600SemiBold,
  Rubik_600SemiBold_Italic,
  Rubik_700Bold,
  Rubik_700Bold_Italic,
  Rubik_800ExtraBold,
  Rubik_800ExtraBold_Italic,
  Rubik_900Black,
  Rubik_900Black_Italic,
} from '@expo-google-fonts/rubik';
import { API_BASE_URL } from './config';

// Import screens
import WelcomeScreen from './screens/WelcomeScreen';
import EmailScreen from './screens/EmailScreen';
import VerifyOTPScreen from './screens/VerifyOTPScreen';
import CreateAccountScreen from './screens/CreateAccountScreen';
import MPINScreen from './screens/MPINScreen';
import ConductorLoginScreen from './screens/ConductorLoginScreen';
import ConductorMPINScreen from './screens/ConductorMPINScreen';
// Removed: ConductorWelcomeScreen - conductors go directly to login
// Removed: CreateConductorAccountScreen - conductors cannot create accounts (admin provides credentials)
import ConductorDashboardScreen from './screens/ConductorDashboardScreen';
import ConductorProfileDetailsScreen from './screens/ConductorProfileDetailsScreen';
import TabNavigator from './navigation/TabNavigator';
import ConductorTabNavigator from './navigation/ConductorTabNavigator';
import ProfileDetailsScreen from './screens/ProfileDetailsScreen';
import PushNotificationsScreen from './screens/PushNotificationsScreen';
import TripScreen from './screens/TripScreen';
import DepartureScheduleScreen from './screens/DepartureScheduleScreen';
import PassengerDetailsScreen from './screens/PassengerDetailsScreen';
import TicketSummaryScreen from './screens/TicketSummaryScreen';
import TicketDetailsScreen from './screens/TicketDetailsScreen';
import TopUpScreen from './screens/TopUpScreen';
import QRScannerScreen from './screens/QRScannerScreen';
import PassengerQRScreen from './screens/PassengerQRScreen';
import CreateScreen from './screens/CreateScreen';
import PhoneNumberScreen from './screens/PhoneNumberScreen';
     
// Use config URL, with smart fallbacks for different environments
const BACKEND_URL = API_BASE_URL || 
  (Platform.OS === 'android' ? 'http://10.0.2.2:8000' : 'http://localhost:8000');

// (optional fallback)
export { BACKEND_URL };

const Stack = createNativeStackNavigator();

export default function App() {
  // App initialization - fonts and navigation setup

  // Load fonts
  const [fontsLoaded] = useFonts({
    Poppins_100Thin,
    Poppins_100Thin_Italic,
    Poppins_200ExtraLight,
    Poppins_200ExtraLight_Italic,
    Poppins_300Light,
    Poppins_300Light_Italic,
    Poppins_400Regular,
    Poppins_400Regular_Italic,
    Poppins_500Medium,
    Poppins_500Medium_Italic,
    Poppins_600SemiBold,
    Poppins_600SemiBold_Italic,
    Poppins_700Bold,
    Poppins_700Bold_Italic,
    Poppins_800ExtraBold,
    Poppins_800ExtraBold_Italic,
    Poppins_900Black,
    Poppins_900Black_Italic,
    Rubik_300Light,
    Rubik_300Light_Italic,
    Rubik_400Regular,
    Rubik_400Regular_Italic,
    Rubik_500Medium,
    Rubik_500Medium_Italic,
    Rubik_600SemiBold,
    Rubik_600SemiBold_Italic,
    Rubik_700Bold,
    Rubik_700Bold_Italic,
    Rubik_800ExtraBold,
    Rubik_800ExtraBold_Italic,
    Rubik_900Black,
    Rubik_900Black_Italic,
  });

  // Show loading indicator while fonts are loading
  if (!fontsLoaded) {
    return (
      <View style={styles.loadingContainer}>
        <ActivityIndicator size="large" color="#007AFF" />
      </View>
    );
  }

  // Helper function to pass BACKEND_URL to screens
  const screenOptions = {
    headerShown: false,
    animation: 'slide_from_right',
  };

  return (
    <NavigationContainer>
      <Stack.Navigator 
        initialRouteName="Welcome"
        screenOptions={screenOptions}
      >
        <Stack.Screen 
          name="Welcome"  
          component={WelcomeScreen}
          initialParams={{ backendUrl: BACKEND_URL }}
        />
        <Stack.Screen 
          name="Email"  
          component={EmailScreen}
          initialParams={{ backendUrl: BACKEND_URL }}
        />
        <Stack.Screen 
          name="VerifyOTP"  
          component={VerifyOTPScreen}
          initialParams={{ backendUrl: BACKEND_URL }}
        />
        <Stack.Screen 
          name="CreateAccount"  
          component={CreateAccountScreen}
          initialParams={{ backendUrl: BACKEND_URL }}
        />
        <Stack.Screen 
          name="MPIN"  
          component={MPINScreen}
          initialParams={{ backendUrl: BACKEND_URL }}
        />
        <Stack.Screen 
          name="ConductorLogin"  
          component={ConductorLoginScreen}
          initialParams={{ backendUrl: BACKEND_URL }}
        />
        <Stack.Screen 
          name="ConductorMPIN"  
          component={ConductorMPINScreen}
          initialParams={{ backendUrl: BACKEND_URL }}
        />
        {/* Removed ConductorWelcome and CreateConductorAccount screens */}
        {/* Conductors now go directly to ConductorLogin from WelcomeScreen */}
        <Stack.Screen 
          name="ConductorDashboard"  
          component={ConductorDashboardScreen}
        />
        <Stack.Screen 
          name="ConductorTabs"  
          component={ConductorTabNavigator}
        />
        <Stack.Screen 
          name="ConductorProfileDetails"  
          component={ConductorProfileDetailsScreen}
        />
        <Stack.Screen 
          name="MainTabs"  
          component={TabNavigator}
        />
        <Stack.Screen 
          name="ProfileDetails"  
          component={ProfileDetailsScreen}
          initialParams={{ backendUrl: BACKEND_URL }}
        />
        <Stack.Screen 
          name="PushNotifications"  
          component={PushNotificationsScreen}
          initialParams={{ backendUrl: BACKEND_URL }}
        />
        <Stack.Screen 
          name="Trip"  
          component={TripScreen}
          initialParams={{ backendUrl: BACKEND_URL }}
        />
        <Stack.Screen 
          name="DepartureSchedule"  
          component={DepartureScheduleScreen}
          initialParams={{ backendUrl: BACKEND_URL }}
        />
        <Stack.Screen 
          name="PassengerDetails"  
          component={PassengerDetailsScreen}
          initialParams={{ backendUrl: BACKEND_URL }}
        />
        <Stack.Screen 
          name="TicketSummary"  
          component={TicketSummaryScreen}
          initialParams={{ backendUrl: BACKEND_URL }}
        />
        <Stack.Screen 
          name="TicketDetails"  
          component={TicketDetailsScreen}
          initialParams={{ backendUrl: BACKEND_URL }}
        />
        <Stack.Screen 
          name="TopUp"  
          component={TopUpScreen}
          initialParams={{ backendUrl: BACKEND_URL }}
        />
        <Stack.Screen 
          name="QRScanner"  
          component={QRScannerScreen}
        />
        <Stack.Screen 
          name="PassengerQR"  
          component={PassengerQRScreen}
        />
        <Stack.Screen 
          name="CreateScreen"  
          component={CreateScreen}
          initialParams={{ backendUrl: BACKEND_URL }}
        />
        <Stack.Screen 
          name="PhoneNumber"  
          component={PhoneNumberScreen}
          initialParams={{ backendUrl: BACKEND_URL }}
        />
      </Stack.Navigator>
    </NavigationContainer>
  );
}

const styles = StyleSheet.create({
  loadingContainer: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
    backgroundColor: '#ffffff',
  },
});
