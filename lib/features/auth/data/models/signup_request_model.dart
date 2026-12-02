class SignupRequestModel {
  final String name;
  final String email;
  final String password;
  final String? phone;

  const SignupRequestModel({
    required this.name,
    required this.email,
    required this.password,
    this.phone,
  });

  Map<String, dynamic> toJson() {
    final normalizedPhone = phone?.trim();
    return {
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'password': password,
      if (normalizedPhone != null && normalizedPhone.isNotEmpty)
        'phone': normalizedPhone,
    };
  }
}
