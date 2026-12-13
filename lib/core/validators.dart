/// Front-end validation rules for the auth screens.
///
/// Every method returns `null` when the value is valid, or a user-facing
/// error message otherwise — the exact contract `TextFormField.validator`
/// expects.
class Validators {
  Validators._();

  static final RegExp _email = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)*\.[a-zA-Z]{2,}$",
  );
  static final RegExp _phone = RegExp(r'^\+?[0-9]{10,15}$');
  static final RegExp _username = RegExp(r'^[a-zA-Z0-9._]+$');
  static final RegExp _fullName = RegExp(r"^[a-zA-ZÀ-ɏ' -]+$");

  static bool isEmail(String value) => _email.hasMatch(value.trim());

  static bool isPhone(String value) =>
      _phone.hasMatch(value.trim().replaceAll(RegExp(r'[\s-]'), ''));

  // ---------- Login ----------

  /// Login accepts a phone number, username or email.
  static String? loginIdentifier(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Enter your phone number, username or email.';
    if (v.contains('@') && !isEmail(v)) return 'Enter a valid email address.';
    if (v.length < 3) return 'This entry is too short.';
    return null;
  }

  static String? loginPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Enter your password.';
    if (v.length < 6) return 'Password must be at least 6 characters.';
    return null;
  }

  // ---------- Sign up ----------

  static String? emailOrPhone(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Enter a mobile number or email address.';
    if (RegExp(r'^[+0-9\s-]+$').hasMatch(v)) {
      return isPhone(v) ? null : 'Enter a valid mobile number (10–15 digits).';
    }
    return isEmail(v) ? null : 'Enter a valid email address.';
  }

  static String? fullName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Enter your full name.';
    if (v.length < 2) return 'Name must be at least 2 characters.';
    if (v.length > 50) return 'Name must be 50 characters or less.';
    if (!_fullName.hasMatch(v)) return 'Name can only contain letters and spaces.';
    return null;
  }

  static String? username(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Choose a username.';
    if (v.length < 3) return 'Username must be at least 3 characters.';
    if (v.length > 30) return 'Username must be 30 characters or less.';
    if (!_username.hasMatch(v)) {
      return 'Use only letters, numbers, periods and underscores.';
    }
    if (v.startsWith('.') || v.endsWith('.')) {
      return "Username can't start or end with a period.";
    }
    if (v.contains('..')) return "Username can't have consecutive periods.";
    if (RegExp(r'^[0-9._]+$').hasMatch(v)) {
      return 'Username must contain at least one letter.';
    }
    return null;
  }

  static String? newPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Create a password.';
    if (v.length < 8) return 'Password must be at least 8 characters.';
    if (!RegExp(r'[A-Z]').hasMatch(v)) return 'Add at least one uppercase letter.';
    if (!RegExp(r'[a-z]').hasMatch(v)) return 'Add at least one lowercase letter.';
    if (!RegExp(r'[0-9]').hasMatch(v)) return 'Add at least one number.';
    if (!RegExp(r'[^A-Za-z0-9]').hasMatch(v)) {
      return 'Add at least one special character (e.g. !@#\$).';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) return 'Confirm your password.';
    if (value != original) return "Passwords don't match.";
    return null;
  }

  /// Password strength score from 0 (empty) to 4 (strong).
  static int passwordStrength(String v) {
    if (v.isEmpty) return 0;
    var score = 0;
    if (v.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(v) && RegExp(r'[a-z]').hasMatch(v)) score++;
    if (RegExp(r'[0-9]').hasMatch(v)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(v)) score++;
    return score == 0 ? 1 : score;
  }
}
