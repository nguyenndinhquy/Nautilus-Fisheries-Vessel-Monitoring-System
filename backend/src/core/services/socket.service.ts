/**
 * Socket.io Service - Real-Time Notification Infrastructure
 * Implements Singleton pattern with JWT authentication and role-based room management
 */

import { Server as HTTPServer } from 'http';
import { Server, Socket } from 'socket.io';
import jwt from 'jsonwebtoken';
import { JWT_SECRET } from '../config';
import { logInfo, logError } from '../utils/logger.util';
import {
  SocketData,
  ServerToClientEvents,
  ClientToServerEvents,
  InterServerEvents,
} from './socket.types';

// Singleton instance
let io: Server<ClientToServerEvents, ServerToClientEvents, InterServerEvents, SocketData> | null = null;

/**
 * Initialize Socket.io server (call once at application startup)
 * @param httpServer - HTTP server instance from Express
 */
export function initSocket(httpServer: HTTPServer): void {
  if (io) {
    logInfo('Socket.io already initialized');
    return;
  }

  // Create Socket.io server with CORS configuration
  io = new Server<ClientToServerEvents, ServerToClientEvents, InterServerEvents, SocketData>(httpServer, {
    cors: {
      origin: '*', // Allow all origins for mobile app connectivity
      methods: ['GET', 'POST'],
      credentials: true,
    },
  });

  // JWT Authentication Middleware
  io.use((socket: Socket<ClientToServerEvents, ServerToClientEvents, InterServerEvents, SocketData>, next) => {
    try {
      const token = socket.handshake.auth.token;

      if (!token) {
        return next(new Error('Authentication error: No token provided'));
      }

      // Verify JWT token
      const decoded = jwt.verify(token, JWT_SECRET) as { userId: string; role: string };

      if (!decoded.userId || !decoded.role) {
        return next(new Error('Authentication error: Invalid token payload'));
      }

      // Attach user data to socket
      socket.data.userId = decoded.userId;
      socket.data.role = decoded.role;

      next();
    } catch (error) {
      logError('Socket authentication failed', error instanceof Error ? error : undefined);
      return next(new Error('Authentication error: Invalid or expired token'));
    }
  });

  // Connection event handler
  io.on('connection', (socket: Socket<ClientToServerEvents, ServerToClientEvents, InterServerEvents, SocketData>) => {
    const { userId, role } = socket.data;

    logInfo(`User connected: ${userId} (Role: ${role})`);

    // Auto-join personal room for all users
    const personalRoom = `user_${userId}`;
    socket.join(personalRoom);

    const rooms = [personalRoom];

    // Auto-join admin room for privileged users
    if (role === 'admin' || role === 'government') {
      socket.join('room_admin');
      rooms.push('room_admin');
      logInfo(`User ${userId} joined admin room`);
    }

    // Send connection success confirmation
    socket.emit('connection_success', {
      userId,
      rooms,
    });

    // Handle ping event (for connection testing)
    socket.on('ping', () => {
      logInfo(`Ping received from user ${userId}`);
    });

    // Handle alert acknowledgment
    socket.on('acknowledge_alert', (alertId: string) => {
      logInfo(`Alert ${alertId} acknowledged by user ${userId}`);
      // TODO: Update alert status in database
    });

    // Handle disconnection
    socket.on('disconnect', (reason) => {
      logInfo(`User disconnected: ${userId} (Reason: ${reason})`);
    });
  });

  logInfo('Socket.io server initialized successfully');
}

/**
 * Get Socket.io server instance (Singleton accessor)
 * @returns Socket.io server instance
 * @throws Error if Socket.io has not been initialized
 */
export function getIO(): Server<ClientToServerEvents, ServerToClientEvents, InterServerEvents, SocketData> {
  if (!io) {
    throw new Error('Socket.io not initialized. Call initSocket() first.');
  }
  return io;
}
