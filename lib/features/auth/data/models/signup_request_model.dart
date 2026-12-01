class SignupRequestModel {
  final String name;
  final String email;
  final String password;
  const SignupRequestModel(
      {required this.name, required this.email, required this.password});

  Map<String, dynamic> toJson() => {
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
      };
}
