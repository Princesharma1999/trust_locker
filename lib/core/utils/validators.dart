class Validators {
  static final _emailRegex = RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+$");

  static String? required(String? value, {String fieldName = 'This field'}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '$fieldName is required';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';
    if (!_emailRegex.hasMatch(v)) return 'Enter a valid email';
    return null;
  }

  static String? password(String? value, {int minLength = 6}) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password is required';
    if (v.length < minLength) return 'Password must be at least $minLength characters';
    return null;
  }

  static String? phone(String? value, {int minDigits = 10}) {
    final v = (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (v.isEmpty) return 'Phone number is required';
    if (v.length < minDigits) return 'Enter a valid phone number';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final v = value ?? '';
    if (v.isEmpty) return 'Confirm password is required';
    if (v != password) return "Passwords don't match";
    return null;
  }
}
