import 'package:hive/hive.dart';

part 'userProgress.g.dart';

@HiveType(typeId: 0)
class UserProgress extends HiveObject{
  @HiveField(0)
  String userId;

  @HiveField(1)
  Map<String, List<double>> activityScores;

  UserProgress({
    required this.userId,
    required this.activityScores,
  });

  double avg(String activity) {
    final scores = this.activityScores[activity];
    if (scores == null || scores.isEmpty){
      return 0;
    }

    return scores.reduce((a, b) => a + b) / scores.length;
  }

  void addScore(String activity, double scoreFraction){
    if (!activityScores.containsKey(activity)){
      activityScores[activity] = [];
    }

    final scores = activityScores[activity]!;
    scores.add(scoreFraction);

    if (scores.length > 3){
      scores.removeAt(0);
    }
  }
}