import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/core/validators.dart';

void main() {
  group('emailOrPhone', () {
    test('accepts valid email and phone', () {
      expect(Validators.emailOrPhone('jane@mail.com'), isNull);
      expect(Validators.emailOrPhone('+923001234567'), isNull);
    });
    test('rejects bad input', () {
      expect(Validators.emailOrPhone(''), isNotNull);
      expect(Validators.emailOrPhone('jane@mail'), isNotNull);
      expect(Validators.emailOrPhone('12345'), isNotNull);
    });
  });

  group('username', () {
    test('valid', () => expect(Validators.username('jane_doe.99'), isNull));
    test('invalid', () {
      expect(Validators.username('ab'), isNotNull);
      expect(Validators.username('.jane'), isNotNull);
      expect(Validators.username('ja..ne'), isNotNull);
      expect(Validators.username('jane doe'), isNotNull);
      expect(Validators.username('1234'), isNotNull);
    });
  });

  group('passwords', () {
    test('newPassword rules', () {
      expect(Validators.newPassword('Abcdef1!'), isNull);
      expect(Validators.newPassword('abcdef1!'), isNotNull);
      expect(Validators.newPassword('Abcdefg!'), isNotNull);
      expect(Validators.newPassword('Abc1!'), isNotNull);
    });
    test('confirm must match', () {
      expect(Validators.confirmPassword('Abcdef1!', 'Abcdef1!'), isNull);
      expect(Validators.confirmPassword('Abcdef1?', 'Abcdef1!'), isNotNull);
    });
    test('strength', () {
      expect(Validators.passwordStrength(''), 0);
      expect(Validators.passwordStrength('Abcdef1!'), 4);
    });
  });

  test('fullName', () {
    expect(Validators.fullName('Jane Doe'), isNull);
    expect(Validators.fullName('J4ne'), isNotNull);
  });
}
