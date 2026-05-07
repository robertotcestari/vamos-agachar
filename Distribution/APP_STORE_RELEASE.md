# Vamos Agachar: Mac App Store Release

This project is prepared for Mac App Store distribution, but the final upload requires local Apple Developer credentials.

## What Is Ready

- App bundle metadata with version/build/category.
- App Sandbox entitlement.
- App icon generation from `Assets/AppIcon/app-icon-master.png`, sourced from Streamline `Squat Pose`.
- Release app bundle script.
- Optional signing/package script for App Store certificates.
- Developer ID signing/notarization script for direct distribution outside the Mac App Store.
- Codex local run script still works for development.

## Two Different Apple Distribution Paths

Clinicar Notes uses a Developer ID signing/notarization flow. That is the right
path for distributing a `.app`, `.zip`, or `.dmg` directly from your own site,
outside the Mac App Store.

The Mac App Store path is different: Apple expects a signed installer package
for App Store Connect, normally using App Store distribution/installer
certificates rather than only Developer ID certificates.

## Local Apple Requirements For Mac App Store

Install and configure:

- Apple Developer Program membership.
- A Mac App Store app record in App Store Connect.
- Bundle ID: `com.robertotcestari.VamosAgachar`, or update scripts/config to your final Bundle ID.
- Certificate: `Apple Distribution`.
- Certificate: `Mac Installer Distribution`, if producing `.pkg` locally. Older tooling may display this as `3rd Party Mac Developer Installer`.
- A Mac App Store provisioning profile for this Bundle ID, if your signing flow requires it.
- Xcode command line tools fully initialized.

Current machine status observed during preparation:

- Xcode is now initialized and `xcodebuild -list` sees the `VamosAgachar` scheme.
- `xcodebuild -scheme VamosAgachar -destination platform=macOS build` succeeds.
- In the Codex shell, `security find-identity -p codesigning -v` still returned `0 valid identities found`, but the same machine successfully signed/notarized via Terminal using the Developer ID flow.

## Diagnose App Store Readiness

Create a local ignored `.env.appstore` file based on `.env.appstore.example`,
then run:

```bash
./script/diagnose_app_store_readiness.sh
```

This checks Xcode, visible code-signing identities, expected App Store
identities, provisioning profile path, release build, bundle metadata, and pkg
signature if a pkg is produced.

## Build A Release App Bundle

```bash
./script/package_app_store.sh
```

This creates:

```text
dist/app-store/VamosAgachar.app
```

Without signing identities, the script still produces an unsigned release bundle for inspection.

## Sign And Notarize Like Clinicar Notes

Create a local ignored `.env.signing` file based on `.env.signing.example`, or
export the same variables in your shell. Then run:

```bash
./script/package_developer_id.sh
```

This script defaults to the same Team ID/identity family used by Clinicar Notes:

```text
Trilhante Educacao Ltda (3MVPY5WN47)
```

It creates:

```text
dist/developer-id/VamosAgachar.app
dist/developer-id/VamosAgachar.zip
```

If notarization credentials are present, it submits the ZIP to Apple and staples
the ticket to the `.app`.

## Sign And Package For App Store

After installing certificates, run:

```bash
./script/package_app_store.sh
```

The script loads `.env.signing` first and `.env.appstore` second, so App Store
specific values can override the Developer ID defaults without touching secrets
in Git.

Example `.env.appstore`:

```dotenv
APP_STORE_PROVISIONING_PROFILE="/path/to/profile.provisionprofile" \
APP_STORE_SIGNING_IDENTITY="Apple Distribution: Your Name (TEAMID)" \
APP_STORE_INSTALLER_IDENTITY="Mac Installer Distribution: Your Name (TEAMID)"
```

This additionally creates:

```text
dist/app-store/VamosAgachar.pkg
```

## Validate Locally

```bash
codesign -dvvv --entitlements :- dist/app-store/VamosAgachar.app
spctl -a -vv dist/app-store/VamosAgachar.app
pkgutil --check-signature dist/app-store/VamosAgachar.pkg
```

## Upload

Use Transporter or `xcrun altool`/App Store Connect workflows after Xcode credentials are configured. The practical no-drama route is:

1. Create the app record in App Store Connect.
2. Confirm Bundle ID and SKU.
3. Validate `dist/app-store/VamosAgachar.pkg` with `./script/validate_app_store_upload.sh`.
4. Upload `dist/app-store/VamosAgachar.pkg` with `./script/upload_app_store.sh` or Transporter.
5. Fill screenshots, description, privacy, age rating, support URL, and review notes.

Provider discovered locally:

```text
Provider: Trilhante Educacao Ltda
Provider public ID: 24e2f3ee-d98a-4594-a5b7-09a1ed631932
WWDR Team ID: 3MVPY5WN47
```

The macOS app record was created with:

```text
Name: Vamos Agachar
Bundle ID: com.robertotcestari.VamosAgachar
SKU: vamos-agachar-mac
Platform: macOS
Primary language: Portuguese (Brazil) or English (US)
```

The App Store package upload succeeded:

```text
Delivery UUID: 44b5e931-ad99-48b2-a080-073deb29813a
Build status: VALID_BINARY
Import status: VALID
Audience: APP_STORE_ELIGIBLE
```

The validation/upload warning about TestFlight is expected for the current
package because it does not embed a provisioning profile. The build is still
eligible for App Store distribution.

## App Review Notes Draft

Vamos Agachar is a menu bar timer that reminds users to do squats every hour during a user-configured daily time window. The app can optionally open at login, controlled by a visible toggle in Settings. It does not collect personal data, does not require a network connection, and stores only local preferences such as start time, end time, pause state, and launch-at-login status.
