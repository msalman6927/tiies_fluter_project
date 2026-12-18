import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/services/api_client.dart';
import 'package:myapp/services/auth_service.dart';
import 'package:myapp/services/local_user_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records requests instead of hitting the network.
class FakeApiClient extends ApiClient {
  final paths = <String>[];

  @override
  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    paths.add(path);
    if (path == '/auth/login') {
      throw ApiException('Invalid credentials', statusCode: 400);
    }
    if (path == '/users/add') return {'id': 209};
    return {'status': 200, 'message': 'OK'};
  }
}

void main() {
  late FakeApiClient api;
  late AuthService auth;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    api = FakeApiClient();
    auth = AuthService(client: api, store: LocalUserStore());
  });

  test('built-in account logs in by email with the right name', () async {
    final user = await auth.login(
      username: 'msalman@gmail.com',
      password: 'Demo1234',
    );
    expect(user.displayName, 'Muhammad Salman');
    expect(api.paths, ['/http/200']); // request was sent to the test server
  });

  test('email is case-insensitive and username works too', () async {
    expect(
      (await auth.login(
        username: 'MSalman@Gmail.com',
        password: 'Demo1234',
      )).displayName,
      'Muhammad Salman',
    );
    expect(
      (await auth.login(username: 'msalman', password: 'Demo1234')).displayName,
      'Muhammad Salman',
    );
  });

  test('wrong password is rejected without calling the server', () async {
    expect(
      () => auth.login(username: 'msalman@gmail.com', password: 'wrong123@'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Incorrect password. Please try again.',
        ),
      ),
    );
    expect(api.paths, isEmpty);
  });

  test('password is stored only as a hash', () async {
    await auth.login(username: 'msalman', password: 'Demo1234');
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('local_users')!;
    expect(saved, contains('msalman@gmail.com'));
    expect(saved, isNot(contains('Demo1234')));
  });

  test('signed-up account is saved and can log in', () async {
    await auth.signup(
      email: 'ali@test.com',
      fullName: 'Ali Khan',
      username: 'alikhan',
      password: 'Secret1!',
    );
    final user = await auth.login(
      username: 'ali@test.com',
      password: 'Secret1!',
    );
    expect(user.displayName, 'Ali Khan');
  });

  test('duplicate email is rejected on signup', () async {
    expect(
      () => auth.signup(
        email: 'test@gmail.com',
        fullName: 'Someone',
        username: 'someone',
        password: 'Secret1!',
      ),
      throwsA(isA<ApiException>()),
    );
  });
}
