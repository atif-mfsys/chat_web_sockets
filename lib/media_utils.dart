import 'package:path_provider/path_provider.dart';
import 'dart:io';

class MediaUtils {
  static Future<String> getTempAudioPath() async {
    final dir = await getTemporaryDirectory();
    return '${dir.path}/audio_${DateTime.now().millisecondsSinceEpoch}.aac';
  }
}
