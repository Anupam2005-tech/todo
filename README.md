# Todo

A premium, offline-first Todo List application built with Flutter. Designed with an ultra-minimalist aesthetic inspired by Apple, Linear, and Vercel — featuring custom theming, smooth micro-interactions, and full SQLite persistence.

---

## Table of Contents

- [Features](#features)
- [Screenshots](#screenshots)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Architecture](#architecture)
- [Theming](#theming)
- [Database Schema](#database-schema)
- [Dependencies](#dependencies)
- [Build & Run](#build--run)
- [License](#license)

---

## Features

| Feature | Description |
|---|---|
| **Offline-first** | All data stored locally in SQLite — no internet required |
| **CRUD operations** | Create, read, update, and delete todos |
| **Swipe to delete** | Dismissible widget with gesture-based deletion |
| **Undo delete** | SnackBar with one-tap undo restores deleted items |
| **Toggle completion** | Checkbox to mark todos done with animated strike-through |
| **Light / Dark / System** | Three-way theme toggle with animated icon rotation |
| **Form validation** | Required title field with inline error messaging |
| **Edit mode** | Tap any todo to pre-populate and update its fields |
| **Premium UI** | Rounded cards, soft shadows, custom ColorScheme — no default Material feel |
| **Adaptive icons** | Custom launcher icon generated for all Android/iOS densities |

---

## Screenshots

| Light Mode | Dark Mode |
|:---:|:---:|
| Clean whites, soft greys, diffused shadows | Deep blacks, crisp borders, high contrast |

| Home (Empty) | Home (With Todos) | Add / Edit |
|:---:|:---:|:---:|
| Minimal "All clear" state | Swipeable list with checkboxes | Form with validation |

> Run the app on a device or emulator to see it live.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter 3.x (null safety) |
| Language | Dart 3.x |
| State Management | `provider` |
| Local Database | `sqflite` (SQLite) |
| Path Resolution | `path_provider` + `path` |
| Date Formatting | `intl` |
| App Icons | `flutter_launcher_icons` |

---

## Project Structure

```
lib/
├── main.dart                          # App entry point, MultiProvider setup, ThemeData
├── models/
│   └── todo.dart                      # Todo data model (toMap / fromMap / copyWith)
├── database/
│   └── database_helper.dart           # Singleton SQLite helper (init, CRUD)
├── providers/
│   ├── todo_provider.dart             # ChangeNotifier for todo state + undo cache
│   └── theme_provider.dart            # ChangeNotifier for theme mode cycling
├── screens/
│   ├── home_screen.dart               # List view, Dismissible swipe, FAB, AppBar
│   └── add_edit_todo_screen.dart      # Form screen for creating/editing todos
└── widgets/
    ├── todo_tile.dart                 # Premium card widget (checkbox, title, description)
    ├── empty_state.dart               # Placeholder when no todos exist
    └── theme_toggle.dart              # Animated icon button (System → Light → Dark)
```

```
assets/
└── icon_foreground.png                # 1024x1024 app icon source
```

---

## Getting Started

### Prerequisites

- Flutter SDK `^3.11.0` ([install guide](https://docs.flutter.dev/get-started/install))
- Dart SDK `^3.11.0`
- Android Studio / Xcode for platform toolchains
- A connected device or emulator

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd todo

# Install dependencies
flutter pub get

# Generate launcher icons (optional — already committed)
dart run flutter_launcher_icons

# Run on a connected device
flutter run
```

---

## Architecture

The app follows a clean separation of concerns:

```
┌─────────────┐     ┌────────────────┐     ┌──────────────────┐
│   Screens   │────▶│    Providers   │────▶│  DatabaseHelper  │
│  (Widgets)  │     │ (ChangeNotifer)│     │   (SQLite DB)    │
└─────────────┘     └────────────────┘     └──────────────────┘
       ▲                    │
       │                    ▼
       │              ┌──────────┐
       └──────────────│  Models  │
                      └──────────┘
```

- **Screens** consume providers via `Consumer<TodoProvider>` and `context.read<TodoProvider>()`
- **Providers** hold state, call `notifyListeners()` after every mutation, and interface with the database
- **DatabaseHelper** is a singleton that manages the SQLite connection and executes raw CRUD queries
- **Models** are pure Dart classes with serialization methods (`toMap`, `fromMap`) and `copyWith` for immutability

---

## Theming

The app ships with two fully custom `ThemeData` configurations — no default Material 3 aesthetics.

### Light Theme

| Property | Value |
|---|---|
| Background | `#FAFAFA` (near-white) |
| Cards | `#FFFFFF` with `0.06α` black shadow |
| Primary | `#6C5CE7` (vibrant purple) |
| Text | `#1A1A2E` (deep navy) |
| Inputs | Filled `#F3F4F6`, no border, focused purple outline |
| Border radius | 12–16px across all components |

### Dark Theme

| Property | Value |
|---|---|
| Background | `#0A0A0B` (near-black) |
| Cards | `#161618` with `#27272A` hairline border |
| Primary | `#A78BFA` (soft violet) |
| Text | `#F9FAFB` (off-white) |
| Inputs | Filled `#1C1C1E`, no border, focused violet outline |
| Border radius | 12–16px across all components |

### Theme Toggle

The AppBar trailing icon cycles: **System** → **Light** → **Dark** → **System** via `ThemeProvider.toggleTheme()`. Each transition uses `AnimatedSwitcher` with a rotation transition on the icon.

---

## Database Schema

Table: `todos`

| Column | Type | Constraints |
|---|---|---|
| `id` | INTEGER | PRIMARY KEY AUTOINCREMENT |
| `title` | TEXT | NOT NULL |
| `description` | TEXT | (nullable) |
| `isCompleted` | INTEGER | NOT NULL DEFAULT 0 |
| `createdAt` | TEXT | NOT NULL (ISO-8601) |

- `isCompleted` stored as `0` / `1` (SQLite has no boolean type)
- `createdAt` stored as ISO-8601 string, parsed back to `DateTime` on read
- Default sort order: `createdAt DESC` (newest first)

---

## Dependencies

### Runtime

| Package | Version | Purpose |
|---|---|---|
| `provider` | `^6.1.2` | State management via `ChangeNotifier` |
| `sqflite` | `^2.4.1` | SQLite database for local persistence |
| `path_provider` | `^2.1.5` | Platform-specific database directory paths |
| `path` | `^1.9.1` | File path manipulation for DB init |
| `intl` | `^0.19.0` | Date/number formatting utilities |
| `cupertino_icons` | `^1.0.8` | iOS-style icon set |

### Development

| Package | Version | Purpose |
|---|---|---|
| `flutter_lints` | `^6.0.0` | Static analysis rules |
| `sqflite_common_ffi` | `^2.4.0+2` | SQLite FFI backend for testing |
| `flutter_launcher_icons` | `^0.14.3` | Auto-generate platform app icons |

---

## Build & Run

```bash
# Debug mode
flutter run

# Release build (Android)
flutter build apk --release

# Release build (iOS)
flutter build ios --release

# Run tests
flutter test

# Static analysis
flutter analyze

# Regenerate launcher icons
dart run flutter_launcher_icons
```

---

## License

This project is provided as-is for personal and educational use.
