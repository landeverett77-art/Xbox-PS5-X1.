# PSBox Cloud Gaming companion integration

## Upstream identity and current release

The old repository URL,
`RafaelNGP/xbox-cloud-gaming-ps5`, is now a temporary update bridge. The
official project is:

- Repository: https://github.com/RafaelNGP/psbox-cloud-gaming
- Latest release reviewed: `v2.0.2`
- Release date: 2026-12-30
- License: GPL-3.0
- Android package ID: `com.rafaelngp.psbox`

The v2.0.2 release notes state that Android source updates are included, but
the attached signed Android APK is still v2.0.1 while the maintainer prepares
the v2.0.2 signing keystore. Do not label the attached APK as v2.0.2.

The release highlights include optional GeForce NOW support, Best (Auto)
resolution by default, live resolution switching, a 1–75 Mbps bitrate slider
plus Auto, improved stream recovery, and Xbox Cloud Gaming free-to-play claiming. These are upstream
features and are not implemented by this Flutter application itself.

## Integration decision

PSBox is integrated as a separate Android companion application, not linked
into the Flutter process. The dashboard can:

- launch the installed PSBox app using its explicit Android launcher activity;
- open the official latest-release page if the companion app is not installed;
- explain that Xbox Cloud Gaming, Xbox Remote Play, and optional GeForce NOW sessions run inside PSBox.

The new Flutter entry point is
`lib/dashboard/cloud_gaming_screen.dart`. The dashboard route is in
`lib/dashboard/dashboard_screen.dart`. Android intent handling is exposed
through the existing `com.example.app/engine_platform` MethodChannel in
`android/app/src/main/kotlin/com/example/app/MainActivity.kt`.

## Account and session boundaries

- PSBox owns its own Microsoft sign-in and cloud/Remote Play session.
- This app does not read PSBox's private account files, tokens, cookies, or
  session state.
- The existing PlayStation sign-in flow is unchanged.
- The Xbox identity/session flow already present in this app is not silently
  linked to PSBox.
- The shared native engine remains independent and is not shut down when PSBox
  is launched or closed.
- The existing platform session handoff is not claimed to own PSBox input;
  PSBox runs in its own Android task and owns its own controller events.

## Why the upstream Android source is not copied into this Flutter app

The upstream Android build is a native SDL3/C++ application, not a small
standalone Java activity. Its Gradle build invokes the upstream CMake project,
packages its assets and SDL Java sources, and builds a substantial native
streaming stack. Copying only its Android activities would not provide a
working streaming client. A future in-process port would require a deliberate
native build/dependency integration and a GPL-3.0 compliance review.

The current companion-app boundary avoids duplicating credentials or
pretending the native streaming engine is embedded. Do not copy or link
upstream GPL-3.0 implementation code into this repository without first
reviewing source provenance, dependency licenses, corresponding-source
obligations, and distribution terms.

## Validation status

- [x] Reviewed the official v2.0.2 release metadata and release notes.
- [x] Added a Flutter Cloud Gaming screen and dashboard entry.
- [x] Added Android intent bridge to launch package
      `com.rafaelngp.psbox`.
- [x] Added a link to the official release page.
- [ ] Verify launch on a physical Android device with PSBox installed.
- [ ] Verify the not-installed path and browser handoff on device.
- [ ] Verify app background/foreground and controller focus behavior on device.

No PSBox APK is bundled into this repository. No stream, Microsoft sign-in,
Remote Play session, or device-level launch has been claimed as tested.
