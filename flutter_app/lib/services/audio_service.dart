import 'dart:io';

typedef AudioPlayerFn = Future<void> Function(List<int> bytes, String contentType);

class AudioService {
  AudioService({AudioPlayerFn? player}) : _player = player ?? _playOnDevice;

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

Future<void> _playOnDevice(List<int> bytes, String contentType) async {
  final extension = contentType.contains('mpeg') || contentType.contains('mp3')
      ? 'mp3'
      : 'wav';
  final file = File(
    '${Directory.systemTemp.path}${Platform.pathSeparator}k12-tts.$extension',
  );
  await file.writeAsBytes(bytes, flush: true);
  if (Platform.isWindows) {
    final uri = file.uri.toString();
    await Process.run('powershell', [
      '-NoProfile',
      '-Command',
      "Add-Type -AssemblyName presentationCore; "
          "\$p = New-Object System.Windows.Media.MediaPlayer; "
          "\$p.Open([uri]'$uri'); "
          "\$p.Play(); "
          "Start-Sleep -Milliseconds 2500",
    ]);
    return;
  }
  if (Platform.isMacOS) {
    await Process.run('afplay', [file.path]);
    return;
  }
  await Process.run('ffplay', ['-nodisp', '-autoexit', file.path]);
}
