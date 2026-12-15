import prisma from '../../core/config/db.config';
import crypto from 'crypto';
import { getIO } from '../../core/services/socket.service';
import { AlertEventPayload } from '../../core/services/socket.types';

interface CreateAlertInput {
  vesselId: string;
  tripId?: string;
  violationId?: string;  // FL4: Link to violation
  alertType: string;
  severity: string;
  title: string;
  message: string;
  recipientRole?: string;
}

/**
 * Create and send alert
 */
export async function createAlert(data: CreateAlertInput) {
  const alert = await prisma.alert.create({
    data: {
      id: crypto.randomUUID(),
      vesselId: data.vesselId,
      alertType: data.alertType as any,
      severity: data.severity as any,
      title: data.title,
      message: data.message,
      alertTime: new Date(),
    },
  });
  
  await sendPushNotification(alert);
  return alert;
}

/**
 * Get last alert by type (for anti-spam check)
 */
export async function getLastAlert(vesselId: string, alertType: string) {
  return await prisma.alert.findFirst({
    where: {
      vesselId,
      alertType: alertType as any,
    },
    orderBy: {
      alertTime: 'desc',
    },
  });
}

/**
 * Send real-time push notification via Socket.io
 */
async function sendPushNotification(alert: any) {
  try {
    const io = getIO();
    
    // Get vessel owner/captain to determine target room
    const vessel = await prisma.vessel.findUnique({
      where: { id: alert.vesselId },
      include: {
        owner: true,
        captainAssignments: {
          where: { isActive: true },
          include: { captain: true },
        },
      },
    });

    if (!vessel) {
      console.error(`Vessel ${alert.vesselId} not found for alert ${alert.id}`);
      return;
    }

    // Prepare alert payload
    const payload: AlertEventPayload = {
      id: alert.id,
      title: alert.title,
      message: alert.message,
      severity: alert.severity,
      type: alert.alertType,
      timestamp: alert.sentAt.toISOString(),
      vesselId: alert.vesselId,
      tripId: alert.tripId,
      violationId: alert.violationId,
    };

    // Route alerts based on recipient role and severity
    if (alert.recipientRole === 'captain') {
      // Send to captain's personal room
      const activeCaptain = vessel.captainAssignments[0]?.captain;
      if (activeCaptain) {
        const captainRoom = `user_${activeCaptain.id}`;
        io.to(captainRoom).emit('alert_new', payload);
        console.log(`[SOCKET.IO] Alert sent to captain ${activeCaptain.id} in room ${captainRoom}`);
      } else {
        // Fallback to vessel owner
        const ownerRoom = `user_${vessel.ownerId}`;
        io.to(ownerRoom).emit('alert_new', payload);
        console.log(`[SOCKET.IO] Alert sent to owner ${vessel.ownerId} in room ${ownerRoom}`);
      }
    } else if (alert.recipientRole === 'government' || alert.severity === 'critical') {
      // Send critical alerts to admin room
      io.to('room_admin').emit('alert_critical', payload);
      console.log(`[SOCKET.IO] Critical alert sent to admin room`);
    }
  } catch (error) {
    console.error('[SOCKET.IO] Failed to send alert:', error);
  }
}

/**
 * FL4 Level 1: Send boundary warning to Captain
 */
export async function sendBoundaryWarning(
  vesselId: string,
  tripId: string | undefined,
  violationId: string,
  zoneName: string
) {
  return await createAlert({
    vesselId,
    tripId,
    violationId,
    alertType: 'boundary_violation_warning',
    severity: 'medium',
    title: 'Cảnh báo vượt biên',
    message: `Tàu đã rời khỏi vùng cho phép. Vui lòng quay lại ngay.`,
    recipientRole: 'captain',
  });
}

/**
 * FL4 Level 2: Send critical alert to Admin/Gov (with anti-spam: 6h)
 */
export async function sendCriticalAlert(
  vesselId: string,
  tripId: string | undefined,
  violationId: string,
  durationMinutes: number
) {
  // Anti-spam: Check last critical alert
  const lastAlert = await getLastAlert(vesselId, 'boundary_violation_critical');
  
  if (lastAlert) {
    const hoursSinceLast = (Date.now() - lastAlert.alertTime.getTime()) / (1000 * 60 * 60);
    
    // Only send if > 6 hours since last critical alert
    if (hoursSinceLast < 6) {
      console.log(`[THROTTLED] Critical alert for vessel ${vesselId} - sent ${hoursSinceLast.toFixed(1)}h ago`);
      return null;
    }
  }
  
  return await createAlert({
    vesselId,
    tripId,
    violationId,
    alertType: 'boundary_violation_critical',
    severity: 'critical',
    title: 'Vi phạm ranh giới nghiêm trọng',
    message: `Tàu đã ở ngoài vùng cho phép ${durationMinutes} phút. Cần can thiệp ngay.`,
    recipientRole: 'government',
  });
}

/**
 * FL5: Send weather warning (with anti-spam: 1h)
 */
export async function sendWeatherAlert(
  vesselId: string,
  tripId: string | undefined,
  zoneName: string,
  regulations: string | null
) {
  // Anti-spam: Only send once per hour per vessel
  const lastAlert = await getLastAlert(vesselId, 'weather_warning');
  
  if (lastAlert) {
    const hoursSinceLast = (Date.now() - lastAlert.alertTime.getTime()) / (1000 * 60 * 60);
    if (hoursSinceLast < 1) {
      console.log(`[THROTTLED] Weather alert for vessel ${vesselId} - sent ${hoursSinceLast.toFixed(1)}h ago`);
      return null;
    }
  }
  
  return await createAlert({
    vesselId,
    tripId,
    alertType: 'weather_warning',
    severity: 'high',
    title: 'Cảnh báo thời tiết xấu',
    message: `Tàu đang ở vùng nguy hiểm: ${zoneName}. ${regulations || 'Ngừng đánh bắt và tìm nơi trú ẩn.'}`,
    recipientRole: 'captain',
  });
}
