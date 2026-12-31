#include "psp_input.h"

#include <string.h>

int psp_input_init(void) {
    int result = sceCtrlSetSamplingCycle(0);
    if (result < 0) {
        return result;
    }
    return sceCtrlSetSamplingMode(PSP_CTRL_MODE_ANALOG);
}

int psp_input_poll(SceCtrlData *state) {
    int result;
    if (state == NULL) {
        return -1;
    }
    memset(state, 0, sizeof(*state));
    result = sceCtrlPeekBufferPositive(state, 1);
    if (result < 0) {
        memset(state, 0, sizeof(*state));
        return result;
    }
    return result;
}
