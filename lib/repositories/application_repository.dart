import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/firestore_ids.dart';
import '../models/application.dart';
import '../models/notification_item.dart';
import 'notification_repository.dart';
import 'internship_repository.dart';
import '../services/firebase_providers.dart';

class ApplicationRepository {
  final FirebaseFirestore _db;
  final InternshipRepository _internshipRepo;
  ApplicationRepository(this._db, this._internshipRepo);
  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestorePaths.applications);

  Future<Application> apply(Application a) async {
    final id =
        a.id.isEmpty ? createApplicationId(a.studentId, a.internshipId) : a.id;
    final created = Application(
      id: id,
      internshipId: a.internshipId,
      internshipTitle: a.internshipTitle,
      startupId: a.startupId,
      founderId: a.founderId,
      studentId: a.studentId,
      studentName: a.studentName,
      studentPhotoUrl: a.studentPhotoUrl,
      cvUrl: a.cvUrl,
      coverLetter: a.coverLetter,
      portfolioUrl: a.portfolioUrl,
      status: ApplicationStatus.applied,
      createdAt: DateTime.now(),
    );
    final docRef = _col.doc(id);
    await docRef.set(created.toMap());

    // Increment application count on the internship
    await _internshipRepo.incrementApplicationCount(a.internshipId);

    await NotificationRepository(_db).push(AppNotification(
      id: '',
      userId: a.founderId,
      type: AppNotificationType.application,
      title: 'New application received',
      body: '${a.studentName} applied to ${a.internshipTitle}',
      data: {
        'applicationId': id,
        'internshipId': a.internshipId,
        'studentId': a.studentId,
      },
      createdAt: DateTime.now(),
    ));
    return created;
  }

  List<Application> _sortedByCreatedAtDesc(List<Application> apps) {
    apps.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return apps;
  }

  Future<void> updateStatus(String id, ApplicationStatus status) async {
    final doc = await _col.doc(id).get();
    if (!doc.exists) return;
    final current = Application.fromMap(doc.data()!);
    await _col
        .doc(id)
        .update({'status': status.value, 'updatedAt': Timestamp.now()});

    final message = switch (status) {
      ApplicationStatus.reviewed =>
        'Your application for ${current.internshipTitle} has been reviewed.',
      ApplicationStatus.interview =>
        'You have been shortlisted for ${current.internshipTitle}.',
      ApplicationStatus.accepted =>
        'You have been accepted for ${current.internshipTitle}.',
      ApplicationStatus.rejected =>
        'Your application for ${current.internshipTitle} was not selected.',
      _ => 'Your application status changed for ${current.internshipTitle}.',
    };

    await NotificationRepository(_db).push(AppNotification(
      id: '',
      userId: current.studentId,
      type: AppNotificationType.application,
      title: 'Application update',
      body: message,
      data: {
        'applicationId': id,
        'internshipId': current.internshipId,
        'status': status.value,
      },
      createdAt: DateTime.now(),
    ));
  }

  Stream<List<Application>> watchByStudent(String studentId) => _col
      .where('studentId', isEqualTo: studentId)
      .snapshots()
      .map((s) => _sortedByCreatedAtDesc(
            s.docs.map((d) => Application.fromMap(d.data())).toList(),
          ));

  Stream<List<Application>> watchByInternship(String internshipId) => _col
      .where('internshipId', isEqualTo: internshipId)
      .snapshots()
      .map((s) => _sortedByCreatedAtDesc(
            s.docs.map((d) => Application.fromMap(d.data())).toList(),
          ));

  Stream<List<Application>> watchByFounder(String founderId) => _col
      .where('founderId', isEqualTo: founderId)
      .snapshots()
      .map((s) => _sortedByCreatedAtDesc(
            s.docs.map((d) => Application.fromMap(d.data())).toList(),
          ));

  Future<Application?> getByStudentAndInternship(
      String studentId, String internshipId) async {
    final id = createApplicationId(studentId, internshipId);
    final doc = await _col.doc(id).get();
    return doc.exists ? Application.fromMap(doc.data()!) : null;
  }

  Future<bool> hasApplied(String studentId, String internshipId) async {
    final s = await _col
        .where('studentId', isEqualTo: studentId)
        .where('internshipId', isEqualTo: internshipId)
        .limit(1)
        .get();
    return s.docs.isNotEmpty;
  }
}

final applicationRepositoryProvider = Provider<ApplicationRepository>(
  (ref) => ApplicationRepository(
    ref.read(firestoreProvider),
    ref.read(internshipRepositoryProvider),
  ),
);
