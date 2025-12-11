⚠️ Business Constraints & Validations

1. Data Immutability (The "Read-Only" Rule)

To strictly comply with IUU regulations regarding data integrity:

Rule: Once a FishingLog has sync_status = 'synced', it CANNOT be edited or deleted on the mobile device.

Reason: Prevent tampering with data after it has been reported to the Government.

UI Logic:

// If synced, edit button is disabled or hidden
bool isReadOnly = log.syncStatus == SyncStatus.synced;


2. Sync Conflict Resolution Strategy

User Generated Data (Logs, Crew Notes): Client Wins.

Scenario: User edits a log offline. Server has an old version.

Resolution: Mobile pushes the new version. Server overwrites.

System State Data (Trip Status, VMS Status): Server Wins.

Scenario: Mobile thinks Trip is in_progress. Admin cancels trip on Desktop.

Resolution: Mobile receives cancelled status on next sync and forces the app to stop the trip workflow.

3. Trip Logic Constraints

Captain Permission: Only a user authenticated with vessel_code can create/start a trip.

Sequential Trips: A vessel cannot have two in_progress trips simultaneously.

Crew Locking: The Crew List is locked (no add/remove) once the Trip Status becomes in_progress.

4. Input Validations (Mobile Side)

Catch Weight:

Must be > 0.

Soft Limit: If catch_weight_kg > 500kg, show a "Confirmation Dialog" (Are you sure?) to prevent typos (e.g., 50 vs 500).

GPS Coordinates:

Latitude: -90 to 90.

Longitude: -180 to 180.

Must not be 0,0 (Null Island).

Timestamps: log_time cannot be in the future relative to device time.

5. Technical & Security Constraints

Local Storage: Must use SQLite (via sqflite or drift) for structured data. SharedPreferences is only for simple settings.

Secure Token Storage: JWT Access/Refresh Tokens must be stored in FlutterSecureStorage (Keychain/Keystore), NEVER in plain text/SQLite.

Background Sync: Must use WorkManager (Android) / BGAppRefresh (iOS). Sync interval should be conservative (e.g., min 15 mins) to save battery.