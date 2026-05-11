import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_client.dart';

/// Remote data source for file uploads / downloads via Supabase Storage.
///
/// Operates on the `meal-photos` and `avatars` buckets.
class StorageRemoteSource {
  final SupabaseClient _client;

  StorageRemoteSource({SupabaseClient? client})
      : _client = client ?? supabaseClient;

  // ---------------------------------------------------------------------------
  // Meal photos
  // ---------------------------------------------------------------------------

  /// Uploads a meal photo and returns the public URL.
  ///
  /// The file is stored at `meal-photos/<userId>/<mealId>.<ext>`.
  Future<String> uploadMealPhoto({
    required String userId,
    required String mealId,
    required Uint8List fileBytes,
    String extension = 'jpg',
  }) async {
    final path = '$userId/$mealId.$extension';

    await _client.storage.from('meal-photos').uploadBinary(
          path,
          fileBytes,
          fileOptions: const FileOptions(upsert: true),
        );

    final publicUrl =
        _client.storage.from('meal-photos').getPublicUrl(path);
    return publicUrl;
  }

  /// Deletes a meal photo from storage.
  Future<void> deleteMealPhoto({
    required String userId,
    required String mealId,
    String extension = 'jpg',
  }) async {
    final path = '$userId/$mealId.$extension';
    await _client.storage.from('meal-photos').remove([path]);
  }

  /// Downloads meal photo bytes.
  Future<Uint8List> downloadMealPhoto({
    required String userId,
    required String mealId,
    String extension = 'jpg',
  }) async {
    final path = '$userId/$mealId.$extension';
    return await _client.storage.from('meal-photos').download(path);
  }

  // ---------------------------------------------------------------------------
  // Avatars
  // ---------------------------------------------------------------------------

  /// Uploads an avatar image and returns the public URL.
  ///
  /// The file is stored at `avatars/<userId>/avatar.<ext>`.
  Future<String> uploadAvatar({
    required String userId,
    required Uint8List fileBytes,
    String extension = 'jpg',
  }) async {
    final path = '$userId/avatar.$extension';

    await _client.storage.from('avatars').uploadBinary(
          path,
          fileBytes,
          fileOptions: const FileOptions(upsert: true),
        );

    final publicUrl = _client.storage.from('avatars').getPublicUrl(path);
    return publicUrl;
  }

  /// Deletes an avatar from storage.
  Future<void> deleteAvatar({
    required String userId,
    String extension = 'jpg',
  }) async {
    final path = '$userId/avatar.$extension';
    await _client.storage.from('avatars').remove([path]);
  }

  /// Downloads avatar bytes.
  Future<Uint8List> downloadAvatar({
    required String userId,
    String extension = 'jpg',
  }) async {
    final path = '$userId/avatar.$extension';
    return await _client.storage.from('avatars').download(path);
  }
}
