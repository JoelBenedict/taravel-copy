import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../api/firebase_user_api.dart';
import '../models/user_model.dart';

// Guided and is based on the sample code provided and discussed in the video.

class UserProvider with ChangeNotifier {
  // Stream for user data
  //Stream.empty(): https://api.flutter.dev/flutter/dart-async/Stream/Stream.empty.html
  late Stream<QuerySnapshot> _userStream = Stream.empty();
  final FirebaseUserAPI firebaseService = FirebaseUserAPI();
  String? _userId;

  TaravelUser? _userData;
  TaravelUser? get userData => _userData;

  UserProvider() {
    fetchUserData();
  }

  // Getter
  Stream<QuerySnapshot> get user => _userStream;
  StreamSubscription? _userSubscription;

  // Setter for userId, then refresh user data
  void setUserId(String userId) {
    _userId = userId;
    _userStream = firebaseService.getUserData(_userId!);
    fetchUserData();
    notifyListeners();
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    super.dispose();
  }

  Future<void> fetchUserData() async {
    _userSubscription?.cancel(); // Cancel previous subscription
    if (_userId != null) {
      try {
        // get initial data
        final snapshot = await _userStream.first;
        if (snapshot.docs.isNotEmpty) {
          _userData = TaravelUser.fromJson(
              snapshot.docs.first.data() as Map<String, dynamic>);
          notifyListeners();
        }
        // listen for updates
        _userSubscription = _userStream.listen((QuerySnapshot snapshot) {
          if (snapshot.docs.isNotEmpty) {
            _userData = TaravelUser.fromJson(
                snapshot.docs.first.data() as Map<String, dynamic>);
            notifyListeners();
          }
        });
      } catch (e) {
        print("Error fetching user data: $e");
      }
    }
  }

  Future<Map<String, dynamic>?> getUserById(String userId) async {
    if (_userId != null) {
      return await firebaseService.getUserById(userId);
    }
    return null;
  }

  Future<void> addUserProfile(TaravelUser item) async {
    String message = await firebaseService.addUserProfile(item.toJson());
    print(message);
    notifyListeners();
  }

  Future<void> editUserProfile(String id, TaravelUser updatedProfile) async {
    String message =
        await firebaseService.editUserProfile(id, updatedProfile.toJson());
    print(message);
    notifyListeners();
  }

  Future<void> deleteUserProfile(String id) async {
    String message = await firebaseService.deleteUserProfile(id);
    print(message);
    notifyListeners();
  }

  Future<void> addInterest(String interest) async {
    if (_userId != null) {
      String message = await firebaseService.addInterest(_userId!, interest);
      print(message);
      notifyListeners();
    }
  }

  Future<void> removeInterest(String interest) async {
    if (_userId != null) {
      String message = await firebaseService.removeInterest(_userId!, interest);
      print(message);
      notifyListeners();
    }
  }

  Future<void> addTravelStyle(String style) async {
    if (_userId != null) {
      String message = await firebaseService.addTravelStyle(_userId!, style);
      print(message);
      notifyListeners();
    }
  }

  Future<void> removeTravelStyle(String style) async {
    if (_userId != null) {
      String message = await firebaseService.removeTravelStyle(_userId!, style);
      print(message);
      notifyListeners();
    }
  }

  Future<void> updateUserField(String field, dynamic value) async {
    if (_userId != null) {
      String message =
          await firebaseService.updateUserField(_userId!, field, value);
      print(message);
      notifyListeners();
    }
  }

  Future<void> updateMultipleFields(Map<String, dynamic> fieldsToUpdate) async {
    if (_userId != null) {
      String message = await firebaseService.updateMultipleUserFields(
          _userId!, fieldsToUpdate);
      print(message);
      notifyListeners();
    }
  }

  Future<void> toggleStatus(String id, bool status) async {
    notifyListeners();
  }

  // Send friend request
  Future<void> sendFriendRequest(String receiverId) async {
    if (_userId != null) {
      String message =
          await firebaseService.sendFriendRequest(_userId!, receiverId);
      print(message);
      notifyListeners();
    }
  }

// Cancel friend request
  Future<void> cancelFriendRequest(String receiverId) async {
    if (_userId != null) {
      String message =
          await firebaseService.cancelFriendRequest(_userId!, receiverId);
      print(message);
      notifyListeners();
    }
  }

// Accept friend request
  Future<void> acceptFriendRequest(String requesterId) async {
    if (_userId != null) {
      try {
        String message =
            await firebaseService.acceptFriendRequest(_userId!, requesterId);
        print(message);
        notifyListeners();
      } catch (e) {
        print("Error accepting friend request: $e");
      }
    }
  }

// Decline friend request
  Future<void> declineFriendRequest(String requesterId) async {
    if (_userId != null) {
      String message =
          await firebaseService.declineFriendRequest(_userId!, requesterId);
      print(message);
      notifyListeners();
    }
  }

// Get friend requests
  Future<List<Map<String, dynamic>>> getFriendRequests(
      {bool sent = false}) async {
    if (_userId != null) {
      return await firebaseService.getFriendRequests(_userId!, sent: sent);
    }
    return [];
  }

  // Find similar users based on interests and travel styles
  Future<List<Map<String, dynamic>>> findSimilarUsers() async {
    if (_userId != null) {
      return await firebaseService.findSimilarUsers(_userId!);
    }
    return [];
  }

  // Remove friend from friend list of current user
  Future<void> removeFriend(String friendUserId) async {
    if (_userId != null) {
      String message =
          await firebaseService.removeFriend(_userId!, friendUserId);
      print(message);
      fetchUserData();
      notifyListeners();
    }
  }

  // Get current user's friends
  Future<List<Map<String, dynamic>>> getCurrentUserFriends() async {
    if (_userId != null) {
      return await firebaseService.getCurrentUserFriends(_userId!);
    }
    return [];
  }

  // Uploading profileImage as base 64 na i2
  Future<String> uploadProfileImage(File imageFile) async {
    if (_userId != null) {
      try {
        String result = await firebaseService.uploadProfileImageAsBase64(
            _userId!, imageFile);
        notifyListeners();
        return result;
      } catch (e) {
        print('Error uploading image: $e');
        return "Error uploading image: $e";
      }
    }
    return "User ID not set";
  }

  // getting the ProfileImage when it changes
  Future<Uint8List?> getProfileImage() async {
    if (_userId != null) {
      // Uint8List: https://api.flutter.dev/flutter/dart-typed_data/Uint8List-class.html
      Uint8List? imageBytes =
          await firebaseService.getProfileImageFromBase64(_userId!);
      notifyListeners();
      return imageBytes;
    }
    return null;
  }
}
