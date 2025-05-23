import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:travel_planning_app/providers/user_provider.dart';
import 'package:travel_planning_app/services/notification_service.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'package:travel_planning_app/providers/travel_plan_provider.dart' as tp_provider;
import 'screens/auth/signin_page.dart';
import 'screens/auth/signup_page.dart';
import 'screens/profile_page.dart';
import 'package:travel_planning_app/screens/travel_plans_page.dart';
import 'screens/find_similar_people_page.dart';
import 'screens/itinerary_page.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ); // Initialize Firebase

  // Initialize notification service
  try {
    await NotificationService.initialize();
    print('✅ NotificationService initialized successfully');
  } catch (e) {
    print('❌ Failed to initialize NotificationService: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => tp_provider.TravelPlanProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider())
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: MaterialApp(
        title: 'Travel Planning App',
        theme: ThemeData(primarySwatch: Colors.blue),
        initialRoute: '/splash',
        routes: {
          '/splash': (context) => SplashScreen(),
          '/': (context) => SignInPage(),
          '/signup': (context) => SignUpPage(),
          '/profile': (context) => ProfilePage(),
          '/travelPlans': (context) => TravelPlansPage(),
          '/findSimilarPeople': (context) => FindSimilarPeoplePage(),
        },
        debugShowCheckedModeBanner:
            false, // //https://www.geeksforgeeks.org/flutter-remove-the-debug-banner/
      ),
    );
  }
}
