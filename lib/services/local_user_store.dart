import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// An account saved on this device.
class LocalUser {
  const LocalUser({
    required this.fullName,
    required this.username,
    required this.passwordHash,
    this.email,
    this.phone,
  });

  final String fullName;
  final String username;
  final String? email;
  final String? phone;

  /// SHA-256 of the password. The plain password is never stored.
  final String passwordHash;

  Map<String, dynamic> toJson() => {
    'fullName': fullName,
    'username': username,
    'email': email,
    'phone': phone,
    'passwordHash': passwordHash,
  };

  factory LocalUser.fromJson(Map<String, dynamic> j) => LocalUser(
    fullName: j['fullName'] as String,
    username: j['username'] as String,
    email: j['email'] as String?,
    phone: j['phone'] as String?,
    passwordHash: j['passwordHash'] as String,
  );

  /// Matches email, username or phone, ignoring letter case.
  bool matches(String identifier) {
    final id = identifier.trim().toLowerCase();
    return id == username.toLowerCase() ||
        id == email?.toLowerCase() ||
        id == phone;
  }
}

/// Accounts saved on the device with SharedPreferences.
///
/// On Android this is the file
/// `/data/data/app.com.myapp/shared_prefs/FlutterSharedPreferences.xml`,
/// under the key `flutter.local_users` (a JSON list).
///
/// Demo-grade only: a real app keeps accounts on a server and hashes
/// passwords there with a slow, salted algorithm (bcrypt/argon2).
class LocalUserStore {
  static const _key = 'local_users';

  /// Built-in account, added the first time the app runs.
  /// Password: Demo1234 (only its SHA-256 hash is stored here).
  static const _seed = LocalUser(
    fullName: 'Muhammad Salman',
    username: 'msalman',
    email: 'msalman@gmail.com',
    passwordHash:
        'b22f213ec710f0b0e86297d10279d69171f50f01a04edf40f472a563e7ad8576',
  );

  static String hashPassword(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  Future<List<LocalUser>> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) {
      debugPrint(
        '[STORE] First run — saving built-in account '
        '${_seed.email}',
      );
      await _save([_seed]);
      return [_seed];
    }
    return (jsonDecode(raw) as List)
        .map((e) => LocalUser.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _save(List<LocalUser> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(users.map((u) => u.toJson()).toList()),
    );
  }

  Future<LocalUser?> find(String identifier) async {
    for (final u in await _load()) {
      if (u.matches(identifier)) return u;
    }
    return null;
  }

  Future<void> add(LocalUser user) async {
    final users = await _load()
      ..add(user);
    await _save(users);
    debugPrint(
      '[STORE] 💾 Saved account @${user.username} '
      '(${users.length} accounts on device)',
    );
  }
}
