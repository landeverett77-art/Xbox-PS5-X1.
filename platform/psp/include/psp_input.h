#ifndef XBOX_PS5_X1_PSP_INPUT_H
#define XBOX_PS5_X1_PSP_INPUT_H

#include <pspctrl.h>

int psp_input_init(void);
int psp_input_poll(SceCtrlData *state);

#endif
