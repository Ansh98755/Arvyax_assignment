# ArvyaX Experience - Flutter

A premium, calm, and minimal mini ArvyaX experience built with Flutter.
Features include an Ambience Library, continuous ambient audio playback with calm visuals, and a post-session journaling functionality persisted locally.

## How to run the project

1. **Prerequisites**: Ensure you have Flutter SDK installed (3.0.0 or preferred ^3.8.1).
2. **Clone** this repository and navigate to the project root `cd arvyax_assignment`.
3. **Fetch dependencies**: Run `flutter pub get`.
4. (Optional) **Generate code** (already generated, but in case of changes to Hive models): `dart run build_runner build -d`.
5. **Run the app**: `flutter run` on iOS, Android, macOS, Windows, or Web.

## Architecture Explanation

This project follows a clean, feature-first architecture heavily utilizing **Riverpod** for state management and DI.
The goal is to separate the data/domain logic from UI presentation drastically.

### Folder Structure
```text
lib/
├── core/
│   ├── routing/ (GoRouter configuration)
│   ├── theme/ (App theme tokens for light/dark mode)
├── data/
│   ├── models/ (Hive annotated models like Ambience, JournalEntry, SessionState)
│   ├── repositories/ (Data providers for Ambiences JSON, Hive Journal boxes, and Session state)
├── features/
│   ├── ambience/ (Home screen, details screen, Search/Filter state controller)
│   ├── journal/ (Reflection screen, Journal History list)
│   ├── player/ (Session player, Breathing animation, PlayerNotifier integrating just_audio)
├── shared/ (Reusable widgets like AmbienceCard, FilterChips, MiniPlayer)
└── main.dart (Entry point, Hive init, ProviderScope, Lifecycle observers)
```

### State Management Approach (Riverpod)
We leverage `flutter_riverpod` globally because it offers robust reactive caching, testability without `BuildContext`, and simple dependency injection.
- **Data flows**: Repositories provide Future/Stream of data -> StateNotifiers handle business logic (like updating filters or managing the AudioPlayer) -> UI watches these providers (`ref.watch`) to build reactively.
- **Ex:** `filteredAmbiencesProvider` depends on both `ambiencesProvider` (repository details) and `homeStateProvider` (search query/tags). Whenever the user types, the list repaints instantly and scalably.

## Packages Used

- **`flutter_riverpod`**: Chosen for reactive state management and seamless dependency injection.
- **`go_router`**: The declarative routing standard. Used for handling paths, parameters (`/details/:id`), and dialogs cleanly.
- **`hive` / `hive_flutter`**: A lightweight, fast NoSQL local storage. Ideal for offline persistence of Journal entries and active session states without SQLite boilerplate.
- **`just_audio`**: Chosen over `audioplayers` for highly stable and performant audio playback, looping capabilities, and granular state streams.
- **`google_fonts`**: Allows pulling `Inter` natively without maintaining huge local font asset files, maintaining an Apple-like pristine typographical hierarchy.
- **`uuid`**: Generates unique IDs quickly for Journal Entries.
- **`intl`**: Easily formats DateTime objects into readable History strings.
- **`build_runner` / `hive_generator`**: Code generation to parse Models into Hive boxes without writing binary readers by hand.

## Tradeoffs

If I had **two more days**, I would focus on:
1. **Writing Tests**: Since the assignment emphasized UI/code structure under a time crunch, unit tests on the Notifiers and Golden UI tests for `HomeScreen` and `SessionPlayer` were skipped.
2. **Smooth Shared Element Transitions**: Adding more complex `Hero` animations to ease the transition between the Ambience Details screen and the Player screen (morphing the background).
3. **Audio Preloading/Streaming UI**: Right now we use local static placeholder loops. With backend integration, I'd implement smart caching via `just_audio_background` for continuous background play even when the phone display is totally off.
4. **Enhanced Typography Metrics**: Further tailor precise letter-spacing and line-heights beyond standard GoogleFonts specs to reach a true 10/10 spatial polish.
