class TaravelUser {
  String? id;
  String? firstName;
  String? lastName;
  String? email;
  String? userName;
  String? phoneNumber;
  List<Map<String, dynamic>> interests = [];
  List<Map<String, dynamic>> travelStyles = [];
  List<String> friends = [];
  int notificationGap;
  String? profileImageUrl;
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
    this.notificationGap = 3,
    this.profileImageUrl,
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
      interests: json['interests'],
      travelStyles: json['travelStyles'],
      friends: json['friends'],
      notificationGap: json['notificationGap'],
      profileImageUrl: json['profileImageUrl'],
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
      'notificationGap': notificationGap,
      'profileImageUrl': profileImageUrl,
      'isPublic': isPublic,
    };
  }
}
