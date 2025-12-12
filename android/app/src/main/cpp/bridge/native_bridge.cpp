#include "llama.h"
#include "llama-vocab.h"
#include "ggml-cpu.h"
#include <string>
#include <vector>
#include <cstring>
#include <jni.h>

// ------------------------------------------------------------
// GLOBALS
// ------------------------------------------------------------
static llama_model *g_model = nullptr;
static llama_context *g_ctx = nullptr;
static llama_sampler *g_sampler = nullptr;

extern "C" {

// ------------------------------------------------------------
// INIT MODEL
// ------------------------------------------------------------
bool init_llama(const char *path) {

    llama_model_params mp = llama_model_default_params();
    g_model = llama_model_load_from_file(path, mp);
    if (!g_model) return false;

    llama_context_params cp = llama_context_default_params();
    g_ctx = llama_init_from_model(g_model, cp);
    if (!g_ctx) return false;

    llama_sampler_chain_params sp = llama_sampler_chain_default_params();
    g_sampler = llama_sampler_chain_init(sp);

    return true;
}

// ------------------------------------------------------------
// FREE RESOURCES
// ------------------------------------------------------------
void free_llama() {
    if (g_sampler) llama_sampler_free(g_sampler);
    if (g_ctx)     llama_free(g_ctx);
    if (g_model)   llama_model_free(g_model);

    g_sampler = nullptr;
    g_ctx = nullptr;
    g_model = nullptr;
}

// ------------------------------------------------------------
// TOKENIZE
// ------------------------------------------------------------
int tokenize(const char *prompt, int32_t *out, int max) {

    if (!g_model) return -1;

    const llama_vocab *vocab = llama_model_get_vocab(g_model);

    return llama_tokenize(
        vocab,
        prompt,
        strlen(prompt),
        out,
        max,
        true,
        false
    );
}

// ------------------------------------------------------------
// GENERATE ONE TOKEN
// ------------------------------------------------------------
int generate_next(int32_t *tokens, int n_tokens) {

    if (!g_ctx) return -1;

    llama_batch batch = llama_batch_init(n_tokens, 0, 1);

    for (int i = 0; i < n_tokens; i++) {
        batch.token[i]   = tokens[i];
        batch.pos[i]     = i;
        batch.seq_id[i][0] = 0;
        batch.n_seq_id[i]  = 1;
    }
    batch.n_tokens = n_tokens;

    if (llama_decode(g_ctx, batch) != 0)
        return -1;

    float *logits = llama_get_logits(g_ctx);

    const llama_vocab *vocab = llama_model_get_vocab(g_model);
    int vocab_size = llama_vocab_n_tokens(vocab);

    std::vector<llama_token_data> data(vocab_size);

    for (int i = 0; i < vocab_size; i++) {
        data[i] = { i, logits[i], 0.0f };
    }

    llama_token_data_array arr = { data.data(), (size_t)vocab_size, false };

    llama_sampler_apply(g_sampler, &arr);

    llama_token tok = llama_sampler_sample(g_sampler, g_ctx, 0);
    return tok;
}

// ------------------------------------------------------------
// TOKEN → STRING
// ------------------------------------------------------------
int token_to_piece(int token, char *buf, int buf_sz) {

    if (!g_model) return -1;

    const llama_vocab *vocab = llama_model_get_vocab(g_model);

    return llama_token_to_piece(
        vocab,
        token,
        buf,
        buf_sz,
        0,
        false
    );
}

} // extern "C"


// ============================================================================
//                        JNI WRAPPER FUNCTIONS
// ============================================================================
//
// MUST MATCH:
// package com.example.local_ai_app
// class NativeBridge { native fun ... }
// ============================================================================

extern "C" {

// JNI: boolean loadModel(String path)
JNIEXPORT jboolean JNICALL
Java_com_example_local_1ai_1app_NativeBridge_loadModel(
        JNIEnv *env,
        jclass,
        jstring jpath
) {
    const char *path = env->GetStringUTFChars(jpath, nullptr);
    bool ok = init_llama(path);
    env->ReleaseStringUTFChars(jpath, path);
    return ok ? JNI_TRUE : JNI_FALSE;
}

// JNI: boolean createContext(int nCtx)
// (context already created in init_llama, so just confirm it's valid)
JNIEXPORT jboolean JNICALL
Java_com_example_local_1ai_1app_NativeBridge_createContext(
        JNIEnv *,
        jclass,
        jint
) {
    return g_ctx != nullptr ? JNI_TRUE : JNI_FALSE;
}

// JNI: String generateToken(String prompt)
JNIEXPORT jstring JNICALL
Java_com_example_local_1ai_1app_NativeBridge_generateToken(
        JNIEnv *env,
        jclass,
        jstring jprompt
) {
    const char *prompt = env->GetStringUTFChars(jprompt, nullptr);

    int32_t tokens[512];
    int n = tokenize(prompt, tokens, 512);

    int next_tok = generate_next(tokens, n);

    char buf[256];
    token_to_piece(next_tok, buf, sizeof(buf));

    env->ReleaseStringUTFChars(jprompt, prompt);
    return env->NewStringUTF(buf);
}

// JNI: void freeResources()
JNIEXPORT void JNICALL
Java_com_example_local_1ai_1app_NativeBridge_freeResources(
        JNIEnv *,
        jclass
) {
    free_llama();
}

} // extern "C"
