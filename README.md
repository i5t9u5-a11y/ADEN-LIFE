# ADEN LIFE

A lightweight Godot 4 Android driving prototype using GDScript and the Mobile renderer.

## Cloud APK build

Push this project to GitHub. The **Android debug APK** workflow builds the project and uploads `ADEN-LIFE-debug.apk` as a downloadable workflow artifact. It uses Godot 4.8 and the matching Android export templates.

The workflow creates a debug APK for sideloading and testing. It does not create a Play Store release or contain release-signing credentials.

## Prototype controls

- Keyboard: W/A/S/D or arrow keys; Space to brake; Shift for handbrake.
- Touchscreen: on-screen steering, throttle, brake, reverse, and drift buttons.

The current scene uses primitive meshes and generated geometry only; no paid assets or plugins are required.
