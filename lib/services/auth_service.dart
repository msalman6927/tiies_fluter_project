import 'package:flutter/foundation.dart';

import 'api_client.dart';
import 'local_user_store.dart';

/// Logged-in or newly created user.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.username,
    required this.fullName,
    this.email,
    this.token,
  });

  final int id;
  final String username;
  final String fullName;
  final String? email;
  final String? token;

  /// Name for greetings: full name if known, otherwise the username.
  String get displayName => fullName.isEmpty ? username : fullName;
}

/// Login / signup.
///
/// Login:
///  1. Accounts saved on this device (e.g. msalman@gmail.com) are checked
///     first, then confirmed with a request to the test server.
///  2. Anything else goes to DummyJSON `POST /auth/login`
///     (its test users, e.g. `emilys` / `emilyspass`).
///
/// Signup: `POST /users/add` on DummyJSON, then the account is saved on the
/// device so it can log in afterwards.
class AuthService {
  AuthService({ApiClient? client, LocalUserStore? store})
    : _client = client ?? ApiClient(),
      _store = store ?? LocalUserStore();

  final ApiClient _client;
  final LocalUserStore _store;

  Future<AuthUser> login({
    required String username,
    required String password,
  }) async {
    final local = await _store.find(username);
    if (local != null) return _loginLocal(local, password);

    debugPrint('[AUTH] "$username" not saved on device → asking DummyJSON');
    final json = await _client.post('/auth/login', {
      'username': username,
      'password': password,
      'expiresInMins': 30,
    });

    final user = AuthUser(
      id: json['id'] as int,
      username: json['username'] as String,
      fullName: '${json['firstName'] ?? ''} ${json['lastName'] ?? ''}'.trim(),
      email: json['email'] as String?,
      token: json['accessToken'] as String?,
    );
    debugPrint(
      '[AUTH] ✅ Login successful → id=${user.id}, '
      'username=${user.username}, name=${user.fullName}',
    );
    return user;
  }

  Future<AuthUser> _loginLocal(LocalUser local, String password) async {
    debugPrint('[AUTH] Found saved account @${local.username} on device');
    if (LocalUserStore.hashPassword(password) != local.passwordHash) {
      debugPrint('[AUTH] ❌ Password hash does not match');
      throw ApiException('Incorrect password. Please try again.');
    }

    // Password is right: confirm the login with the test server.
    await _client.post('/http/200', {
      'event': 'login',
      'username': local.username,
      'email': local.email,
    });

    final user = AuthUser(
      id: 0,
      username: local.username,
      fullName: local.fullName,
      email: local.email,
    );
    debugPrint(
      '[AUTH] ✅ Login successful → username=${user.username}, '
      'name=${user.fullName}',
    );
    return user;
  }

  /// Emails treated as already registered (simulated duplicate check).
  static const existingEmails = ['test@gmail.com', 'msalman@gmail.com'];

  /// True for a hardcoded email or one already saved on this device.
  Future<bool> isEmailAlreadyRegistered(String email) async {
    final value = email.trim().toLowerCase();
    return existingEmails.contains(value) || await _store.find(value) != null;
  }

  Future<AuthUser> signup({
    required String email,
    required String fullName,
    required String username,
    required String password,
  }) async {
    if (await isEmailAlreadyRegistered(email)) {
      throw ApiException('User already exists');
    }
    if (await _store.find(username) != null) {
      throw ApiException('This username is already taken.');
    }

    // The password is deliberately not sent to the public test server.
    final parts = fullName.trim().split(RegExp(r'\s+'));
    // Best effort: registration is simulated, so an unreachable test
    // server must not block it.
    var id = 0;
    try {
      final json = await _client.post('/users/add', {
        'firstName': parts.first,
        'lastName': parts.skip(1).join(' '),
        'username': username,
        'email': email,
      });
      id = json['id'] as int;
    } on ApiException catch (e) {
      debugPrint('[AUTH] ⚠️ Test server unreachable: ${e.message}');
    }

    await _store.add(
      LocalUser(
        fullName: fullName.trim(),
        username: username,
        email: email.toLowerCase(),
        passwordHash: LocalUserStore.hashPassword(password),
      ),
    );

    final user = AuthUser(
      id: id,
      username: username,
      fullName: fullName.trim(),
      email: email,
    );
    debugPrint(
      '[AUTH] ✅ Signup successful → id=${user.id}, '
      'username=${user.username}',
    );
    return user;
  }
}
