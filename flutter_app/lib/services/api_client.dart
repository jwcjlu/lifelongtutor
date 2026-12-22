import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/error_lecture.dart';
import '../models/error_record.dart';
import '../models/exam_report.dart';
import '../models/gamification.dart';
import '../models/learning_archive.dart';
import '../models/pet.dart';
import '../models/student_profile.dart';
import '../models/teacher_persona.dart';
import '../models/teaching_skill.dart';
import '../models/textbook.dart';
import '../models/variant_grade.dart';
import '../models/word_entry.dart';

class K12ApiException implements Exception {
  K12ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class K12ApiClient {
  K12ApiClient({
    required this.baseUrl,
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  final Uri baseUrl;
  final http.Client _httpClient;

  static final Uri defaultBaseUrl = Uri.parse('http://127.0.0.1:8001/api/k12');

  Future<List<Textbook>> listTextbooks({int? grade, String? subject}) async {
    final payload = await _getMasteryJson('/mastery-paths/topics');
    return Textbook.listFromMasteryTopics(payload);
  }

  Future<GamificationState> getGamification() async {
    final payload = await _getJson('/gamification');
    return GamificationState.fromJson(payload);
  }

  Future<GamificationState> checkIn() async {
    final payload = await _postJson('/gamification/check-in');
    return GamificationState.fromJson(payload);
  }

  Future<StudentProfile> getProfile() async {
    final payload = await _getJson('/profile');
    return StudentProfile.fromJson(payload);
  }

  Future<TextbookDetail> getTextbook(String textbookId) async {
    final payload = await _getMasteryJson('/mastery-paths/progress/$textbookId/map');
    return TextbookDetail.fromMasteryMap(payload);
  }

  Future<EnrollResult> enrollTextbook(String textbookId) async {
    // Mastery topics are already created in the Web UI — enrollment confirms
    // the path exists by fetching its map.
    await _getMasteryJson('/mastery-paths/progress/$textbookId/map');
    return EnrollResult(
      pathId: textbookId,
      textbookId: textbookId,
      status: 'active',
      message: '已在学习',
    );
  }

  Future<PetCollection> listPets() async {
    final payload = await _getJson('/pets');
    return PetCollection.fromJson(payload);
  }

  Future<Pet> adoptPet({
    required String subject,
    required String species,
    required String name,
  }) async {
    final payload = await _postJson(
      '/pets/adopt',
      body: {'subject': subject, 'species': species, 'name': name},
    );
    return Pet.fromJson(payload);
  }

  Future<Pet> feedPet(String subject) async {
    final payload = await _postJson('/pets/$subject/feed');
    return Pet.fromJson(payload);
  }

  static const sampleExamText = '''
1. 秒针走一圈是多少秒？
学生答案：60
正确答案：60

2. 2分 = （ ）秒
学生答案：100
正确答案：120
''';

  Future<List<Map<String, dynamic>>> parseExam({
    String text = '',
    String fileBase64 = '',
    String mimeType = '',
  }) async {
    final payload = await _postJson(
      '/exams/parse',
      body: {
        'text': text,
        'file_base64': fileBase64,
        'mime_type': mimeType,
      },
    );
    final items = payload['items'];
    if (items is! List) {
      throw K12ApiException('试卷解析结果格式不正确');
    }
    return items
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<ExamDiagnosisResult> diagnoseSampleExam() async {
    final items = await parseExam(text: sampleExamText);
    final payload = await _postJson(
      '/exams/diagnose',
      body: {
        'textbook_id': 'pep-math-g3-a',
        'exam_title': '三年级数学期中考试',
        'exam_date': '2026-12-15',
        'items': items,
      },
    );
    return ExamDiagnosisResult.fromJson(payload);
  }

  Future<LearningArchive> getArchive() async {
    final payload = await _getJson('/archive');
    return LearningArchive.fromJson(payload);
  }

  /// One question the learner could ask here, for the composer placeholder.
  /// Empty when there is none (the composer keeps its static placeholder).
  Future<String> getAskHint(String pathId, {String sessionId = ''}) async {
    final payload = await _getMasteryJson(
      '/mastery-paths/topics/$pathId/ask-hint',
      query: sessionId.isEmpty ? null : {'session_id': sessionId},
    );
    return (payload['hint'] as String? ?? '').trim();
  }

  Future<List<ErrorRecord>> listErrors() async {
    final payload = await _getJson('/errors');
    return ErrorRecord.listFromJson(payload);
  }

  Future<ErrorRecord> advanceError(String questionId, String event) async {
    final payload = await _postJson(
      '/errors/$questionId/advance',
      body: {'event': event},
    );
    return ErrorRecord.fromJson(payload);
  }

  Future<ErrorLecture> lectureError(String questionId) async {
    final payload = await _postJson('/errors/$questionId/lecture');
    return ErrorLecture.fromJson(payload);
  }

  Future<String> transcribeSpeech({
    required String audioBase64,
    String mimeType = 'audio/webm',
  }) async {
    final payload = await _postJson(
      '/voice/stt',
      body: {'audio_base64': audioBase64, 'mime_type': mimeType},
    );
    return payload['text'] as String? ?? '';
  }

  Future<List<int>> synthesizeSpeech({
    required String text,
    required String personaId,
  }) async {
    final spoken = await synthesizeSpeechResult(
      text: text,
      personaId: personaId,
    );
    return spoken.bytes;
  }

  Future<SpokenAudio> synthesizeSpeechResult({
    required String text,
    required String personaId,
  }) async {
    final payload = await _postJson(
      '/voice/tts',
      body: {'text': text, 'persona_id': personaId},
    );
    final encoded = payload['audio_base64'] as String? ?? '';
    return SpokenAudio(
      bytes: base64Decode(encoded),
      contentType: payload['content_type'] as String? ?? 'audio/wav',
    );
  }

  Future<VariantGradeResult> submitErrorVariant(String questionId, String answer) async {
    final payload = await _postJson(
      '/errors/$questionId/variant',
      body: {'answer': answer},
    );
    return VariantGradeResult.fromJson(payload);
  }

  Future<List<Map<String, dynamic>>> listQuestions() async {
    final payload = await _getJson('/questions');
    final items = payload['questions'];
    if (items is! List) {
      return const [];
    }
    return items
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<Map<String, dynamic>> addQuestion({
    required String questionText,
    required String correctAnswer,
    List<String> tags = const ['家长导入', '中等'],
  }) async {
    return _postJson(
      '/questions',
      body: {
        'question_text': questionText,
        'correct_answer': correctAnswer,
        'tags': tags,
      },
    );
  }

  Future<Map<String, dynamic>> importQuestions({
    String text = '',
    List<String> tags = const ['拍照导入'],
  }) async {
    return _postJson(
      '/questions/import',
      body: {'text': text, 'tags': tags},
    );
  }

  Future<Map<String, dynamic>> createPlan({
    required String title,
    String kind = 'knowledge',
    List<String> questionIds = const [],
  }) async {
    return _postJson(
      '/plans',
      body: {
        'title': title,
        'kind': kind,
        'question_ids': questionIds,
      },
    );
  }

  Future<void> updateErrorTags(String questionId, List<String> tags) async {
    await _postJson('/errors/$questionId/tags', body: {'tags': tags});
  }

  Future<List<int>> exportErrorsPdf({List<String> questionIds = const []}) async {
    final payload = await _postJson(
      '/errors/export-pdf',
      body: {'question_ids': questionIds},
    );
    return base64Decode(payload['pdf_base64'] as String? ?? '');
  }

  Future<List<WordEntry>> listWords() async {
    final payload = await _getJson('/words');
    return WordEntry.listFromJson(payload);
  }

  Future<WordEntry> practiceWord(String wordId) async {
    final payload = await _postJson(
      '/words/$wordId/practice',
      body: {'mode': 'flashcard', 'result': 'correct'},
    );
    return WordEntry.fromJson(payload);
  }

  Future<String> sendLoginCode({
    required String account,
    required String channel,
  }) async {
    final payload = await _postJson(
      '/auth/send-code',
      body: {'account': account, 'channel': channel},
    );
    return payload['preview_code'] as String? ?? '';
  }

  Future<Map<String, dynamic>> login({
    required String account,
    required String code,
  }) async {
    return _postJson(
      '/auth/login',
      body: {'account': account, 'code': code},
    );
  }

  Future<List<TeacherPersona>> listTeacherPresets({int? grade, String? subject}) async {
    final query = <String, String>{};
    if (grade != null) {
      query['grade'] = '$grade';
    }
    if (subject != null) {
      query['subject'] = subject;
    }
    final payload = await _getJson('/personas/presets', query: query);
    return TeacherPersona.listFromJson(payload);
  }

  /// Teaching-method skills: DeepTutor skills tagged `teaching` (the K12
  /// 教学方式 selectable in the lesson). The skill's `name` is what goes in
  /// the turn's `skills` field.
  Future<List<TeachingSkill>> listTeachingSkills() async {
    final payload = await _getMasteryJson('/skills/list');
    final items = payload['skills'] as List<dynamic>? ?? const [];
    return items
        .map((item) => Map<String, dynamic>.from(item as Map))
        .where((item) {
          final tags = item['tags'] as List<dynamic>? ?? const [];
          return tags.map((tag) => '$tag').contains('teaching');
        })
        .map(
          (item) => TeachingSkill(
            id: '${item['name']}',
            name: '${item['name']}',
            description: '${item['description'] ?? ''}',
          ),
        )
        .toList();
  }

  Future<Map<String, dynamic>> _getJson(
    String path, {
    Map<String, String>? query,
  }) async {
    final uri = _uri(path, query: query);
    final response = await _httpClient.get(uri);
    return _decode(response);
  }

  /// Mastery paths are served by DeepTutor's own `/api/mastery-paths`
  /// router, one level above the K12 base url.
  Future<Map<String, dynamic>> _getMasteryJson(
    String path, {
    Map<String, String>? query,
  }) async {
    final apiRoot = baseUrl.path.replaceFirst(RegExp(r'/k12/?$'), '');
    final uri = baseUrl.replace(
      path: '$apiRoot$path',
      queryParameters: query == null || query.isEmpty ? null : query,
    );
    final response = await _httpClient.get(uri);
    return _decode(response);
  }

  Future<Map<String, dynamic>> _postJson(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final response = await _httpClient.post(
      _uri(path),
      headers: body == null ? null : {'content-type': 'application/json'},
      body: body == null ? null : jsonEncode(body),
    );
    return _decode(response);
  }

  Uri _uri(String path, {Map<String, String>? query}) {
    return baseUrl.replace(
      path: '${baseUrl.path}$path',
      queryParameters: (query == null || query.isEmpty) ? null : query,
    );
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw K12ApiException(
        '请求失败 (${response.statusCode})',
        statusCode: response.statusCode,
      );
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map) {
      throw K12ApiException('接口返回格式不正确');
    }
    return Map<String, dynamic>.from(decoded);
  }
}

class SpokenAudio {
  const SpokenAudio({required this.bytes, required this.contentType});

  final List<int> bytes;
  final String contentType;
}
