import 'package:flutter_test/flutter_test.dart';
import 'package:alu_internship_connect/core/utils/firestore_ids.dart';

void main() {
  group('Firestore identifier helpers', () {
    test(
        'creates deterministic application ids from student and internship ids',
        () {
      expect(
        createApplicationId('student-123', 'internship-456'),
        'student-123__internship-456',
      );
    });

    test('creates deterministic bookmark ids from user and internship ids', () {
      expect(
        createBookmarkId('user-789', 'internship-456'),
        'user-789__internship-456',
      );
    });
  });
}
