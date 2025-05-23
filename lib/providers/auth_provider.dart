import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:travel_planning_app/api/firebase_auth_api.dart';
import 'package:email_validator/email_validator.dart';

class AuthProvider with ChangeNotifier {
  late FirebaseAuthAPI authService;
  late Stream<User?> userStream;

  AuthProvider() {
    authService = FirebaseAuthAPI();
    userStream = authService.getUserStream();
  }

  Future<void> signIn(String id, String password, BuildContext context) async {
    try {
      String? email;

      // check if given id is email or hinde
      if (EmailValidator.validate(id)) {
        //if email set local var email as given id
        email = id;
      } else {
        // else fetch ung email from firestore using id
        email = await authService.getEmailByUserName(id);
      }
      // if id does not exist in db return error message
      if (email == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('User not found.')));
        return;
      }
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      // Pagkatapos mag sign in, punta sa profile page
      Navigator.pushReplacementNamed(context, '/travelPlans');
    } on FirebaseAuthException catch (e) {
      // Pang identify ng ibat ibang errors for sign in
      String errorMessage;
      if (e.code == 'user-not-found') {
        errorMessage = 'No user found for that account.';
      } else if (e.code == 'wrong-password') {
        errorMessage = 'Incorrect password.';
      } else {
        errorMessage = 'Sign In Failed: ${e.message}';
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage)));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('An unexpected error occurred.')));
    }
  }

  Future<String> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String userName,
  }) async {
    String message = await authService.signUp(
      email: email,
      password: password,
      firstName: firstName,
      lastName: lastName,
      userName: userName,
    );
    notifyListeners();
    return message;
  }

  Future<void> updateUserPreferences({
    required List<String> travelStyles,
    required List<String> interests,
  }) async {
    await authService.updateUserPreferences(
      travelStyles: travelStyles,
      interests: interests,
    );
    notifyListeners();
  }
}
