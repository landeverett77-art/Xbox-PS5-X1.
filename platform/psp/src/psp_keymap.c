#include "psp_keymap.h"

#include <stddef.h>

enum {
    X360_DPAD_UP    = 0x0001,
    X360_DPAD_DOWN  = 0x0002,
    X360_DPAD_LEFT  = 0x0004,
    X360_DPAD_RIGHT = 0x0008,
    X360_START      = 0x0010,
    X360_BACK       = 0x0020,
    X360_LS         = 0x0040,
    X360_RS         = 0x0080,
    X360_LB         = 0x0100,
    X360_RB         = 0x0200,
    X360_GUIDE      = 0x0400,
    X360_A          = 0x1000,
    X360_B          = 0x2000,
    X360_X          = 0x4000,
    X360_Y          = 0x8000
};

static const uint32_t kPspButtons[PSP_KEYMAP_BIND_COUNT] = {
    PSP_CTRL_UP, PSP_CTRL_DOWN, PSP_CTRL_LEFT, PSP_CTRL_RIGHT,
    PSP_CTRL_START, PSP_CTRL_SELECT,
    PSP_CTRL_CROSS, PSP_CTRL_CIRCLE, PSP_CTRL_SQUARE, PSP_CTRL_TRIANGLE,
    PSP_CTRL_LTRIGGER, PSP_CTRL_RTRIGGER
};

void psp_keymap_init_defaults(PadKeymapConfig *cfg) {
    unsigned int i;
    if (cfg == NULL) return;

    for (i = 0; i < PSP_KEYMAP_BIND_COUNT; ++i) {
        cfg->base[i].psp_mask = kPspButtons[i];
        cfg->base[i].type = ACT_NONE;
        cfg->base[i].param = 0;
        cfg->shifted[i] = cfg->base[i];
    }

    cfg->base[0].type = ACT_X360_BTN; cfg->base[0].param = X360_DPAD_UP;
    cfg->base[1].type = ACT_X360_BTN; cfg->base[1].param = X360_DPAD_DOWN;
    cfg->base[2].type = ACT_X360_BTN; cfg->base[2].param = X360_DPAD_LEFT;
    cfg->base[3].type = ACT_X360_BTN; cfg->base[3].param = X360_DPAD_RIGHT;
    cfg->base[4].type = ACT_X360_BTN; cfg->base[4].param = X360_START;
    cfg->base[5].type = ACT_X360_BTN; cfg->base[5].param = X360_BACK;
    cfg->base[6].type = ACT_X360_BTN; cfg->base[6].param = X360_A;
    cfg->base[7].type = ACT_X360_BTN; cfg->base[7].param = X360_B;
    cfg->base[8].type = ACT_X360_BTN; cfg->base[8].param = X360_X;
    cfg->base[9].type = ACT_X360_BTN; cfg->base[9].param = X360_Y;
    cfg->base[10].type = ACT_LT;
    cfg->base[11].type = ACT_RT;

    cfg->shifted[0].type = ACT_RSTICK_YP;
    cfg->shifted[1].type = ACT_RSTICK_YN;
    cfg->shifted[2].type = ACT_RSTICK_XN;
    cfg->shifted[3].type = ACT_RSTICK_XP;
    cfg->shifted[4].type = ACT_X360_BTN; cfg->shifted[4].param = X360_START;
    cfg->shifted[5].type = ACT_X360_BTN; cfg->shifted[5].param = X360_GUIDE;
    cfg->shifted[6].type = ACT_X360_BTN; cfg->shifted[6].param = X360_A;
    cfg->shifted[7].type = ACT_X360_BTN; cfg->shifted[7].param = X360_RB;
    cfg->shifted[8].type = ACT_X360_BTN; cfg->shifted[8].param = X360_LB;
    cfg->shifted[9].type = ACT_X360_BTN; cfg->shifted[9].param = X360_Y;
    cfg->shifted[10].type = ACT_X360_BTN; cfg->shifted[10].param = X360_LS;
    cfg->shifted[11].type = ACT_X360_BTN; cfg->shifted[11].param = X360_RS;

    cfg->deadzone = 12;
    cfg->invert_ly = 1;
}

int psp_keymap_validate(const PadKeymapConfig *cfg) {
    unsigned int layer, i;
    if (cfg == NULL || cfg->deadzone > 64 || cfg->invert_ly > 1) return 0;

    for (layer = 0; layer < 2; ++layer) {
        const ButtonBind *binds = layer == 0 ? cfg->base : cfg->shifted;
        for (i = 0; i < PSP_KEYMAP_BIND_COUNT; ++i) {
            if (binds[i].psp_mask != kPspButtons[i]) return 0;
            if (binds[i].type < ACT_NONE || binds[i].type > ACT_RSTICK_YN) return 0;
            if (binds[i].type != ACT_X360_BTN && binds[i].param != 0) return 0;
            if (binds[i].type == ACT_X360_BTN &&
                binds[i].param != 0x0001 && binds[i].param != 0x0002 &&
                binds[i].param != 0x0004 && binds[i].param != 0x0008 &&
                binds[i].param != 0x0010 && binds[i].param != 0x0020 &&
                binds[i].param != 0x0040 && binds[i].param != 0x0080 &&
                binds[i].param != 0x0100 && binds[i].param != 0x0200 &&
                binds[i].param != 0x0400 && binds[i].param != 0x1000 &&
                binds[i].param != 0x2000 && binds[i].param != 0x4000 &&
                binds[i].param != 0x8000) return 0;
        }
    }
    return 1;
}
