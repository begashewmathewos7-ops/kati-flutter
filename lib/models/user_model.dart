class UserModel {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final String role;
  final bool isVerified;
  final String? profileImage;
  final String? country;
  final String currency;

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    required this.role,
    required this.isVerified,
    this.profileImage,
    this.country,
    required this.currency,
  });

  String get fullName => '$firstName $lastName';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      role: json['role'] ?? 'freelancer',
      isVerified: json['isVerified'] ?? false,
      profileImage: json['profileImage'],
      country: json['country'],
      currency: json['currency'] ?? 'ETB',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'role': role,
      'isVerified': isVerified,
      'profileImage': profileImage,
      'country': country,
      'currency': currency,
    };
  }
}
