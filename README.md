# Gentle Cues

A quiet Flutter app for exploring everyday body language, words, tone and conversation. Each of the 34 short lessons separates what you can observe from what you might assume. You can change one detail, compare two responses, save a useful phrase or move on. There are no scores, timers or streaks.

![Two friends talking at a café. The listener holds a cup and looks towards the window.](assets/scenes/cafe.png)

## Try the café scene

Open **Explore moment** from Home, or search for **A glance away** in the Library. Press **Play**. The speaker gestures as the listener’s eyes move first and their head follows. Their hands stay on the cup. What happens next matters. Compare **A question** with **A bus arrives**.

* Pause, scrub through the 4.5-second scene, replay or tap **1×** to switch to half speed.
* Use the magnifying glass for a closer view of both faces. **Eyes shift** stops just before the head follows.
* **Reduce motion** uses the original still pictures. **Hide illustrations** keeps the full scene in words. Both settings apply throughout the app.
* The animation is silent, starts only on request and stops after one pass. This is the first animated lesson. The other illustrated scenes still use pictures.

The library includes six moments about cultural differences. Its 27 linked sources explain the evidence behind the lessons. The examples are possibilities. A glance, posture or accent does not tell you what a person thinks or wants.

## Run locally

Version 1.0.1+2 uses Flutter stable 3.50.1 and Dart 3.14.0. For Android, install Android Studio with SDK 36, Build Tools 36.0.0 and the NDK required by Flutter. The Android Gradle plugin is 9.3.1 and the wrapper uses Gradle 9.5.0.

```sh
flutter doctor -v
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run
```

Choose an Android device or run `flutter run -d chrome`. The minimum Android API is 24. Check the target again before a store release.

## Project layout

* `lib/main.dart` sets up navigation and reading preferences. `lib/model.dart` loads lessons and stores settings and bookmarks.
* `lib/browse.dart` contains Home, Library, Saved and the topic filters. `lib/learn.dart` contains lessons, still comparisons and practice.
* `lib/cafe_art.dart` draws the scene from individually illustrated poses, eye and mouth drawings, moving shadows and an elbow and wrist gesture. `lib/cafe_player.dart` controls playback, speed, zoom and seeking. The app plays the drawings directly without a video player or remote service.
* `assets/cafe/` contains the animation sheets and background pieces. `assets/scenes/` contains the original stills. The illustrations were created with AI assistance. The original font licences are in `assets/fonts/LICENSE.txt`.
* `lib/settings.dart` contains the guide, privacy notice and source summaries. `lib/ui.dart` contains shared widgets.
* `assets/moments.json` and `assets/sources.json` contain the English content. Keep moment IDs stable so bookmarks survive updates. Review and test both explanations and replies when editing a lesson.

## Export the animation

The same Flutter painter is used for the app and frame export. Run the following from the project root after fetching dependencies. FFmpeg is needed only to encode the optional MP4.

```sh
flutter test --no-pub tool/render_cafe.dart --dart-define=EXPORT=true
ffmpeg -framerate 24 -i build/cafe/frame%03d.png -vf "scale=1920:818:out_color_matrix=bt709:flags=lanczos,format=yuv420p" -colorspace bt709 -color_trc bt709 -color_primaries bt709 -c:v libx264 -crf 15 -movflags +faststart -an build/cafe.mp4
```

Omit `--dart-define=EXPORT=true` to render only selected stills and contact sheets. Run `flutter test test/previews.dart` for phone screenshots. These tests use the real widget tree and the bundled fonts.

## Data and permissions

No sign-in, analytics, ads or cloud service. Settings and bookmarks stay in local preferences, which can be cleared in Settings. Search and practice state are temporary. The Android release has no internet, camera or microphone permission. Opening a source launches an external browser. Copying a phrase uses the system clipboard. The web version uses storage on the current browser origin.

## Build for Android

The candidate Play package is `app.gentlecues.learn`. Confirm availability and ownership before the first upload. The current café test variant has a separate package, `app.gentlecues.learn.preview.cafe`. It can be built by setting the Gradle project property `preview=true` and signing the resulting unsigned APK with a dedicated test key.

For production, follow the [Flutter Android release guide](https://docs.flutter.dev/deployment/android). Keep the upload key outside the project. Copy `android/key.properties.example` to `android/key.properties` locally and enter the correct values. Use forward slashes in a Windows keystore path. Replace the sample contact below with a monitored public address and supply the published privacy policy in Play Console.

```sh
flutter build appbundle --release --dart-define=PRIVACY_CONTACT=privacy@example.invalid
jarsigner -verify build/app/outputs/bundle/release/app-release.aab
```

Without a signing configuration the release is unsigned. Never commit keys, passwords or local settings. Repeat the normal release lint checks before publishing. Test on Android devices with TalkBack, enlarged text and reduced motion, and invite autistic and non-autistic learners to review the examples. The app has not been submitted to Google Play.

## Optional web preview

```sh
flutter build web --release --no-web-resources-cdn
python tool/package_preview.py
```

The Windows launcher in `build/pc` needs Python 3.10 or later. It serves the packaged web build on this computer’s loopback interface.
