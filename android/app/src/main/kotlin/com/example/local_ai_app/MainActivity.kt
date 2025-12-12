package com.example.local_ai_app

import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "local_ai_channel"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->

                try {
                    when (call.method) {

                        "loadModel" -> {
                            val path = call.argument<String>("path")
                            if (path == null) {
                                result.error("ARG_ERROR", "path is null", null)
                                return@setMethodCallHandler
                            }
                            result.success(NativeBridge.loadModel(path))
                        }

                        "createContext" -> {
                            val nCtx = call.argument<Int>("nCtx")
                            if (nCtx == null) {
                                result.error("ARG_ERROR", "nCtx is null", null)
                                return@setMethodCallHandler
                            }
                            result.success(NativeBridge.createContext(nCtx))
                        }

                        "generateToken" -> {
                            val prompt = call.argument<String>("prompt")
                            if (prompt == null) {
                                result.error("ARG_ERROR", "prompt is null", null)
                                return@setMethodCallHandler
                            }
                            result.success(NativeBridge.generateToken(prompt))
                        }

                        "free" -> {
                            NativeBridge.freeResources()
                            result.success(null)
                        }

                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("NATIVE_ERROR", e.message, null)
                }
            }
    }
}
