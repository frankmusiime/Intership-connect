import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alu_internship_connect/models/internship.dart';

void main() {
  test('Internship toMap/fromMap round-trip preserves core fields', () {
    final now = DateTime.now();
    final i = Internship(
      id: 'i1', startupId: 's1', startupName: 'Acme',
      founderId: 'f1', title: 'Engineer Intern', description: 'Build things.',
      category: 'Engineering', workMode: WorkMode.remote, isPaid: true,
      duration: '3 months', deadline: now.add(const Duration(days: 30)),
      requiredSkills: const ['flutter', 'firebase'], createdAt: now,
    );
    final map = i.toMap();
    // emulate Firestore Timestamp behavior on read
    map['createdAt'] = Timestamp.fromDate(now);
    map['deadline'] = Timestamp.fromDate(i.deadline);
    final r = Internship.fromMap(map);
    expect(r.title, i.title);
    expect(r.workMode, WorkMode.remote);
    expect(r.requiredSkills, contains('flutter'));
  });
}
