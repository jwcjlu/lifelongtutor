import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/services/audio_service.dart';

void main() {
  test('audio service plays synthesized teacher speech', () async {
    final played = <int>[];
    var contentType = '';
    final service = AudioService(
      player: (bytes, type) async {
        played
          ..clear()
          ..addAll(bytes);
        contentType = type;
      },
    );

    await service.playBytes([82, 73, 70, 70], contentType: 'audio/wav');
    expect(played, [82, 73, 70, 70]);
    expect(contentType, 'audio/wav');
  });
}
