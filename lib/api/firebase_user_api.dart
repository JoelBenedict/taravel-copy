import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseUserAPI {
  final FirebaseFirestore db = FirebaseFirestore.instance;
  final FirebaseStorage storage = FirebaseStorage.instance;

  // Getting user data stream
  Stream<QuerySnapshot> getUserData(String userId) {
    return db
        .collection('users')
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
  Future<String> editUserProfile(
      String id, Map<String, dynamic> updatedData) async {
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

  Future<String> updateMultipleUserFields(
      String id, Map<String, dynamic> fieldsToUpdate) async {
    try {
      await db.collection('users').doc(id).update(fieldsToUpdate);
      return "Successfully updated user profile!";
    } on FirebaseException catch (e) {
      return "Error on ${e.code}: ${e.message}";
    }
  }

  // Add friend to friend list of current user
  Future<String> addFriend(String currentUserId, String friendUserId) async {
    try {
      await db.collection('users').doc(currentUserId).update({
        'friends': FieldValue.arrayUnion([friendUserId])
      });
      return "Successfully added friend!";
    } on FirebaseException catch (e) {
      return "Error on ${e.code}: ${e.message}";
    }
  }

  // Remove friend from friend list of current user
  Future<String> removeFriend(String currentUserId, String friendUserId) async {
    try {
      await db.collection('users').doc(currentUserId).update({
        'friends': FieldValue.arrayRemove([friendUserId])
      });

      await db.collection('users').doc(friendUserId).update({
        'friends': FieldValue.arrayRemove([currentUserId])
      });

      return "Successfully removed friend!";
    } on FirebaseException catch (e) {
      return "Error on ${e.code}: ${e.message}";
    }
  }

  // Find similar users based on interests and travel styles
  Future<List<Map<String, dynamic>>> findSimilarUsers(String userId) async {
    try {
      // Get current user's interests and travel styles
      final currentUserDoc = await db.collection('users').doc(userId).get();
      if (!currentUserDoc.exists) return [];

      final currentUserData = currentUserDoc.data() as Map<String, dynamic>;
      final List<dynamic> currentInterests = currentUserData['interests'] ?? [];
      final List<dynamic> currentStyles = currentUserData['travelStyles'] ?? [];

      if (currentInterests.isEmpty && currentStyles.isEmpty) return [];

      // list of users
      final query = db
          .collection('users')
          .where(FieldPath.documentId, isNotEqualTo: userId);

      final List<QueryDocumentSnapshot> docs = []; // store query results

      // add users to docs with similar interesets
      if (currentInterests.isNotEmpty) {
        final interestQuery = await query
            .where('interests', arrayContainsAny: currentInterests)
            .get();
        docs.addAll(interestQuery.docs);
      }

      // add users to docs with similar travelstyles
      if (currentStyles.isNotEmpty) {
        final styleQuery = await query
            .where('travelStyles', arrayContainsAny: currentStyles)
            .get();
        // only add if not already in docs
        for (var doc in styleQuery.docs) {
          if (!docs.any((d) => d.id == doc.id)) {
            docs.add(doc);
          }
        }
      }

      // return list of similar users
      return docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'id': doc.id,
          'firstName': data['firstName'] ?? '',
          'lastName': data['lastName'] ?? '',
          'userName': data['userName'] ?? '',
          'interests': List<String>.from(data['interests'] ?? []),
          'travelStyles': List<String>.from(data['travelStyles'] ?? []),
        };
      }).toList();
    } catch (e) {
      print("Error finding similar users: $e");
      return [];
    }
  }

  // Fetch friends data based on their IDs
  Future<List<Map<String, dynamic>>> getFriendsData(
      List<String> friendIds) async {
    try {
      final querySnapshot = await db
          .collection('users')
          .where(FieldPath.documentId, whereIn: friendIds)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'firstName': data['firstName'],
          'lastName': data['lastName'],
          'userName': data['userName'],
          'interests': List<String>.from(data['interests'] ?? []),
          'travelStyles': List<String>.from(data['travelStyles'] ?? []),
        };
      }).toList();
    } catch (e) {
      print("Error fetching friends: $e");
      return [];
    }
  }

  // Get current user's friends
  Future<List<Map<String, dynamic>>> getCurrentUserFriends(
      String userId) async {
    try {
      // get the current user friend IDs
      final userDoc = await db.collection('users').doc(userId).get();
      if (!userDoc.exists) return [];

      final userData = userDoc.data() as Map<String, dynamic>;
      final List<dynamic> friendIds = userData['friends'] ?? [];

      if (friendIds.isEmpty) return [];

      // get friends' data
      return await getFriendsData(List<String>.from(friendIds));
    } catch (e) {
      print("Error getting current user friends: $e");
      return [];
    }
  }

  // Storing image as Base64 sa Firestore
  Future<String> uploadProfileImageAsBase64(
      String userId, File imageFile) async {
    try {
      // Convert image to Base64
      List<int> imageBytes = await imageFile.readAsBytes();
      // base64Encode: https://api.flutter.dev/flutter/dart-convert/base64Encode.html
      String base64Image = base64Encode(imageBytes);

      // Store Base64 string in Firestore
      await db
          .collection('users')
          .doc(userId)
          .update({'profileImageBase64': base64Image});

      return "Successfully uploaded image as Base64!";
    } catch (e) {
      print('Error converting/uploading image: $e');
      return "Error uploading image: $e";
    }
  }

  // Retrieving and decoding the Base64 image galing sa Firestore
  Future<Uint8List?> getProfileImageFromBase64(String userId) async {
    try {
      DocumentSnapshot doc = await db.collection('users').doc(userId).get();
      if (doc.exists && doc.data() != null) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        if (data.containsKey('profileImageBase64')) {
          String base64Image = data['profileImageBase64'];
          // base64Decode: https://api.flutter.dev/flutter/dart-convert/Base64Decoder-class.html
          return base64Decode(base64Image);
        }
      }
      return null;
    } catch (e) {
      print('Error retrieving image: $e');
      return null;
    }
  }

  // Share a travel plan with a user
  Future<String> shareTravelPlan(String planId, String userId) async {
    try {
      await db.collection('travelPlans').doc(planId).update({
        'sharedWith': FieldValue.arrayUnion(
            [userId]) // Add the user to the sharedWith list
      });
      return "Successfully shared travel plan!";
    } on FirebaseException catch (e) {
      return "Error sharing plan: ${e.message}";
    }
  }

  // Unshare a travel plan with a user
  Future<String> unshareTravelPlan(String planId, String userId) async {
    try {
      await db.collection('travelPlans').doc(planId).update({
        'sharedWith': FieldValue.arrayRemove(
            [userId]) // Remove the user from the sharedWith list
      });
      return "Successfully unshared travel plan!";
    } on FirebaseException catch (e) {
      return "Error unsharing plan: ${e.message}";
    }
  }

  // Get user by username
  Future<Map<String, dynamic>?> getUserByUsername(String username) async {
    try {
      final query = await db
          .collection('users')
          .where('userName', isEqualTo: username)
          .limit(1)
          .get();

      if (query.docs.isEmpty) return null;

      final doc = query.docs.first;
      return {
        'id': doc.id,
        'userName': doc['userName'],
        'firstName': doc['firstName'],
        'lastName': doc['lastName'],
      };
    } catch (e) {
      print("Error getting user by username: $e");
      return null;
    }
  }

  // Get user by ID
  Future<Map<String, dynamic>?> getUserById(String userId) async {
    try {
      final doc = await db.collection('users').doc(userId).get();
      if (!doc.exists) return null;

      final data = doc.data() as Map<String, dynamic>;
      return {
        'id': doc.id,
        'firstName': data['firstName'] ?? '',
        'lastName': data['lastName'] ?? '',
        'userName': data['userName'] ?? '',
        'bio': data['bio'] ?? '',
        'interests': List<String>.from(data['interests'] ?? []),
        'travelStyles': List<String>.from(data['travelStyles'] ?? []),
      };
    } catch (e) {
      print("Error getting user by ID: $e");
      return null;
    }
  }

  // send friend request
  Future<String> sendFriendRequest(String senderId, String receiverId) async {
    try {
      // add to sender sent requests
      await db.collection('users').doc(senderId).update({
        'sentFriendRequests': FieldValue.arrayUnion([receiverId])
      });

      // add to receiver received requests
      await db.collection('users').doc(receiverId).update({
        'receivedFriendRequests': FieldValue.arrayUnion([senderId])
      });

      return "Friend request sent!";
    } on FirebaseException catch (e) {
      return "Error sending friend request: ${e.message}";
    }
  }

