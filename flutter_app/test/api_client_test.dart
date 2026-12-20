import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:k12_student/services/api_client.dart';

void main() {
  test('lists textbooks from GET /api/k12/textbooks', () async {
    final client = K12ApiClient(
      baseUrl: Uri.parse('http://127.0.0.1:8001/api/k12'),
      httpClient: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/k12/textbooks');
        return http.Response(
          jsonEncode({
            'textbooks': [
              {
                'id': 'pep-math-g3-a',
                'name': '人教版数学三年级上册',
                'subject': 'math',
                'grade': 3,
                'semester': '上',
                'publisher': '人民教育出版社',
                'units': 8,
                'knowledge_points': 29,
              }
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );

    final textbooks = await client.listTextbooks();
    expect(textbooks.single.id, 'pep-math-g3-a');
    expect(textbooks.single.knowledgePoints, 29);
  });

  test('loads profile from GET /api/k12/profile', () async {
    final client = K12ApiClient(
      baseUrl: Uri.parse('http://127.0.0.1:8001/api/k12'),
      httpClient: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/k12/profile');
        return http.Response(
          jsonEncode({
            'user_id': 'stu-1',
            'nickname': '小明',
            'grade': 3,
            'active_textbook_id': null,
            'enrolled_textbooks': [],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );

    final profile = await client.getProfile();
    expect(profile.nickname, '小明');
    expect(profile.grade, 3);
  });

  test('loads textbook detail and enrolls', () async {
    final client = K12ApiClient(
      baseUrl: Uri.parse('http://127.0.0.1:8001/api/k12'),
      httpClient: MockClient((request) async {
        if (request.method == 'GET' &&
            request.url.path == '/api/k12/textbooks/pep-math-g3-a') {
          return http.Response(
            jsonEncode({
              'id': 'pep-math-g3-a',
              'name': '人教版数学三年级上册',
              'subject': 'math',
              'grade': 3,
              'semester': '上',
              'publisher': '人民教育出版社',
              'units': 1,
              'knowledge_points': 2,
              'modules': [
                {
                  'id': 'pep-m3-u1',
                  'name': '时、分、秒',
                  'order': 1,
                  'source_pages': '第2-8页',
                  'knowledge_points': [
                    {'kp_id': 'pep-m3-u1-k1', 'name': '认识秒'},
                  ],
                }
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        if (request.method == 'POST' &&
            request.url.path == '/api/k12/textbooks/pep-math-g3-a/enroll') {
          return http.Response(
            jsonEncode({
              'path_id': 'k12-pep-math-g3-a',
              'textbook_id': 'pep-math-g3-a',
              'status': 'enrolled',
              'message': 'Enrolled',
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('not found', 404);
      }),
    );

    final detail = await client.getTextbook('pep-math-g3-a');
    expect(detail.modules.single.name, '时、分、秒');

    final enrolled = await client.enrollTextbook('pep-math-g3-a');
    expect(enrolled.pathId, 'k12-pep-math-g3-a');
    expect(enrolled.textbookId, 'pep-math-g3-a');
  });

  test('sends login code and verifies login', () async {
    final client = K12ApiClient(
      baseUrl: Uri.parse('http://127.0.0.1:8001/api/k12'),
      httpClient: MockClient((request) async {
        if (request.url.path.endsWith('/auth/send-code')) {
          return http.Response(
            jsonEncode({
              'sent': true,
              'expires_in': 300,
              'preview_code': '654321',
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        if (request.url.path.endsWith('/auth/login')) {
          return http.Response(
            jsonEncode({
              'account': '13800138000',
              'student_id': 'stu-abc',
              'token': 'tok-1',
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('not found', 404);
      }),
    );

    final code = await client.sendLoginCode(
      account: '13800138000',
      channel: 'phone',
    );
    expect(code, '654321');
    final session = await client.login(account: '13800138000', code: code);
    expect(session['student_id'], 'stu-abc');
  });
}
