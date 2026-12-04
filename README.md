# NightFox FPS

**NightFox FPS** is an original mobile-first 3D arena FPS prototype made with Godot 4.3.

## Included in this starter build
- First-person 3D movement and mouse look (desktop testing)
- Android touch look and a basic left-side movement pad
- Center crosshair
- Two fictional energy weapons with a weapon-switch animation
- Magazine reload animation and ammo/reserve counter
- Hitscan target practice and score counter
- Procedurally built enclosed arena with cover, lanes and raised platform
- GitHub Actions workflow for Android debug APK artifacts

## Engine
Godot 4.3, Compatibility renderer. The project intentionally uses procedural placeholder geometry so it can be opened without downloading copyrighted game assets.

## Open and test
1. Install Godot 4.3.
2. Import this folder using **Import** in Godot Project Manager.
3. Open the project and press **F6/F5**.
4. Desktop: WASD to move, mouse to look, left click to fire, R to reload, Q to switch weapon, Space to jump.
5. Android: export using an installed Android build template and SDK. Touch the right side to look; use the on-screen action buttons.

## Build APK with GitHub
1. Create a GitHub repository and upload the contents of this folder to its root.
2. In GitHub, open **Actions** and run **Build Android APK** (or push to `main`).
3. Download the `NightFoxFPS-Android` artifact from the workflow run.

### Important Android export setup
Godot's Android export templates and Android SDK/JDK must be available to the build environment. The workflow installs Java 17, Android SDK Platform 34 / Build Tools 34.0.0, the official Godot 4.3 binary, and matching Android export templates automatically. It creates a temporary debug keystore for CI builds. For a signed release APK, configure a keystore securely with GitHub Actions secrets; never commit signing keys or passwords.

## Current prototype limitations
This is a playable foundation, not a finished CS2-scale game. It currently has placeholder geometry, basic target bots, no multiplayer, no sound pack, no polished character rigs, and no optimized imported map/weapon assets. The included weapons are fictional energy blasters, not replicas of real firearms. Next milestones: proper mobile joystick, bot navigation/AI, original character models, sound and effects, map polish, settings, performance profiling, and multiplayer architecture.

## Asset licensing
Only add 3D models, textures, maps, fonts, and audio that you created or that have licenses permitting redistribution in an APK and source repository. Keep each asset's license/attribution in `ASSET_LICENSES.md`.


## GitHub Actions export note (v4)
The Android preset uses Godot's standard Android export templates (`gradle_build/use_gradle_build=false`).
This avoids requiring a project-local `android/build` Gradle template, which caused the
"Android build template not installed in the project" export error. The workflow installs
the matching Godot 4.3 templates into the exact versioned export-template directory and
checks `android_source.zip`, `android_debug.apk`, and `android_release.apk` before export.


### GitHub Actions Android SDK requirements
The workflow installs Android Platform 34, Build Tools 34.0.0, Platform-Tools, NDK 23.2.8568313, and CMake 3.10.2.4988404 for the Godot 4.3 Android exporter.


### Android texture compression
The project enables ETC2/ASTC texture import for Android export. This is required by the Godot 4.3 Android exporter.
