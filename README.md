# FindBack — CSCI 4311 Group Project

Section 1 · Group 8 · Topic 8 — Lost & Found

## Project Overview

FindBack is a campus lost-and-found mobile application developed using Flutter. It allows students to report, search, manage and track lost and found items through the Lost → Found → Returned status workflow.

The application uses SharedPreferences for local data persistence, allowing reported items and profile information to remain available after restarting the application.

## Members

1. **Muhammad Hannan bin Rozlan (2319717)** — built: local data persistence, JSON serialization and deserialization, CRUD persistence integration, Profile screen, About screen and full item details clipboard functionality.
2. **Muhammad Haikal Faiq bin Hairulhuda (2318463)** — built: Items screen, Item model, sample data, navigation, search and filtering, and statistics card.
3. **Muhammad Harith Syafi bin Jasmi (2313387)** — built: Item Details screen, status transitions, status timeline, deletion confirmation, reusable StatusBadge widget and Copy Contact functionality.
4. **Muhammad Mirza Aqashah bin Abdul Razak (2319639)** — built: Add/Edit Item form, form validation, date picker, status selection, swipe-to-delete and Undo functionality.

## How to run it

Clone the repository:

```bash
git clone https://github.com/hyklfaiq/findback.git
cd findback
```

Install dependencies and run the application:

```bash
flutter pub get
flutter run
```

Ensure that an Android emulator or a physical device is connected before running the application.

## Demo videos (unlisted — total ~15 min)

| Member | Demonstrates | Link |
|---|---|---|
| Muhammad Hannan Rozlan | Local persistence, CRUD persistence integration, Profile screen, About screen and Copy Item Details | [Watch video](https://youtu.be/CyWpHO78Udo) |
| Muhammad Haikal Faiq | Items screen, navigation, search, filtering and statistics card | [Watch video](https://youtu.be/LhDLmIkC_Lw) |
| Muhammad Harith Syafi | Item Details screen, status transitions, deletion confirmation and Copy Contact | [Watch video](https://youtu.be/h_E26Rp1bug) |
| Muhammad Mirza Aqashah | Add/Edit Item form, validation, swipe-to-delete and Undo | [Watch video](YOUTUBE_LINK) |

## Features checklist

### Core spec

- [x] **C1 — Four screens:** Items List, Item Details, Add/Edit Item Form and About, with an additional Profile screen.
- [x] **C2 — One model class with 5+ fields:** Item model containing name, location, date, status, contact and description.
- [x] **C3 — Full CRUD:** Create, read, update and delete items with deletion confirmation.
- [x] **C4 — Data survives a restart:** Local persistence using SharedPreferences and JSON serialization.
- [x] **C5 — Search/filter on the list:** Search by item name or location and filter by All, Lost, Found or Returned.
- [x] **C6 — Form validation:** Required item name, location and contact information, with additional contact validation.
- [x] **C7 — One custom widget reused in two places:** StatusBadge widget reused across the Items, Item Details and About screens.

### Extensions (required: members − 1)

- [x] **E3 — Statistics card:** Display the total number of Lost, Found and Returned items.
- [x] **E4 — Swipe to delete + Undo SnackBar:** Allow users to swipe an item to delete it with confirmation and restore it using Undo.
- [x] **E6 — Copy item details to clipboard:** Allow users to copy complete item details or contact information separately.

### Topic-specific requirements

- [x] Lost → Found → Returned status workflow.
- [x] Confirmation dialog before changing item status.
- [x] Visual item status timeline.

### Additional features

- [x] Editable student Profile screen.
- [x] Profile information persists after restarting the application.
- [x] Profile validation for name, matric number, email and contact number.
- [x] Deletion reason selection.
- [x] Undo restores the latest edited version of an item.
- [x] Loading indicators and storage error handling.
- [x] Empty state when no matching items are available.
- [x] Application logo and custom launcher icon.
- [x] Consistent Material Design interface.

## Contribution table

| Member | Built |
|---|---|
| **Muhammad Hannan bin Rozlan (2319717)** | Implemented the ItemStorage service using SharedPreferences; JSON serialization and deserialization; CRUD, status update and Undo persistence integration; Profile screen with editing, validation and local persistence; About screen ; E6 full item details clipboard; merge conflict resolution, README documentatiom. |
| **Muhammad Haikal Faiq bin Hairulhuda (2318463)** | Established the Git repository; implemented the Item model and sample data, Items screen, bottom navigation, Navigator routes, search functionality, status filter chips and E3 statistics card. |
| **Muhammad Harith Syafi bin Jasmi (2313387)** | Implemented the Item Details screen, status transitions, confirmation dialogs, deletion with reason selection, visual status timeline, reusable StatusBadge widget and E6 Copy Contact functionality. |
| **Muhammad Mirza Aqashah bin Abdul Razak (2319639)** | Implemented the Add/Edit Item form, form validation, date picker, status dropdown and E4 swipe-to-delete with Undo SnackBar. |

## Technologies Used

- Flutter
- Dart
- Material Design
- SharedPreferences
- JSON serialization
- Git and GitHub

---

CSCI 4311 — Mobile Application Development

Kulliyyah of Information and Communication Technology (KICT)

International Islamic University Malaysia (IIUM)
