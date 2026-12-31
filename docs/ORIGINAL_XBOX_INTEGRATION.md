# Original Xbox emulator integration

## Scope

The Original Xbox emulator is a separate module in Xbox-PS5-X1. It does not
replace the existing console dashboard, PlayStation sign-in, Xbox sign-in,
PSPad controller configuration, or shared native engine.

The Flutter entry point is:

- `lib/dashboard/original_xbox_screen.dart`
- Dashboard tile and search entry: `lib/dashboard/dashboard_screen.dart`

The screen is an integration landing page only. It deliberately does not claim
that an emulator core, firmware importer, game library, or game launcher is
already connected. The launch control remains disabled until the native runtime
and its lifecycle are implemented and tested.

## Upstream reference

Primary Android reference:

- https://github.com/WinDroidEmulation/X1-BOX

X1-BOX describes itself as an Android original-Xbox emulator based on xemu.
Its documentation identifies an ARM64 Android target, Vulkan-capable graphics,
physical USB/Bluetooth controllers, and a touch controller. Its Android README
also describes an SDL2 bootstrap and explicitly says that the xemu core is not
yet wired in that documented build path. Validate the exact release/tag and
native source tree before treating any upstream build as a working emulator.

The upstream README recommends 8 GB RAM or more. This is a recommendation, not
a hard-coded requirement in this app.

## Planned module boundaries

1. **Flutter UI** — library, setup status, per-game settings, and launch flow.
2. **Android host adapter** — activity lifecycle, SAF document selection,
   Vulkan/device capability reporting, and Android controller discovery.
3. **SDL input adapter** — map the existing shared controller model to SDL
   controller events. Do not fork or replace PSPad's existing keymap logic.
4. **Native xemu runtime** — isolated C/C++ build target for arm64-v8a, with
   explicit init, run/pause, stop, and teardown operations.
5. **Media and firmware storage** — retain user-selected document URIs and
   copy/import only into app-private storage after validating file type and
   user consent. Never bundle copyrighted BIOS, firmware, or game images.
6. **Session ownership** — add an explicit local-emulator owner to the
   controller ownership policy before enabling game input. The current
   authenticated platform handoff covers PlayStation and Xbox sessions only;
   it does not yet register an Original Xbox emulator owner. Stopping a game
   must release emulator input before restoring the prior controller route.

## Device and content requirements

The upstream project documents Android 8.0 / API 26 or newer, 64-bit ARM,
Vulkan support, and recommends at least 8 GB RAM. Runtime capability checks
must be performed on the actual device; a build target alone does not prove
Vulkan availability or adequate performance.

Users must provide their own legally obtained Xbox files, such as the MCPX
boot ROM, flash ROM/BIOS, hard disk image, and game images. The app must not
download or redistribute these files.

## Licensing and source provenance

X1-BOX identifies its emulator code as inheriting xemu/QEMU licensing,
primarily GNU GPL version 2, with component-specific licenses. Before copying,
modifying, statically linking, or distributing any upstream source or binary:

- inspect each source file's copyright and license header;
- preserve LICENSE, COPYING, COPYING.LIB, and relevant notices;
- determine whether the distribution constitutes a combined/derivative work;
- provide corresponding source and build scripts where required by the
  applicable license;
- record the exact upstream commit/tag used.

This integration plan does not copy upstream implementation code. Keep new
Flutter-side code independent until the licensing and native build plan is
reviewed.

## Validation gates

- [ ] Select and pin a known-good X1-BOX/xemu source revision.
- [ ] Confirm its actual Android native core build path; do not rely on README
      feature descriptions alone.
- [ ] Confirm all transitive native dependency licenses.
- [ ] Build arm64-v8a debug runtime in CI.
- [ ] Add SAF-based user firmware/game import with validation.
- [ ] Verify Vulkan capability and graceful unsupported-device handling.
- [ ] Route physical and virtual controller input through a single SDL adapter.
- [ ] Test pause/resume, app backgrounding, stop, crash cleanup, and controller
      restoration on physical Android hardware.
- [ ] Enable the Launch control only after the above gates pass.

## Current status

The Flutter dashboard entry and setup/status screen are committed. The xemu
runtime, Android file importer, SDL bridge, game library, and launch lifecycle
are not yet implemented. No Android build or device test is claimed.
