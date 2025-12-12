cmake_minimum_required(VERSION 3.10.2)
project(local_llama_engine)

# --------------------------------------------------
# 🔥 FORCE CMake to ONLY build arm64-v8a
# --------------------------------------------------
if (NOT ANDROID_ABI)
    # If Gradle didn't pass ANDROID_ABI, we force it
    set(ANDROID_ABI "arm64-v8a")
endif()

if (NOT ANDROID_ABI STREQUAL "arm64-v8a")
    message(FATAL_ERROR "❌ Unsupported ABI: ${ANDROID_ABI}. This project only supports arm64-v8a.")
endif()

set(CMAKE_ANDROID_ARCH_ABI "arm64-v8a")
set(CMAKE_OSX_ARCHITECTURES "arm64")

add_definitions(
    -DGGML_VERSION="b7354"
    -DGGML_COMMIT="unknown"
)

# --------------------------------------------------
# Compiler setup
# --------------------------------------------------
set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 17)

set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -O3 -fPIC -march=armv8-a -pthread -ffast-math")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -O3 -fPIC -march=armv8-a -pthread -ffast-math")

# Fix NDK NEON duplicate intrinsic
add_definitions(-DGGML_ARM_NO_VCVTNQ_F32)

# --------------------------------------------------
# Include directories
# --------------------------------------------------
include_directories(
    ${CMAKE_SOURCE_DIR}/ggml/include
    ${CMAKE_SOURCE_DIR}/ggml/src
    ${CMAKE_SOURCE_DIR}/llama
    ${CMAKE_SOURCE_DIR}/llama/include
    ${CMAKE_SOURCE_DIR}/llama/models
    ${CMAKE_SOURCE_DIR}/bridge
)

# --------------------------------------------------
# GGML sources
# --------------------------------------------------
set(GGML_SRC
    ggml/src/ggml.c
    ggml/src/ggml.cpp
    ggml/src/ggml-alloc.c
    ggml/src/ggml-backend.cpp
    ggml/src/ggml-backend-reg.cpp
    ggml/src/ggml-opt.cpp
    ggml/src/ggml-threading.cpp
    ggml/src/gguf.cpp
    ggml/src/ggml-quants.c
)

# --------------------------------------------------
# LLAMA sources
# --------------------------------------------------
set(LLAMA_SRC
    llama/llama.cpp
    llama/llama-adapter.cpp
    llama/llama-arch.cpp
    llama/llama-batch.cpp
    llama/llama-chat.cpp
    llama/llama-context.cpp
    llama/llama-cparams.cpp
    llama/llama-grammar.cpp
    llama/llama-graph.cpp
    llama/llama-hparams.cpp
    llama/llama-impl.cpp
    llama/llama-io.cpp
    llama/llama-kv-cache.cpp
    llama/llama-kv-cache-iswa.cpp
    llama/llama-memory.cpp
    llama/llama-memory-hybrid.cpp
    llama/llama-memory-recurrent.cpp
    llama/llama-mmap.cpp
    llama/llama-model-loader.cpp
    llama/llama-model-saver.cpp
    llama/llama-model.cpp
    llama/llama-quant.cpp
    llama/llama-sampling.cpp
    llama/llama-vocab.cpp
    llama/unicode.cpp
    llama/unicode-data.cpp
)

# --------------------------------------------------
# Model architecture files
# --------------------------------------------------
file(GLOB MODEL_SRC "llama/models/*.cpp")

# --------------------------------------------------
# Bridge file
# --------------------------------------------------
set(BRIDGE_SRC bridge/native_bridge.cpp)

# --------------------------------------------------
# Build shared library
# --------------------------------------------------
add_library(
    llama SHARED
    ${GGML_SRC}
    ${LLAMA_SRC}
    ${MODEL_SRC}
    ${BRIDGE_SRC}
)

find_library(log-lib log)
target_link_libraries(llama ${log-lib})
