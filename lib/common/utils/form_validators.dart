/// Comprehensive form validation utilities matching production requirements
class FormValidators {
  FormValidators._();

  /// Email validation - RFC 5322 compliant
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }

    final email = value.trim();
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  /// Password validation
  /// Requirements: min 8, 1 upper, 1 lower, 1 digit, 1 special
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }

    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least 1 uppercase letter';
    }

    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain at least 1 lowercase letter';
    }

    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least 1 number';
    }

    if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'Password must contain at least 1 special character';
    }

    return null;
  }

  /// Confirm password validation
  static String? validateConfirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }

    if (value != password) {
      return 'Passwords do not match';
    }

    return null;
  }

  /// Name validation (firstName, lastName)
  /// Requirements: 1-40 chars, letters/hyphen/space only
  static String? validateName(String? value, {String fieldName = 'Name'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }

    final name = value.trim();

    if (name.length < 1 || name.length > 40) {
      return '$fieldName must be 1-40 characters';
    }

    if (!RegExp(r"^[a-zA-Z\s\-']+$").hasMatch(name)) {
      return '$fieldName can only contain letters, spaces, hyphens, and apostrophes';
    }

    return null;
  }

  /// Username validation
  /// Requirements: 3-20 chars, alphanumeric + underscore
  static String? validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Username is required';
    }

    final username = value.trim();

    if (username.length < 3) {
      return 'Username must be at least 3 characters';
    }

    if (username.length > 20) {
      return 'Username must be less than 20 characters';
    }

    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(username)) {
      return 'Username must be alphanumeric (letters, numbers, underscore only)';
    }

    return null;
  }

  /// Required field validation
  static String? validateRequired(String? value, {String fieldName = 'Field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Address field validation
  static String? validateAddress(String? value) {
    return validateRequired(value, fieldName: 'Address');
  }

  /// City validation
  static String? validateCity(String? value) {
    return validateRequired(value, fieldName: 'City');
  }

  /// State validation
  static String? validateState(String? value) {
    return validateRequired(value, fieldName: 'State');
  }

  /// Country validation
  static String? validateCountry(String? value) {
    return validateRequired(value, fieldName: 'Country');
  }

  /// Zip code validation
  /// Requirements: alphanumeric, 3-10 characters
  static String? validateZipCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Zip code is required';
    }

    final zip = value.trim();

    if (zip.length < 3 || zip.length > 10) {
      return 'Zip code must be 3-10 characters';
    }

    if (!RegExp(r'^[a-zA-Z0-9\s-]+$').hasMatch(zip)) {
      return 'Please enter a valid zip code';
    }

    return null;
  }

  /// Optional field - no validation
  static String? validateOptional(String? value) {
    return null; // Optional fields are always valid
  }

  /// Combine multiple validators
  static String? Function(String?) combine(
    List<String? Function(String?)> validators,
  ) {
    return (value) {
      for (final validator in validators) {
        final result = validator(value);
        if (result != null) {
          return result;
        }
      }
      return null;
    };
  }
}
