/**
 * Socket.io Type Definitions for FVMMS Real-Time Notifications
 * Defines interfaces for type-safe Socket.io communication
 */

/**
 * Data attached to each socket connection
 */
export interface SocketData {
  userId: string;
  role: string;
}

/**
 * Alert event payload structure
 */
export interface AlertEventPayload {
  id: string;
  title: string;
  message: string;
  severity: 'low' | 'medium' | 'high' | 'critical';
  type: string;
  timestamp: string;
  vesselId?: string;
  tripId?: string;
  violationId?: string;
}

/**
 * Events that the server can emit to clients
 */
export interface ServerToClientEvents {
  alert_new: (payload: AlertEventPayload) => void;
  alert_critical: (payload: AlertEventPayload) => void;
  connection_success: (data: { userId: string; rooms: string[] }) => void;
}

/**
 * Events that the server can receive from clients
 */
export interface ClientToServerEvents {
  ping: () => void;
  acknowledge_alert: (alertId: string) => void;
}

/**
 * Events for inter-server communication (for future scaling)
 */
export interface InterServerEvents {
  broadcast_alert: (payload: AlertEventPayload) => void;
}
