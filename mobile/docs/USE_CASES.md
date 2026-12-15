📘 Use Cases - FVMMS Mobile App

🎣 UC-01: Captain Authentication (Vessel-Based)

Actor: Captain / Vessel Representative
Goal: Access the application to manage trip and logs.
Context: Authentication is based on vessel_code, not a personal email. This is crucial because multiple captains might operate the same vessel over time.

Preconditions

Vessel account created by Government/Admin.

Device has Internet connection (required for initial login).

Main Flow

User opens app and enters vessel_code and password.

System validates credentials against User table (verifying role is captain or fleet_owner linked to vessel).

System returns JWT Token + Vessel Profile.

Bootstrapping: App automatically downloads "Master Data" (Species list, Port list) for offline usage.

App redirects to Home Dashboard.

Alternative Flows

2a. Credentials Invalid: Show error "Mã tàu hoặc mật khẩu không đúng".

2b. Vessel Status != active: Deny login, show "Tàu đang bị đình chỉ hoặc bảo trì".

4a. Download Failed: Retry button appears. User cannot proceed without Master Data.

🚢 UC-02: Start Fishing Trip ("Go Immediately")

Actor: Captain
Goal: Declare the start of a fishing trip immediately without waiting for manual admin approval.
Context: Captain needs to leave port immediately. The system prioritizes operation speed but flags risks asynchronously.

Preconditions

User is logged in.

No other trip is currently in_progress locally.

Main Flow

Captain selects "Tạo chuyến đi mới" (Create New Trip).

App generates a local Trip ID and sets status to planned.

Captain reviews/updates Crew List (optional).

Captain clicks "Xuất bến" (Start Trip).

App updates Trip status to in_progress locally.

Background: App attempts to sync start event to Server.

Server validates documents. If valid -> Server confirms in_progress.

Alternative Flows

6a. No Network: Trip remains in_progress locally. Sync is queued.

7a. Documents Expired/Missing: Server sets status to in_progress_at_risk. Mobile app receives this status later and notifies Captain via alert, but does not stop the trip (Safety First principle).

🐟 UC-03: Recording Catch (Offline-First)

Actor: Fisherman / Captain
Goal: Record a catch log (species, weight, location) for IUU compliance.
Context: Usually happens at sea with NO Internet connection. Accuracy and speed are key.

Preconditions

Trip is in_progress.

GPS location service is enabled on the device.

Main Flow

User opens "Nhật ký khai thác" -> "Thêm mới".

App auto-fills GPS (latitude, longitude) and Time (log_time).

User selects Species (from offline Master Data).

User enters catch_weight_kg.

Validation: If weight > 500kg, show confirmation dialog (Soft Validation).

User clicks Save.

App saves to Local DB (SQLite) with sync_status = 'pending'.

App adds item to OfflineQueue.

Alternative Flows

2a. No GPS Signal: Allow manual entry but flag gps_accuracy as null or high error.

6a. Validation Fail: User corrects weight or species.

🔄 UC-04: Sync Data (Return to Connectivity)

Actor: System (Background Service) / Captain
Goal: Synchronize offline logs to the server to ensure data integrity.
Context: Vessel moves into cellular range or connects to Wi-Fi at port.

Main Flow

Network connection is detected by connectivity_plus or WorkManager.

Background service queries OfflineQueue.

Batch Upload: App sends pending FishingLog items to API.

Server processes and acknowledges success (HTTP 200).

App updates local sync_status to synced.

App locks the log entry (UI becomes Read-Only).

Business Rules

Client Wins: For log creation details (weight, species), mobile data is the source of truth.

Server Wins: For Trip Status updates (e.g., if Admin cancelled trip remotely), mobile accepts server state.