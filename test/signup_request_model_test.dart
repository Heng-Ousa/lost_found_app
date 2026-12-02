import 'package:flutter_test/flutter_test.dart';
import 'package:l_f_app/features/auth/data/models/signup_request_model.dart';

void main() {
  test('includes a normalized optional phone in signup payload', () {
    final request = SignupRequestModel(
      name: '  Avery User ',
      email: ' Avery@Example.com ',
      password: 'secure-password',
      phone: ' +855 12 345 678 ',
    );

    expect(request.toJson(), {
      'name': 'Avery User',
      'email': 'avery@example.com',
      'password': 'secure-password',
      'phone': '+855 12 345 678',
    });
  });

  test('omits a blank optional phone from signup payload', () {
    final request = SignupRequestModel(
      name: 'Avery User',
      email: 'avery@example.com',
      password: 'secure-password',
      phone: '  ',
    );

    expect(request.toJson().containsKey('phone'), isFalse);
  });
}
