#pragma once

#include <stdint.h>

#if defined(_WIN32)
  #if defined(ENGINE_BUILD_SHARED)
    #define ENGINE_API __declspec(dllexport)
  #else
    #define ENGINE_API
  #endif
#else
  #define ENGINE_API __attribute__((visibility("default")))
#endif

#ifdef __cplusplus
extern "C" {
#endif

typedef struct EngineHandle EngineHandle;

// Creates an engine instance. Returns nullptr on allocation failure.
ENGINE_API EngineHandle* engine_create(void);
// Stops and releases an engine instance. Safe for nullptr.
ENGINE_API void engine_destroy(EngineHandle* handle);
// Advances the engine by delta_seconds. Invalid handles are ignored.
ENGINE_API void engine_tick(EngineHandle* handle, double delta_seconds);
// Returns the API version implemented by this library.
ENGINE_API uint32_t engine_api_version(void);

#ifdef __cplusplus
}
#endif
