# Festivo Android Build & Installation Instructions

## Application Metadata

- **Application Name**: Festivo
- **Application ID**: `com.festivo.app`
- **Version**: `1.1.0` (versionCode `2`)
- **Framework**: Flutter 3.50.3 / Dart 3.14.3
- **Android SDK**: API 36 (core library desugaring enabled for `flutter_local_notifications`)

## 1. Release Signing

If `Source-Code/android/key.properties` does not exist, Gradle falls back to debug signing so
you can install and test the release APK immediately. **The artifacts currently in `apk/` are
debug-signed.**

For production / Play Store, follow **[RELEASE_SIGNING.md](RELEASE_SIGNING.md)** — it covers
keystore generation outside the repo, `key.properties` permissions, `git check-ignore`
verification, `apksigner` checks, Play App Signing, and the reinstall requirement when the
signer changes.

Quick version:

1. Generate an upload keystore **outside** the repository:
   ```powershell
   keytool -genkeypair -v -keystore "$env:USERPROFILE\keystores\festivo-upload.jks" `
     -alias festivo -keyalg RSA -keysize 2048 -validity 10000 -storetype PKCS12
   ```
2. Create `Source-Code/android/key.properties` (already gitignored):
   ```properties
   storePassword=YOUR_STORE_PASSWORD
   keyPassword=YOUR_KEY_PASSWORD
   keyAlias=festivo
   storeFile=C:/path/to/festivo-upload.jks
   ```
3. Rebuild — Gradle switches to the release signer automatically.

## 2. Build Release APK

From `Common-Template/Source-Code`:

```powershell
flutter pub get
flutter build apk --release
```

With the optional Supabase backend enabled:

```powershell
flutter build apk --release `
  --dart-define=FESTIVO_SUPABASE_URL=https://YOUR_PROJECT.supabase.co `
  --dart-define=FESTIVO_SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY
```

Output:
- `Source-Code/build/app/outputs/flutter-apk/app-release.apk`
- Copied to `Common-Template/apk/Festivo-1.1.0.apk`

## 3. Build Release App Bundle (AAB)

```powershell
flutter build appbundle --release
```

Output:
- `Source-Code/build/app/outputs/bundle/release/app-release.aab`
- Copied to `Common-Template/apk/Festivo-1.1.0.aab`

## 4. Install APK on an Android Device

### Via USB (`adb`)
```powershell
adb install -r "Common-Template/apk/Festivo-1.1.0.apk"
```

### Direct Install on Phone
1. Copy `Festivo-1.1.0.apk` to your Android phone.
2. Open it from **Files / Downloads**.
3. Allow **Install unknown apps** if prompted.
4. Tap **Install** → **Open**.
5. When prompted, allow **Notifications** to receive 7-day, 3-day, and 1-day festival reminders (`Asia/Kolkata`).

> Installing a differently-signed build over an existing one fails — uninstall first
> (`adb uninstall com.festivo.app`), which clears local plans, favourites and settings.

## 5. Size-Optimized Build (ABI splits)

The universal APK carries three copies of the native runtime (`libflutter.so` +
`libapp.so`), so it is ~56 MB. `--split-per-abi` produces one APK per ABI:

```powershell
flutter build apk --release --split-per-abi
```

| Output | Size | versionCode |
|---|---:|---|
| `flutter-apk/app-arm64-v8a-release.apk` | 20.1 MB | 2001 |
| `flutter-apk/app-armeabi-v7a-release.apk` | 18.0 MB | 1001 |
| `flutter-apk/app-x86_64-release.apk` | 21.4 MB | 4001 |

- `app-release.apk` (universal, versionCode 2) is **not** overwritten by this command.
- Flutter derives the split `versionCode`s so the variants can coexist; ship **one** per device.
- Almost every phone in use today is `arm64-v8a` — distribute that one for sideloading.
- The **AAB** already avoids this problem on Play: Google delivers only the device's ABI.

Further reduction (`--obfuscate --split-debug-info=...`, `minifyEnabled`) is *not* applied,
because it cannot be validated without a device. See IMPLEMENTATION_PLAN.md §I.

## 6. Verify Before Shipping

```powershell
$bt = "$env:LOCALAPPDATA\Android\Sdk\build-tools\36.0.0"

flutter analyze          # must report: No issues found
flutter test             # must report: All tests passed (11 tests)

& "$bt\aapt2.exe" dump badging .\apk\Festivo-1.1.0.apk | Select-Object -First 1
# package: name='com.festivo.app' versionCode='2' versionName='1.1.0'

& "$bt\apksigner.bat" verify --print-certs .\apk\Festivo-1.1.0.apk
```

Confirm the signer DN is **your** organisation once `key.properties` exists; `CN=Android Debug`
means production signing is still outstanding.
