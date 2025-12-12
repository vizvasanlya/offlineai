package com.example.local_ai_app

object NativeBridge {

    init {
        System.loadLibrary("llama")
    }

    external fun loadModel(modelPath: String): Boolean

    external fun createContext(nCtx: Int): Boolean

    external fun freeResources()

    external fun generateToken(prompt: String): String
}
