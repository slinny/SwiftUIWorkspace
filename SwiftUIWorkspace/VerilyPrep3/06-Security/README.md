# 06 — Security and PHI on iOS

Verily builds regulated health software. Security questions are not a formality
here, and "I'd put it in UserDefaults" ends the interview.

## The five rules

1. **Secrets go in the Keychain, never `UserDefaults`.** `UserDefaults` is a
   plist in the app container, readable from a backup and from a jailbroken
   device.
2. **Use the right accessibility class.** For tokens that background sync needs:
   `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`. For data that should only
   be available while unlocked: `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`.
   `ThisDeviceOnly` prevents migration to a new device via backup.
3. **Do not log PHI.** No names, MRNs, dates of birth, lab values, or tokens in
   `print`, `os_log`, crash reports, or analytics. Log identifiers and counts.
4. **Blur the app snapshot.** iOS captures the screen when the app backgrounds.
   Cover sensitive views in `scenePhase == .inactive`.
5. **Encrypt at rest with the OS, not a home-grown cipher.** Use
   `.completeFileProtection` for local files. Do not roll your own AES wrapper.

## Keychain accessibility classes

| Class | Available | Migrates with backup | Use for |
|---|---|---|---|
| `WhenUnlocked` | Device unlocked | Yes | Low-risk convenience secrets |
| `WhenUnlockedThisDeviceOnly` | Device unlocked | No | Session tokens, device-bound keys |
| `AfterFirstUnlock` | After first unlock | Yes | Background refresh tokens |
| `AfterFirstUnlockThisDeviceOnly` | After first unlock | No | **Default choice for auth tokens** |
| `WhenPasscodeSetThisDeviceOnly` | Passcode set + unlocked | No | Highest-sensitivity keys |

The trade-off to state out loud: `AfterFirstUnlock` is needed for background
sync, but it means the item is readable whenever the device has been unlocked
once since boot. If background access is not required, use
`WhenUnlockedThisDeviceOnly`.

## PHI logging rules

```swift
// Wrong
print("Loaded labs for \(patient.name): \(labs)")

// Right
logger.debug("Loaded \(labs.count) lab results for patient \(patient.id, privacy: .private)")
```

`os.Logger` supports `privacy: .private` so values are redacted in release
logs. Use it. Also redact the `Authorization` header in any network logger, and
disable body logging in release builds entirely.

## Screen capture and backgrounding

```swift
@Environment(\.scenePhase) private var scenePhase

.overlay {
    if scenePhase != .active {
        Rectangle().fill(.ultraThinMaterial)
            .ignoresSafeArea()
    }
}
```

Also set `UIApplication.shared.isIdleTimerDisabled = false` (the default) and
consider `UITextField.isSecureTextEntry` for anything sensitive.

## App Transport Security

- Do not add `NSAllowsArbitraryLoads`. If a test server needs HTTP, scope an
  exception to that domain only, and remove it before shipping.
- Pin certificates only if you can support rotation. Bad pinning causes
  outages that look like "the app is broken" to users.

## Jailbreak / tampering

Say this carefully: detection is best-effort, not a security boundary. A
determined attacker on a compromised device wins. The real controls are
server-side authorization, short-lived tokens, and not storing what you do not
need. Mentioning that nuance scores better than claiming you can detect
jailbreak reliably.

## Biometric gating

For "unlock the app with Face ID":

1. Store the secret in the Keychain with an access-control flag:
   `SecAccessControlCreateWithFlags(..., .biometryCurrentSet, ...)`.
2. Read it with `kSecUseAuthenticationContext` and a
   `LAContext` you have already evaluated.
3. Handle `errSecUserCanceled` and `errSecAuthFailed` distinctly. Do not fall
   back to a passcode prompt unless the product says so.
4. `biometryCurrentSet` invalidates the item when the enrolled biometrics
   change. That is the behaviour you want.

## The 45-second answer

> Tokens and any long-lived secrets go in the Keychain with
> `AfterFirstUnlockThisDeviceOnly`, so background sync works but the item never
> migrates to another device. Local files use complete file protection. Logs use
> `os.Logger` with private interpolation and never contain PHI or the
> Authorization header. The app covers its content when it backgrounds, because
> iOS snapshots the screen. ATS stays on; I would scope any exception to a
> single host. And I would say plainly that jailbreak detection is best-effort —
> authorization belongs on the server.

## Questions they ask next

- "Where does the refresh token live?" → Keychain, `AfterFirstUnlockThisDeviceOnly`.
- "What happens on logout?" → delete the item, clear the cache, cancel in-flight
  requests, and scope the sync queue per user.
- "How do you stop PHI reaching Crashlytics?" → redact at the logging boundary;
  never pass models to the crash logger.
- "Is the Keychain encrypted?" → yes, by the OS, tied to the device passcode and
  the Secure Enclave.
- "What about screenshots?" → detect `scenePhase != .active` and cover the UI.
