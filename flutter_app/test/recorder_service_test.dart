import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/services/recorder_service.dart';

void main() {
  test('recorder service returns captured wav bytes', () async {
    final recorder = RecorderService(
      capture: () async => [82, 73, 70, 70, 1, 2],
    );
    final bytes = await recorder.record();
    expect(bytes, [82, 73, 70, 70, 1, 2]);
  });
}
