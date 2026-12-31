#include <jni.h>

#include "engine_c_api.h"

extern "C" JNIEXPORT jlong JNICALL
Java_com_example_app_EngineBridge_nativeCreate(JNIEnv*, jobject) {
  return reinterpret_cast<jlong>(engine_create());
}

extern "C" JNIEXPORT void JNICALL
Java_com_example_app_EngineBridge_nativeDestroy(JNIEnv*, jobject, jlong handle) {
  engine_destroy(reinterpret_cast<EngineHandle*>(handle));
}
