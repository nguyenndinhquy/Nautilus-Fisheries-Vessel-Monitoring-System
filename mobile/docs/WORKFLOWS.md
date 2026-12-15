🔄 API Workflows & Sequences

WF-01: Authentication & Bootstrapping

Sequence to initialize the app state and prepare for offline usage.

Login:

Endpoint: POST /api/auth/login

Body: { "vessel_code": "VN-12345-TS", "password": "..." }

Response: { "accessToken": "jwt...", "refreshToken": "...", "user": {...}, "vesselId": "uuid" }

Action: Store tokens in flutter_secure_storage.

Load Master Data (Offline Cache):

Endpoint: GET /api/sync/download?type=species

Endpoint: GET /api/sync/download?type=ports

Action: Save JSON response to SQLite tables species and ports.

Check Current Trip State:

Endpoint: GET /api/trips?status=in_progress&limit=1

Logic:

If exists (200 OK + Data): Navigate to Trip Dashboard.

If null (200 OK + Empty): Navigate to Home (Ready to create trip).

WF-02: Offline Log Creation & Sync Strategy

Phase 1: Local Save (No Network)

User Action: Click "Save" on Catch Form.

Local DB (SQLite):

INSERT INTO fishing_logs (id, trip_id, weight, species_code, sync_status, lat, lng, created_at)
VALUES ('uuid-v4', 'current-trip-id', 120.5, 'TUN', 'pending', 9.5, 105.2, NOW());


Queueing:

Ideally, query WHERE sync_status = 'pending' directly rather than a separate queue table to reduce complexity.

Phase 2: Background Sync (WorkManager)

Trigger: Network ON or Periodic Task (15 mins).

Read: SELECT * FROM fishing_logs WHERE sync_status = 'pending'.

Loop/Batch Send:

Endpoint: POST /api/fishing-logs/batch (Preferred over single requests)

Payload:

{
  "tripId": "current-trip-id",
  "logs": [
    {
      "localId": "uuid-v4",
      "speciesCode": "TUN",
      "catchWeightKg": 120.5,
      "clientTimestamp": "2025-10-27T08:00:00Z",
      "coordinates": { "lat": 9.5, "lng": 105.2 }
    }
  ]
}


On Success (HTTP 200/201):

Action: UPDATE fishing_logs SET sync_status = 'synced' WHERE id IN (...).

UI Update: Use Riverpod ref.invalidate(logsProvider) to refresh UI state (disable Edit button).

On Conflict/Error:

400 Bad Request: Mark as failed locally. Show specific error on UI (e.g., "Invalid Species").

500 Server Error: Do nothing. Retry next cycle (Exponential backoff).

WF-03: Ending a Trip

Pre-check:

App checks SELECT count(*) FROM fishing_logs WHERE sync_status != 'synced'.

If count > 0: Show warning dialog "Bạn còn dữ liệu chưa đồng bộ. Vui lòng kết nối mạng để đồng bộ trước khi kết thúc."

Send Request:

Endpoint: PATCH /api/trips/:id

Body: { "tripStatus": "completed", "actualReturnTime": "ISO-DATE" }

Handle Response:

Success: Clear local current_trip_id. Show Summary Screen.

Fail: Alert user (e.g., "Trip cannot be closed while at sea").