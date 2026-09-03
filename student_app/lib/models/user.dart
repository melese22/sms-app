class LoginResponse {
  final String id;
  final String token;
  final String email;
  final String firstName;
  final String lastName;
  final String schoolId;
  final List<String> roles;

  LoginResponse({
    required this.id,
    required this.token,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.schoolId,
    required this.roles,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      id: json['id'] as String? ?? '',
      token: json['token'] as String? ?? '',
      email: json['email'] as String? ?? '',
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      schoolId: json['school_id'] as String? ?? '',
      roles: (json['roles'] as List?)?.map((e) => e as String).toList() ?? [],
    );
  }

  String get displayName => '$firstName $lastName';
}
