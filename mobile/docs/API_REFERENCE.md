# API Reference - FVMMS Backend

> **Base URL**: `/api`  
> **Authentication**: Most endpoints require Bearer Token in header: `Authorization: Bearer {token}`

---

## 📋 Table of Contents
1. [Authentication](#authentication)
2. [User Management](#user-management)
3. [Vessel Management](#vessel-management)
4. [Dashboard](#dashboard)
5. [Trip Planning](#trip-planning)
6. [Fishing Logs](#fishing-logs)
7. [Crew Management](#crew-management)
8. [Geofence & Violations](#geofence--violations)
9. [Sync](#sync)
10. [Compliance Reports](#compliance-reports)
11. [Upload](#upload)

---

## Authentication

| Method | Endpoint | Auth Required | Request Body | Data Type | Validation Rules | Success Response |
|--------|----------|---------------|--------------|-----------|------------------|------------------|
| POST | `/api/auth/register` | ❌ | `username`, `password`, `confirmPassword`, `email?`, `phone?`, `role?` | String, String, String, String, String, Enum | username: min=4, max=32<br>password: min=8, max=128, must include uppercase, lowercase, digit, special char<br>confirmPassword: must match password<br>email: valid email format, max=100<br>phone: regex `/^0\d{9}$/`<br>role: enum(admin, government, fleet_owner, fisherman, captain) | `{status:"success", data:{user, accessToken, refreshToken}}` |
| POST | `/api/auth/login` | ❌ | `username?`, `email?`, `password`, `rememberMe?` | String, String, String, Boolean | username OR email required<br>password: min=8, max=128<br>rememberMe: boolean (default: false) | `{status:"success", data:{user, accessToken, refreshToken}}` |
| POST | `/api/auth/refresh` | ❌ | `refreshToken` | String | refreshToken: min=10 | `{status:"success", data:{accessToken, refreshToken}}` |
| POST | `/api/auth/forgot-password` | ❌ | `email?`, `username?` | String, String | email OR username required<br>email: valid email format | `{status:"success", message:"Password reset email sent"}` |
| POST | `/api/auth/reset-password` | ❌ | `token`, `newPassword`, `confirmPassword` | String, String, String | token: min=10<br>newPassword: min=8, must include uppercase, lowercase, digit, special char<br>confirmPassword: must match newPassword | `{status:"success", message:"Password reset successful"}` |
| POST | `/api/auth/change-password` | ✅ | `currentPassword`, `newPassword`, `confirmPassword` | String, String, String | currentPassword: min=8<br>newPassword: min=8, must differ from current, must include uppercase, lowercase, digit, special char<br>confirmPassword: must match newPassword | `{status:"success", message:"Password changed successfully"}` |
| POST | `/api/auth/logout` | ✅ | - | - | - | `{status:"success", message:"Logout successful"}` |
| GET | `/api/auth/me` | ✅ | - | - | - | `{status:"success", data:{user}}` |

---

## User Management

| Method | Endpoint | Auth Required | Request Body/Params | Data Type | Validation Rules | Success Response |
|--------|----------|---------------|---------------------|-----------|------------------|------------------|
| GET | `/api/user/me` | ✅ | - | - | - | `{status:"success", data:{user}}` |
| PATCH | `/api/user/me` | ✅ | `username?`, `email?`, `phone?` | String, String, String | username: min=4, max=32<br>email: valid email, max=100<br>phone: regex `/^0\d{9}$/` | `{status:"success", data:{user}}` |
| GET | `/api/user` | ✅ (Admin/Gov/Owner) | Query: `keyword?`, `role?`, `limit?`, `offset?` | String, Enum, Number, Number | keyword: string<br>role: enum(admin, government, fleet_owner, fisherman, captain)<br>limit: min=1, max=100, default=20<br>offset: min=0, default=0 | `{status:"success", data:{items, total, limit, offset}}` |
| POST | `/api/user` | ✅ (Admin/Gov) | `username`, `password`, `email?`, `phone?`, `role?`, `isActive?` | String, String, String, String, Enum, Boolean | username: min=4, max=32<br>password: min=6<br>email: valid email, max=100<br>phone: regex `/^0\d{9}$/`<br>role: enum(admin, government, fleet_owner, fisherman, captain)<br>isActive: boolean | `{status:"success", data:{user}}` |

---

## Vessel Management

### General

| Method | Endpoint | Auth Required | Request Body/Params | Data Type | Validation Rules | Success Response |
|--------|----------|---------------|---------------------|-----------|------------------|------------------|
| POST | `/api/vessels` | ✅ (Admin/Gov) | `vesselCode`, `vesselName?`, `vesselType?`, `lengthMeters?`, `grossTonnage?`, `enginePowerHp?`, `buildYear?`, `registrationPort?`, `imoNumber?`, `vmsDeviceId?` | Multiple | *See vessel.validation* | `{status:"success", data:{vessel}}` |
| GET | `/api/vessels` | ✅ | Query: `search?`, `status?`, `limit?`, `offset?` | String, Enum, Number, Number | search: string<br>status: enum(active, inactive, maintenance, decommissioned)<br>limit: default=20<br>offset: default=0 | `{status:"success", data:{items, total}}` |
| GET | `/api/vessels/lookup` | ❌ | Query: `code` | String | code: string (vesselCode) | `{status:"success", data:{vessel}}` |
| GET | `/api/vessels/:id` | ✅ | Params: `id` | UUID | id: valid UUID | `{status:"success", data:{vessel}}` |
| PUT | `/api/vessels/:id` | ✅ (Admin/Gov) | Same as POST (all optional) | Multiple | - | `{status:"success", data:{vessel}}` |
| DELETE | `/api/vessels/:id` | ✅ (Admin/Gov) | Params: `id` | UUID | id: valid UUID | `{status:"success", message}` |

### Captain Assignment

| Method | Endpoint | Auth Required | Request Body/Params | Data Type | Validation Rules | Success Response |
|--------|----------|---------------|---------------------|-----------|------------------|------------------|
| GET | `/api/vessels/captain/me/vessels` | ✅ (Captain) | - | - | - | `{status:"success", data:{vessels}}` |
| POST | `/api/vessels/captain/:vesselId/captain` | ✅ (Admin/Gov/Owner) | `captainId`, `joinDate`, `notes?` | UUID, Date, String | captainId: valid UUID<br>joinDate: valid date<br>notes: string | `{status:"success", data:{assignment}}` |
| GET | `/api/vessels/captain/:vesselId/captain` | ✅ (Admin/Gov/Owner) | Params: `vesselId` | UUID | vesselId: valid UUID | `{status:"success", data:{captain}}` |
| GET | `/api/vessels/captain/:vesselId/captain/history` | ✅ (Admin/Gov/Owner) | Params: `vesselId` | UUID | vesselId: valid UUID | `{status:"success", data:{history}}` |
| DELETE | `/api/vessels/captain/:vesselId/captain/:assignmentId` | ✅ (Admin/Gov/Owner) | Params: `vesselId`, `assignmentId`<br>Body: `leaveDate?` | UUID, UUID, Date | leaveDate: valid date | `{status:"success", message}` |

### Tracking (VMS)

| Method | Endpoint | Auth Required | Request Body/Params | Data Type | Validation Rules | Success Response |
|--------|----------|---------------|---------------------|-----------|------------------|------------------|
| POST | `/api/vessels/:vesselId/tracking` | ✅ | `latitude`, `longitude`, `timestamp`, `speedKnots?`, `headingDegrees?` | Decimal, Decimal, DateTime, Decimal, Number | latitude: -90 to 90<br>longitude: -180 to 180<br>timestamp: valid datetime<br>speedKnots: >=0<br>headingDegrees: 0-360 | `{status:"success", data:{vmsData}}` |
| GET | `/api/vessels/:vesselId/tracking/current` | ✅ | Params: `vesselId` | UUID | vesselId: valid UUID | `{status:"success", data:{position}}` |
| GET | `/api/vessels/:vesselId/tracking/history` | ✅ | Query: `startDate`, `endDate`, `limit?` | DateTime, DateTime, Number | startDate: valid datetime<br>endDate: valid datetime<br>limit: default=100 | `{status:"success", data:{history}}` |

### Documents

| Method | Endpoint | Auth Required | Request Body/Params | Data Type | Validation Rules | Success Response |
|--------|----------|---------------|---------------------|-----------|------------------|------------------|
| POST | `/api/vessels/:vesselId/documents` | ✅ (Admin/Gov/Owner/Captain) | `documentType`, `documentNumber?`, `fileUrl`, `fileName?`, `expiryDate?` | String, String, String, String, Date | documentType: string, max=50<br>fileUrl: valid URL<br>fileName: max=255 | `{status:"success", data:{document}}` |
| GET | `/api/vessels/:vesselId/documents` | ✅ (Admin/Gov/Owner/Captain) | Params: `vesselId` | UUID | vesselId: valid UUID | `{status:"success", data:{documents}}` |
| GET | `/api/vessels/:vesselId/documents/expiring` | ✅ (Admin/Gov/Owner) | Query: `daysAhead?` | Number | daysAhead: number, default=30 | `{status:"success", data:{documents}}` |
| PATCH | `/api/vessels/:vesselId/documents/:id/approve` | ✅ (Admin/Gov) | `reviewNotes?` | String | reviewNotes: string | `{status:"success", data:{document}}` |
| PATCH | `/api/vessels/:vesselId/documents/:id/reject` | ✅ (Admin/Gov) | `reviewNotes` | String | reviewNotes: required string | `{status:"success", data:{document}}` |

### Devices (VMS)

| Method | Endpoint | Auth Required | Request Body/Params | Data Type | Validation Rules | Success Response |
|--------|----------|---------------|---------------------|-----------|------------------|------------------|
| POST | `/api/vessels/:vesselId/device` | ✅ | `vmsDeviceId` | String | vmsDeviceId: string, max=50 | `{status:"success", data:{device}}` |
| GET | `/api/vessels/:vesselId/device/status` | ✅ | Params: `vesselId` | UUID | vesselId: valid UUID | `{status:"success", data:{status}}` |

### Violations

| Method | Endpoint | Auth Required | Request Body/Params | Data Type | Validation Rules | Success Response |
|--------|----------|---------------|---------------------|-----------|------------------|------------------|
| GET | `/api/vessels/:vesselId/violations` | ✅ | Params: `vesselId` | UUID | vesselId: valid UUID | `{status:"success", data:{violations}}` |

---

## Dashboard

| Method | Endpoint | Auth Required | Request Body/Params | Data Type | Validation Rules | Success Response |
|--------|----------|---------------|---------------------|-----------|------------------|------------------|
| GET | `/api/dashboard` | ✅ | Query: `vesselId` | UUID | vesselId: required, valid UUID | `{status:"success", data:{totalTrips, currentTrip, totalCatchWeight, pendingNotifications, expiringDocuments}}` |

**Description:** Get dashboard statistics for a specific vessel.

**Authorization Rules:**
- `captain`: Can only view vessels they are assigned to
- `fleet_owner`: Can only view their own vessels  
- `admin`, `government`: Can view all vessels

**Response Fields:**
- `totalTrips` (integer): Total number of trips for this vessel (all statuses)
- `currentTrip` (object|null): Current in_progress trip, null if no active trip
- `totalCatchWeight` (number): Sum of catch weight (kg) from all completed trips
- `pendingNotifications` (integer): Count of unacknowledged alerts (isAcknowledged = false)
- `expiringDocuments` (integer): Count of documents expiring within 30 days

**Example Response:**
```json
{
  "status": "success",
  "data": {
    "totalTrips": 15,
    "currentTrip": {
      "id": "a54714c9-54a9-497a-9e65-45d9ecb09703",
      "tripCode": "TRIP-ABC123",
      "tripStatus": "in_progress",
      "departureTime": "2025-12-10T06:00:00.000Z",
      "vessel": {
        "id": "97e34dd1-a2aa-4f7d-b1da-69ea4cd4b86c",
        "vesselCode": "VN-001",
        "vesselName": "Ngư Dân 01"
      }
    },
    "totalCatchWeight": 1250.5,
    "pendingNotifications": 3,
    "expiringDocuments": 2
  }
}
```

**Error Responses:**
- `400`: Missing vesselId parameter
- `403`: Unauthorized to view this vessel's dashboard
- `404`: Vessel not found

---

## Trip Planning

| Method | Endpoint | Auth Required | Request Body/Params | Data Type | Validation Rules | Success Response |
|--------|----------|---------------|---------------------|-----------|------------------|------------------|
| GET | `/api/trips/planning/me` | ✅ (Captain/Owner) | Query: `tripStatus?`, `limit?`, `offset?` | Enum, Number, Number | tripStatus: enum(planned, awaiting_approval, approved, in_progress, returning, completed, cancelled)<br>limit: default=10<br>offset: default=0 | `{status:"success", data:{items, total}}` |
| GET | `/api/trips/planning` | ✅ | Query: `vesselId?`, `tripStatus?`, `approvalStatus?`, `startDate?`, `endDate?`, `limit?`, `offset?` | UUID, Enum, Enum, Date, Date, Number, Number | tripStatus: enum(planned, awaiting_approval, approved, in_progress, returning, completed, cancelled)<br>approvalStatus: enum(pending, approved, rejected)<br>limit: default=10<br>offset: default=0 | `{status:"success", data:{items, total}}` |
| POST | `/api/trips/planning` | ✅ (Owner/Captain) | `vesselId`, `tripCode?`, `departurePort`, `departureTime`, `expectedReturnTime?` | UUID, String, String, DateTime, DateTime | vesselId: valid UUID<br>tripCode: string, max=50<br>departurePort: string, max=100<br>departureTime: valid datetime<br>expectedReturnTime: valid datetime | `{status:"success", data:{trip}}` |
| GET | `/api/trips/planning/:id` | ✅ | Params: `id` | UUID | id: valid UUID | `{status:"success", data:{trip}}` |
| PUT | `/api/trips/planning/:id` | ✅ (Owner/Captain) | `departurePort?`, `departureTime?`, `expectedReturnTime?`, `actualReturnTime?` | String, DateTime, DateTime, DateTime | Same as POST (all optional) | `{status:"success", data:{trip}}` |
| PATCH | `/api/trips/planning/:id/status` | ✅ (Owner/Captain/Admin/Gov) | `tripStatus` | Enum | tripStatus: enum(planned, in_progress, returning, completed, cancelled) | `{status:"success", data:{trip}}` |
| PATCH | `/api/trips/planning/:id/submit` | ✅ (Captain) | - | - | Changes status to `awaiting_approval` | `{status:"success", data:{trip}}` |
| PATCH | `/api/trips/planning/:id/approve` | ✅ (Admin/Gov) | `approvalNotes?` | String | approvalNotes: string | `{status:"success", data:{trip}}` |
| PATCH | `/api/trips/planning/:id/returning` | ✅ (Captain) | - | - | Changes status to `returning` | `{status:"success", data:{trip}}` |
| DELETE | `/api/trips/planning/:id` | ✅ (Admin/Gov) | Params: `id` | UUID | id: valid UUID | `{status:"success", message}` |
| POST | `/api/trips/planning/:id/crew` | ✅ (Owner/Captain) | `crewId`, `role?` | UUID, String | crewId: valid UUID<br>role: string, max=50 | `{status:"success", data:{assignment}}` |
| DELETE | `/api/trips/planning/:id/crew/:crewId` | ✅ (Owner/Captain) | Params: `id`, `crewId` | UUID, UUID | - | `{status:"success", message}` |
| GET | `/api/trips/planning/:id/crew` | ✅ | Params: `id` | UUID | id: valid UUID | `{status:"success", data:{crew}}` |

---

## Fishing Logs

| Method | Endpoint | Auth Required | Request Body/Params | Data Type | Validation Rules | Success Response |
|--------|----------|---------------|---------------------|-----------|------------------|------------------|
| GET | `/api/trips/fishing-logs` | ✅ | Query: `tripId?`, `vesselId?`, `startDate?`, `endDate?`, `limit?`, `offset?` | UUID, UUID, DateTime, DateTime, Number, Number | tripId: valid UUID<br>vesselId: valid UUID<br>limit: default=20<br>offset: default=0 | `{status:"success", data:{items, total}}` |
| POST | `/api/trips/fishing-logs` | ✅ (Captain/Fisherman) | `tripId`, `latitude`, `longitude`, `speciesCode`, `catchWeightKg`, `fishingMethod?`, `depthMeters?`, `waterTemperatureC?`, `notes?`, `logTime?` | UUID, Decimal, Decimal, String, Decimal, String, Number, Decimal, String, DateTime | tripId: valid UUID<br>latitude: -90 to 90<br>longitude: -180 to 180<br>speciesCode: max=10<br>catchWeightKg: >=0<br>fishingMethod: max=50<br>logTime: valid datetime | `{status:"success", data:{log}}` |
| GET | `/api/trips/fishing-logs/:id` | ✅ | Params: `id` | UUID | id: valid UUID | `{status:"success", data:{log}}` |
| GET | `/api/trips/fishing-logs/trip/:tripId` | ✅ | Params: `tripId` | UUID | tripId: valid UUID | `{status:"success", data:{logs}}` |
| PUT | `/api/trips/fishing-logs/:id` | ✅ (Captain/Creator) | Same as POST (all optional except tripId) | Multiple | - | `{status:"success", data:{log}}` |
| DELETE | `/api/trips/fishing-logs/:id` | ✅ (Admin/Gov/Captain) | Params: `id` | UUID | id: valid UUID | `{status:"success", message}` |

---

## Crew Management

| Method | Endpoint | Auth Required | Request Body/Params | Data Type | Validation Rules | Success Response |
|--------|----------|---------------|---------------------|-----------|------------------|------------------|
| POST | `/api/crew` | ✅ (Owner/Captain/Admin/Gov) | `fullName`, `citizenId?`, `dateOfBirth?`, `phone?`, `address?`, `roleOnVessel?`, `certificationNumber?`, `photoUrl?`, `idDocumentUrl?` | String, String, Date, String, String, String, String, URL, URL | fullName: min=1, max=100<br>citizenId: max=20<br>phone: max=20<br>roleOnVessel: max=50<br>photoUrl/idDocumentUrl: valid URL | `{status:"success", data:{crew}}` |
| GET | `/api/crew` | ✅ (Owner/Captain/Admin/Gov) | Query: `search?`, `limit?`, `offset?` | String, Number, Number | search: string<br>limit: min=1, max=100, default=20<br>offset: min=0, default=0 | `{status:"success", data:{items, total}}` |
| GET | `/api/crew/:id` | ✅ (Owner/Captain/Admin/Gov) | Params: `id` | UUID | id: valid UUID | `{status:"success", data:{crew}}` |
| PUT | `/api/crew/:id` | ✅ (Owner/Captain/Admin/Gov) | Same as POST (all optional) | Multiple | - | `{status:"success", data:{crew}}` |
| DELETE | `/api/crew/:id` | ✅ (Admin/Gov) | Params: `id` | UUID | id: valid UUID | `{status:"success", message}` |
| POST | `/api/crew/:id/certificate` | ✅ (Owner/Captain/Admin/Gov) | `certificateType`, `certificateNumber?`, `issueDate?`, `expiryDate?`, `issuingAuthority?`, `documentUrl?` | String, String, Date, Date, String, URL | certificateType: min=1, max=50<br>certificateNumber: max=50<br>issuingAuthority: max=100<br>documentUrl: valid URL | `{status:"success", data:{certificate}}` |
| GET | `/api/crew/:id/certificates` | ✅ | Params: `id` | UUID | id: valid UUID | `{status:"success", data:{certificates}}` |
| GET | `/api/crew/:id/assignments` | ✅ | Params: `id` | UUID | id: valid UUID | `{status:"success", data:{assignments}}` |

---

## Geofence & Violations

### Geofence Zones

| Method | Endpoint | Auth Required | Request Body/Params | Data Type | Validation Rules | Success Response |
|--------|----------|---------------|---------------------|-----------|------------------|------------------|
| GET | `/api/geofence` | ✅ | Query: `zoneType?`, `isActive?` | Enum, Boolean | zoneType: enum(eez, territorial, restricted, fishing_ground, protected)<br>isActive: boolean | `{status:"success", data:{zones}}` |
| POST | `/api/geofence` | ✅ (Admin/Gov) | `zoneName`, `zoneType`, `geom`, `countryCode?`, `regulations?` | String, Enum, String, String, String | zoneName: max=100<br>zoneType: enum<br>geom: WKT format<br>countryCode: 2 chars | `{status:"success", data:{zone}}` |
| GET | `/api/geofence/:id` | ✅ | Params: `id` | UUID | id: valid UUID | `{status:"success", data:{zone}}` |
| PUT | `/api/geofence/:id` | ✅ (Admin/Gov) | Same as POST (all optional) | Multiple | - | `{status:"success", data:{zone}}` |
| DELETE | `/api/geofence/:id` | ✅ (Admin/Gov) | Params: `id` | UUID | id: valid UUID | `{status:"success", message}` |

### Violations

| Method | Endpoint | Auth Required | Request Body/Params | Data Type | Validation Rules | Success Response |
|--------|----------|---------------|---------------------|-----------|------------------|------------------|
| GET | `/api/violations` | ✅ (Admin/Gov) | Query: `vesselId?`, `tripId?`, `startDate?`, `endDate?`, `severity?`, `limit?`, `offset?` | UUID, UUID, DateTime, DateTime, Enum, Number, Number | severity: enum(low, medium, high, critical)<br>limit: default=20<br>offset: default=0 | `{status:"success", data:{items, total}}` |
| GET | `/api/violations/:id` | ✅ | Params: `id` | UUID | id: valid UUID | `{status:"success", data:{violation}}` |
| PATCH | `/api/violations/:id/acknowledge` | ✅ (Admin/Gov/Owner/Captain) | `resolutionNotes?` | String | resolutionNotes: string | `{status:"success", data:{violation}}` |
| GET | `/api/trips/:tripId/violations` | ✅ | Params: `tripId` | UUID | tripId: valid UUID | `{status:"success", data:{violations}}` |

---

## Sync

| Method | Endpoint | Auth Required | Request Body/Params | Data Type | Validation Rules | Success Response |
|--------|----------|---------------|---------------------|-----------|------------------|------------------|
| POST | `/api/sync/push` | ✅ | `vesselId`, `data`, `entityType`, `operation` | UUID, JSON, String, Enum | vesselId: valid UUID<br>entityType: max=50<br>operation: enum(create, update, delete)<br>data: valid JSON | `{status:"success", data:{syncResult}}` |
| GET | `/api/sync/logs/:vesselId` | ✅ | Params: `vesselId`<br>Query: `limit?`, `offset?` | UUID, Number, Number | vesselId: valid UUID<br>limit: default=20<br>offset: default=0 | `{status:"success", data:{logs}}` |

---

## Compliance Reports

| Method | Endpoint | Auth Required | Request Body/Params | Data Type | Validation Rules | Success Response |
|--------|----------|---------------|---------------------|-----------|------------------|------------------|
| POST | `/api/reports/compliance/generate` | ✅ (Admin/Gov) | `vesselId`, `startDate`, `endDate` | UUID, Date, Date | vesselId: valid UUID<br>startDate: valid date<br>endDate: valid date, must be after startDate | `{status:"success", data:{report}}` |
| GET | `/api/vessels/:vesselId/compliance/summary` | ✅ (Owner/Captain) | Params: `vesselId` | UUID | vesselId: valid UUID | `{status:"success", data:{summary}}` |

---

## Upload

| Method | Endpoint | Auth Required | Request Body/Params | Data Type | Validation Rules | Success Response |
|--------|----------|---------------|---------------------|-----------|------------------|------------------|
| POST | `/api/upload` | ✅ | FormData: `file` | File | file: multipart/form-data<br>Allowed types: images, PDFs, documents<br>Max size: typically 10MB | `{status:"success", data:{fileUrl, fileName}}` |

---

## 📌 Notes

1. **Authentication**: Add `Authorization: Bearer {accessToken}` header for protected endpoints
2. **Date Format**: ISO 8601 format (`YYYY-MM-DDTHH:mm:ss.sssZ`)
3. **Pagination**: Use `limit` and `offset` query parameters
4. **Error Response Format**: `{status:"error", message:"Error description", errors?:[]}`
5. **UUIDs**: All IDs use UUID v4 format
6. **Enums**: Case-sensitive, use lowercase with underscores

---

*Last Updated: December 2025*
