import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:travel_planning_app/models/travel_plan_model.dart';
import 'package:uuid/uuid.dart';

class TravelPlanProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final String _collectionPath = 'travelPlans';
  
  List<TravelPlan> _travelPlans = [];
  List<TravelPlan> get travelPlans => _travelPlans;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> fetchTravelPlans() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final String currentUserId = _auth.currentUser!.uid;
      
      final ownedPlansQuery = await _firestore
          .collection(_collectionPath)
          .where('userId', isEqualTo: currentUserId)
          .get();
          
      final sharedPlansQuery = await _firestore
          .collection(_collectionPath)
          .where('sharedWith', arrayContains: currentUserId)
          .get();
      
      final ownedPlans = ownedPlansQuery.docs.map((doc) => TravelPlan.fromFirestore(doc)).toList();
      final sharedPlans = sharedPlansQuery.docs.map((doc) => TravelPlan.fromFirestore(doc)).toList();
      
      _travelPlans = [...ownedPlans, ...sharedPlans];
      
    } catch (e) {
      print('Error fetching travel plans: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> addTravelPlan(
    String name,
    DateTime startDate,
    DateTime endDate,
    String location,
    {
      String? flightDetails,
      String? accommodation,
      String? notes,
      List<String>? sharedWith,
    }
  ) async {
    try {
      final String currentUserId = _auth.currentUser!.uid;
      final String planId = const Uuid().v4();
      
      final travelPlan = TravelPlan(
        id: planId,
        name: name,
        startDate: startDate,
        endDate: endDate,
        location: location,
        userId: currentUserId,
        flightDetails: flightDetails,
        accommodation: accommodation,
        notes: notes,
        sharedWith: sharedWith ?? [],
      );
      
      await _firestore.collection(_collectionPath).doc(planId).set(travelPlan.toMap());
      
      _travelPlans.add(travelPlan);
      notifyListeners();
      
    } catch (e) {
      print('Error adding travel plan: $e');
      rethrow;
    }
  }

  Future<void> updateTravelPlan(TravelPlan plan) async {
    try {
      await _firestore.collection(_collectionPath).doc(plan.id).update(plan.toMap());

      final index = _travelPlans.indexWhere((p) => p.id == plan.id);
      if (index != -1) {
        _travelPlans[index] = plan;
        notifyListeners();
      }
      
    } catch (e) {
      print('Error updating travel plan: $e');
      rethrow;
    }
  }
  
  Future<void> deleteTravelPlan(String planId) async {
    try {
      await _firestore.collection(_collectionPath).doc(planId).delete();

      _travelPlans.removeWhere((plan) => plan.id == planId);
      notifyListeners();
      
    } catch (e) {
      print('Error deleting travel plan: $e');
      rethrow;
    }
  }
  
  bool isOwner(TravelPlan plan) {
    final String currentUserId = _auth.currentUser!.uid;
    return plan.userId == currentUserId;
  }
  
  Future<void> saveItinerary(String planId, Itinerary itinerary) async {
    try {
      final plan = _travelPlans.firstWhere((p) => p.id == planId);
      
      if (plan.itineraries == null) {
        plan.itineraries = [];
      }
      
      final existingIndex = plan.itineraries!.indexWhere((i) => i.id == itinerary.id);
      
      if (existingIndex >= 0) {
        plan.itineraries![existingIndex] = itinerary;
      } else {
        plan.itineraries!.add(itinerary);
      }
      
      await updateTravelPlan(plan);
      
    } catch (e) {
      print('Error saving itinerary: $e');
      rethrow;
    }
  }
  
  Future<void> updateChecklist(String planId, List<ChecklistItem> items) async {
    try {
      final plan = _travelPlans.firstWhere((p) => p.id == planId);
      plan.checklist = items;
      await updateTravelPlan(plan);
      
    } catch (e) {
      print('Error updating checklist: $e');
      rethrow;
    }
  }
} 