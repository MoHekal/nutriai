import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Stores meal photo bytes in memory, keyed by meal ID.
/// On mobile, this could be extended to write to disk.
/// On web, dart:io is unavailable, so we keep bytes in memory.
class LocalPhotoStorage {
  final Map<String, Uint8List> _photos = {};

  /// Save photo bytes for a meal and return the meal ID as the key.
  Future<String> saveMealPhoto(String mealId, Uint8List bytes) async {
    _photos[mealId] = bytes;
    return mealId;
  }

  /// Retrieve photo bytes by meal ID.
  Uint8List? getPhoto(String mealId) => _photos[mealId];

  /// Delete a stored photo.
  Future<void> deleteMealPhoto(String mealId) async {
    _photos.remove(mealId);
  }

  /// Check if a photo exists.
  bool hasPhoto(String mealId) => _photos.containsKey(mealId);
}

final localPhotoStorageProvider = Provider<LocalPhotoStorage>((ref) {
  return LocalPhotoStorage();
});
