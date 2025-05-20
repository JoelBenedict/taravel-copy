class TaravelUser {
  String? id;
  String? firstName;
  String? lastName;
  String? email;
  String? userName;
  String? phoneNumber;
  List<String> interests = [];
  List<String> travelStyles = [];
  List<String> friends = [];
  List<String> sentFriendRequests = [];
  List<String> receivedFriendRequests = [];
  int notificationGap;
  String? profileImageBase64;
  bool isPublic;

  TaravelUser({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.userName,
    required this.phoneNumber,
    this.interests = const [],
    this.travelStyles = const [],
    this.friends = const [],
    this.sentFriendRequests = const [],
    this.receivedFriendRequests = const [],
    this.notificationGap = 3,
    this.profileImageBase64,
    this.isPublic = true,
  });

  factory TaravelUser.fromJson(Map<String, dynamic> json) {
    return TaravelUser(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      email: json['email'],
      userName: json['userName'],
      phoneNumber: json['phoneNumber'],
      interests: List<String>.from(json['interests'] ?? []),
      travelStyles: List<String>.from(json['travelStyles'] ?? []),
      sentFriendRequests: List<String>.from(json['sentFriendRequests'] ?? []),
      receivedFriendRequests:
          List<String>.from(json['receivedFriendRequests'] ?? []),
      friends: List<String>.from(json['friends'] ?? []),
      notificationGap: json['notificationGap'] ?? 3,
      profileImageBase64: json['profileImageBase64'],
      isPublic: json['isPublic'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'userName': userName,
      'phoneNumber': phoneNumber,
      'interests': interests,
      'travelStyles': travelStyles,
      'friends': friends,
      'sentFriendRequests': sentFriendRequests,
      'receivedFriendRequests': receivedFriendRequests,
      'notificationGap': notificationGap,
      'profileImageBase64': profileImageBase64,
      'isPublic': isPublic,
    };
  }
}
