#ifndef PSP_KEYMAP_H
#define PSP_KEYMAP_H

#include <stdint.h>
#include <pspctrl.h>

#ifdef __cplusplus
extern "C" {
#endif

#define PSP_KEYMAP_BIND_COUNT 12

typedef enum {
    ACT_NONE = 0,
    ACT_X360_BTN,
    ACT_LT,
    ACT_RT,
    ACT_RSTICK_XP,
    ACT_RSTICK_XN,
    ACT_RSTICK_YP,
    ACT_RSTICK_YN
} MapActionType;

typedef struct {
    uint32_t psp_mask;
    MapActionType type;
    uint16_t param;
} ButtonBind;

typedef struct {
    ButtonBind base[PSP_KEYMAP_BIND_COUNT];
    ButtonBind shifted[PSP_KEYMAP_BIND_COUNT];
    uint8_t deadzone;
    uint8_t invert_ly;
} PadKeymapConfig;

/* Initialize all button bindings and analog settings to the PSPad defaults. */
void psp_keymap_init_defaults(PadKeymapConfig *cfg);

/* Validate configuration data before accepting it from a frontend or driver. */
int psp_keymap_validate(const PadKeymapConfig *cfg);

#ifdef __cplusplus
}
#endif

#endif
