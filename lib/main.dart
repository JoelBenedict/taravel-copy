import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'screens/auth/signin_page.dart';
import 'screens/auth/signup_page.dart';
import 'screens/profile_page.dart';
import 'screens/travel_plans_page.dart';
import 'screens/find_similar_people_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ); // Initialize Firebase
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: MaterialApp(
        title: 'Travel Planning App',
        theme: ThemeData(primarySwatch: Colors.blue),
        initialRoute: '/', // Set the initial route to the Sign In page
        routes: {
          '/': (context) => SignInPage(), // Sign In page
          '/signup': (context) => SignUpPage(), // Sign Up page
          '/profile': (context) => ProfilePage(), // Profile page
          '/travelPlans': (context) => TravelPlansPage(), // Travel Plans page
          '/findSimilarPeople':
              (context) => FindSimilarPeoplePage(), // Find Similar People page
        },
        debugShowCheckedModeBanner:
          false, // //https://www.geeksforgeeks.org/flutter-remove-the-debug-banner/
      ),
    );
  }
}
