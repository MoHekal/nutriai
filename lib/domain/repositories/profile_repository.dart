import '../entities/goal.dart';
import '../entities/user.dart';

abstract class ProfileRepository {
  Future<User> getProfile(String userId);

  Future<User> updateProfile(User user);

  Future<Goal> getActiveGoal(String userId);

  Future<Goal> setNewGoal({
    required String userId,
    required int calorieTarget,
    required int proteinTarget,
    required int carbTarget,
    required int fatTarget,
    int workoutTarget = 3,
  });

  Future<void> completeOnboarding(String userId);

  Future<String> uploadAvatar(String userId, dynamic imageFile);
}
