# Lost & Found

## Android development on Windows

If Flutter reports that plugins require symlink support, run these commands
from the project root in PowerShell. The first line skips Windows desktop
plugin links for this terminal session. Android plugins stay enabled.

```powershell
$env:FLUTTER_WINDOWS = 'false'
flutter pub get
flutter test
flutter build apk --debug
```

For Windows desktop builds, enable Developer Mode in Windows Settings
(`Start-Process ms-settings:developers`) and open a fresh terminal.

### Google Maps

Add `MAPS_API_KEY=your_key_here` to the existing `android/local.properties`.
Keep the SDK paths in that file. Use a key configured for Maps SDK for Android
and the app's package (`com.example.l_f_app`) and signing certificate.
Keep the key out of Git and rebuild after changing it.

### USB device with a local backend

With Spring Boot on port 8080 and MinIO on port 9000, connect one authorized
Android device and run these commands in the same terminal.

```powershell
adb devices
adb reverse tcp:8080 tcp:8080
adb reverse tcp:9000 tcp:9000
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8080
```

## Location privacy demo

Use the Spring Boot backend with migration `V33__item_location_privacy.sql`.
Older servers cannot remove saved coordinates when a report is set to Hidden.

Start Docker Desktop. In the backend folder, run the two-account integration
test before rebuilding the app service. The test uses disposable containers.
Use your normal Compose environment for the rebuild. Flyway V33 runs at startup.

```powershell
.\mvnw.cmd "-Dtest=ItemFlowIntegrationTest#locationPrivacyAcrossTwoAccounts" test
docker compose --profile app up -d --build --wait app
```

V33 keeps valid existing coordinate pairs as approximate and clears incomplete
or invalid pairs. Hidden reports store neither coordinate. Closing or returning
an approximate report hides its public area. Reopening restores the area unless
the owner removed it. Hiding a location cannot recall information seen earlier.

For the USB demo, run the two reverse commands above. From the Flutter folder,
install the locally built ARM64 debug APK with
`adb install -r .\build\presentation\lost-found-arm64-debug.apk`, then open
the app. For a new build, use the Flutter run command above.

1. As reporter A, create a found wallet with a fictional storage location.
   Pick a public campus area and show the shaded preview.
2. With account B, open the report and map. Confirm an area appears without
   an exact pin or the private storage text. Tap the circle to open the card.
3. As A, edit the report, choose Hidden and save. Refresh B's list and
   reopen the report. The listing should remain searchable without a map.
4. Pick an area again and close the report. Refresh B's map and verify
   the area disappears. Repeat for a returned item through chat.
5. With GPS permission denied, verify manual map selection and hidden
   reporting still work.
