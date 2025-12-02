import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import rateLimit from 'express-rate-limit';
import { PORT } from './core/config';
import { errorMiddleware } from './core/middlewares/error.middleware';
import { logInfo } from './core/utils/logger.util';
import authRoutes from './api/auth/auth.route';
import vesselRoutes from './api/vessels/vessel.route';
import userRoutes from './api/user/user.route';
import tripPlanningRoutes from './api/trips/planning/planning.route';
import fishingLogsRoutes from './api/trips/fishing-logs/fishing-logs.route';
import uploadRoutes from './api/upload/upload.route';
import crewRoutes from './api/crew/crew.route';
import geofenceRoutes from './api/geofence/geofence.route';
import violationRoutes from './api/violations/violation.route';
import * as violationController from './api/violations/violation.controller';
import swaggerUi from 'swagger-ui-express';
import swaggerSpec from './swagger';

const app = express();

// Middlewares
app.use(helmet());
app.use(cors());
app.use(express.json());

// Serve static files from uploads directory
app.use('/uploads', express.static('uploads'));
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
app.use('/api/vessels', vesselRoutes);
app.use('/api/user', userRoutes);
app.use('/api/trips/planning', tripPlanningRoutes);
app.use('/api/trips/fishing-logs', fishingLogsRoutes);
app.use('/api/upload', uploadRoutes);
app.use('/api/crew', crewRoutes);
app.use('/api/geofence', geofenceRoutes);
app.use('/api/violations', violationRoutes);

// Nested routes for vessel and trip violations
app.get('/api/vessels/:vesselId/violations', violationController.getViolationsByVessel);
app.get('/api/trips/:tripId/violations', violationController.getViolationsByTrip);

// Global error handler (phải đặt cuối cùng)
app.use(errorMiddleware);

app.listen(PORT, () => {
  logInfo(`Server running on port ${PORT}`);
  logInfo(`API docs available at http://localhost:${PORT}/api-docs`);
});

