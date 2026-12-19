abstract final class Validators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _pkPhoneRegex = RegExp(r'^(\+92|0)3[0-9]{9}$');

  static String? requiredField(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required.';
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email address is required.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? password(String? value, {int minLength = 8}) {
    final v = value ?? '';
    if (v.isEmpty) {
      return 'Password is required.';
    }
    if (v.length < minLength) {
      return 'Password must be at least $minLength characters.';
    }
    return null;
  }

  static String? pakistanPhone(String? value, {String label = 'Phone number'}) {
    final cleaned = (value ?? '').replaceAll(RegExp(r'[\s\-()]'), '');
    if (cleaned.isEmpty) {
      return '$label is required.';
    }
    if (!_pkPhoneRegex.hasMatch(cleaned)) {
      return 'Enter a valid Pakistan mobile number (e.g. 03001234567 or +923001234567).';
    }
    return null;
  }
}
