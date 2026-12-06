// Staff user (Admin / Doctor / Reception).
class UserModel {
  final int id;
  final String fullName;
  final String email;
  final String role;
  final String? specialization;
  final double? fee;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.specialization,
    this.fee,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num).toInt(),
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? '',
      specialization: json['specialization'] as String?,
      fee: (json['fee'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'role': role,
      'specialization': specialization,
      'fee': fee,
    };
  }

  bool get isAdmin => role == 'Admin';
  bool get isDoctor => role == 'Doctor';
  bool get isReception => role == 'Reception';
}

class LoginRequest {
  final String email;
  final String password;

  LoginRequest({required this.email, required this.password});

  Map<String, dynamic> toJson() => {'email': email, 'password': password};
}

class LoginResponse {
  final String token;
  final UserModel user;

  LoginResponse({required this.token, required this.user});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    return LoginResponse(
      token: data['token'] as String? ?? '',
      user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
    );
  }
}
