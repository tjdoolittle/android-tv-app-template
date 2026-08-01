# Android TV App Template

A ready-to-ship starting point for **Android TV / Google TV** apps. Clone it and you
get a buildable leanback app plus the whole delivery pipeline already wired up:

- 📺 Minimal TV app — leanback launcher entry, D-pad-navigable screen, adaptive icon + TV banner
- 🔏 **Release signing** via a gitignored `keystore.properties` (unsigned-safe on fresh clones)
- 🤖 **GitHub Actions** — builds a debug APK on every push, and a **signed release** attached to a GitHub Release on every `v*` tag
- ⚡ **One-command sideload** — `install` / `uninstall` scripts (PowerShell + bash) that connect over ADB, install, and launch
- 🧱 Committed Gradle wrapper + `.gitattributes` so it builds identically everywhere

## Use this template

Click **“Use this template”** on GitHub (or clone), then:

### 1. Rename the package

Replace `com.example.tvapp` everywhere with your own:

- `app/build.gradle.kts` → `namespace` and `applicationId`
- move `app/src/main/java/com/example/tvapp/` to your package path + update the `package` line in `MainActivity.kt`
- `$Pkg` / `PKG` in `install.*` and `uninstall.*`

### 2. Build

Open in **Android Studio** and Run, or from the CLI:

```bash
./gradlew assembleDebug
```

### 3. Sideload to a TV

Enable Developer options + debugging on the TV, then:

```bash
# Windows
.\install.ps1 <TV_IP>
# macOS / Linux
./install.sh <TV_IP>
```

Newer Google TV uses **Wireless debugging** (pair first): `adb pair <ip>:<pairPort> <code>`,
then pass the connect port, e.g. `.\install.ps1 <ip>:<connectPort>`.

### 4. Signed releases (optional)

Local: copy `keystore.properties.example` → `keystore.properties`, generate a keystore
(command is in that file), then `./gradlew assembleRelease`.

CI: add repo secrets `KEYSTORE_BASE64` (`base64 -w0 release.keystore`), `KEYSTORE_PASSWORD`,
`KEY_ALIAS`, `KEY_PASSWORD`. Then cut a release:

```bash
git tag v1.0 && git push origin v1.0
```

The signed APK appears on the repo’s Releases page.

## Toolchain

AGP 8.7.3 · Kotlin 1.9.25 · Gradle 8.14.3 · compileSdk 34 · minSdk 21 · JDK 17.

## Project layout

```
app/src/main/
├── AndroidManifest.xml        # leanback launcher entry
├── java/.../MainActivity.kt   # your starting screen
└── res/                       # layout, values, adaptive icon, TV banner
.github/workflows/             # build.yml (CI) + release.yml (release-on-tag)
install.* / uninstall.*        # ADB sideload helpers
```
