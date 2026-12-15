import swaggerJsdoc from 'swagger-jsdoc';

const options: swaggerJsdoc.Options = {
  definition: {
    openapi: '3.0.0',
    info: {
      title: 'FVMMS API',
      version: '1.0.0',
      description: 'API documentation for the Fishing Vessel Monitoring and Management System (FVMMS). This API provides endpoints for managing fishing vessels, crew, trips, compliance reporting, and real-time VMS tracking.',
      contact: {
        name: 'FVMMS Development Team',
        email: 'support@fvmms.com',
      },
      license: {
        name: 'MIT',
        url: 'https://opensource.org/licenses/MIT',
      },
    },
    servers: [
      {
        url: 'http://localhost:3000/api',
        description: 'Development server',
      },
    ],
    components: {
      securitySchemes: {
        bearerAuth: {
          type: 'http',
          scheme: 'bearer',
          bearerFormat: 'JWT',
          description: 'Enter your JWT token in the format: Bearer {token}',
        },
      },
      schemas: {
        // ============================================================
        // ERROR RESPONSES
        // ============================================================
        ErrorResponse: {
          type: 'object',
          properties: {
            status: {
              type: 'string',
              example: 'error',
            },
            message: {
              type: 'string',
              example: 'An error occurred',
            },
          },
        },
        ValidationError: {
          type: 'object',
          properties: {
            status: {
              type: 'string',
              example: 'error',
            },
            message: {
              type: 'string',
              example: 'Validation failed',
            },
            errors: {
              type: 'array',
              items: {
                type: 'object',
                properties: {
                  field: { type: 'string' },
                  message: { type: 'string' },
                },
              },
            },
          },
        },
        // ============================================================
        // USER & AUTH SCHEMAS
        // ============================================================
        User: {
          type: 'object',
          properties: {
            id: { type: 'string', format: 'uuid' },
            username: { type: 'string' },
            fullName: { type: 'string', nullable: true },
            email: { type: 'string', nullable: true },
            phone: { type: 'string', nullable: true },
            role: {
              type: 'string',
              enum: ['admin', 'government', 'fleet_owner', 'fisherman', 'captain'],
            },
            isActive: { type: 'boolean' },
            lastLogin: { type: 'string', format: 'date-time', nullable: true },
            createdAt: { type: 'string', format: 'date-time' },
            updatedAt: { type: 'string', format: 'date-time' },
          },
        },
        LoginRequest: {
          type: 'object',
          required: ['username', 'password'],
          properties: {
            username: { type: 'string', example: 'captain_nam' },
            password: { type: 'string', format: 'password', example: 'password123' },
          },
        },
        RegisterRequest: {
          type: 'object',
          required: ['username', 'password', 'role'],
          properties: {
            username: { type: 'string' },
            password: { type: 'string', format: 'password' },
            fullName: { type: 'string' },
            email: { type: 'string', format: 'email' },
            phone: { type: 'string' },
            role: {
              type: 'string',
              enum: ['admin', 'government', 'fleet_owner', 'fisherman', 'captain'],
            },
          },
        },
        AuthResponse: {
          type: 'object',
          properties: {
            status: { type: 'string', example: 'success' },
            data: {
              type: 'object',
              properties: {
                user: { $ref: '#/components/schemas/User' },
                accessToken: { type: 'string' },
                refreshToken: { type: 'string' },
              },
            },
          },
        },
        // ============================================================
        // VESSEL SCHEMAS
        // ============================================================
        Vessel: {
          type: 'object',
          properties: {
            id: { type: 'string', format: 'uuid' },
            vesselCode: { type: 'string' },
            vesselName: { type: 'string', nullable: true },
            ownerId: { type: 'string', format: 'uuid' },
            vesselType: { type: 'string', nullable: true },
            lengthMeters: { type: 'number', nullable: true },
            grossTonnage: { type: 'number', nullable: true },
            enginePowerHp: { type: 'integer', nullable: true },
            buildYear: { type: 'integer', nullable: true },
            registrationPort: { type: 'string', nullable: true },
            imoNumber: { type: 'string', nullable: true },
            vmsDeviceId: { type: 'string', nullable: true },
            status: {
              type: 'string',
              enum: ['active', 'inactive', 'maintenance', 'decommissioned'],
            },
            createdAt: { type: 'string', format: 'date-time' },
            updatedAt: { type: 'string', format: 'date-time' },
          },
        },
        CreateVesselRequest: {
          type: 'object',
          required: ['vesselCode', 'ownerId'],
          properties: {
            vesselCode: { type: 'string' },
            vesselName: { type: 'string' },
            ownerId: { type: 'string', format: 'uuid' },
            vesselType: { type: 'string' },
            lengthMeters: { type: 'number' },
            grossTonnage: { type: 'number' },
            enginePowerHp: { type: 'integer' },
            buildYear: { type: 'integer' },
            registrationPort: { type: 'string' },
            imoNumber: { type: 'string' },
            vmsDeviceId: { type: 'string' },
            status: {
              type: 'string',
              enum: ['active', 'inactive', 'maintenance', 'decommissioned'],
            },
          },
        },
        // ============================================================
        // CREW SCHEMAS
        // ============================================================
        Crew: {
          type: 'object',
          properties: {
            id: { type: 'string', format: 'uuid' },
            fullName: { type: 'string' },
            citizenId: { type: 'string', nullable: true },
            dateOfBirth: { type: 'string', format: 'date', nullable: true },
            phone: { type: 'string', nullable: true },
            address: { type: 'string', nullable: true },
            roleOnVessel: { type: 'string', nullable: true },
            certificationNumber: { type: 'string', nullable: true },
            photoUrl: { type: 'string', nullable: true },
            idDocumentUrl: { type: 'string', nullable: true },
            createdAt: { type: 'string', format: 'date-time' },
            updatedAt: { type: 'string', format: 'date-time' },
          },
        },
        CrewCertificate: {
          type: 'object',
          properties: {
            id: { type: 'string', format: 'uuid' },
            crewId: { type: 'string', format: 'uuid' },
            certificateType: { type: 'string' },
            certificateNumber: { type: 'string', nullable: true },
            issueDate: { type: 'string', format: 'date', nullable: true },
            expiryDate: { type: 'string', format: 'date', nullable: true },
            issuingAuthority: { type: 'string', nullable: true },
            documentUrl: { type: 'string', nullable: true },
            status: {
              type: 'string',
              enum: ['valid', 'expired', 'suspended'],
            },
            createdAt: { type: 'string', format: 'date-time' },
          },
        },
        // ============================================================
        // TRIP SCHEMAS
        // ============================================================
        Trip: {
          type: 'object',
          properties: {
            id: { type: 'string', format: 'uuid' },
            vesselId: { type: 'string', format: 'uuid' },
            tripCode: { type: 'string', nullable: true },
            departurePort: { type: 'string', nullable: true },
            departureTime: { type: 'string', format: 'date-time' },
            expectedReturnTime: { type: 'string', format: 'date-time', nullable: true },
            actualReturnTime: { type: 'string', format: 'date-time', nullable: true },
            tripStatus: {
              type: 'string',
              enum: ['planned', 'awaiting_approval', 'approved', 'in_progress', 'returning', 'completed', 'cancelled'],
            },
            approvalStatus: {
              type: 'string',
              enum: ['pending', 'approved', 'rejected'],
            },
            approvedBy: { type: 'string', format: 'uuid', nullable: true },
            approvalNotes: { type: 'string', nullable: true },
            createdAt: { type: 'string', format: 'date-time' },
            updatedAt: { type: 'string', format: 'date-time' },
          },
        },
        CreateTripRequest: {
          type: 'object',
          required: ['vesselId', 'departureTime'],
          properties: {
            vesselId: { type: 'string', format: 'uuid' },
            tripCode: { type: 'string' },
            departurePort: { type: 'string' },
            departureTime: { type: 'string', format: 'date-time' },
            expectedReturnTime: { type: 'string', format: 'date-time' },
          },
        },
        // ============================================================
        // FISHING LOG SCHEMAS
        // ============================================================
        FishingLog: {
          type: 'object',
          properties: {
            id: { type: 'string', format: 'uuid' },
            tripId: { type: 'string', format: 'uuid' },
            logTime: { type: 'string', format: 'date-time' },
            latitude: { type: 'number', format: 'double' },
            longitude: { type: 'number', format: 'double' },
            gpsAccuracyMeters: { type: 'number', nullable: true },
            speciesCode: { type: 'string', nullable: true },
            catchWeightKg: { type: 'number' },
            fishingMethod: { type: 'string', nullable: true },
            depthMeters: { type: 'integer', nullable: true },
            waterTemperatureC: { type: 'number', nullable: true },
            photoUrl: { type: 'string', nullable: true },
            notes: { type: 'string', nullable: true },
            syncStatus: {
              type: 'string',
              enum: ['pending', 'synced', 'conflict', 'failed'],
            },
            createdAt: { type: 'string', format: 'date-time' },
          },
        },
        CreateFishingLogRequest: {
          type: 'object',
          required: ['tripId', 'logTime', 'latitude', 'longitude', 'catchWeightKg'],
          properties: {
            tripId: { type: 'string', format: 'uuid' },
            logTime: { type: 'string', format: 'date-time' },
            latitude: { type: 'number', format: 'double' },
            longitude: { type: 'number', format: 'double' },
            gpsAccuracyMeters: { type: 'number' },
            speciesCode: { type: 'string' },
            catchWeightKg: { type: 'number' },
            fishingMethod: { type: 'string' },
            depthMeters: { type: 'integer' },
            waterTemperatureC: { type: 'number' },
            notes: { type: 'string' },
          },
        },
        // ============================================================
        // VMS DATA SCHEMAS
        // ============================================================
        VMSData: {
          type: 'object',
          properties: {
            id: { type: 'string', format: 'uuid' },
            vesselId: { type: 'string', format: 'uuid' },
            tripId: { type: 'string', format: 'uuid', nullable: true },
            timestamp: { type: 'string', format: 'date-time' },
            latitude: { type: 'number', format: 'double' },
            longitude: { type: 'number', format: 'double' },
            gpsAccuracyMeters: { type: 'number', nullable: true },
            speedKnots: { type: 'number', nullable: true },
            headingDegrees: { type: 'integer', nullable: true },
            signalQuality: { type: 'integer', nullable: true },
            deviceStatus: {
              type: 'string',
              enum: ['online', 'offline', 'error'],
            },
            createdAt: { type: 'string', format: 'date-time' },
          },
        },
        // ============================================================
        // DOCUMENT SCHEMAS
        // ============================================================
        Document: {
          type: 'object',
          properties: {
            id: { type: 'string', format: 'uuid' },
            vesselId: { type: 'string', format: 'uuid' },
            tripId: { type: 'string', format: 'uuid', nullable: true },
            documentType: { type: 'string' },
            documentNumber: { type: 'string', nullable: true },
            fileUrl: { type: 'string', nullable: true },
            fileName: { type: 'string', nullable: true },
            fileSizeBytes: { type: 'integer', nullable: true },
            mimeType: { type: 'string', nullable: true },
            submittedBy: { type: 'string', format: 'uuid' },
            submittedAt: { type: 'string', format: 'date-time' },
            status: {
              type: 'string',
              enum: ['pending', 'approved', 'rejected', 'expired'],
            },
            reviewedBy: { type: 'string', format: 'uuid', nullable: true },
            reviewedAt: { type: 'string', format: 'date-time', nullable: true },
            reviewNotes: { type: 'string', nullable: true },
            expiryDate: { type: 'string', format: 'date', nullable: true },
          },
        },
        // ============================================================
        // VIOLATION SCHEMAS
        // ============================================================
        BoundaryViolation: {
          type: 'object',
          properties: {
            id: { type: 'string', format: 'uuid' },
            vesselId: { type: 'string', format: 'uuid' },
            tripId: { type: 'string', format: 'uuid', nullable: true },
            zoneId: { type: 'string', format: 'uuid' },
            violationTime: { type: 'string', format: 'date-time' },
            latitude: { type: 'number', format: 'double', nullable: true },
            longitude: { type: 'number', format: 'double', nullable: true },
            violationType: {
              type: 'string',
              enum: ['boundary_cross', 'restricted_zone', 'prohibited_area'],
            },
            severity: {
              type: 'string',
              enum: ['low', 'medium', 'high', 'critical'],
            },
            alertSent: { type: 'boolean' },
            acknowledged: { type: 'boolean' },
            acknowledgedBy: { type: 'string', format: 'uuid', nullable: true },
            acknowledgedAt: { type: 'string', format: 'date-time', nullable: true },
            resolutionNotes: { type: 'string', nullable: true },
            createdAt: { type: 'string', format: 'date-time' },
          },
        },
        // ============================================================
        // COMPLIANCE REPORT SCHEMAS
        // ============================================================
        ComplianceReport: {
          type: 'object',
          properties: {
            id: { type: 'string', format: 'uuid' },
            vesselId: { type: 'string', format: 'uuid' },
            reportPeriodStart: { type: 'string', format: 'date' },
            reportPeriodEnd: { type: 'string', format: 'date' },
            totalTrips: { type: 'integer' },
            totalViolations: { type: 'integer' },
            logbookComplianceRate: { type: 'number', nullable: true },
            vmsUptimeRate: { type: 'number', nullable: true },
            boundaryComplianceRate: { type: 'number', nullable: true },
            overallScore: { type: 'number', nullable: true },
            status: {
              type: 'string',
              enum: ['compliant', 'warning', 'non_compliant'],
            },
            generatedBy: { type: 'string', format: 'uuid' },
            generatedAt: { type: 'string', format: 'date-time' },
            reportFileUrl: { type: 'string', nullable: true },
          },
        },
        GenerateComplianceReportRequest: {
          type: 'object',
          required: ['vesselId', 'startDate', 'endDate'],
          properties: {
            vesselId: { type: 'string', format: 'uuid' },
            startDate: { type: 'string', format: 'date' },
            endDate: { type: 'string', format: 'date' },
          },
        },
        // ============================================================
        // GEOFENCE SCHEMAS
        // ============================================================
        GeofenceZone: {
          type: 'object',
          properties: {
            id: { type: 'string', format: 'uuid' },
            zoneName: { type: 'string' },
            zoneType: {
              type: 'string',
              enum: ['eez', 'territorial', 'restricted', 'fishing_ground', 'protected'],
            },
            countryCode: { type: 'string', nullable: true },
            geom: { type: 'string', description: 'WKT format geometry' },
            regulations: { type: 'string', nullable: true },
            isActive: { type: 'boolean' },
            effectiveDate: { type: 'string', format: 'date', nullable: true },
            expiryDate: { type: 'string', format: 'date', nullable: true },
            createdAt: { type: 'string', format: 'date-time' },
            updatedAt: { type: 'string', format: 'date-time' },
          },
        },
        // ============================================================
        // ALERT SCHEMAS
        // ============================================================
        Alert: {
          type: 'object',
          properties: {
            id: { type: 'string', format: 'uuid' },
            vesselId: { type: 'string', format: 'uuid' },
            alertType: {
              type: 'string',
              enum: ['weather', 'storm', 'boundary_violation', 'vms_offline', 'logbook_missing', 'document_expiry'],
            },
            severity: {
              type: 'string',
              enum: ['info', 'warning', 'critical'],
            },
            title: { type: 'string' },
            message: { type: 'string' },
            latitude: { type: 'number', format: 'double', nullable: true },
            longitude: { type: 'number', format: 'double', nullable: true },
            alertTime: { type: 'string', format: 'date-time' },
            expiryTime: { type: 'string', format: 'date-time', nullable: true },
            isAcknowledged: { type: 'boolean' },
            acknowledgedBy: { type: 'string', format: 'uuid', nullable: true },
            acknowledgedAt: { type: 'string', format: 'date-time', nullable: true },
            actionTaken: { type: 'string', nullable: true },
            createdAt: { type: 'string', format: 'date-time' },
          },
        },
      },
    },
    tags: [
      {
        name: 'Authentication',
        description: 'User authentication and authorization endpoints',
      },
      {
        name: 'Users',
        description: 'User management endpoints',
      },
      {
        name: 'Vessels',
        description: 'Vessel management and CRUD operations',
      },
      {
        name: 'Crew',
        description: 'Crew member management and certificates',
      },
      {
        name: 'Trip Planning',
        description: 'Trip planning and management endpoints',
      },
      {
        name: 'Fishing Logs',
        description: 'Fishing activity logging and catch reporting',
      },
      {
        name: 'VMS Tracking',
        description: 'Vessel Monitoring System tracking data',
      },
      {
        name: 'Documents',
        description: 'Document upload and approval workflow',
      },
      {
        name: 'Geofencing',
        description: 'Geofence zone management',
      },
      {
        name: 'Violations',
        description: 'Boundary violation monitoring and reporting',
      },
      {
        name: 'Compliance',
        description: 'Compliance reporting and analytics',
      },
      {
        name: 'Sync',
        description: 'Offline data synchronization',
      },
    ],
    security: [
      {
        bearerAuth: [],
      },
    ],
  },
  // API route files to scan for JSDoc annotations
  apis: ['./src/api/**/*.route.ts', './src/core/docs/*.yaml'],
};

const swaggerSpec = swaggerJsdoc(options);

export default swaggerSpec;
