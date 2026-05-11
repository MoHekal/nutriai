import 'dart:typed_data';

import '../../domain/entities/goal.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/remote/profile_remote_source.dart';
import '../datasources/remote/storage_remote_source.dart';
import '../models/user_model.dart';

/// Concrete implementation of [ProfileRepository] backed by Supabase.
class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteSource _profileRemoteSource;
  final StorageRemoteSource _storageRemoteSource;

  ProfileRepositoryImpl({
    required ProfileRemoteSource profileRemoteSource,
    required StorageRemoteSource storageRemoteSource,
  })  : _profileRemoteSource = profileRemoteSource,
        _storageRemoteSource = storageRemoteSource;

  @override
  Future<User> getProfile(String userId) async {
    try {
      final model = await _profileRemoteSource.getProfile(userId);
      return model.toEntity();
    } catch (e) {
      throw Exception('Failed to fetch profile: $e');
    }
  }

  @override
  Future<User> updateProfile(User user) async {
    try {
      final model = UserModel.fromEntity(user);
      final result = await _profileRemoteSource.updateProfile(model);
      return result.toEntity();
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  @override
  Future<Goal> getActiveGoal(String userId) async {
    try {
      final model = await _profileRemoteSource.getActiveGoal(userId);
      return model.toEntity();
    } catch (e) {
      throw Exception('Failed to fetch active goal: $e');
    }
  }

  @override
  Future<Goal> setNewGoal({
    required String userId,
    required int calorieTarget,
    required int proteinTarget,
    required int carbTarget,
    required int fatTarget,
    int workoutTarget = 3,
  }) async {
    try {
      final model = await _profileRemoteSource.setNewGoal(
        userId: userId,
        calorieTarget: calorieTarget,
        proteinTarget: proteinTarget,
        carbTarget: carbTarget,
        fatTarget: fatTarget,
        workoutTarget: workoutTarget,
      );
      return model.toEntity();
    } catch (e) {
      throw Exception('Failed to set new goal: $e');
    }
  }

  @override
  Future<void> completeOnboarding(String userId) async {
    try {
      await _profileRemoteSource.completeOnboarding(userId);
    } catch (e) {
      throw Exception('Failed to complete onboarding: $e');
    }
  }

  @override
  Future<String> uploadAvatar(String userId, dynamic imageFile) async {
    try {
      Uint8List bytes;
      if (imageFile is Uint8List) {
        bytes = imageFile;
      } else {
        throw ArgumentError(
            'imageFile must be Uint8List. Received ${imageFile.runtimeType}');
      }

      final url = await _storageRemoteSource.uploadAvatar(
        userId: userId,
        fileBytes: bytes,
      );
      return url;
    } catch (e) {
      throw Exception('Failed to upload avatar: $e');
    }
  }
}
