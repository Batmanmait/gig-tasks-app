class Validators {
  Validators._();

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter your email';
    if (!_email.hasMatch(v)) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Enter your password';
    if (value.length < 6) return 'Use at least 6 characters';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Confirm your password';
    if (value != original) return 'Passwords do not match';
    return null;
  }

  static String? requiredText(String? value, {required String label, int max = 100}) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter a $label';
    if (v.length > max) return 'Keep the $label under $max characters';
    return null;
  }

  static String? maxLength(String? value, {required String label, required int max}) {
    if ((value ?? '').trim().length > max) {
      return 'Keep the $label under $max characters';
    }
    return null;
  }
}
