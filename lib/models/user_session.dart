class UserSession {
  const UserSession({
    required this.token,
    required this.userId,
    required this.businessName,
    required this.email,
  });

  final String token;
  final String userId;
  final String businessName;
  final String email;

  Map<String, dynamic> toJson() => {
        'token': token,
        'userId': userId,
        'businessName': businessName,
        'email': email,
      };

  factory UserSession.fromJson(Map<String, dynamic> json) {
    return UserSession(
      token: json['token'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      businessName: json['businessName'] as String? ?? '',
      email: json['email'] as String? ?? '',
    );
  }
}
