# 🃏 Card Organizer App — In-Class Activity 08

A Flutter application that organizes all 52 playing cards into four suit-based folders using **SQLite local storage**.

---

## Features

- **Four Suit Folders** — Hearts, Diamonds, Clubs, Spades — auto-created on first launch  
- **52 Pre-populated Cards** — all ranks (Ace–King) loaded automatically  
- **Full CRUD** — create, read, update, and delete both folders and cards  
- **Cascade Deletion** — deleting a folder removes all its cards automatically (via `ON DELETE CASCADE`)  
- **Search** — filter cards by name or suit within any folder  
- **Live Card Preview** — see a rendered card preview while filling out the add/edit form  
- **Image URL support** — optionally attach a network image to any card  
- **Confirmation dialogs** — prevents accidental deletions  
- **Repository Pattern** — all database logic isolated from UI  

---

## Project Structure

```
lib/
├── main.dart                        # App entry point & theme
├── database/
│   └── database_helper.dart         # SQLite singleton, schema creation, prepopulation
├── models/
│   ├── folder.dart                  # Folder model with toMap/fromMap
│   └── playing_card.dart            # PlayingCard model with toMap/fromMap
├── repositories/
│   ├── folder_repository.dart       # CRUD for folders
│   └── card_repository.dart         # CRUD + search for cards
├── screens/
│   ├── folders_screen.dart          # Home — grid of suit folders
│   ├── cards_screen.dart            # Cards inside a folder
│   ├── add_edit_card_screen.dart    # Form to add or edit a card
│   └── add_edit_folder_screen.dart  # Form to add or edit a folder
├── widgets/
│   └── playing_card_widget.dart     # Reusable playing-card face widget
└── helpers/
    └── suit_utils.dart              # Icons, colors, symbols, rank shortcuts
```

---

## Setup & Running

### Prerequisites
- Flutter SDK ≥ 3.0.0  
- Android Studio / VS Code with Flutter plugin  
- A connected device or emulator  

### Steps

```bash
# 1. Open the project
cd card_organizer

# 2. Install dependencies
flutter pub get

# 3. Run the app
flutter run

# 4. Build APK (for submission)
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

---

## Database Schema

### `folders`
| Column        | Type    | Notes                  |
|---------------|---------|------------------------|
| id            | INTEGER | Primary Key, auto-inc  |
| folder_name   | TEXT    | e.g. Hearts            |
| timestamp     | TEXT    | ISO 8601 creation time |

### `cards`
| Column     | Type    | Notes                             |
|------------|---------|-----------------------------------|
| id         | INTEGER | Primary Key, auto-inc             |
| card_name  | TEXT    | e.g. Ace, King, 7                 |
| suit       | TEXT    | Hearts / Diamonds / Clubs / Spades|
| image_url  | TEXT    | Optional network image URL        |
| folder_id  | INTEGER | FK → folders(id) ON DELETE CASCADE|

---

## Team Members
- Student 1: ___________________
- Student 2: ___________________

## GitHub Repository
https://github.com/___________________

---

*In-Class Activity 08 — Mobile App Development*
