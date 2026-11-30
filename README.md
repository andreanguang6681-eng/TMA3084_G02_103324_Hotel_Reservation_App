# Luxe Stay Hotel Reservation App

![Flutter CI](https://github.com/andreanguang6681-eng/TMA3084_G02_103324_Hotel_Reservation_App/actions/workflows/ci.yml/badge.svg)

A Flutter-based hotel reservation prototype developed for **TMA3084 Software Engineering Laboratory – Lab 06, Lesson 08**.

## Project Overview

Luxe Stay is a hotel reservation application that allows users to enter booking details, customise their preferences, and explore available room options.

## Features

- Guest information form
- Name, email and phone number validation
- Check-in date selection
- Guest number adjustment
- Room preference selection
- Breakfast preference
- Hotel policy acceptance
- Room listing with expandable room details
- Booking summary

## Technologies Used

- Flutter
- Dart
- Material Design 3
- Git and GitHub
- GitHub Actions

## Project Structure

```text
lib/
├── main.dart
├── booking_form_page.dart
├── room_list_page.dart
├── room_type.dart
└── validators.dart

test/
├── validators_test.dart
├── booking_form_test.dart
└── room_list_test.dart

.github/
└── workflows/
    └── ci.yml
```

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Visual Studio Code or Android Studio

### Installation

1. Clone the repository:

```bash
git clone https://github.com/andreanguang6681-eng/TMA3084_G02_103324_Hotel_Reservation_App.git
```

2. Navigate to the project folder:

```bash
cd TMA3084_G02_103324_Hotel_Reservation_App
```

3. Install dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run
```

## Testing and Code Coverage

Run code analysis:

```bash
flutter analyze
```

Run all tests:

```bash
flutter test
```

Generate code coverage:

```bash
flutter test --coverage
```

### Test Results

- Total tests passed: 23
- Code analysis: No issues found
- Line coverage: 92.13%
- Required coverage: At least 60%

## Continuous Integration (CI)

GitHub Actions automatically performs the following tasks whenever code is pushed to the `main` branch or a pull request targets `main`:

1. Checks out the repository.
2. Sets up the Flutter environment.
3. Installs project dependencies.
4. Runs Flutter code analysis.
5. Executes automated tests with coverage.
6. Uploads the coverage report as an artifact.

## GitHub Repository

[Hotel Reservation App](https://github.com/andreanguang6681-eng/TMA3084_G02_103324_Hotel_Reservation_App)

## Course Information

- **Course:** TMA3084 Software Engineering Laboratory
- **Lab:** Lab 06 – Lesson 08
- **Group:** G02
- **Student Matrix Number:** 103324