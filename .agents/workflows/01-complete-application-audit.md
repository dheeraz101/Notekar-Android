# Workflow 01: Complete Application Audit

> **Command**: `/app-audit`  
> **Objective**: Conduct an exhaustive health, architecture, lint, and security assessment across the Notekar codebase before any major release or architectural phase.

---

## 1. Preconditions
- Clean Git working tree (`git status` shows no uncommitted files).
- Current branch is documented or switched to a dedicated audit branch.
- Flutter SDK and Android SDK are reachable on PATH.

---

## 2. Execution Steps

### Step 1: Architecture & Dependencies Scan
1. Inspect `pubspec.yaml` and `pubspec.lock`. Verify all packages comply with license requirements (MIT, BSD, Apache 2.0).
2. Check for deprecated packages or mismatched SDK constraints:
   ```powershell
   flutter pub outdated
   ```
3. Verify Android Gradle configuration (`android/build.gradle.kts`, `android/app/build.gradle.kts`) for SDK compatibility (`compileSdk = 36`, `targetSdk = 35`, Java 17).

### Step 2: Static Analysis & Lint Audit
Run strict static analysis across both Dart and Kotlin codebases:
```powershell
flutter analyze --fatal-infos --fatal-warnings
```
- Capture all warnings, info hints, or deprecations.
- Target: **0 errors, 0 warnings, 0 fatal infos**.

### Step 3: Code Formatting Check
Verify formatting conformity with standard Dart style:
```powershell
dart format --output=none --set-exit-if-changed lib/ test/
```

### Step 4: Automated Test Suite Audit
Execute the entire test battery:
```powershell
flutter test
```
- Count total passing tests and verify test execution time.
- Identify any flaky, skipped, or slow tests.

### Step 5: Android Native Layer Audit
1. Verify `AndroidManifest.xml` permissions:
   - Ensure only declared permissions exist (`RECEIVE_BOOT_COMPLETED`, `VIBRATE`, `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `CAMERA`).
   - Confirm zero internet permissions (`android.permission.INTERNET` must NOT be present).
2. Verify all dynamic BroadcastReceivers explicitly pass `Context.RECEIVER_EXPORTED` or `Context.RECEIVER_NOT_EXPORTED` on API 33+.
3. Check notification small icon vector asset (`ic_stat_notekar`).

### Step 6: Security & Air-Gap Audit
1. Search codebase for any remote HTTP/HTTPS network calls, WebSocket connections, or third-party analytics imports.
2. Verify encrypted vault implementation adheres to PBKDF2 (>= 100k iterations) and AES-256-GCM.

---

## 3. Safeguards & Abort Conditions
- If `flutter analyze` reports fatal errors, stop and report the exact locations before modifying anything.
- If any test fails, do not proceed to release or feature development until the regression is isolated.
- If uncommitted changes exist, stash them before auditing.

---

## 4. Completion Criteria
- An audit report artifact is produced summarizing:
  - Repository health score.
  - Dependency status.
  - Static analysis pass status.
  - Test suite pass count and runtime.
  - Native Android and security verification.
