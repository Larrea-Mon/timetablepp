# timetablepp

A simple, efficient Timetable app for personal use. 

## Building a release

Release builds are signed with an upload key that is never committed.

1. Create the keystore once, somewhere outside the repository, and keep a
   backup (without it, installed copies can't be updated):

   ```powershell
   New-Item -ItemType Directory -Force "$env:USERPROFILE\keys" | Out-Null
   keytool -genkeypair -v -keystore "$env:USERPROFILE\keys\timetablepp-upload.jks" -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

   `keytool` comes with the JDK (e.g. `C:\dev\jdk23\bin\keytool.exe`, or
   `jbr\bin\keytool.exe` inside Android Studio) and is often not on the PATH.

2. Create `android/key.properties` (git-ignored) pointing at it:

   ```properties
   storeFile=C:/Users/you/keys/timetablepp-upload.jks
   storePassword=...
   keyAlias=upload
   keyPassword=...
   ```

3. Build and install on a phone connected over USB:

   ```sh
   flutter build apk --release
   flutter install --release
   ```

   The APK is at `build/app/outputs/flutter-apk/app-release.apk`, ready to
   attach to a GitHub release.

## Privacy

Timetable++ works fully offline and doesn't collect any data. See the [privacy policy](PRIVACY.md).

## License

Released under the [MIT License](LICENSE.md).
