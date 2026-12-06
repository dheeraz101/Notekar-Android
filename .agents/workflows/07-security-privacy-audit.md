# Workflow 07: Security & Air-Gap Audit

> **Command**: `/security-audit`  
> **Objective**: Verify NoteKar's air-gapped sovereign architecture, zero-telemetry guarantee, cryptographic strength, and Android IPC security.

---

## 1. Preconditions
- Access to the full repository source (`lib/`, `android/`, `pubspec.yaml`).
- Git working tree clean.

---

## 2. Audit Checklist & Verification Steps

### Step 1: Zero-Telemetry & Air-Gap Verification
1. Scan all Dart source code for remote network calls:
   - Search for `http.`, `HttpClient`, `Dio`, `WebSocket`, or URL schemes.
   - Confirm only user-requested update checking (if opted in) uses network.
2. Verify package dependencies in `pubspec.yaml`:
   - Confirm absence of `firebase_core`, `firebase_analytics`, `google_mobile_ads`, `mixpanel_flutter`, `sentry_flutter`, or Facebook SDKs.
3. Verify Android permissions in `android/app/src/main/AndroidManifest.xml`:
   - Confirm `android.permission.INTERNET` is NOT declared in main manifest.

### Step 2: Cryptographic Vault Verification
1. Inspect `vault_encryption_service.dart`:
   - Key derivation algorithm: Must be **PBKDF2 with HMAC-SHA256**.
   - Iteration count: Must be **>= 100,000**.
   - Salt: Must be a **16-byte cryptographically secure random value** (`Random.secure()`).
   - Cipher: **AES-256-GCM** with 12-byte IV and 128-bit authentication tag.
2. Verify encrypted file extension: `.notekar-vault`.
3. Test vault encryption & decryption cycle:
   ```powershell
   flutter test test/vault_encryption_service_test.dart
   ```

### Step 3: Biometric & Local Storage Security
1. Verify `FlutterSecureStorage` is used for master keys and PIN hashes.
2. Confirm plaintext passwords or PINs are NEVER written to `SharedPreferences` or Isar entities.
3. Verify Android `data_extraction_rules.xml` and `backup_rules.xml`:
   - Sensitive encrypted keys must be excluded from unencrypted cloud backups (`exclude domain="sharedpref" path="FlutterSecureStorage.xml"`).

### Step 4: Android IPC & BroadcastReceiver Export Flags
1. Inspect all `<activity>`, `<service>`, and `<receiver>` elements in `AndroidManifest.xml`:
   - Components with `<intent-filter>` must explicitly declare `android:exported="true"` or `android:exported="false"`.
   - Internal receivers (e.g. `ReminderReceiver`, `AutomationBroadcastReceiver`) must be `android:exported="false"` unless intended for system broadcast consumption.
2. Check dynamic registrations in Kotlin:
   - Must specify `ContextCompat.RECEIVER_NOT_EXPORTED` for app-internal broadcasts, or `ContextCompat.RECEIVER_EXPORTED` for system events on API 33+.

---

## 3. Safeguards
- Any finding that introduces unauthorized network communication is an immediate P0 blocker.
- Any finding of hardcoded keys or weak ciphers (e.g. DES, AES-ECB) must be patched immediately.

---

## 4. Completion Criteria
- Security audit log generated.
- Cryptographic vault test passes 100%.
- Zero third-party telemetry confirmed.
- Android IPC exports confirmed secure.
