import 'audio_service_stub.dart'
    if (dart.library.io) 'audio_service_io.dart';

typedef AudioPlayerFn = Future<void> Function(List<int> bytes, String contentType);

class AudioService {
  AudioService({AudioPlayerFn? player}) : _player = player ?? playOnDevice;

  final AudioPlayerFn _player;

  Future<void> playBytes(
    List<int> bytes, {
    String contentType = 'audio/wav',
  }) async {
    if (bytes.isEmpty) {
      return;
    }
    await _player(bytes, contentType);
  }
}
