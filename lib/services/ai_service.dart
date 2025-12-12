import 'package:flutter/services.dart';

class AIService {
  static const platform = MethodChannel("local_ai_channel");

  static Future<bool> loadModel(String path) async {
    return await platform.invokeMethod("loadModel", {"path": path});
  }

  static Future<bool> createContext(int nCtx) async {
    return await platform.invokeMethod("createContext", {"nCtx": nCtx});
  }

  static Future<String> generateToken(String prompt) async {
    return await platform.invokeMethod("generateToken", {"prompt": prompt});
  }

  static Future<String> generate(String prompt) async {
    return await generateToken(prompt);
  }

  static Future<void> free() async {
    await platform.invokeMethod("free");
  }
}
