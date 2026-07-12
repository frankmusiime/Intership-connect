import '../../../core/constants/app_constants.dart';

class Validators {
  static String? email(String? v) {
    if (v == null || v.isEmpty) return 'Email is required';
    final r = RegExp(r'^[\w.+-]+@[\w.-]+\.\w+$');
    if (!r.hasMatch(v)) return 'Enter a valid email';
    return null;
  }

  static String? aluEmail(String? v) {
    if (v == null || v.isEmpty) return 'Email is required';
    final r = RegExp(r'^[\w.+-]+@[\w.-]+\.\w+$');
    if (!r.hasMatch(v)) return 'Enter a valid email';
    
    // Validate ALU email domain
    if (!v.endsWith('@${AppConstants.aluEmailDomain}')) {
      return 'Must use your ${AppConstants.aluEmailDomain} email';
    }
    return null;
  }

  static String? password(String? v) {
    if (v == null || v.length < 8) return 'At least 8 characters';
    return null;
  }

  static String? required(String? v, [String label = 'This field']) {
    if (v == null || v.trim().isEmpty) return '$label is required';
    return null;
  }

  static String? url(String? v) {
    if (v == null || v.isEmpty) return null;
    final uri = Uri.tryParse(v);
    if (uri == null || !uri.hasAbsolutePath) return 'Invalid URL';
    return null;
  }
}
