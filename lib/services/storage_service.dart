import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/exam.dart';

class StorageService {
  static const String _examsKey = 'gwk_exams';

  // Сохранить список экзаменов
  static Future<void> saveExams(List<Exam> exams) async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = jsonEncode(exams.map((e) => e.toJson()).toList());
    await prefs.setString(_examsKey, encodedData);
  }

  // Загрузить список экзаменов
  static Future<List<Exam>> loadExams() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encodedData = prefs.getString(_examsKey);
    
    if (encodedData == null) return [];

    final List<dynamic> decodedData = jsonDecode(encodedData);
    return decodedData.map((item) => Exam.fromJson(item)).toList();
  }
}