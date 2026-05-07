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
- Certificate: `3rd Party Mac Developer Installer`, if producing `.pkg` locally.
- A Mac App Store provisioning profile for this Bundle ID, if your signing flow requires it.
- Xcode command line tools fully initialized.

Current machine blockers observed during preparation:

- `security find-identity -p codesigning -v` returned `0 valid identities found`.
- `xcodebuild -list` failed because Xcode could not load `IDESimulatorFoundation` and suggested `xcodebuild -runFirstLaunch`.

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
APP_STORE_SIGNING_IDENTITY="Apple Distribution: Your Name (TEAMID)" \
APP_STORE_INSTALLER_IDENTITY="3rd Party Mac Developer Installer: Your Name (TEAMID)" \
./script/package_app_store.sh
```

If you have a provisioning profile:

```bash
APP_STORE_PROVISIONING_PROFILE="/path/to/profile.provisionprofile" \
APP_STORE_SIGNING_IDENTITY="Apple Distribution: Your Name (TEAMID)" \
APP_STORE_INSTALLER_IDENTITY="3rd Party Mac Developer Installer: Your Name (TEAMID)" \
./script/package_app_store.sh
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
3. Upload `dist/app-store/VamosAgachar.pkg` with Transporter.
4. Fill screenshots, description, privacy, age rating, support URL, and review notes.

## App Review Notes Draft

Vamos Agachar is a menu bar timer that reminds users to do squats every hour during a user-configured daily time window. The app can optionally open at login, controlled by a visible toggle in Settings. It does not collect personal data, does not require a network connection, and stores only local preferences such as start time, end time, pause state, and launch-at-login status.
