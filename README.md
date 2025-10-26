# 🪶 Project Raven

> Because juggling multiple apps for each small feature should be simplified.

[![Flutter](https://img.shields.io/badge/Flutter-3.7+-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.7+-0175C2?logo=dart)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android)](https://www.android.com)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

<div align="center">
  <img src="docs/assets/screenshots/banner.png" alt="Project Raven Banner" width="100%">
</div>

---

## 📖 Table of Contents

**📌 About**
- [What is Project Raven?](#-what-is-project-raven)
- [Features](#-features)
- [Screenshots](#-screenshots)

**🚀 Getting Started**
- [Prerequisites & Installation](#-getting-started)
- [Building the App](#-building-the-app)

**🏗️ Technical Documentation**
- [Project Architecture](#-project-architecture)
- [Technology Stack](#-technology-stack)
- [Development Guide](#-development)

**📚 Additional Info**
- [Why I Built This](#-why-i-built-this)
- [Roadmap](#-roadmap)
- [Contributing](#-contributing)
- [License](#-license)

---

## 🎯 What is Project Raven?

Project Raven is a self-coded all-in-one productivity app that consolidates multiple everyday tools into one seamless experience. Born from my own frustration with app-switching, it's designed to handle the tasks I do every day: tracking goals, managing events, writing notes, organizing links, composing emails, and receiving shared files.

**Built with:** Flutter + Dart  
**Developed for:** Android (tested exclusively on Samsung and Google Pixel Emulator)  
**Development Philosophy:** Learn by building something I actually use

### Key Highlights

- 📅 **In-App Calendar** - Recurring events with customizable notification timing (8 options)
- 🎯 **Daily Goals** - Visual progress tracking with customizable icons
- 📝 **Markdown Editor** - Full-featured note-taking with live preview
- 🔗 **Link Manager** - Save and organize important URLs
- ✉️ **Email Templates** - Compose emails faster with reusable templates
- 📁 **File Receiver** - Handle shared files from anywhere on Android
- 🐛 **Debug Console** - Real-time logging and troubleshooting

> ⚠️ **Platform Note:** This app has been developed and tested exclusively on Android. iOS/macOS builds are untested as I don't own Apple devices, though the code should be compatible with minimal modifications.

---

## ✨ Features

### 📅 Daily Goals & In-App Calendar

Your daily command center with visual goal tracking and integrated event management.

<table>
<tr>
<td width="55%">

**Daily Goals:**
- ✅ Create custom daily goals with icons and progress tracking
- 📊 Visual progress indicators for each goal
- 🎯 Quick-access shortcuts to other app sections
-  Automatic daily reset at midnight
- 🎨 Customizable goal icons from Material Design library

**In-App Calendar Events:**
- 📆 Create personal events with title, date, time, and color
- 🔄 **Recurring events** - Daily, Weekly, or Monthly patterns
- ⏱️ Time-until countdown for upcoming events ("in 2d", "5h ago")
- 🔔 **Customizable notifications** - 8 timing options (30m, 1h, 1d, 1w, etc.)
- 🎯 Shows only next occurrence for recurring events
- 🗑️ Quick event deletion with long-press
- 📋 Scrollable list showing 2 events at a time
- 🎨 Color-coded events with recurring events

</td>
<td width="45%" align="center">
  <img src="docs/assets/screenshots/daily_goals.png" alt="Daily Goals" width="280">
</td>
</tr>
</table>

**Perfect for:** Daily habits, workout tracking, study goals, appointments, meetings, or any recurring tasks

> 💡 **Note:** In-app calendar events are separate from your device calendar. They're stored locally and designed for personal event tracking with automatic notifications.

---

### ✏️ Markdown Editor

A powerful markdown editor with live preview and smart file handling.

<table>
<tr>
<td width="45%" align="center">
  <img src="docs/assets/gifs/markdown_editor.gif?raw=true" alt="Markdown Editor" width="280">
</td>
<td width="55%">

**What you can do:**
- 📝 Create and manage multiple markdown documents
- 👁️ Toggle between edit and preview modes
- 💾 Auto-save functionality (never lose your work)
- 📥 Import files: `.md`, `.txt`, `.json`, and code files
- 📤 Download as `.md` files to your Downloads folder
- 📋 Automatic title extraction from # headings

</td>
</tr>
</table>

**Perfect for:** Notes, documentation, code snippets, project planning, journaling

---

### 🔗 Link Manager

Save and organize important links with automatic metadata fetching.

<table>
<tr>
<td width="55%">

**What you can do:**
- 🌐 Store URLs with titles and descriptions
- 🤖 Automatic metadata extraction from websites
- 🔍 Search and filter your link collection
- 📤 Export entire collection as markdown
- 📱 Quick-open links in your browser

</td>
<td width="45%" align="center">
  <img src="docs/assets/screenshots/link_manager.png" alt="Link Manager" width="280">
</td>
</tr>
</table>

**Perfect for:** Research links, tutorials, articles, reference materials, because we all lose some links we wish we had saved

---

### 📧 Email Templates

Compose emails faster with customizable templates and placeholders.

<table>
<tr>
<td width="45%" align="center">
  <img src="docs/assets/screenshots/email_templates.png" alt="Email Templates" width="280">
</td>
<td width="55%">

**What you can do:**
- ✉️ Create reusable email templates
- 🔤 Use dynamic placeholders (`{{name}}`, `{{date}}`, etc.)
- 📋 Pre-filled form fields for quick composition
- 💾 Import/export templates as JSON
- ✏️ Edit and manage template library
- 🚀 Launch email client with one tap

</td>
</tr>
</table>

**Perfect for:** Business emails, follow-ups, standard replies

---

### 📁 File Receiver

Ever tried to download a file, but only found the option to share it? Handle files shared to your app from anywhere on Android and be able to download them issue free from there.

<table>
<tr>
<td width="55%">

**What you can do:**
- 📲 Receive files via Android share intent
- 📊 Track file metadata (size, type, received date)
- ⏰ Automatic expiration management (30 days)
- 💾 Download files to public Downloads folder
- 🔍 Search and filter received files
- ✏️ Rename files and clean up storage

</td>
<td width="45%" align="center">
  <img src="docs/assets/screenshots/file_receiver.png" alt="File Receiver" width="280">
</td>
</tr>
</table>

**Perfect for:** Temporary file storage, file transfers, quick access to shared content

---

### ⚙️ Settings & Customization

Control your experience with flexible settings and debugging tools.

<table>
<tr>
<td width="45%" align="center">
  <img src="docs/assets/screenshots/settings.png" alt="Settings" width="280">
</td>
<td width="55%">

**What you can configure:**
- 🏠 Choose your starting page
- 🎯 Manage daily goals and shortcuts
- 🎨 Customize page shortcuts with icons
- 🔐 Manage app permissions
- 📅 Select which device calendars to display
- 🔔 Test notification system functionality
- 🐛 **Debug Console** - View real-time logs
- 🔄 Reset preferences when needed

**Debug & Testing:**
- ✅ Send test notifications to verify setup
- 📊 Real-time feedback with success/error messages
- 🔍 Access comprehensive debug logs

</td>
</tr>
</table>

---

### 🐛 Debug Console

A comprehensive debugging tool to monitor app behavior and troubleshoot issues.

<table>
<tr>
<td width="55%">

**What you can do:**
- 📊 View real-time logs from all services
- 🔍 Filter logs by level (INFO/WARNING/ERROR/DEBUG)
- 🔎 Search logs by keywords
- 📋 Export all logs to clipboard
- 🎨 Color-coded log levels for easy scanning
- 📍 See which component generated each log
- 🕐 Timestamp for every log entry

**Monitored Components:**
- CalendarService (device calendar permissions, access, events)
- InAppCalendarService (event creation, updates, deletion)
- NotificationService (scheduling, permissions, delivery)
- SettingsService (all settings operations)
- PreferencesService (data storage operations)
- DailyGoalsPage (lifecycle, goal loading)
- SettingsPage (settings changes, navigation)

</td>
<td width="45%" align="center">
  <img src="docs/assets/screenshots/debug_console.png" alt="Debug Console" width="280">
</td>
</tr>
</table>

**Perfect for:** Troubleshooting calendar issues, monitoring app behavior, development debugging

---

### 🗺️ Navigation

Navigate seamlessly between all features using the slide-out drawer menu.

<table>
<tr>
<td width="55%">

**What you can do:**
- 🎯 Quick access to all six main features
- 📱 Tap the menu icon (bottom-left) to open the drawer
- 🔄 Smooth transitions between sections
- 🏠 Return to Starting Page from anywhere

</td>
<td width="45%" align="center">
  <img src="docs/assets/screenshots/navigation.png" alt="Navigation Drawer" width="280">
</td>
</tr>
</table>

**Perfect for:** Switching between tasks without losing your place

---

## 📅 In-App Calendar & Notification System

**What it does:** Create personal events with customizable notifications and recurring patterns. Events are stored locally in the app.

### Creating Events

Go to **Daily Goals → Upcoming Events → + Add Event**

- **Title, Date, Time** - Basic event info
- **Color** - Visual organization (7 colors)
- **Reminder** - When to notify: None, At time, 30m/1h/3h before, 1d/2d/1w before
- **Repeat** - Daily, Weekly, or Monthly (optional end date)

### Features

- 🔄 **Recurring events** - Shows only next occurrence (e.g., "DAILY" badge)
- ⏱️ **Live countdown** - "in 2d 5h" or "5h ago"
- 🔔 **Smart notifications** - Scheduled automatically, works when app is closed
- 🗑️ **Long-press to delete**

### Troubleshooting

**Test:** Settings → Debug & Testing → Test Notification

**Not working?** Enable notifications in Android Settings → Apps → Project Raven → Notifications

---

##  Screenshots

| Daily Goals | Markdown Editor | Link Manager |
|-------------|-----------------|--------------|
| <img src="docs/assets/screenshots/daily_goals.png" width="250" style="object-fit: contain;" alt="Daily Goals"> | <img src="docs/assets/screenshots/markdown_editor.png" width="250" style="object-fit: contain;" alt="Markdown Editor"> | <img src="docs/assets/screenshots/link_manager.png" width="250" style="object-fit: contain;" alt="Link Manager"> |

| Email Templates | File Receiver | Settings |
|-----------------|---------------|----------|
| <img src="docs/assets/screenshots/email_templates.png" width="250" style="object-fit: contain;" alt="Email Templates"> | <img src="docs/assets/screenshots/file_receiver.png" width="250" style="object-fit: contain;" alt="File Receiver"> | <img src="docs/assets/screenshots/settings.png" width="250" style="object-fit: contain;" alt="Settings"> |


---

## 🚀 Getting Started

### Prerequisites

Make sure you have these installed:

- **Flutter SDK** (3.7.0 or higher) - [Install Flutter](https://flutter.dev/docs/get-started/install)
- **Dart SDK** (3.7.0 or higher) - Comes with Flutter
- **Android Studio** or **VS Code** with Flutter extensions
- **Android Device or Emulator** (iOS untested)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/Le0nyx/raven_project.git
   cd raven_project/prjct_raven
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

That's it! The app should launch on your connected device or emulator.

---

## 🔨 Building the App

### Android APK (Debug)

```bash
flutter build apk
```
📁 Output: `build/app/outputs/flutter-apk/app-debug.apk`

### Android APK (Release)

```bash
flutter build apk --release
```
📁 Output: `build/app/outputs/flutter-apk/app-release.apk`


### Troubleshooting Builds

If you encounter build issues:

```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter run

# For Android Gradle issues
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
```

---

## 🏗️ Project Architecture

### Directory Structure

```
prjct_raven/
├── lib/
│   ├── main.dart                      #  App entry point & navigation
│   │
│   ├── config/                        
│   │   ├── app_config.dart           # App-wide constants
│   │   ├── app_icons.dart            # Centralized icon definitions
│   │   └── theme_config.dart         # Color schemes & themes
│   │
│   ├── models/                        
│   │   ├── calendar_event.dart       # In-app calendar event structure
│   │   ├── daily_goal.dart           # Daily goal structure
│   │   ├── email_template.dart       # Email template structure
│   │   ├── markdown_file.dart        # Markdown file structure
│   │   ├── received_file.dart        # Received file metadata
│   │   └── saved_link.dart           # Link data structure
│   │
│   ├── services/           
│   │   ├── calendar_service.dart     # Device calendar integration
│   │   ├── debug_service.dart        # Debug logging system
│   │   ├── email_service.dart        # Email template operations
│   │   ├── file_service.dart         # File handling & storage
│   │   ├── in_app_calendar_service.dart  # In-app event CRUD operations
│   │   ├── link_service.dart         # Link management & metadata
│   │   ├── markdown_service.dart     # Markdown file operations
│   │   ├── notification_service.dart # Push notification scheduling
│   │   ├── preferences_service.dart  # SharedPreferences wrapper
│   │   ├── settings_service.dart     # App settings management
│   │   └── sharing_service.dart      # Android share intents
│   │
│   ├── pages/                       #  UI Screens
│   │   ├── daily_goals/              
│   │   ├── debug/                    # Debug console UI
│   │   ├── email_template/           
│   │   ├── file_receiver/           
│   │   ├── link_manager/       
│   │   ├── markdown_editor/   
│   │   ├── permissions/     
│   │   └── settings/       
│   │
│   └── utils/                         #  Utility Functions
│       ├── download_helper.dart  # Unified download 
│       └── icon_helper.dart          # Icon mapping
│
├── android/                         #  Android-specific code
├── assets/                            #  App assets
│   └── icon/                         # App icon files
├── docs/                              #  Documentation
│   └── assets/screenshots/           
│
├── pubspec.yaml                       #  Dependencies & configuration
├── analysis_options.yaml              #  Linter rules
└── README.md                          
```

### Architecture Patterns

**Clean Architecture Principles:**
- **Models** - Data structures with serialization (`lib/models/`)
- **Services** - Business logic, data persistence, API calls (`lib/services/`)
- **Pages** - UI screens and state management (`lib/pages/`)
- **Widgets** - Reusable UI components (within each page)
- **Config** - App-wide constants and configuration (`lib/config/`)
- **Utils** - Helper functions and utilities (`lib/utils/`)

**Key Design Decisions:**
- ✅ Service layer pattern for separation of concerns
- ✅ StatefulWidget for state management (simple and effective)
- ✅ SharedPreferences + File System for data persistence
- ✅ Singleton pattern for services
- ✅ Material Design 3 for modern UI

---

## 🔧 Technology Stack

### Core Technologies

| Technology | Version | Purpose |
|------------|---------|---------|
| **Flutter** | 3.7+ | Cross-platform UI framework |
| **Dart** | 3.7+ | Programming language |
| **Material Design 3** | Latest | UI/UX design system |

### Key Dependencies

#### Core Storage & Preferences
- **shared_preferences** `^2.3.2` - Local key-value storage for settings
- **path_provider** `^2.1.4` - Access to file system directories

#### Date & Time
- **intl** `^0.19.0` - Date formatting and internationalization
- **timezone** `^0.9.4` - Timezone support for notification scheduling

#### Calendar & Notifications
- **device_calendar** `^4.3.1` - Access device calendar events
- **flutter_local_notifications** `^18.0.1` - Local push notifications for event reminders
- **permission_handler** `^11.3.1` - Runtime permissions management

#### File Operations
- **file_picker** `^8.1.4` - File selection from device
- **receive_sharing_intent** `^1.8.1` - Receive shared files/links

#### Network & URLs
- **url_launcher** `^6.3.1` - Launch URLs and compose emails
- **http** `^1.2.2` - HTTP requests for link metadata
- **html** `^0.15.4` - HTML parsing for link previews

### Development Tools

- **flutter_lints** `^5.0.0` - Recommended linting rules
- **flutter_launcher_icons** `^0.14.3` - Generate app icons

---

## 💻 Development

### Quick Commands

```bash
# Run the app
flutter run

# Run on specific device
flutter devices
flutter run -d <device_id>

# Hot reload (r) / Hot restart (R)
# Press in terminal while app is running

# Check for issues
flutter analyze

# Format code
dart format .

# Run tests
flutter test

# View logs
flutter logs

# Update dependencies
flutter pub upgrade

# Clean build
flutter clean
flutter pub get
```

### Updating the App Icon

After modifying `assets/icon/app_icon.png`:

```bash
flutter pub run flutter_launcher_icons:main
```

### Testing Fresh Install

To clear all app data during development:

```dart
import 'package:shared_preferences/shared_preferences.dart';

final prefs = await SharedPreferences.getInstance();
await prefs.clear();
```

Or use Android Settings:
1. Settings → Apps → Project Raven
2. Storage → Clear Data

### Code Style

This project follows the official [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style):

```bash
# Format all files
dart format .

# Check formatting
dart format --set-exit-if-changed .
```

### Adding New Features

**Step-by-step guide:**

1. **Create Data Model** (`lib/models/`)
   ```dart
   class MyFeature {
     final String id;
     final String title;
     // ... add fields
     
     Map<String, dynamic> toJson() => {...};
     factory MyFeature.fromJson(Map<String, dynamic> json) => ...;
   }
   ```

2. **Create Service** (`lib/services/`)
   ```dart
   class MyFeatureService {
     Future<List<MyFeature>> loadItems() async {...}
     Future<void> saveItems(List<MyFeature> items) async {...}
   }
   ```

3. **Create Page** (`lib/pages/my_feature/`)
   ```dart
   class MyFeaturePage extends StatefulWidget {...}
   ```

4. **Add Navigation** (`lib/main.dart`)
   ```dart
   '/my_feature': (context) => const MyFeaturePage(),
   ```

5. **Add Icons** (`lib/config/app_icons.dart`) if needed

### Common Development Tasks

#### Adding a New Dependency

1. Add to `pubspec.yaml`:
   ```yaml
   dependencies:
     new_package: ^1.0.0
   ```

2. Install:
   ```bash
   flutter pub get
   ```

3. Import in your code:
   ```dart
   import 'package:new_package/new_package.dart';
   ```

#### Debugging

**Enable DevTools:**
```bash
flutter pub global activate devtools
flutter pub global run devtools
```

**Common Debug Locations:**
- App Documents: `getApplicationDocumentsDirectory()`
- Downloads: Public `/storage/emulated/0/Download/`
- App-Specific External: `getExternalStorageDirectory()`

---

## 💡 Why I Built This

### The Problem

I was constantly switching between multiple apps throughout the day:
- 📝 Note-taking apps for markdown
- ✅ Habit trackers for daily goals  
- 🔖 Browser bookmarks (hard to organize across devices)
- ✉️ Writing similar emails repeatedly
- 📁 Managing files shared from other apps

**The result?** Context switching, lost productivity, and frustration.

### The Solution

Build **one app** that does all these things in a way that works for me. No unnecessary features, no bloat just the tools I actually use daily.

### The Learning Experience

This project serves a dual purpose:
1. ✅ **Practical Tool** - I use this app every single day
2. 📚 **Learning Platform** - Hands-on experience with:
   - Flutter framework and Dart language
   - State management patterns
   - File I/O and data persistence
   - Android permissions and intents
   - Material Design 3
   - App architecture and clean code

---

## 🗺️ Roadmap

### ✅ Completed (v1.0)

- [x] Daily goals tracking with device calendar integration
- [x] In-app calendar system with event creation and management
- [x] **Recurring events** - Daily, Weekly, Monthly patterns with optional end dates
- [x] **Customizable notification timing** - 8 options (none, at time, 30m, 1h, 3h, 1d, 2d, 1w)
- [x] Smart recurring event display (shows only next occurrence)
- [x] Markdown editor with import/export
- [x] Link manager with metadata fetching
- [x] Email templates with placeholders
- [x] File receiver with share intent
- [x] Settings and customization
- [x] Unified download system
- [x] Calendar selection (choose which device calendars to show)
- [x] Debug console with comprehensive logging
- [x] Material Design 3 UI


### 🔮 Future Features (Ideas)

- [ ] **Cloud Sync** - Sync data across devices
- [ ] **Dark/Light Theme Toggle** - User-selectable themes
- [ ] **Home Screen Widgets** - Quick access widgets
- [ ] **Advanced Calendar Features** - Create/edit device calendar events
- [ ] **Backup & Restore** - Export/import all app data
- [ ] **Global Search** - Search across all features
- [ ] **Categories & Tags** - Better organization
- [ ] **Statistics Dashboard** - Goal completion tracking
- [ ] **Multi-language Support** - Internationalization

> 💭 These are just ideas! This is a personal project, so features get added when I need them.

---

## 🤝 Contributing

This is primarily a **personal learning project**, but contributions are welcome!

### How to Contribute

1. **Report Bugs** - Open an issue with details
2. **Suggest Features** - Describe your idea
3. **Submit Pull Requests** - Fork, code, and PR

### Testing

**Primary Platform:** Android (Samsung)  
**Untested Platforms:** iOS, macOS, Web

If you have Apple devices and want to help test iOS/macOS compatibility, please reach out!

---

## 📄 License

This project is open source and available under the **MIT License**.

```
MIT License

Copyright (c) 2025 Le0nyx

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

<div align="center">

**Made with sleepless nights and lots of ☕**

*This is a personal learning project developed and tested exclusively on Android.*  
*The code may not follow all best practices, but it's functional*

<br>

~ [Leon](https://github.com/Le0nyx) and help of [Juli](https://github.com/MrJulol)

</div>
