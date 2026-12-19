import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/nbrc_question.dart';

class QuestionService {
  static const _rawUrl =
      'https://raw.githubusercontent.com/JennMP88/respiq/main/questions.json';
  static const _cacheKey = 'respiq_cached_questions_json';

  Future<QuestionBatch> loadDailyQuestions({bool forceRefresh = false}) async {
    final prefs = await SharedPreferences.getInstance();

    try {
      final uri = Uri.parse(
        '$_rawUrl?t=${DateTime.now().millisecondsSinceEpoch}',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final batch = QuestionBatch.fromRawJson(response.body);
        if (batch.questions.isNotEmpty) {
          await prefs.setString(_cacheKey, response.body);
          return batch;
        }
      }
      throw Exception('Invalid payload (HTTP ${response.statusCode})');
    } catch (_) {
      final cached = prefs.getString(_cacheKey);
      if (cached != null && cached.isNotEmpty) {
        return QuestionBatch.fromRawJson(cached);
      }
      rethrow;
    }
  }
}
