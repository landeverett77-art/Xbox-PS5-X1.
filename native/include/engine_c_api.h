#pragma once

#include <stdint.h>

#if defined(_WIN32)
  #if defined(ENGINE_BUILD_SHARED)
    #define ENGINE_API __declspec(dllexport)
  #elif defined(ENGINE_USE_SHARED)
    #define ENGINE_API __declspec(dllimport)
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
typedef void (*EngineEventCallback)(int32_t code, const char* payload,
                                    void* user_data);

ENGINE_API EngineHandle* engine_create(void);
ENGINE_API void engine_destroy(EngineHandle* handle);
ENGINE_API void engine_tick(EngineHandle* handle, double delta_seconds);
ENGINE_API uint32_t engine_api_version(void);
ENGINE_API double engine_elapsed_seconds(EngineHandle* handle);

// Detaching a callback waits for callbacks already executing to return.
// Do not call this function from inside the registered callback itself.
ENGINE_API void engine_set_event_callback(EngineHandle* handle,
                                          EngineEventCallback callback,
                                          void* user_data);
// Queues an owned copy of payload for asynchronous delivery. Returns 1 on
// successful queueing, 0 for invalid input or a stopped engine.
ENGINE_API int32_t engine_post_event(EngineHandle* handle, int32_t code,
                                     const char* payload);
// Releases a payload allocated for a callback. Safe for nullptr.
ENGINE_API void engine_free_string(EngineHandle* handle, const char* payload);

#ifdef __cplusplus
}
#endif
