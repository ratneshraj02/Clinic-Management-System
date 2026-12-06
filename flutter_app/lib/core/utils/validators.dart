// Simple form validators.
class Validators {
  Validators._();

  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$field is required';
    }
    return null;
  }

  static String? email(String? value) {
    final requiredErr = required(value, field: 'Email');
    if (requiredErr != null) return requiredErr;
    final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegExp.hasMatch(value!.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? password(String? value, {int min = 6}) {
    final requiredErr = required(value, field: 'Password');
    if (requiredErr != null) return requiredErr;
    if (value!.trim().length < min) {
      return 'Password must be at least $min characters';
    }
    return null;
  }

  static String? phone(String? value) {
    final requiredErr = required(value, field: 'Phone');
    if (requiredErr != null) return requiredErr;
    final phoneRegExp = RegExp(r'^\+?[\d\s\-\(\)]{7,}$');
    if (!phoneRegExp.hasMatch(value!.trim())) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  static String? positiveNumber(String? value, {String field = 'Amount'}) {
    final requiredErr = required(value, field: field);
    if (requiredErr != null) return requiredErr;
    final n = double.tryParse(value!.trim());
    if (n == null || n < 0) {
      return 'Enter a valid $field';
    }
    return null;
  }
}
