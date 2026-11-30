# My Study Planner — Flutter & Dart Final Project

**Group Number:** 7  
**Project:** My Study Planner  
**Framework:** Flutter  
**Programming Language:** Dart  
**Database:** Firebase Cloud Firestore

---

## Group Registration Numbers

| No. | Registration Number |
|---|---|
| 1 | 26495/2024 |
| 2 | 27087/2024 |
| 3 | 27130/2024 |
| 4 | 26455/2024 |
| 5 | 27869/2024 |

---

## 1. Project Description

**My Study Planner** is a Flutter mobile application developed to help students organize their study goals, manage study hours, and monitor their academic progress.

The application provides a simple and interactive interface where students can create study goals, mark tasks as completed or incomplete, delete goals, search for specific goals, and view study statistics.

The application uses **Firebase Cloud Firestore** to store and manage study goals, allowing saved information to remain available when the application is closed and reopened.


## Application Screenshots

Home Screen

<img width="210" height="467" alt="1" src="https://github.com/user-attachments/assets/a501462a-e84f-4dd6-8c6d-f888bb5871b8" />


Add Goal Screen

<img width="209" height="471" alt="2" src="https://github.com/user-attachments/assets/19f216bb-c1f4-4a37-b8c9-c8fc49e468b4" />


Completed Goal

<img width="208" height="463" alt="3" src="https://github.com/user-attachments/assets/32ac3b37-9dd9-4b7b-b785-8618826c720d" />


## 2. Project Development Phases

### Phase 1: Static Screen

- Created a Flutter project named `study_planner`.
- Used `MaterialApp`, `Scaffold`, and `StatelessWidget`.
- Added an AppBar with the title **My Study Planner**.
- Created the initial study goal interface.
- Added a heading and Floating Action Button (FAB).
- Included `STATIC` comments above major widget sections.

### Phase 2: Working List

- Converted the main screen into a `StatefulWidget`.
- Stored study goals in a List of Maps.
- Used `ListView.builder` to display study goals dynamically.
- Added checkboxes to mark goals as completed or incomplete.
- Applied strikethrough styling to completed goals.
- Added functionality to delete study goals.
- Used `setState()` to update the user interface.
- Included `LOGIC` and `CONNECTION` comments.

### Phase 3: Statistics & Cards

- Added three statistics cards:
  - Total Study Hours
  - Completed Goals
  - Remaining Goals
- Used `fold()` to calculate total study hours.
- Used `where()` to count completed and remaining goals.
- Created a reusable `StatCard` StatelessWidget.
- Used `Row` and `Expanded` to arrange statistics cards.
- Implemented automatic statistics updates whenever study goals change.
- Added a friendly message when there are no study goals.

### Phase 4: Second Screen

- Created a separate `AddGoalScreen`.
- Added subject and study-hours input fields.
- Used `TextEditingController` to manage user input.
- Implemented input validation.
- Used `Navigator.push()` to open the second screen.
- Used `Navigator.pop()` to return the newly created goal.
- Used `dispose()` to release controllers and manage resources properly.

### Phase 5: Firebase Database Integration

- Integrated Firebase Cloud Firestore for database storage.
- Created a Firebase project named **My Study Planner**.
- Configured Firebase for the Flutter application using FlutterFire CLI.
- Added the `firebase_core` and `cloud_firestore` packages.
- Created a separate database helper file named `database_helper.dart`.
- Created a Firestore collection named `goals`.
- Implemented the following database operations:

| Method | Description |
|---|---|
| `getGoals()` | Retrieves saved study goals from Firestore. |
| `addGoal()` | Adds a new study goal to Firestore. |
| `updateGoal()` | Updates a goal's completion status. |
| `deleteGoal()` | Deletes a study goal from Firestore. |

- Used `async` and `await` for asynchronous database operations.
- Initialized Firebase before running the application.
- Implemented data persistence so study goals remain available after closing and reopening the application.

## 3. Key Features

- Add new study goals.
- Enter a subject and the number of study hours.
- Track total study hours.
- Mark study goals as completed or incomplete.
- Delete existing study goals.
- View completed and remaining goals.
- Search for study goals.
- Refresh the study-goal list.
- View statistics that update automatically.
- Save and retrieve study goals using Firebase Cloud Firestore.

## 4. Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Mobile application development framework. |
| Dart | Programming language. |
| Firebase Cloud Firestore | Cloud database for storing study goals. |
| `firebase_core` | Initializes Firebase in the Flutter application. |
| `cloud_firestore` | Connects Flutter to Cloud Firestore. |
| FlutterFire CLI | Configures Firebase for Flutter. |
| Visual Studio Code | Code editor and development environment. |
| Android Emulator / Android Device | Application testing. |

## 5. Project Structure

```text
Group_7_Study_Planner/
│
├── lib/
│   ├── main.dart
│   ├── database_helper.dart
│   └── firebase_options.dart
│
├── android/
├── web/
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

**Main files:**

- `main.dart` – Contains the application interface, navigation, and application logic.
- `database_helper.dart` – Handles communication with Firebase Firestore.
- `firebase_options.dart` – Contains Firebase configuration generated by FlutterFire CLI.
- `pubspec.yaml` – Defines project dependencies and configuration.

## 6. How to Run the Project

### Requirements

- Flutter SDK
- Dart SDK
- Visual Studio Code or Android Studio
- Android Emulator or a physical Android device
- Internet connection
- Firebase project configuration

### Installation Steps

**1. Clone the repository**

```bash
git clone https://github.com/izabayonazer-hash/Group_7_Study_Planner.git
```

**2. Open the project directory**

```bash
cd Group_7_Study_Planner
```

**3. Install project dependencies**

```bash
flutter pub get
```

**4. Check connected devices**

```bash
flutter devices
```

**5. Run the application**

```bash
flutter run
```

**Note:** The project requires its Firebase configuration to be present. The `firebase_options.dart` file is generated through FlutterFire CLI during Firebase setup.

## 7. Learning Outcomes

Through this project, Group 7 gained practical experience in:

- Building mobile applications using Flutter and Dart.
- Understanding Flutter widgets and layouts.
- Managing application state using `StatefulWidget` and `setState()`.
- Creating reusable widgets.
- Implementing navigation between screens.
- Handling and validating user input.
- Performing asynchronous operations using `async` and `await`.
- Integrating Firebase Cloud Firestore into a Flutter application.
- Performing database operations such as adding, retrieving, updating, and deleting records.

## 8. Conclusion

**My Study Planner** is a Flutter and Dart mobile application designed to help students organize their academic activities and monitor their study progress.

The application provides essential study-management features, including creating study goals, tracking study hours, marking tasks as completed, deleting goals, searching, and viewing statistics.

By integrating Firebase Cloud Firestore, the application also provides cloud-based storage for study goals.

Through this project, Group 7 demonstrated practical knowledge of mobile application development, Flutter widgets, state management, navigation, asynchronous programming, and Firebase database integration.

---

**Developed by Group 7**  
**Project:** My Study Planner  
**Framework:** Flutter  
**Language:** Dart  
**Database:** Firebase Cloud Firestore
