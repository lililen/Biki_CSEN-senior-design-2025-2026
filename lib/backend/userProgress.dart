@HiveType(typeId: 0)
class UserProgress extends HiveObject{
  @HiveField(0)
  String userId;

  @HiveField(1)
  Map<String, List<String>> completedWords;

  @HiveField(2)
  Map<String, double> categoryProgress;

  UserProgress({
    required this.userId,
    required this.completedWords,
    required this.categoryProgress,
  });
}