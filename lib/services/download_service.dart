import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class DownloadService {
  static Future<String> getModelsPath() async {
    final dir = await getApplicationDocumentsDirectory();
    final modelsDir = Directory("${dir.path}/models");

    if (!modelsDir.existsSync()) modelsDir.createSync(recursive: true);

    return modelsDir.path;
  }

  static Future<bool> fileExists(String filename) async {
    String path = "${await getModelsPath()}/$filename";
    return File(path).existsSync();
  }

  static Future<void> downloadModel({
    required String url,
    required String filename,
    required Function(double) onProgress,
  }) async {
    String savePath = "${await getModelsPath()}/$filename";

    var request = http.Request('GET', Uri.parse(url));
    var response = await http.Client().send(request);

    int total = response.contentLength ?? 0;
    int received = 0;

    File file = File(savePath);
    var sink = file.openWrite();

    await response.stream.listen((chunk) {
      received += chunk.length;
      sink.add(chunk);

      if (total != 0) {
        onProgress(received / total);
      }
    }).asFuture();

    await sink.close();
  }
}
