# Siddu - Shared Accommodation Manager

A Flutter mobile application designed for people living in shared accommodations (PGs, rented rooms, or employee stays). This app helps manage rent, bills, chores, maintenance issues, and notes — all completely offline (no internet or login required).

## Features

### 🏠 Home Dashboard
- Visual summary cards showing rent status, bills total, chores completion, and maintenance issues
- Color-coded indicators (Green for completed, Red for pending)
- Quick action buttons for adding new entries

### 💰 Rent Tracker
- Add monthly rent amounts
- Mark rent as Paid/Unpaid
- Store payment dates and amounts
- View rent history for each month
- Track rent status with visual indicators

### 📄 Bills Manager
- Add any type of bill (Electricity, Water, Wi-Fi, Groceries, etc.)
- Input amount, who paid, and date
- Automatically split total among roommates
- Show summary per person
- Manage roommate list

### ✅ Chores/Task Manager
- Add daily, weekly, or monthly chores
- Examples: Cleaning, Cooking, Laundry
- Mark as Done/Pending with simple tick system
- Assign chores to specific roommates
- Track completion history

### 🔧 Maintenance Log
- Add maintenance issues (e.g., leaking tap, broken fan)
- Mark as Pending/Fixed
- Priority levels (Low, Medium, High, Urgent)
- Track who reported and who fixed issues
- Optional notes field for details

### 📝 Notes/Notice Board
- Add simple text notes or reminders
- Pin important notes to the top
- Categorize notes (Reminder, Shopping, Important, etc.)
- "Pay rent tomorrow", "Buy cleaning liquid"
- Stored offline, automatically saved

## Technical Details

### Platform
- **Android (APK)**
- Built using Flutter for cross-platform compatibility
- Uses Hive Database for local, fast, lightweight storage

### Storage & Logic
- Uses Hive (NoSQL local DB) for all data storage
- Everything works offline
- Data saved instantly — no loading or syncing required
- Optional "Clear All Data" button to reset the app

### UI Design
- Very simple and clean Android-style UI (Material 3 Design)
- Large buttons and icons for easy use
- Floating "+" button on all pages to add entries
- Swipe to delete or mark as done
- Light/Dark mode support

## What It Will NOT Have
- ❌ No login/signup
- ❌ No online sync or cloud backup
- ❌ No chatting or messaging
- ❌ No internet dependency

## Getting Started

### Prerequisites
- Flutter SDK (latest stable version)
- Android Studio or VS Code with Flutter extensions
- Android device or emulator for testing

### Installation
1. Clone or download this project
2. Navigate to the project directory
3. Run `flutter pub get` to install dependencies
4. Run `flutter run` to start the app

### Building APK
1. Run `flutter build apk --release` to build the release APK
2. The APK will be generated in `build/app/outputs/flutter-apk/`

## App Structure
```
lib/
├── main.dart                 # App entry point
├── models/                   # Hive data models
│   ├── rent_model.dart
│   ├── bill_model.dart
│   ├── chore_model.dart
│   ├── maintenance_model.dart
│   └── note_model.dart
├── screens/                  # UI screens
│   ├── home_screen.dart
│   ├── rent_screen.dart
│   ├── bills_screen.dart
│   ├── chores_screen.dart
│   ├── maintenance_screen.dart
│   └── notes_screen.dart
├── utils/                    # Utilities
│   ├── hive_boxes.dart       # Database configuration
│   └── app_theme.dart        # Theme configuration
└── widgets/                   # Reusable widgets (if any)
```

## Usage Tips

1. **Roommate Management**: Use the people icon in Bills, Chores, and Maintenance screens to manage your roommate list
2. **Quick Actions**: Use the dashboard quick action cards to quickly add new entries
3. **Data Management**: Use the "Clear All Data" option in the home screen menu to reset the app
4. **Theme**: Toggle between light and dark mode using the theme button in the app bar
5. **Offline First**: All data is stored locally, so you don't need internet connectivity

## Perfect For
- People living in shared accommodations (PGs, hostels, shared apartments)
- Roommates who want to track shared expenses
- Anyone who needs a simple, offline way to manage shared living responsibilities
- People who prefer not to use multiple apps or remember everything manually

## License
This project is open source and available under the MIT License.
