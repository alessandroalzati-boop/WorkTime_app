# WorkTime – Work Hours & Overtime Tracker

## Overview

**WorkTime** is a cross-platform application developed using **Flutter and Dart**, designed to help users track their working hours, monitor overtime, and organize their work schedules.

The application provides a simple and intuitive interface for recording daily work activities, keeping track of completed hours, and viewing useful information about working time.

WorkTime aims to make work-hour management easier by providing users with a dedicated digital tool for monitoring their working activity and keeping their records organized.

## Main Features

### 1. Work Hours Tracking

WorkTime allows users to record and manage their daily working hours.

The application supports:

- Recording work start and end times.
- Managing daily working sessions.
- Calculating total working time.
- Recording break durations.
- Tracking completed working hours.

### 2. Overtime Management

The application helps users monitor overtime by comparing their actual working hours with their ordinary working schedule.

This allows users to keep track of additional time worked and better understand their working activity.

### 3. Workday Management

WorkTime provides tools for organizing and reviewing individual workdays.

Users can manage their daily records and access information about their working activity.

### 4. Workday Types

The application supports different workday types, including:

- **Regular Working Days:** days dedicated to ordinary work activities.
- **Holidays:** days identified as holidays within the application's workday management system.

### 5. Notifications

WorkTime includes a local notification system designed to provide reminders related to working hours.

Notifications help users stay informed about relevant work-time events.

### 6. Virtual Assistant

The application includes an integrated virtual assistant that provides predefined answers to frequently asked questions about WorkTime and its features.

It also includes a Help Center to make application information easier to access.

## Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development and user interface implementation. |
| Dart | Programming language used for application logic and functionality. |
| SQLite | Local database for storing work-hour records. |
| sqflite | Flutter package used to interact with the SQLite database. |
| Provider | State management and data sharing across application components. |
| flutter_local_notifications | Local notification management. |
| SharedPreferences | Local storage for application preferences. |

## Application Architecture

WorkTime is developed using Flutter and follows a structured approach to application development.

The project separates its main functionalities into different components to improve code organization, readability, and maintainability.

The application manages:

- Work-hour records.
- Daily working sessions.
- Break durations.
- Ordinary working time.
- Overtime calculations.
- Workday classifications.
- Local notifications.
- User preferences.

## Data Storage

WorkTime uses **SQLite** as its local database system.

Working records are stored directly on the device, allowing users to access their information without requiring a remote database connection.

This approach provides local data persistence and allows the application to retain saved records between sessions.

## Getting Started

To run WorkTime locally, make sure you have the required development tools installed.

### Requirements

- Flutter SDK.
- Dart SDK (included with Flutter).
- Android Studio or Visual Studio Code.
- An Android emulator or a compatible physical device.

### Installation

1. Clone the repository:

```bash
git clone YOUR_REPOSITORY_URL
```

2. Open the project directory:

```bash
cd WorkTime-Tracker
```

3. Install the project dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run
```

### Build an Android APK

To generate a release APK, execute:

```bash
flutter build apk --release
```

The generated APK can be found at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Useful Flutter Resources

If you are new to Flutter development, the following official resources can help you get started:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write Your First Flutter App](https://docs.flutter.dev/get-started/codelab)
- [Flutter Learning Resources](https://docs.flutter.dev/reference/learning-resources)
- [Flutter Official Documentation](https://docs.flutter.dev/)

These resources include tutorials, examples, development guides, and a complete API reference.

## Project Goals

WorkTime was developed as a software development project focused on working-time management.

The project provides practical experience with several important development concepts:

- Cross-platform mobile development using Flutter.
- Dart programming.
- User interface development.
- Local database integration with SQLite.
- Data persistence.
- Work-hour and overtime calculations.
- State management.
- Local notification systems.
- Application architecture and code organization.

## Summary

**WorkTime** is a work-hours and overtime tracking application developed with Flutter and Dart. It provides tools for recording working sessions, calculating completed hours, monitoring overtime, managing workdays, and receiving local notifications.

By combining Flutter, SQLite, and local application services, WorkTime offers an organized solution for managing working-time records directly on a device.
