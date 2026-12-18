# Bills & Renewals v0.11.0 (private Android pilot)

Free, local-only family reminders for renewals, document expiries and bills. No sign-in, network permission, advertising SDK, or server. Device alerts use Android's notification and alarm facilities; they are not push messages.

## What changed
- Use Home → Scan or import document for the full review. Check the detected amounts and identifiers before saving. Add → Scan or Import opens the same review. Scans attached from an existing reminder still use the date picker.
- English LSTM OCR and rules extract labelled GST values and deadlines. No filing, tax calculation, verification service or remote model. Input accuracy depends on layout. Process one document per import. One selected deadline creates one reminder. Multiple reminders share the original file. The last linked deletion removes it.
- The camera estimates brightness, contrast and page boundaries. A failed image read can retry with a corrected perspective. Highlighting needs first-pass OCR coordinates and may be absent for digital PDFs and rotated pages.
- Run bash tests/ocr-fixtures.sh for the JVM and desktop OCR suite. 187 checks passed. Android device testing pending for UI, linked storage, camera, alerts and upgrade.
- tests/fixtures/fictional-GST-invoice.pdf should give 25 March 2027 and INR 11800. The invoice date is 10 March 2027. gst-1.png has two independent sample deadlines. gst-2.png has a relative period only.
- Vehicle tax receipts use labelled tax end dates and date ranges. Review the suggestion against the original. A printed tax validity date is not a calculated statutory payment deadline.
- On Android 15 or newer the PDF reader tries embedded text before OCR. The first five pages are considered. Images with no readable date can retry rotated orientations. English date recognition remains local.
- Test with tests/fixtures/vehicle-tax-sample.pdf. Expect 31 March 2027, not the fitness date. Save both, reopen in Wallet and compare the original. Record the Android version, input method and label if this fails.
- Calendar-check launcher and notification icons. Add opens Speak, Type, Scan or Import. A scanned draft offers Save both, Save document only and Save reminder only. The last option discards the new scan. Editing an existing attachment preserves its previous file unless replaced.
- Speech previews depend on partial results from the installed recognizer. Review the proposed text and time before saving. Timed reminders offer Done, Snooze and Reschedule in the notification.
- Warm Hearth dashboard, active profile, daily tasks and a five-tab navigation bar.
- Add a custom task with a date and optional local time. On Android 12+ with an installed on-device recognizer, Speak a reminder accepts short commands in English or Hindi. Check the suggested task, time and recurrence before saving. Typed input works without speech support.
- Settings controls household briefings at 08:00 and 21:00 local time. Lock screen titles are hidden by default. Android controls delivery and lock screen visibility.
- Camera and local JPG, PNG or PDF imports are staged in private cache before English OCR. Local files up to 12 MiB and five PDF pages are scanned. Verify suggested dates before saving. Save document only stores the original privately and creates no active alert. From Wallet you can open the file or attach a reminder. Profiles are filters on the same phone.
- Settings shows permission and the next regular alert estimate, plus an instant notification and a separate two-minute scheduled test. The test creates no due-item record and uses Android's alarm delivery, not a timer inside the app. Dismiss/switch away normally; Android may delay the alert. A phone reboot reschedules from saved state after unlocking. Force Stop can prevent notification delivery.
- Records remain device-only. Uninstalling or clearing storage deletes them; there is no export/restore in this version. Test with fictional files before relying on it for real deadlines.

## Upgrade
Use the signed v0.11 pilot APK over v0.10 (do not uninstall). It keeps the same package identifier and signing certificate and increments the version code. A re-signed build will not replace the existing installation. The private signing key is not part of this source archive.

## Build and checks
- The Android source tree and test scripts are inside `Bills-and-Renewals-Android-Project-v0.11.zip`; the repository root does not contain the `app/` or `tests/` directories. Extract the archive to a separate temporary directory before building or testing:
  ```bash
  source_dir="$(mktemp -d)"
  unzip -q Bills-and-Renewals-Android-Project-v0.11.zip -d "$source_dir"
  cd "$source_dir"
  ```
- Android SDK Platform 35 and Build Tools 35.0.0; JDK 17 or later; Bash, unzip and zip. From the extracted source directory, run `./build-apk.sh` or use Gradle 8.x with the Android plugin in build.gradle. Set `ANDROID_HOME`, or set `KEEP_BUILD_TOOLS` and `KEEP_ANDROID_JAR` explicitly. Set `KEEPSURE_DEBUG_KEYSTORE` to the original signing key only for in-place pilot updates; a newly generated debug key is for fresh test installs.
- From the extracted source directory, run `tests/run.sh` for pure Java checks covering deadlines, reminder times, test alert policy, profile scopes and scan parsing.
- From the extracted source directory, run `tests/ocr-fixtures.sh`; it uses desktop Tesseract, the bundled language data and Poppler to test JPEG/PNG/PDF content and date crops. This does not certify Android camera, JNI or alarms.
- Device acceptance: install over v0.10 without uninstalling and inspect existing records; in airplane mode import the fictional utility PDF from Downloads (only 7 July 2027 is the payment due date), try the image formats and photograph the sample; for the motor sample compare the two dates to their policy labels; confirm before saving. Try a renewal and a bill under separate profiles. Settings → Device notifications → send the instant test, then schedule a test and leave the app without force-stopping. Repeat while rebooting once and unlocking before checking. If the scanner says it couldn't start or the notification doesn't arrive, report that exact message and Android version, without sharing any real bill or policy.
