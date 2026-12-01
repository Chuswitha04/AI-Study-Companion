# AI-Study-Companion

### UNAI TECH Virtual Internship Program 2026

**A Student-Focused Mobile Application for Study Notes Management**

---

## 1. Project Overview

AI-Study-Companion is a mobile application developed to help students organize, manage and access their study notes in one place.

The application provides a centralized platform where students can create notes, view saved notes, search for specific information and filter notes according to subjects.

The project is developed using Flutter and Dart for the frontend, Python FastAPI for backend services and SQLite for database management.

The application is designed to support future AI-powered learning functionalities such as automatic note summarization, flashcard generation and quiz generation.

## 2. Problem Statement

Students often maintain their study materials in different notebooks, documents and applications. This makes it difficult to organize information and find specific topics during revision.

AI-Study-Companion aims to provide a simple mobile application that helps students manage their study notes in an organized and convenient way.

## 3. Project Objectives

- Develop a user-friendly mobile application.
- Provide a platform for creating and managing study notes.
- Allow students to view their saved notes.
- Implement search functionality.
- Filter notes according to subjects.
- Integrate the frontend with backend APIs.
- Store note information using SQLite.
- Provide a foundation for future AI-based study assistance.

## 4. Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Mobile application development |
| Dart | Frontend programming |
| Python | Backend programming |
| FastAPI | REST API development |
| SQLite | Database management |
| HTTP | Frontend-backend communication |
| JSON | Data exchange format |
| Visual Studio Code | Code editor |
| Android Studio | Android emulator |
| Git | Version control |
| GitHub | Source code hosting |

## 5. Main Features

### Currently Implemented in the Project Code

- Notes Management interface.
- Note data model.
- SQLite database helper.
- FastAPI backend structure.
- Note creation and retrieval API endpoints.
- Note update and deletion API endpoints.
- Search and subject-filter controls.
- HTTP/JSON API service.

### Functionality Requiring Final Verification

- Creating and saving notes through the application.
- Viewing saved notes.
- Searching and filtering notes.
- Deleting notes.
- Updating notes through the mobile interface.
- Frontend and backend communication.
- Database persistence.

### Planned AI Features

- AI-based note summarization.
- Automatic flashcard generation.
- AI quiz generation.
- Personalized study assistance.
- Study progress tracking.

**Note:** The AI features listed above are planned enhancements and are not yet confirmed as integrated into the current application.

## 6. System Architecture

The application follows a frontend-backend-database architecture.

```text
              STUDENT / USER
                    |
                    v
          FLUTTER MOBILE APPLICATION
                    |
                    v
            NOTES MANAGEMENT
                    |
                    v
                API SERVICE
                HTTP / JSON
                    |
                    v
             PYTHON FASTAPI
                 BACKEND
                    |
                    v
              SQLITE DATABASE
```

### Application Workflow

1. The student opens the Flutter mobile application.
2. The Notes Management screen is displayed.
3. The student performs a note-management operation.
4. The API service sends requests to the backend where applicable.
5. FastAPI processes the request.
6. SQLite stores or retrieves the relevant information.
7. The response is returned to the application.

## 7. Project Modules

### 7.1 Notes Management Module

This is the primary module of the application.

Functionalities include:

- Creating study notes.
- Viewing saved notes.
- Searching notes.
- Filtering notes by subject.
- Deleting notes.

### 7.2 Frontend Module

Developed using Flutter and Dart.

It provides the user interface and handles user interactions.

### 7.3 Backend Module

Developed using Python FastAPI.

It handles HTTP requests and provides note-management API endpoints.

### 7.4 Database Module

SQLite is used to store and manage study-note information.

### 7.5 Future AI Study Assistance Module

Planned features include note summarization, flashcards and quiz generation.

## 8. Database Design

The main database entity is the Notes table.

| Field | Description |
|---|---|
| id | Unique note identifier |
| title | Title of the note |
| subject | Subject associated with the note |
| content | Main note content |
| createdAt | Note creation date and time |

The database supports the following operations:

- INSERT – Add a new note.
- SELECT – Retrieve notes.
- UPDATE – Modify existing notes.
- DELETE – Remove notes.

The project includes a Flutter SQLite database helper and a backend SQLite implementation. These are separate database components unless synchronization is explicitly implemented.

## 9. API Documentation

The Python FastAPI backend provides the following note-management endpoints.

| HTTP Method | Endpoint | Description |
|---|---|---|
| GET | `/` | Backend welcome endpoint |
| GET | `/notes` | Retrieve all notes |
| POST | `/notes` | Create a new note |
| PUT | `/notes/{note_id}` | Update an existing note |
| DELETE | `/notes/{note_id}` | Delete a note |

### API Testing

FastAPI provides an interactive Swagger UI for testing API endpoints.

When the backend is running locally, open:

```text
http://127.0.0.1:8000/docs
```

The `/health` endpoint can also be tested if it is present in the submitted backend version.

## 10. Project Folder Structure

The following is the logical organization of the project. Actual folder names may differ according to the existing project structure.

