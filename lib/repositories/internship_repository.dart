import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';
import '../models/internship.dart';
import '../services/firebase_providers.dart';

class InternshipFilter {
  final String? search;
  final String? category;
  final WorkMode? workMode;
  final bool? paidOnly;
  final List<String> skills;
  const InternshipFilter(
      {this.search,
      this.category,
      this.workMode,
      this.paidOnly,
      this.skills = const []});
}

class InternshipRepository {
  final FirebaseFirestore _db;
  InternshipRepository(this._db);
  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestorePaths.internships);

  Future<Internship> create(Internship draft) async {
    final id = draft.id.isEmpty ? const Uuid().v4() : draft.id;
    final fresh = Internship(
      id: id,
      startupId: draft.startupId,
      startupName: draft.startupName,
      startupLogoUrl: draft.startupLogoUrl,
      founderId: draft.founderId,
      title: draft.title,
      description: draft.description,
      responsibilities: draft.responsibilities,
      requirements: draft.requirements,
      requiredSkills: draft.requiredSkills,
      category: draft.category,
      location: draft.location,
      workMode: draft.workMode,
      isPaid: draft.isPaid,
      compensation: draft.compensation,
      duration: draft.duration,
      deadline: draft.deadline,
      status: draft.status,
      applicationCount: 0,
      createdAt: DateTime.now(),
    );
    await _col.doc(id).set(fresh.toMap());
    return fresh;
  }

  Future<void> update(Internship i) =>
      _col.doc(i.id).update({...i.toMap(), 'updatedAt': Timestamp.now()});

  Future<void> delete(String id) => _col.doc(id).delete();

  Future<void> setStatus(String id, InternshipStatus status) =>
      _col.doc(id).update({
        'status': status.value,
        'updatedAt': Timestamp.now(),
      });

  Future<void> incrementApplicationCount(String internshipId) async {
    await _col.doc(internshipId).update({
      'applicationCount': FieldValue.increment(1),
      'updatedAt': Timestamp.now(),
    });
  }

  Stream<List<Internship>> watchActive({int limit = 20}) => _col
      .where('status', isEqualTo: 'active')
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots()
      .map((s) => s.docs.map((d) => Internship.fromMap(d.data())).toList());

  Stream<List<Internship>> watchByFounder(String founderId) => _col
      .where('founderId', isEqualTo: founderId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => Internship.fromMap(d.data())).toList());

  Future<Internship?> get(String id) async {
    final s = await _col.doc(id).get();
    return s.exists ? Internship.fromMap(s.data()!) : null;
  }

  /// Simple client-side search/filter. For scale, replace with Algolia/Typesense.
  Future<List<Internship>> search(InternshipFilter f) async {
    Query<Map<String, dynamic>> q = _col.where('status', isEqualTo: 'active');
    if (f.category != null) q = q.where('category', isEqualTo: f.category);
    if (f.workMode != null) {
      q = q.where('workMode', isEqualTo: f.workMode!.value);
    }
    if (f.paidOnly == true) q = q.where('isPaid', isEqualTo: true);
    final snap =
        await q.orderBy('createdAt', descending: true).limit(100).get();
    var list = snap.docs.map((d) => Internship.fromMap(d.data())).toList();
    if (f.search != null && f.search!.trim().isNotEmpty) {
      final s = f.search!.toLowerCase();
      list = list
          .where((i) =>
              i.title.toLowerCase().contains(s) ||
              i.startupName.toLowerCase().contains(s) ||
              i.requiredSkills.any((sk) => sk.contains(s)))
          .toList();
    }
    if (f.skills.isNotEmpty) {
      final wanted = f.skills.map((e) => e.toLowerCase()).toSet();
      list = list
          .where(
              (i) => i.requiredSkills.toSet().intersection(wanted).isNotEmpty)
          .toList();
    }
    return list;
  }

  Future<List<Internship>> recommendedFor(List<String> skills,
      {int limit = 10}) async {
    try {
      if (skills.isEmpty) {
        final s = await _col
            .where('status', isEqualTo: 'active')
            .orderBy('createdAt', descending: true)
            .limit(limit)
            .get();
        return s.docs.map((d) => Internship.fromMap(d.data())).toList();
      }
      final lower = skills.map((e) => e.toLowerCase()).take(10).toList();
      final s = await _col
          .where('status', isEqualTo: 'active')
          .where('requiredSkills', arrayContainsAny: lower)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();
      return s.docs.map((d) => Internship.fromMap(d.data())).toList();
    } catch (_) {
      final snap =
          await _col.where('status', isEqualTo: 'active').limit(100).get();
      final lower = skills.map((e) => e.toLowerCase()).toSet();
      final list = snap.docs.map((d) => Internship.fromMap(d.data())).toList();
      final filtered = lower.isEmpty
          ? list
          : list
              .where((i) => i.requiredSkills
                  .map((e) => e.toLowerCase())
                  .toSet()
                  .intersection(lower)
                  .isNotEmpty)
              .toList();
      filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return filtered.take(limit).toList();
    }
  }
}

final internshipRepositoryProvider = Provider<InternshipRepository>(
  (ref) => InternshipRepository(ref.read(firestoreProvider)),
);
