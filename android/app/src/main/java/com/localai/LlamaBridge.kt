package com.localai

import android.content.Context

class LlamaBridge {
    companion object {
        init {
            System.loadLibrary("llama")
        }
    }

    external fun loadModel(modelPath: String): Boolean
    external fun generate(prompt: String): String
}
