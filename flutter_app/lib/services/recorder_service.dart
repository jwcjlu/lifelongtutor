import 'recorder_service_stub.dart'
    if (dart.library.io) 'recorder_service_io.dart';

typedef AudioCaptureFn = Future<List<int>> Function();

class RecorderService {
  RecorderService({AudioCaptureFn? capture})
      : _capture = capture ?? recordOnDevice;

  final AudioCaptureFn _capture;

  Future<List<int>> record() {
    return _capture();
  }
}
