import 'dart:io';

typedef AudioCaptureFn = Future<List<int>> Function();

class RecorderService {
  RecorderService({AudioCaptureFn? capture}) : _capture = capture ?? _recordOnDevice;

  final AudioCaptureFn _capture;

  Future<List<int>> record() {
    return _capture();
  }
}

Future<List<int>> _recordOnDevice() async {
  final file = File(
    '${Directory.systemTemp.path}${Platform.pathSeparator}k12-record.wav',
  );
  if (await file.exists()) {
    await file.delete();
  }
  if (Platform.isWindows) {
    final listed = await Process.run('ffmpeg', [
      '-list_devices',
      'true',
      '-f',
      'dshow',
      '-i',
      'dummy',
    ]);
    final output = '${listed.stderr}';
    final match = RegExp(r'"([^"]+)"\s+\(audio\)').firstMatch(output);
    final device = match?.group(1);
    if (device == null) {
      throw StateError('没有找到可用的麦克风');
    }
    final recorded = await Process.run('ffmpeg', [
      '-y',
      '-f',
      'dshow',
      '-i',
      'audio=$device',
      '-t',
      '3',
      file.path,
    ]);
    if (recorded.exitCode != 0 || !await file.exists()) {
      throw StateError('录音失败');
    }
    return file.readAsBytes();
  }
  final recorded = await Process.run('ffmpeg', [
    '-y',
    '-f',
    Platform.isMacOS ? 'avfoundation' : 'alsa',
    '-i',
    Platform.isMacOS ? ':0' : 'default',
    '-t',
    '3',
    file.path,
  ]);
  if (recorded.exitCode != 0 || !await file.exists()) {
    throw StateError('录音失败');
  }
  return file.readAsBytes();
}
