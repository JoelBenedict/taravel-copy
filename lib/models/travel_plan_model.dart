import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart' show TimeOfDay;

class TravelPlan {
  String id;
  String name;
  DateTime startDate;
  DateTime endDate;
  String location;
  String userId;
  List<String> sharedWith;
  
  // Optional fields
  String? flightDetails;
  String? accommodation;
  String? notes;
  List<ChecklistItem>? checklist;
  List<Itinerary>? itineraries;

  TravelPlan({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.location,
    required this.userId,
    this.sharedWith = const [],
    this.flightDetails,
    this.accommodation,
    this.notes,
    this.checklist,
    this.itineraries,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'location': location,
      'userId': userId,
      'sharedWith': sharedWith,
      'flightDetails': flightDetails,
      'accommodation': accommodation,
      'notes': notes,
      'checklist': checklist?.map((item) => item.toMap()).toList(),
      'itineraries': itineraries?.map((item) => item.toMap()).toList(),
    };
  }

  // Create from Firestore document
  factory TravelPlan.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    
    return TravelPlan(
      id: doc.id,
      name: data['name'] ?? '',
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
      location: data['location'] ?? '',
      userId: data['userId'] ?? '',
      sharedWith: List<String>.from(data['sharedWith'] ?? []),
      flightDetails: data['flightDetails'],
      accommodation: data['accommodation'],
      notes: data['notes'],
      checklist: data['checklist'] != null 
          ? (data['checklist'] as List).map((item) => ChecklistItem.fromMap(item)).toList() 
          : null,
      itineraries: data['itineraries'] != null 
          ? (data['itineraries'] as List).map((item) => Itinerary.fromMap(item)).toList() 
          : null,
    );
  }
}

class ChecklistItem {
  String title;
  bool isCompleted;

  ChecklistItem({
    required this.title,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'isCompleted': isCompleted,
    };
  }

  factory ChecklistItem.fromMap(Map<String, dynamic> map) {
    return ChecklistItem(
      title: map['title'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
    );
  }
}

class Itinerary {
  String id;
  DateTime date;
  List<Activity> activities;

  Itinerary({
    required this.id,
    required this.date,
    required this.activities,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': Timestamp.fromDate(date),
      'activities': activities.map((activity) => activity.toMap()).toList(),
    };
  }

  factory Itinerary.fromMap(Map<String, dynamic> map) {
    return Itinerary(
      id: map['id'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
      activities: (map['activities'] as List)
          .map((activity) => Activity.fromMap(activity))
          .toList(),
    );
  }
}

class Activity {
  String id;
  String title;
  String? location;
  TimeOfDay? startTime;
  TimeOfDay? endTime;
  String? notes;

  Activity({
    required this.id,
    required this.title,
    this.location,
    this.startTime,
    this.endTime,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'location': location,
      'startTime': startTime != null ? '${startTime!.hour}:${startTime!.minute}' : null,
      'endTime': endTime != null ? '${endTime!.hour}:${endTime!.minute}' : null,
      'notes': notes,
    };
  }

  factory Activity.fromMap(Map<String, dynamic> map) {
    TimeOfDay? _parseTimeOfDay(String? timeString) {
      if (timeString == null) return null;
      final parts = timeString.split(':');
      return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    }

    return Activity(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      location: map['location'],
      startTime: _parseTimeOfDay(map['startTime']),
      endTime: _parseTimeOfDay(map['endTime']),
      notes: map['notes'],
    );
  }
} 