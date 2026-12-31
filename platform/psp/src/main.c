#include <pspdebug.h>
#include <pspdisplay.h>
#include <pspkernel.h>
#include <pspctrl.h>

#include <stdio.h>

#include "psp_input.h"

PSP_MODULE_INFO("XboxPS5X1", 0, 1, 0);
PSP_MAIN_THREAD_ATTR(THREAD_ATTR_USER);

static void render_status(const SceCtrlData *pad) {
    pspDebugScreenSetXY(0, 0);
    pspDebugScreenPrintf("Xbox-PS5-X1. | PSP platform adapter\n");
    pspDebugScreenPrintf("------------------------------------\n");
    pspDebugScreenPrintf("PSPDEV / PSPSDK user-mode prototype\n");
    pspDebugScreenPrintf("Buttons: 0x%08X                  \n", (unsigned int)pad->Buttons);
    pspDebugScreenPrintf("Analog X: %3u   Analog Y: %3u       \n",
        (unsigned int)pad->Lx, (unsigned int)pad->Ly);
    pspDebugScreenPrintf("\nPress START to exit.\n");
}

int main(int argc, char *argv[]) {
    SceCtrlData pad;
    int result;
    (void)argc;
    (void)argv;

    pspDebugScreenInit();
    result = psp_input_init();
    if (result < 0) {
        pspDebugScreenPrintf("Controller initialization failed: 0x%08X\n",
            (unsigned int)result);
        sceKernelSleepThread();
        return 1;
    }

    pspDebugScreenClear();
    do {
        result = psp_input_poll(&pad);
        if (result < 0) {
            pspDebugScreenSetXY(0, 0);
            pspDebugScreenPrintf("Controller read failed: 0x%08X\n",
                (unsigned int)result);
            break;
        }
        render_status(&pad);
        sceDisplayWaitVblankStart();
    } while ((pad.Buttons & PSP_CTRL_START) == 0);

    sceKernelExitGame();
    return 0;
}
