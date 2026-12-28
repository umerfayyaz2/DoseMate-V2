
# DoseMate V2

**A Full-Stack iOS Application for Medication Tracking and Management.**

DoseMate V2 is a medication tracking application that I developed to help users manage their medicines, organize medication schedules, track daily doses, and monitor their medication history.

The application consists of a native iOS frontend built with SwiftUI and a REST API backend developed using Spring Boot and Java. It uses MySQL for data storage and provides features such as medication management, dose tracking, inventory monitoring, and automated missed-dose detection.

The project is organized into separate frontend, backend, and database modules to keep the codebase structured, maintainable, and easy to extend.

---

## 1. Project Organization

```text
DoseMate - v2/
│
├── ios/
│   └── DoseMateV2/
│       ├── DoseMateV2.xcodeproj     # Native SwiftUI Xcode project
│       └── DoseMateV2/
│           ├── App/                  # Application entry point and app state
│           ├── Core/
│           │   ├── Networking/       # APIClient and API communication
│           │   └── Services/         # Keychain, Haptics, Notifications
│           ├── Theme/                # DesignTokens and custom medicine shapes
│           ├── Components/           # Reusable UI components
│           ├── Models/               # User, Medicine, and Dose models
│           ├── Features/
│           │   ├── Auth/             # Authentication
│           │   ├── Onboarding/       # User onboarding
│           │   ├── Dashboard/        # Main dashboard
│           │   ├── Medicines/        # Medicine management
│           │   ├── Doses/            # Dose tracking
│           │   ├── History/          # Medication history
│           │   ├── Profile/          # User profile
│           │   └── MainTabView.swift
│           └── Resources/            # AppIcon and AccentColor
│
├── backend/
│   ├── pom.xml                       # Maven build configuration
│   └── src/
│       └── main/
│           ├── java/com/dosemate/v2/
│           │   ├── DoseMateV2Application.java
│           │   ├── config/           # SecurityConfig, JwtUtils
│           │   ├── controller/       # REST API controllers
│           │   ├── dto/              # Data Transfer Objects
│           │   ├── entity/           # Database entities
│           │   ├── exception/        # Exception handling
│           │   ├── repository/       # Database repositories
│           │   ├── security/         # Authentication and JWT security
│           │   └── service/          # Application business logic
│           └── resources/
│               └── application.properties.example
│
├── database/
│   └── create_database.sql           # Database schema
│
├── .gitignore                        # Git ignore configuration
└── README.md                         # Project documentation
```

---

## 2. Key Highlights & Features

### 1. Interactive Drag-the-Pill Gesture
- A custom horizontal slider allows users to mark a dose as TAKEN by dragging the pill-shaped control beyond 85% of its track.
- Includes haptic feedback and smooth spring animations.

### 2. 5-Second Instant Undo
- After taking or skipping a dose, a floating notification appears with a 5-second countdown.
- Users can undo their action, with the associated inventory changes automatically restored.

### 3. Timezone-Aware UTC Scheduling
- Medication schedules use the user's local time and configured IANA timezone (such as `Asia/Karachi`).
- Dose timestamps are stored in UTC.
- Future schedules are recalculated when the timezone changes without modifying historical records.

### 4. Decimal-Based Medicine Inventory
- Supports fractional medicine quantities, such as 0.5 tablets, using `DECIMAL(10,2)` precision.
- Inventory management prevents stock from becoming negative.

### 5. Automatic Missed-Dose Detection
- A scheduled Spring Boot background task checks pending doses every hour.
- Automatically marks overdue doses as MISSED after a two-hour grace period.

### 6. Medication History Preservation
- Dose records maintain historical medicine details, including medicine name, dosage, medicine type, and units per dose.
- Previous medication history remains available even if a medicine is deleted.

---

## 3. Technology Stack

| Component | Technology |
|---|---|
| iOS Frontend | Swift, SwiftUI |
| Backend | Java 21, Spring Boot 3.3.4 |
| API | REST API |
| Database | MySQL |
| Database Access | Spring Data JPA |
| Authentication | JWT |
| Build Tool | Maven |
| IDE | Xcode |

---

## 4. Quickstart

### Backend (Spring Boot)

1. Make sure MySQL is running on `localhost:3306`.
2. Execute `database/create_database.sql` to create the `dosemate_v2` database.
3. Copy `backend/src/main/resources/application.properties.example` to `backend/src/main/resources/application.properties`.
4. Configure your MySQL credentials and JWT secret in the local properties file.
5. Open the terminal and run:

```bash
cd backend
mvn spring-boot:run
```

6. Verify the backend using:

```bash
curl http://localhost:8081/api/v1/health
```

Expected response:

```json
{
  "status": "UP",
  "application": "DoseMate V2"
}
```

### iOS Frontend (Xcode)

1. Open `ios/DoseMateV2/DoseMateV2.xcodeproj` in Xcode 16 or later.
2. Select the `DoseMateV2` target scheme.
3. Select an available iOS Simulator.
4. Press **Cmd + R** to build and run the application.

**Note:** Make sure the backend is running and the API base URL is correctly configured for your simulator or device before testing API-dependent features.

---

## 5. Project Repository

**GitHub:** https://github.com/umerfayyaz2/DoseMate-V2
