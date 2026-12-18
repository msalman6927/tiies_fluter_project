import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/services/api_client.dart';
import 'package:myapp/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OfflineApiClient extends ApiClient {
  @override
  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body,
  ) async => throw ApiException('No internet connection.');
}

void main() {
  test('signup still succeeds when the test server is unreachable', () async {
    SharedPreferences.setMockInitialValues({});
    final auth = AuthService(client: OfflineApiClient());
    final user = await auth.signup(
      email: 'ali@example.com',
      fullName: 'Ali Khan',
      username: 'alikhan',
      password: 'Demo1234',
    );
    expect(user.displayName, 'Ali Khan');
    expect(await auth.isEmailAlreadyRegistered('ali@example.com'), isTrue);
  });
}
