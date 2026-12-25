# DoseMate V2

**A Simplified, Beginner-Friendly, Modular Full-Stack iOS Application for Medication Tracking.**

Built as an independent, clean-slate second version of DoseMate. Designed specifically for undergraduate-level learning, internship presentation clarity, and ease of explanation.

---

## 1. Project Organization

```text
DoseMate - v2/
│
├── ios/
│   └── DoseMateV2/
│       ├── DoseMateV2.xcodeproj     # Native SwiftUI Xcode project (PBXFileSystemSynchronizedRootGroup)
│       └── DoseMateV2/               # Clean SwiftUI source structure
│           ├── App/                  # Application entry point (DoseMateV2App, AppState)
│           ├── Core/
│           │   ├── Networking/       # Native async/await APIClient with UTC ISO-8601 parsing
│           │   └── Services/         # KeychainService, HapticService, NotificationService
│           ├── Theme/                # DesignTokens, MedicineShapeView (6 vector shapes)
│           ├── Components/           # DragPillSlider, CommonViews (Buttons, Badges, Rings, Toasts)
│           ├── Models/               # UserModels, MedicineModels, DoseModels
│           ├── Features/             # MainTabView, Auth, Onboarding, Dashboard, Medicines, Doses, History, Profile
│           └── Resources/            # Assets.xcassets (AppIcon, AccentColor)
│
├── backend/                          # Spring Boot 3.3.4 REST API Service (Java 21)
│   ├── pom.xml                       # Maven build descriptor
│   └── src/
│       ├── main/java/com/dosemate/v2/
│       │   ├── DoseMateV2Application.java # Spring Boot entry point (@EnableScheduling)
│       │   ├── config/               # SecurityConfig, JwtUtils
│       │   ├── controller/           # AuthController, UserController, MedicineController, DoseController, DashboardController, HealthController
│       │   ├── dto/                  # AuthDtos, MedicineDtos, DoseDtos, DashboardResponse, HealthResponse
│       │   ├── entity/               # User, Medicine, MedicationSchedule, DoseRecord, Inventory
│       │   ├── exception/            # AppException, ResourceNotFoundException, GlobalExceptionHandler
│       │   ├── repository/           # UserRepository, MedicineRepository, MedicationScheduleRepository, DoseRecordRepository, InventoryRepository
│       │   ├── security/             # CustomUserDetails, JwtAuthenticationFilter
│       │   └── service/              # AuthService, MedicineService, DoseService, DashboardService, ScheduleGeneratorService, DoseSchedulerService
│       └── resources/
│           └── application.properties.example # Safe config template (copy to application.properties)
│
├── database/
│   └── create_database.sql           # Verified DDL schema for dosemate_v2
│
├── .gitignore                        # Git ignore rules for macOS, Xcode, Maven
└── README.md                         # Project introduction and quickstart
```

---

## 2. Key Highlights & Signature Features

1. **Interactive "Drag-the-Pill" Gesture:**
   - Custom horizontal slider where sliding the pill knob past 85% marks a dose as TAKEN with haptic feedback and spring physics.
2. **5-Second Floating Instant Undo:**
   - A floating countdown snackbar appears at the bottom after taking or skipping a dose, allowing instant one-tap undo with automated inventory restoration.
3. **Timezone-Aware UTC Scheduling:**
   - Doses are scheduled based on the patient's local wall-clock time in their configured IANA timezone (e.g. `Asia/Karachi`) and stored as precise UTC instants. Changing timezone safely recalculates future doses without altering historical patient records.
4. **Decimal Fractional Inventory:**
   - Supports fractional doses (e.g. 0.5 tablets) stored with `DECIMAL(10,2)` precision, preventing negative stock.
5. **Missed-Dose Auto Detection:**
   - Hourly Spring `@Scheduled` background task automatically transitions overdue pending doses (>2h grace period) to `MISSED`.
6. **Patient History Preservation:**
   - Dose records maintain historical snapshot columns (`medicine_name`, `dosage`, `medicine_type`, `units_per_dose`) with foreign key `ON DELETE SET NULL`, ensuring patient medical history remains intact even if a medicine is deleted.

---

## 3. Quickstart

### Backend (Spring Boot)
1. Ensure MySQL is running on `localhost:3306` and execute `database/create_database.sql` to create `dosemate_v2`.
2. Copy `backend/src/main/resources/application.properties.example` to `backend/src/main/resources/application.properties` and set your MySQL password and JWT secret.
3. Start the backend:
   ```bash
   cd backend
   mvn spring-boot:run
   ```
4. Verify the health check:
   ```bash
   curl http://localhost:8081/api/v1/health
   ```
   *Response:* `{"status":"UP","application":"DoseMate V2"}`

### iOS Frontend (Xcode)
1. Open `ios/DoseMateV2/DoseMateV2.xcodeproj` in Xcode 16+.
2. Select target scheme **DoseMateV2** and an iOS Simulator (e.g. iPhone 17).
3. Press **Cmd + R** to build and run.
