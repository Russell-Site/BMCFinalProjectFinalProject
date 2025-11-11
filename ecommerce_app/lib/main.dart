import 'package:ecommerce_app/providers/cart_provider.dart'; // 1. Need this
import 'package:ecommerce_app/screens/auth_wrapper.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart'; // 2. Need this
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart'; 


const Color kForestGreen = Color(0xFF2E7D32);  // Deep nature green
const Color kSkyBlue = Color(0xFF64B5F6);      // Clear sky
const Color kDesertSand = Color(0xFFE0C097);   // Soft desert beige
const Color kCreamWhite = Color(0xFFFAF3E0);   // Warm neutral background
const Color kSunsetOrange = Color(0xFFFF7043); // Vibrant sunset accent
const Color kOceanBlue = Color(0xFF0277BD);    // Deep travel ocean blue

// 🌊 --- NEW COLOR ADDITIONS FOR TRAVEL BLUE THEME ---
const Color kNavyBlue = Color(0xFF0D47A1);     // Deep navy accent
const Color kLightOcean = Color(0xFFB3E5FC);   // Light blue hint for cards/backgrounds


void main() async {
  
  // 1. Preserve the splash screen
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  
  // 2. Initialize Firebase (from Module 1)
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform, 
  );
  
  final cartProvider = CartProvider();
  
  cartProvider.initializeAuthListener();

  // 3. Run the app (from Module 1)
  // 7. This is the NEW code for runApp
  runApp(
    // 8. We use ChangeNotifierProvider.value
    ChangeNotifierProvider.value(
      value: cartProvider, // 9. We provide the instance we already created
      child: const MyApp(),
    ),
  );


  // 4. Remove the splash screen after app is ready
  FlutterNativeSplash.remove(); 
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TRAVEL G&A.',
      
      // 1. --- THIS IS THE NEW, COMPLETE THEME ---
      theme: ThemeData(
        // 2. Set the main color scheme
        colorScheme: ColorScheme.fromSeed(
          seedColor: kOceanBlue, // Our main blue
          brightness: Brightness.light,
          primary: kOceanBlue,
          onPrimary: Colors.white,
          secondary: kNavyBlue, // Navy accent
          background: Colors.white, // ✅ Plain white background
        ),
        useMaterial3: true,
        
        // 3. Set the background color for all screens
        scaffoldBackgroundColor: Colors.white, // ✅ Changed to white

        // 4. --- (FIX) APPLY THE GOOGLE FONT ---
        // This applies "Lato" to all text in the app
        textTheme: GoogleFonts.latoTextTheme(
          Theme.of(context).textTheme,
        ),

        // 5. --- (FIX) GLOBAL BUTTON STYLE ---
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kOceanBlue, // ✅ Ocean blue buttons
            foregroundColor: Colors.white, // Text color
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12), // Rounded corners
            ),
          ),
        ),

        // 6. --- (FIX) GLOBAL TEXT FIELD STYLE ---
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[400]!),
          ),
          labelStyle: TextStyle(color: kNavyBlue.withOpacity(0.8)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: kOceanBlue, width: 2.0),
          ),
        ),
      
        // 7. --- (FIX) GLOBAL CARD STYLE ---
        cardTheme: CardThemeData(
          elevation: 2, // Slight shadow for depth
          color: kLightOcean.withOpacity(0.3), // ✅ Light blue tint for travel vibes
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          // 8. This ensures the images inside the card are rounded
          clipBehavior: Clip.antiAlias, 
        ),
        
        
        // 9. --- (NEW) GLOBAL APPBAR STYLE ---
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white, // Clean white AppBar
          foregroundColor: kNavyBlue,    // ✅ Deep blue icons/text
          elevation: 0, // No shadow, modern look
          centerTitle: true,
        ),
      ),
      // --- END OF NEW THEME ---

      home: const AuthWrapper(),
    );
  }
}
