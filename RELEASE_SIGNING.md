# Festivo — Secure Android Release Signing

**Status of the artifacts currently in `apk/`:** they are signed with the **Android debug
certificate**, because `Source-Code/android/key.properties` does not exist. Gradle falls back to
`signConfigs.debug` in that case (see `Source-Code/android/app/build.gradle.kts`). This is fine for
sideloading and QA on your own devices, but **a Play Store upload and any production distribution
require a release keystore**.

Verify the current signer at any time:

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\build-tools\36.0.0\apksigner.bat" verify --print-certs `
  .\apk\Festivo-1.1.0.apk
# Expect: CN=Android Debug, O=Android, C=US   <-- NOT production-ready
```

---

## 1. Generate the upload keystore (one time, on a secure machine)

```powershell
keytool -genkeypair -v `
  -keystore "$env:USERPROFILE\keystores\festivo-upload.jks" `
  -alias festivo `
  -keyalg RSA -keysize 2048 `
  -validity 10000 `
  -storetype PKCS12
```

You will be prompted for:

- **keystore password** — long, unique, stored in a password manager
- **key password** — may be the same as the keystore password
- **name / organisation / city / country** — these become the certificate DN, e.g.
  `C=IN, O=Your Org, CN=Festivo Upload`

> `keytool` ships with the JDK. If it is not on `PATH`, run it from
> `%JAVA_HOME%\bin\keytool.exe` (the JDK that Gradle is using).

### Rules for the keystore

| Rule | Why |
|---|---|
| Store the `.jks` **outside the repository**, e.g. `C:\Users\<you>\keystores\` | `.gitignore` cannot protect a file that is already committed |
| Never commit `festivo-upload.jks`, `key.properties`, or any password | Git history is permanent; a leaked upload key lets attackers publish as you |
| Keep an **encrypted offline backup** (password manager + external drive) | Losing the key means you can never update your app again with that identity |
| Do **not** use the same keystore for other apps | Blast-radius containment |
| Prefer **Play App Signing** (see §5) | Google holds the app-signing key; you only hold the upload key |

---

## 2. Create `Source-Code/android/key.properties`

This path is already covered by `Source-Code/android/.gitignore` and the root `.gitignore`.
**Never** put the file anywhere else.

```properties
storePassword=<YOUR_STORE_PASSWORD>
keyPassword=<YOUR_KEY_PASSWORD>
keyAlias=festivo
storeFile=C:/Users/<you>/keystores/festivo-upload.jks
```

Notes:

- Use **forward slashes** (`C:/...`) in `storeFile`; Gradle resolves it with `file(...)`.
- The file is read by `android/app/build.gradle.kts` at configuration time:

  ```kotlin
  val keystorePropertiesFile = rootProject.file("key.properties")
  val hasReleaseSigning = keystorePropertiesFile.exists()
  ```

  As soon as the file exists, the `release` build type switches from the debug signer to
  `signConfigs.release` automatically — no Gradle code change is required.

### Lock down file permissions (Windows)

```powershell
icacls "$env:USERPROFILE\keystores\festivo-upload.jks" /inheritance:r /grant:r "$env:USERNAME:R"
icacls "Source-Code\android\key.properties" /inheritance:r /grant:r "$env:USERNAME:R"
```

### Confirm the file is ignored

```powershell
git check-ignore -v Source-Code/android/key.properties
# Should print a matching .gitignore rule. If it prints nothing -> STOP, do not commit.
git status --short | Select-String key.properties   # must return nothing
```

---

## 3. Build the signed release

```powershell
cd "Common-Template\Source-Code"

flutter pub get
flutter analyze
flutter test

flutter build apk --release
flutter build appbundle --release
```

Outputs (Gradle signs them during packaging):

- `build\app\outputs\flutter-apk\app-release.apk`
- `build\app\outputs\bundle\release\app-release.aab`

### Optional ABI-split APKs (much smaller, see BUILD_INSTRUCTIONS.md §5)

```powershell
flutter build apk --release --split-per-abi
```

> Split APKs get Flutter's derived `versionCode` values (`1001` / `2001` / `4001`) so they can be
> installed side-by-side with the universal APK. Ship only one of them to a given device.

---

## 4. Verify the signature before shipping

```powershell
$bt = "$env:LOCALAPPDATA\Android\Sdk\build-tools\36.0.0"

# 4a. Signature is valid and comes from YOUR certificate (not "Android Debug")
& "$bt\apksigner.bat" verify --print-certs .\apk\Festivo-1.1.0.apk

# 4b. Package identity
& "$bt\aapt2.exe" dump badging .\apk\Festivo-1.1.0.apk | Select-Object -First 1
# package: name='com.festivo.app' versionCode='2' versionName='1.1.0'

# 4c. Bundle (Play upload) — bundletool sanity check
& "$bt\apksigner.bat" verify --print-certs .\apk\Festivo-1.1.0.aab 2>$null
```

**Acceptance criteria**

- Signer DN is your organisation, **not** `CN=Android Debug, O=Android`.
- `name='com.festivo.app'`, `versionName='1.0.0'`, `versionCode='1'`.
- `apksigner verify` exits with code 0 and reports no warnings.

---

## 5. Google Play App Signing (recommended)

1. Create the app in Play Console → **Setup → App integrity → App signing**.
2. Play generates the **app-signing key** (held by Google).
3. You generate and register an **upload key** — this is the `festivo-upload.jks` above.
4. Upload the `.aab`; Play re-signs it with the app-signing key before distribution.
5. If the upload key is ever compromised, request a **reset of the upload key** from Play
   Console without losing the app listing (another reason to prefer Play App Signing).

**Enrollment keeps you safe from the classic failure mode**: an app signed with a *different* key
than the installed build cannot be updated in place — users must uninstall first and lose data.
Play App Signing removes that risk for store installs.

---

## 6. Rotating / migrating a leaked or lost key

| Situation | Action |
|---|---|
| Keystore lost, app **not** yet on Play | Generate a new one and rebuild — nothing is bound yet |
| Keystore lost, app **on Play, not** using Play App Signing | Contact Google Play support; a key reset may be possible but is not guaranteed |
| Upload key leaked, using Play App Signing | Play Console → *Reset upload key* (keeps app-signing key and listing intact) |
| Not using Play App Signing | Treat as an incident; you cannot silently change the signing key |

---

## 7. Pre-release signing checklist

- [ ] `festivo-upload.jks` exists **outside** the repo and is backed up in two places
- [ ] `android/key.properties` exists, is gitignored (`git check-ignore` passes), and is not staged
- [ ] No password appears in any committed file, doc, CI log, or screenshot
- [ ] `apksigner verify --print-certs` shows your DN, not `Android Debug`
- [ ] `aapt2 dump badging` shows `com.festivo.app` / `versionCode='1'`
- [ ] `flutter analyze` clean and `flutter test` passing
- [ ] A fresh install of the signed APK launches (uninstall the debug-signed build first —
      different signer = upgrade will be rejected by Android)
- [ ] Play App Signing upload key registered (if publishing to Play)

---

## 8. Debug vs release signing — why a reinstall is needed

The currently shipped `Festivo-1.1.0.apk` is debug-signed. The first release-signed build will
have a **different signer**, so Android refuses to install it over the top of the existing app:

```powershell
adb uninstall com.festivo.app     # removes local plans/favourites/preferences
adb install -r .\apk\Festivo-1.1.0.apk
```

Warn testers that uninstalling clears their local planner data, favourites and settings
(`SharedPreferences` are removed with the app). There is currently **no cloud backup of local
plans** unless Supabase sync is configured.
