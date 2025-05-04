import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseAuthAPI {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore db = FirebaseFirestore.instance;

  Stream<User?> getUserStream() {
    return auth.authStateChanges();
  }

  Future<String> signIn(String email, String password) async {
    try {
      await auth.signInWithEmailAndPassword(email: email, password: password);
      return "Successfully signed in!";
    } on FirebaseAuthException catch (e) {
      return "Failed at error ${e.code}";
    }
  }

  Future<String> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String userName,
  }) async {
    try {
      // Check if username already exists
      QuerySnapshot usernameSnapshot = await db
          .collection('users')
          .where('userName', isEqualTo: userName)
          .get();

      if (usernameSnapshot.docs.isNotEmpty) {
        return "Username already taken";
      }

      UserCredential credential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      //save user credentials
      await db.collection('users').doc(credential.user?.uid).set({
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'userName': userName,
      });

      return "Successfully signed up!";
    } on FirebaseAuthException catch (e) {
      return "Failed at error ${e.code}";
    }
  }

  Future<void> signOut() async {
    await auth.signOut();
  }

  Future<String?> getEmailByUserName(String userName) async {
    // find the email with given username in signin in the firestore db
    try {
      QuerySnapshot snapshot = await db
          .collection('users')
          .where('userName', isEqualTo: userName)
          .get();

      if (snapshot.docs.isEmpty) {
        return null;
      }

      //return email
      return snapshot.docs.first['email'] as String;
    } catch (e) {
      return null;
    }
  }

  // update user preferences in db
  Future<void> updateUserPreferences({
    required List<String> travelStyles,
    required List<String> interests,
  }) async {
    try {
      if (auth.currentUser == null) return;

      await db.collection('users').doc(auth.currentUser!.uid).update({
        'travelStyles': travelStyles,
        'interests': interests,
      });
    } catch (e) {
      throw e;
    }
  }
}
