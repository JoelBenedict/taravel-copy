class TaravelUser {
  String? id;
  String? firstName;
  String? lastName;
  String? email;
  String? userName;
  // List<Map<String, dynamic>> interests = [];
  // List<Map<String, dynamic>> travelStyles = [];

  TaravelUser({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.userName,
    // this.interests,
    // this.travelStyles,
  });

  factory TaravelUser.fromJson(Map<String, dynamic> json) {
    return TaravelUser(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      email: json['email'],
      userName: json['userName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'userName': userName,
    };
  }
}