// cancel friend request
  Future<String> cancelFriendRequest(String senderId, String receiverId) async {
    try {
      // remove from sender sent requests
      await db.collection('users').doc(senderId).update({
        'sentFriendRequests': FieldValue.arrayRemove([receiverId])
      });

      // remove from receiver received requests
      await db.collection('users').doc(receiverId).update({
        'receivedFriendRequests': FieldValue.arrayRemove([senderId])
      });

      return "Friend request canceled!";
    } on FirebaseException catch (e) {
      return "Error canceling friend request: ${e.message}";
    }
  }

// accept friend request
  Future<String> acceptFriendRequest(
      String currentUserId, String requesterId) async {
    try {
      // remove from current user received requests
      await db.collection('users').doc(currentUserId).update({
        'receivedFriendRequests': FieldValue.arrayRemove([requesterId])
      });

      // remove from requesters sent requests
      await db.collection('users').doc(requesterId).update({
        'sentFriendRequests': FieldValue.arrayRemove([currentUserId])
      });

      // add to both users friends lists
      await db.collection('users').doc(currentUserId).update({
        'friends': FieldValue.arrayUnion([requesterId])
      });

      await db.collection('users').doc(requesterId).update({
        'friends': FieldValue.arrayUnion([currentUserId])
      });

      return "Friend request accepted!";
    } on FirebaseException catch (e) {
      return "Error accepting friend request: ${e.message}";
    }
  }

// decline friend request
  Future<String> declineFriendRequest(
      String currentUserId, String requesterId) async {
    try {
      // remove from current user received requests
      await db.collection('users').doc(currentUserId).update({
        'receivedFriendRequests': FieldValue.arrayRemove([requesterId])
      });

      // remove from requester sent requests
      await db.collection('users').doc(requesterId).update({
        'sentFriendRequests': FieldValue.arrayRemove([currentUserId])
      });

      return "Friend request declined!";
    } on FirebaseException catch (e) {
      return "Error declining friend request: ${e.message}";
    }
  }

// get friend requests
  Future<List<Map<String, dynamic>>> getFriendRequests(String userId,
      {bool sent = false}) async {
    try {
      final userDoc = await db.collection('users').doc(userId).get();
      if (!userDoc.exists) return [];

      final userData = userDoc.data() as Map<String, dynamic>;
      final List<dynamic> requestIds = sent
          ? userData['sentFriendRequests'] ?? []
          : userData['receivedFriendRequests'] ?? [];

      if (requestIds.isEmpty) return [];

      final querySnapshot = await db
          .collection('users')
          .where(FieldPath.documentId, whereIn: requestIds)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'firstName': data['firstName'],
          'lastName': data['lastName'],
          'userName': data['userName'],
        };
      }).toList();
    } catch (e) {
      print("Error getting friend requests: $e");
      return [];
    }
  }
}
