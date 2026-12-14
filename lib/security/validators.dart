class EmailValidator {
  static final RegExp _emailPattern = RegExp(
    r"^(?=.{1,254}$)(?=.{1,64}@)[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+$",
  );

  static String sanitize(String? value) => (value ?? '').trim();

  static String normalize(String? value) => sanitize(value).toLowerCase();

  static String? validate(String? value) {
    final email = normalize(value);

    if (email.isEmpty) {
      return 'Email is required.';
    }

    if (email.contains(RegExp(r'\s'))) {
      return 'Email cannot contain spaces.';
    }

    if (!_emailPattern.hasMatch(email)) {
      return 'Enter a valid email address.';
    }

    return null;
  }
}

class PasswordValidator {
  static final RegExp _uppercasePattern = RegExp(r'[A-Z]');
  static final RegExp _lowercasePattern = RegExp(r'[a-z]');
  static final RegExp _numberPattern = RegExp(r'\d');
  static final RegExp _specialCharacterPattern = RegExp(
    r"[!@#%^&*()_+=\-\[\]{};:,.?/|<>~`]",
  );

  static String? validate(String? value) {
    final password = (value ?? '').trim();

    if (password.isEmpty) {
      return 'Password is required.';
    }

    if (password.length < 8) {
      return 'Password must contain at least 8 characters.';
    }

    if (!_uppercasePattern.hasMatch(password)) {
      return 'Password must contain an uppercase letter.';
    }

    if (!_lowercasePattern.hasMatch(password)) {
      return 'Password must contain a lowercase letter.';
    }

    if (!_numberPattern.hasMatch(password)) {
      return 'Password must contain a number.';
    }

    if (!_specialCharacterPattern.hasMatch(password)) {
      return 'Password must contain a special character.';
    }

    return null;
  }

  static String? validateConfirmation(String? value, {required String password}) {
    final confirmation = (value ?? '').trim();

    if (confirmation.isEmpty) {
      return 'Please confirm your password.';
    }

    if (confirmation != password) {
      return 'Passwords do not match.';
    }

    return null;
  }
}

class PhoneNumberValidator {
  static String normalize(String? value) {
    final cleaned = (value ?? '').replaceAll(RegExp(r'[^0-9+]'), '').trim();

    if (cleaned.isEmpty) {
      return '';
    }

    if (cleaned.startsWith('+91')) {
      return cleaned.substring(3);
    }

    if (cleaned.startsWith('91') && cleaned.length == 11) {
      return cleaned.substring(2);
    }

    return cleaned;
  }

  static String? validate(String? value) {
    final trimmedValue = (value ?? '').trim();

    if (trimmedValue.isEmpty) {
      return null;
    }

    final normalized = normalize(trimmedValue);
    final pattern = RegExp(r'^(?:\+91)?[6-9]\d{9}$');
    final fullValue = trimmedValue.startsWith('+')
        ? trimmedValue
        : '+91$normalized';

    if (!pattern.hasMatch(fullValue)) {
      return 'Enter a valid 10-digit Indian mobile number.';
    }

    return null;
  }
}

class RequiredTextValidator {
  static String? validate(
    String? value, {
    required String fieldName,
    int? maxLength,
  }) {
    final trimmed = (value ?? '').trim();

    if (trimmed.isEmpty) {
      return '$fieldName is required.';
    }

    if (maxLength != null && trimmed.length > maxLength) {
      return '$fieldName must be at most $maxLength characters.';
    }

    return null;
  }
}
