import 'package:hive/hive.dart';
import '../models/userProgress.dart';

class HiveService{
  static const String boxName = "progressBox";

  static Future<Box<UserProgress>> openBox() async{
    return await Hive.openBox<UserProgress>(boxName);
  }

  static Future<void> saveProgress(UserProgress progress) async{
    final box = await openBox();
    await box.put(progress.userId, progress);
  }
}