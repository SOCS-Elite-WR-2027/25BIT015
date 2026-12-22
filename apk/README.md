# apk/

Release artifacts are copied here after a build. Generated artifacts — do not edit by hand.

## Inventory (v1.1.0, built 2026-12-22)

| File | Size | ABI | versionCode | Signed with |
|---|---:|---|---|---|
| `Festivo-1.1.0.apk` | 57.8 MB | arm64-v8a + armeabi-v7a + x86_64 | 2 | Android **debug** cert |
| `Festivo-1.1.0.aab` | 56.3 MB | all (Play delivers per-device) | 2 | Android **debug** cert |
| `Festivo-1.0.0.apk` | 56.0 MB | arm64-v8a + armeabi-v7a + x86_64 | 1 | Android **debug** cert |
| `Festivo-1.0.0-arm64-v8a.apk` | 20.1 MB | arm64-v8a | 2001 | Android **debug** cert |
| `Festivo-1.0.0-armeabi-v7a.apk` | 18.0 MB | armeabi-v7a | 1001 | Android **debug** cert |
| `Festivo-1.0.0.aab` | 54.6 MB | all (Play delivers per-device) | 1 | Android **debug** cert |

All six carry `package = com.festivo.app`, `minSdk 24`, `targetSdk 36`. SHA-256:

- `Festivo-1.1.0.apk`: `B9DB32F3BC6FBFF745D3F6447C05A575A960F716F2DDB16543E49A8D047B2FD6`
- `Festivo-1.1.0.aab`: `D2D6F9AFA4AA36C142D32CF1BBEA7773F34F3E956C08B66A286A83395D764E6D`
- `Festivo-1.0.0.apk` (preserved): `26FFF9FF3A7739C531117959B39E490DCDAC09DB9DA99A2CA03E659EF0D6F4C8`

**v1.1.0 is the current build** — no login/signup and no AI chatbot; the app opens straight
into Home. The 2026-12-22 build adds the year-accurate festival calendar/countdown fixes,
the calendar Add Activity button geometry fix and the local editable profile. The 1.0.0
files are kept untouched for rollback.

Pick **one** APK per device. For split per-ABI builds of 1.1.0 run `--split-per-abi` and copy
the outputs with the new version name (the existing split APKs are 1.0.0).

## Rebuilding

```powershell
cd ..\Source-Code
flutter build apk --release                      # universal  -> app-release.apk
flutter build appbundle --release                # bundle     -> app-release.aab
flutter build apk --release --split-per-abi      # small APKs -> app-<abi>-release.apk

Copy-Item build\app\outputs\flutter-apk\app-release.apk    ..\apk\Festivo-1.1.0.apk
Copy-Item build\app\outputs\bundle\release\app-release.aab ..\apk\Festivo-1.1.0.aab
```

`--split-per-abi` does **not** overwrite `app-release.apk`.

## Installing

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install -r .\Festivo-1.1.0.apk
```

Or copy the file to the phone and open it from **Files / Downloads**, allowing
**Install unknown apps** when prompted.

## Signing

These artifacts are currently signed with the **Android debug certificate** because
`Source-Code/android/key.properties` does not exist. That is acceptable for sideload QA only.
Create a release keystore and rebuild before publishing — see
[../RELEASE_SIGNING.md](../RELEASE_SIGNING.md).

Because the signer changes, the first release-signed build requires an **uninstall** first
(`adb uninstall com.festivo.app`), which clears local plans, favourites and settings.
