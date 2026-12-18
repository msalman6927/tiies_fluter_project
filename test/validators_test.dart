import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/core/validators.dart';

void main() {
  group('email', () {
    test('accepts a valid email', () {
      expect(Validators.email('user@example.com'), isNull);
    });
    test('rejects bad input', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('jane@mail'), isNotNull);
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
    test('newPassword needs 8 characters', () {
      expect(Validators.newPassword('abcdefgh'), isNull);
      expect(Validators.newPassword('abc123'), isNotNull);
      expect(Validators.newPassword(''), isNotNull);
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
