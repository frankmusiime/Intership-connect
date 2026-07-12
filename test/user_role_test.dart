import 'package:flutter_test/flutter_test.dart';
import 'package:alu_internship_connect/models/user_role.dart';

void main() {
  test('UserRole round trip', () {
    for (final r in UserRole.values) {
      expect(UserRole.fromString(r.value), r);
    }
  });
  test('defaults to student', () {
    expect(UserRole.fromString('bogus'), UserRole.student);
  });
}
