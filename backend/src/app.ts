import express from 'express';
import { createServer } from 'http';
import cors from 'cors';
import helmet from 'helmet';
import rateLimit from 'express-rate-limit';
import { PORT } from './core/config';
import { errorMiddleware } from './core/middlewares/error.middleware';
import { logInfo } from './core/utils/logger.util';
import { initSocket } from './core/services/socket.service';
import authRoutes from './api/auth/auth.route';
import vesselRoutes from './api/vessels/vessel.route';
import userRoutes from './api/user/user.route';
import tripPlanningRoutes from './api/trips/planning/planning.route';
import fishingLogsRoutes from './api/trips/fishing-logs/fishing-logs.route';
import uploadRoutes from './api/upload/upload.route';
import crewRoutes from './api/crew/crew.route';
import geofenceRoutes from './api/geofence/geofence.route';
import violationRoutes from './api/violations/violation.route';
import syncRoutes from './api/sync/sync.route';
import complianceRoutes from './api/reports/compliance.route';
import reportsRoutes from './api/reports/reports.route';
import dashboardRoutes from './api/dashboard/dashboard.route';
import speciesRoutes from './api/master-data/species/species.route';
import * as violationController from './api/violations/violation.controller';
import swaggerUi from 'swagger-ui-express';
import swaggerSpec from './swagger';

const app = express();

// Middlewares
app.use(helmet());
app.use(cors());
app.use(express.json());

import path from 'path';

// Serve static files from uploads directory (Absolute path for safety)
app.use('/uploads', express.static(path.join(process.cwd(), 'uploads')));
// rate limit cơ bản cho toàn bộ API
const apiLimiter = rateLimit({ windowMs: 15 * 60 * 1000, limit: 100 });
app.use('/api', apiLimiter);

// API Documentation
app.use('/api-docs', swaggerUi.serve, swaggerUi.setup(swaggerSpec));

// Health check route
app.get('/', (req, res) => {
  res.status(200).json({ status: 'UP', message: 'Server is running' });
});

// Mount routes
app.use('/api/auth', authRoutes);
app.use('/api/dashboard', dashboardRoutes);
app.use('/api/vessels', vesselRoutes);
app.use('/api/user', userRoutes);
app.use('/api/trips/planning', tripPlanningRoutes);
app.use('/api/trips/fishing-logs', fishingLogsRoutes);
app.use('/api/upload', uploadRoutes);
app.use('/api/crew', crewRoutes);
app.use('/api/geofence', geofenceRoutes);
app.use('/api/violations', violationRoutes);
app.use('/api/sync', syncRoutes);
app.use('/api/reports/compliance', complianceRoutes);
app.use('/api/reports', reportsRoutes); // Reports analytics (catch-by-species, etc.)
app.use('/api/species', speciesRoutes); // Master data for species dropdown

// Nested routes for vessel and trip violations
app.get('/api/vessels/:vesselId/violations', violationController.getViolationsByVessel);
app.get('/api/trips/:tripId/violations', violationController.getViolationsByTrip);

// Global error handler (phải đặt cuối cùng)
app.use(errorMiddleware);

// Create HTTP server and initialize Socket.io
const httpServer = createServer(app);
initSocket(httpServer);

httpServer.listen(PORT, () => {
  logInfo(`Server running on port ${PORT}`);
  logInfo(`API docs available at http://localhost:${PORT}/api-docs`);
  logInfo(`Socket.io ready for real-time notifications`);
});

