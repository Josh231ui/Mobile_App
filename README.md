# AccelLab

AccelLab is an interactive Flutter learning app that helps students connect **acceleration** concepts with visible motion. It offers eight progressive sessions across four difficulty levels, bilingual lessons, vehicle animations, simulations, practice, quizzes, challenges, and bundled videos and comics.

The app is **offline-first**: lessons, media, simulations, practice, challenges, progress, and settings all work without an internet connection. An optional **Online mode** adds Supabase-backed class features for students and teachers.

## Features

### Sessions and levels
- **Beginner:** Session 1 – Introduction to Acceleration; Session 2 – Speed vs. Velocity
- **Intermediate:** Session 3 – Net Force Causes Acceleration; Session 4 – Acceleration Formula
- **Advanced:** Session 5 – Positive and Negative Acceleration; Session 6 – Acceleration Graphs
- **Expert:** Session 7 – Real-Life Acceleration; Session 8 – Acceleration Mastery
- Difficulties unlock in order as earlier sessions are completed.
- Each session opens a workspace with **Learn / Matuto**, **Explore / Mag-explore**, **Practice / Pagsasanay**, **Challenge / Hamon**, and **Quiz / Pagsusulit** tabs.

### Explore tools and individual challenges

| Session | Explore tool | Individual challenge | Bundled media |
|---|---|---|---|
| 1 – Introduction to Acceleration | Acceleration Lab | Acceleration Rush | Video + 2 comic pages |
| 2 – Speed vs. Velocity | Force & Motion exploration | Choose the Lane, then Sort the Motion | Video + 4 comic pages |
| 3 – Net Force Causes Acceleration | Force & Motion exploration | Net Force Challenge | Video + 5 comic pages |
| 4 – Acceleration Formula | Formula exploration in the Acceleration Lab | Formula Master | Video only |
| 5 – Positive and Negative Acceleration | What-if scenarios | Direction Dash | 4 comic pages only |
| 6 – Acceleration Graphs | Velocity–time graph exploration | Graph Builder | Video + 3 comic pages |
| 7 – Real-Life Acceleration | What-if scenarios | Traffic Mission | 4 comic pages only |
| 8 – Acceleration Mastery | Acceleration and graph exploration | Session 8 Mastery Challenge | None |

### Challenge modes
- **Individual:** play the session-specific challenge or quiz on your own device.
- **Pair:** two players share one device, answer the same questions in turns, and compare scores.
- **Classroom:** teacher-projected team game where teams answer, and the teacher reveals answers and awards points.

### Media library
- Sessions 1, 2, 3, 4, and 6 include a recorded lesson video.
- Sessions 1, 2, 3, 5, 6, and 7 include comic pages. Sessions 5 and 7 show comics only; Session 6 shows both Video and Comics tabs.
- Video playback supports play, pause, and replay, and pauses background music while playing.

### Language, settings, and accessibility
- Switch between **English** and **Tagalog** across the interface and lessons.
- **Sound & Music** toggle, **Animation** toggle, **Text Size** (Small / Medium / Large), and **App Mode** (Online / Offline) in Settings.
- **Progress** tab with current difficulty, completion bars, problems solved, and difficulty levels, plus a **Review** screen.
- **Reset Progress** and **About AccelLab** options.

## Online and Offline modes

The selected mode is saved on the device and restored at every launch.

### Online mode
- Shows the Welcome screen on launch with **I'M A STUDENT**, **I'M A TEACHER**, and **Continue offline (no class)**.
- **Students** join a class with a class code and username (no student password). Joining stores the class login, enables class sync, and turns Offline mode off.
- **Teachers** create an account or sign in with a username and password, then open the teacher dashboard to:
  - create classes with generated join codes and delete classes;
  - view joined students and their recorded scores;
  - create, edit, and delete custom challenges (multiple-choice quiz or website link) in solo, duo, or group mode.
- When a joined student completes a lesson or challenge, the score is recorded in Supabase and appears in the teacher dashboard.
- If the class has a teacher-created challenge for a session, it replaces that session's built-in challenge or quiz for the joined student.

### Offline mode
- Skips the Welcome screen and opens the app directly.
- Disables all online service calls; the Online/Offline pill in the Learn header shows the current mode and opens Settings.
- Lessons, media, simulations, practice, challenges, local progress, and the remembered class login remain available. Switching back to Online mode resumes class sync.

## Tech stack
- **Framework:** Flutter / Dart
- **Local storage:** `shared_preferences`
- **Online services (optional):** `supabase_flutter` (authentication + PostgreSQL)
- **Media and links:** `video_player`, `just_audio`, `url_launcher`
- **Launcher icon:** `flutter_launcher_icons`
- **Android:** minimum Android 7.0 (API 24), compile/target SDK 36, app version `1.0.0+1`

## Getting started

Requirements: Flutter SDK and an Android device or emulator.

```bash
flutter pub get
flutter run
```

Run the automated tests:

```bash
flutter test
```

Build a release APK:

```bash
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

### Supabase configuration

Online features read the project URL and publishable/anon key from `lib/config/supabase_config.dart`. Set those values for your own Supabase project:

```dart
class SupabaseConfig {
  static const String url = 'https://YOUR-PROJECT.supabase.co';
  static const String anonKey = 'YOUR-PUBLISHABLE-OR-ANON-KEY';
}
```

The backend uses the `classes`, `students`, `scores`, and `challenges` tables and a `join_class` RPC. If the configuration is left as the placeholder or the project is unavailable, online features are unavailable, while Offline mode and all local learning features continue to work. Only use the publishable/anon key in the app; never ship a service-role key.

## Project structure

```text
lib/
  main.dart                 App entry, theme, and text scaling
  theme.dart                Colors and light theme
  config/
    supabase_config.dart    Supabase URL and publishable key
  data/
    content.dart            Sessions, lessons, examples, quizzes, and levels
  state/
    app_state.dart          Local progress, preferences, and Offline mode
  services/
    online_service.dart     Supabase auth, classes, students, scores, challenges
    background_music.dart   Background music playback
  screens/                  Splash, shell, Learn, lesson/media, Explore tools,
                            Practice, Quiz, challenges, Progress, Settings,
                            and Online/teacher screens
  widgets/                  Shared UI and session navigation
assets/
  icon/                     App logo
  vehicles/                 Vehicle images
  images/                   Lesson illustrations
  audio/                    Background music
  media/                    Bundled session videos and comic pages
test/                       Automated widget and unit tests
```

## App icon

The launcher icon is generated from `assets/icon/icon.png` into `android/` using `flutter_launcher_icons`:

```bash
dart run flutter_launcher_icons
```

Run this after replacing the logo image.

## Notes and limitations
- Saved progress and preferences are stored on the same device; clearing app data, uninstalling the app, or switching devices may lose local progress.
- Online mode requires an internet connection and a configured Supabase project.
- Students join with a class code and username rather than individual passwords, so class codes should be shared only within the class. Teachers protect dashboard access with an account password.
- The app covers introductory acceleration concepts rather than a full physics curriculum.