```text
AI-Study-Companion/
│
├── app/
│   ├── lib/
│   │   ├── main.dart
│   │   ├── models/
│   │   │   └── note.dart
│   │   ├── screens/
│   │   │   └── notes_screen.dart
│   │   ├── services/
│   │   │   └── api_service.dart
│   │   └── database/
│   │       └── database_helper.dart
│   │
│   ├── android/
│   ├── test/
│   └── pubspec.yaml
│
├── backend/
│   ├── main.py
│   ├── requirements.txt
│   └── study_companion.db
│
├── README.md
└── docs/
    └── screenshots/
```

## 11. Installation and Setup

### Prerequisites

Install the following tools:

- Flutter SDK.
- Dart SDK (included with Flutter).
- Python 3.
- Visual Studio Code.
- Android Studio.
- Android Emulator.
- Git.

### Step 1: Clone the Repository

Open PowerShell or the terminal and execute:

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
```

Navigate to the project folder:

```bash
cd AI-Study-Companion
```

### Step 2: Set Up the Flutter Application

Navigate to the Flutter application folder:

```bash
cd app
```

Install dependencies:

```bash
flutter pub get
```

Check the Flutter installation:

```bash
flutter doctor
```

### Step 3: Set Up the Backend

Open another terminal and navigate to the backend directory:

```bash
cd backend
```

Install the required Python packages:

```bash
python -m pip install -r requirements.txt
```

### Step 4: Start the FastAPI Server

Execute:

```bash
python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

The backend server will be available at:

```text
http://127.0.0.1:8000
```

API documentation:

```text
http://127.0.0.1:8000/docs
```

Keep the backend terminal running while testing the application.

### Step 5: Configure the Android Emulator

For an Android emulator running on the same computer as the backend, the Flutter application can access the computer's local server using:

```dart
static const String baseUrl = 'http://10.0.2.2:8000';
```

If using a physical Android phone, configure the computer's reachable local network IP address instead.

For development using HTTP, Android may require cleartext traffic to be enabled in the existing Android application manifest.

### Step 6: Run the Flutter Application

Open a separate terminal in the `app` directory.

Execute:

```bash
flutter pub get
```

Check for code issues:

```bash
flutter analyze
```

Run tests:

```bash
flutter test
```

Check connected devices:

```bash
flutter devices
```

Run the application:

```bash
flutter run
```

To select a particular emulator, use its device ID shown by `flutter devices`:

```bash
flutter run -d emulator-5554
```

## 12. Testing

The application has undergone initial development and emulator testing.

| Test Case | Current Status |
|---|---|
| Flutter project build | Successfully built |
| Application launch | Opened in Android emulator |
| Add Note dialog | Opened using an ADB-injected tap |
| Manual button interaction | Further verification required |
| Note creation | End-to-end verification required |
| Search and filtering | End-to-end verification required |
| Note deletion | End-to-end verification required |
| API integration | Requires final verification |
| Database persistence | Requires final verification |

Further functional and integration testing is required to confirm the complete application workflow.

## 13. Challenges Faced

### ADB Connection Issue

Initially, the ADB command was not recognized by PowerShell because the Android SDK Platform-Tools directory was not configured in the system PATH.

**Resolution:** The Android SDK Platform-Tools location was identified and used to execute ADB commands.

### Emulator Device Detection

Flutter successfully generated the debug APK, but the emulator was temporarily not detected during installation.

**Resolution:** The emulator connection was checked and the application was subsequently opened.

### Button Interaction Issue

The application opened in the emulator, but manual button interaction was unreliable.

**Current Action:** Further debugging and emulator interaction testing are required.

### Backend Integration

Connecting the Flutter frontend with FastAPI and SQLite requires consistent request and response handling.

**Current Action:** Additional API and database integration testing is required.

## 14. Future Enhancements

The following features are planned for future development:

1. Complete and stabilize note-management operations.
2. Improve application navigation and user experience.
3. Complete the mobile note-editing interface.
4. Implement AI-based note summarization.
5. Develop automatic flashcard generation.
6. Implement AI-based quiz generation.
7. Add study progress tracking.
8. Introduce study reminders.
9. Improve application security.
10. Perform comprehensive testing.
11. Prepare the application for deployment.

## 15. December Development Roadmap

| Milestone | Planned Work |
|---|---|
| Milestone 1 | Stabilize the application and emulator interactions |
| Milestone 2 | Complete and verify note-management features |
| Milestone 3 | Improve backend and database integration |
| Milestone 4 | Develop AI summaries, flashcards and quizzes |
| Milestone 5 | Improve security, testing and deployment readiness |

## 16. Conclusion

AI-Study-Companion is developed to provide students with a convenient platform for managing study notes.

The project has established the Flutter frontend, Notes Management interface, note data model, SQLite database helper and FastAPI backend structure.

The development process has provided practical experience in mobile application development, backend API development, database management, debugging and testing.

The next development phase will focus on stabilizing the existing application and introducing advanced AI-based learning features.

## 17. Project Information

**Project Name:** AI-Study-Companion

**Internship:** UNAI TECH Virtual Internship Program 2026

**Submitted By:** T. Chuswitha

**Domain:** Mobile App Development

**GitHub Repository:** https://github.com/Chuswitha04/AI-Study-Companion

---

## Author

**T. Chuswitha**

Mobile App Development Intern
