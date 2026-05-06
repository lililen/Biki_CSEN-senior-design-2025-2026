import 'package:hive/hive.dart';
import '../backend/userProgress.dart';
import '../backend/authService.dart';

class HiveService{
  static const String boxName = "progressBox";

  static Future<Box<UserProgress>> openBox() async{
    return await Hive.openBox<UserProgress>(boxName);
  }

  static Future<void> saveProgress(UserProgress progress) async{
    final box = await openBox();
    await box.put(progress.userId, progress);
  }

  static Future<UserProgress?> getUserProgress(String userId) async{
    final box = await openBox();
    return box.get(userId);
  }

  static Future<void> addScore(
    String userId,
    String activity,
    double scoreFraction,
  ) async{
    final box = await openBox();

    UserProgress? progress = box.get(userId);

    if (progress == null) {
      progress = UserProgress(
        userId: userId,
        activityScores:{},
      );
    }

    progress.addScore(activity, scoreFraction);
    await box.put(userId, progress);
  }

  static double avg(UserProgress progress, String activity){
    return progress.avg(activity);
  }
    /*
    final scores = progress.activityScores[activity] ?? [];

    scores.add(score);

    if (scores.length > 3){
      scores.removeAt(0);
    }

    progress.activityScores[activity] = scores;

    await box.put(userId, progress);
  }

  static double avg(UserProgress progress, String activity) {
    final scores = progress.activityScores[activity];

    if (scores == null || scores.isEmpty)
      return 0;
    return scores.reduce((a, b) => a + b) / scores.length;
  }*/
}