import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../models/startup.dart';
import '../models/notification_item.dart';
import '../models/verification_request.dart';
import 'notification_repository.dart';
import '../services/firebase_providers.dart';

class StartupRepository {
  final FirebaseFirestore _db;
  StartupRepository(this._db);

  CollectionReference<Map<String, dynamic>> get _startups =>
      _db.collection(FirestorePaths.startups);
  CollectionReference<Map<String, dynamic>> get _verif =>
      _db.collection(FirestorePaths.verificationRequests);

  Future<Startup> create(Startup s) async {
    final id = s.id.isEmpty ? const Uuid().v4() : s.id;
    final created = Startup(
      id: id,
      founderId: s.founderId,
      name: s.name,
      description: s.description,
      industry: s.industry,
      logoUrl: s.logoUrl,
      bannerUrl: s.bannerUrl,
      website: s.website,
      location: s.location,
      mission: s.mission,
      vision: s.vision,
      team: s.team,
      socials: s.socials,
      status: StartupStatus.pending,
      createdAt: DateTime.now(),
    );
    await _startups.doc(id).set(created.toMap());
    return created;
  }

  Future<void> update(Startup s) =>
      _startups.doc(s.id).set(s.toMap(), SetOptions(merge: true));

  Stream<Startup?> watch(String id) => _startups
      .doc(id)
      .snapshots()
      .map((d) => d.exists ? Startup.fromMap(d.data()!) : null);

  Stream<List<Startup>> watchByFounder(String founderId) => _startups
      .where('founderId', isEqualTo: founderId)
      .snapshots()
      .map((s) => s.docs.map((d) => Startup.fromMap(d.data())).toList());

  Stream<List<Startup>> watchAllStartups() => _startups
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => Startup.fromMap(d.data())).toList());

  Stream<List<VerificationRequest>> watchPendingRequests() => _verif
      .where('status', isEqualTo: 'pending')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) =>
          s.docs.map((d) => VerificationRequest.fromMap(d.data())).toList());

  Future<VerificationRequest> submitVerification(VerificationRequest v) async {
    final id = v.id.isEmpty ? const Uuid().v4() : v.id;
    final req = VerificationRequest(
      id: id,
      founderId: v.founderId,
      startupId: v.startupId,
      startupName: v.startupName,
      aluEmail: v.aluEmail,
      businessDescription: v.businessDescription,
      evidenceUrls: v.evidenceUrls,
      status: VerificationStatus.pending,
      createdAt: DateTime.now(),
    );
    await _verif.doc(id).set(req.toMap());
    return req;
  }

  Future<void> reviewVerification({
    required String requestId,
    required String startupId,
    required bool approve,
    String? note,
  }) async {
    final startupDoc = await _startups.doc(startupId).get();
    final startup =
        startupDoc.exists ? Startup.fromMap(startupDoc.data()!) : null;
    final batch = _db.batch();
    batch.update(_verif.doc(requestId), {
      'status': approve ? 'approved' : 'rejected',
      'note': note,
      'reviewedAt': Timestamp.now(),
    });
    batch.update(_startups.doc(startupId), {
      'status': approve ? 'approved' : 'rejected',
      'rejectionReason': approve ? null : note,
      'approvedAt': approve ? Timestamp.now() : null,
    });
    await batch.commit();

    if (startup != null) {
      await NotificationRepository(_db).push(AppNotification(
        id: '',
        userId: startup.founderId,
        type: AppNotificationType.verification,
        title: approve ? 'Startup verified' : 'Verification reviewed',
        body: approve
            ? '${startup.name} is now approved. You can post internships.'
            : '${startup.name} verification was rejected${note == null ? '' : ': $note'}',
        data: {
          'startupId': startupId,
          'approved': approve,
          'requestId': requestId,
        },
        createdAt: DateTime.now(),
      ));
    }
  }

  Future<void> suspend(String startupId, String reason) => _startups
      .doc(startupId)
      .update({'status': 'suspended', 'rejectionReason': reason});

  Future<void> setStatus(
    String startupId,
    StartupStatus status, {
    String? reason,
  }) async {
    final startupDoc = await _startups.doc(startupId).get();
    final startup =
        startupDoc.exists ? Startup.fromMap(startupDoc.data()!) : null;
    await _startups.doc(startupId).update({
      'status': status.value,
      'rejectionReason':
          status == StartupStatus.rejected || status == StartupStatus.suspended
              ? reason
              : null,
      'approvedAt': status == StartupStatus.approved ? Timestamp.now() : null,
    });

    if (startup != null) {
      final body = switch (status) {
        StartupStatus.approved => '${startup.name} has been approved.',
        StartupStatus.rejected =>
          '${startup.name} was rejected${reason == null ? '' : ': $reason'}',
        StartupStatus.suspended =>
          '${startup.name} was suspended${reason == null ? '' : ': $reason'}',
        StartupStatus.pending => '${startup.name} was moved back to pending.',
      };

      await NotificationRepository(_db).push(AppNotification(
        id: '',
        userId: startup.founderId,
        type: AppNotificationType.verification,
        title: 'Startup status updated',
        body: body,
        data: {
          'startupId': startupId,
          'status': status.value,
        },
        createdAt: DateTime.now(),
      ));
    }
  }
}

final startupRepositoryProvider = Provider<StartupRepository>(
  (ref) => StartupRepository(ref.read(firestoreProvider)),
);
