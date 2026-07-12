import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'firebase_providers.dart';

class StorageService {
  final FirebaseStorage _storage;
  StorageService(this._storage);

  Future<String> uploadImage({
    required String path,
    required XFile image,
  }) async {
    final contentType = _contentTypeFor(image);
    final metadata = SettableMetadata(contentType: contentType);

    final TaskSnapshot snapshot;
    if (!kIsWeb && image.path.isNotEmpty) {
      snapshot = await _storage
          .ref(path)
          .putFile(File(image.path), metadata)
          .whenComplete(() {});
    } else {
      final data = await image.readAsBytes();
      if (data.isEmpty) {
        throw FirebaseException(
          plugin: 'firebase_storage',
          code: 'invalid-image',
          message: 'Selected image is empty.',
        );
      }
      snapshot = await _storage
          .ref(path)
          .putData(data, metadata)
          .whenComplete(() {});
    }

    if (snapshot.state != TaskState.success) {
      throw FirebaseException(
        plugin: 'firebase_storage',
        code: 'upload-failed',
        message: 'Upload did not complete successfully.',
      );
    }

    return snapshot.ref.getDownloadURL();
  }

  Future<String> uploadBytes({
    required String path,
    required Uint8List data,
    String contentType = 'image/jpeg',
  }) async {
    if (data.isEmpty) {
      throw FirebaseException(
        plugin: 'firebase_storage',
        code: 'invalid-image',
        message: 'Selected image is empty.',
      );
    }

    final snapshot = await _storage
        .ref(path)
        .putData(data, SettableMetadata(contentType: contentType))
        .whenComplete(() {});

    if (snapshot.state != TaskState.success) {
      throw FirebaseException(
        plugin: 'firebase_storage',
        code: 'upload-failed',
        message: 'Upload did not complete successfully.',
      );
    }

    return snapshot.ref.getDownloadURL();
  }

  String _contentTypeFor(XFile image) {
    final mimeType = image.mimeType;
    if (mimeType != null && mimeType.startsWith('image/')) {
      return mimeType;
    }

    final lowerPath = image.path.toLowerCase();
    if (lowerPath.endsWith('.png')) return 'image/png';
    if (lowerPath.endsWith('.webp')) return 'image/webp';
    if (lowerPath.endsWith('.gif')) return 'image/gif';
    return 'image/jpeg';
  }

  Future<void> deleteFile(String url) async {
    try {
      await _storage.refFromURL(url).delete();
    } catch (_) {}
  }
}

final storageServiceProvider = Provider<StorageService>(
  (ref) => StorageService(ref.read(storageProvider)),
);
