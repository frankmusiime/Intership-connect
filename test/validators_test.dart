import 'package:flutter_test/flutter_test.dart';
import 'package:alu_internship_connect/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('returns null for valid email', () {
      expect(Validators.email('foo@alustudent.com'), isNull);
    });
    test('returns error for empty', () {
      expect(Validators.email(''), isNotNull);
    });
    test('returns error for invalid', () {
      expect(Validators.email('not-an-email'), isNotNull);
    });
  });

  group('Validators.password', () {
    test('rejects short passwords', () {
      expect(Validators.password('abc'), isNotNull);
    });
    test('accepts long passwords', () {
      expect(Validators.password('abcdefgh'), isNull);
    });
  });
}
