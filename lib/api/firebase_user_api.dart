import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseUserAPI {
  final FirebaseFirestore db = FirebaseFirestore.instance;
  final FirebaseStorage storage = FirebaseStorage.instance;

  // Getting user data stream
  Stream<QuerySnapshot> getUserData(String userId) {
    return db.collection('users')
        .where(FieldPath.documentId, isEqualTo: userId)
        .snapshots();
  }

  // Add new user profile - similar to addExpense in Exer 9
  Future<String> addUserProfile(Map<String, dynamic> userData) async {
    try {
      // Create a document ID if not provided
      userData['id'] = db.collection('users').doc().id;
      await db.collection('users').doc(userData['id']).set(userData);
      return "Successfully added user profile!";
    } on FirebaseException catch (e) {
      return "Error on ${e.code}: ${e.message}";
    }
  }

  // Delete user profile - similar to deleteExpense in Exer 9
  Future<String> deleteUserProfile(String id) async {
    try {
      await db.collection('users').doc(id).delete();
      return "Successfully deleted user profile!";
    } on FirebaseException catch (e) {
      return "Error on ${e.code}: ${e.message}";
    }
  }

  // Edit user profile - similar to editExpense in Exer 9
  Future<String> editUserProfile(String id, Map<String, dynamic> updatedData) async {
    try {
      await db.collection('users').doc(id).update(updatedData);
      return "Successfully edited user profile!";
    } on FirebaseException catch (e) {
      return "Error on ${e.code}: ${e.message}";
    }
  }

  // Add interest to array
  Future<String> addInterest(String id, String interest) async {
    try {
      await db.collection('users').doc(id).update({
        // arrayUnion: https://firebase.google.com/docs/reference/swift/firebasefirestore/api/reference/Classes/FieldValue
        // https://stackoverflow.com/questions/52332758/fieldvalue-arrayunion-and-cloud-firestore-with-flutter
        'interests': FieldValue.arrayUnion([interest])
      });
      return "Successfully added interest!";
    } on FirebaseException catch (e) {
      return "Error on ${e.code}: ${e.message}";
    }
  }

  // Remove interest from array
  Future<String> removeInterest(String id, String interest) async {
    try {
      await db.collection('users').doc(id).update({
        // arrayRemove: https://firebase.google.com/docs/reference/swift/firebasefirestore/api/reference/Classes/FieldValue
        // https://stackoverflow.com/questions/59694940/fieldvalue-arrayremove-to-remove-an-object-from-array-of-objects-based-on-prop
        'interests': FieldValue.arrayRemove([interest])
      });
      return "Successfully removed interest!";
    } on FirebaseException catch (e) {
      return "Error on ${e.code}: ${e.message}";
    }
  }

  // Add travel style to array
  Future<String> addTravelStyle(String id, String style) async {
    try {
      await db.collection('users').doc(id).update({
         // arrayUnion: https://firebase.google.com/docs/reference/swift/firebasefirestore/api/reference/Classes/FieldValue
        // https://stackoverflow.com/questions/52332758/fieldvalue-arrayunion-and-cloud-firestore-with-flutter
        'travelStyles': FieldValue.arrayUnion([style])
      });
      return "Successfully added travel style!";
    } on FirebaseException catch (e) {
      return "Error on ${e.code}: ${e.message}";
    }
  }

  // Remove travel style from array
  Future<String> removeTravelStyle(String id, String style) async {
    try {
      await db.collection('users').doc(id).update({
        // arrayRemove: https://firebase.google.com/docs/reference/swift/firebasefirestore/api/reference/Classes/FieldValue
        // https://stackoverflow.com/questions/59694940/fieldvalue-arrayremove-to-remove-an-object-from-array-of-objects-based-on-prop
        'travelStyles': FieldValue.arrayRemove([style])
      });
      return "Successfully removed travel style!";
    } on FirebaseException catch (e) {
      return "Error on ${e.code}: ${e.message}";
    }
  }

  // Update specific field
  Future<String> updateUserField(String id, String field, dynamic value) async {
    try {
      await db.collection('users').doc(id).update({field: value});
      return "Successfully updated $field!";
    } on FirebaseException catch (e) {
      return "Error on ${e.code}: ${e.message}";
    }
  }

  Future<String> updateMultipleUserFields(String id, Map<String, dynamic> fieldsToUpdate) async {
    try {
      await db.collection('users').doc(id).update(fieldsToUpdate);
      return "Successfully updated user profile!";
    } on FirebaseException catch (e) {
      return "Error on ${e.code}: ${e.message}";
    }
  }

}