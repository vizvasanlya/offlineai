
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../data/model_data.dart';

class ModelsService {
  static const String url =
      "https://gist.githubusercontent.com/pdfqrscan/f95bdba919ad008b4b43dc2ebdb3204c/raw/277c9fb0a397e787ce0260c18f6f3eb625308b02/models.json";

  static Future<List<AIModelInfo>> fetchModels() async {
    final response = await http.get(Uri.parse(url));

    if (response.statusCode != 200) {
      throw Exception("Failed to load models list");
    }

    List<dynamic> jsonList = jsonDecode(response.body);
    return jsonList.map((e) => AIModelInfo.fromJson(e)).toList();
  }
}
