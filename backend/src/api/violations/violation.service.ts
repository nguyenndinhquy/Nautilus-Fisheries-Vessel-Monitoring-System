import { createViolationRepository } from './violation.repository';
import { createGeofenceRepository } from '../geofence/geofence.repository';
import {
  GetViolationsQuery,
  AcknowledgeViolationBody,
} from './violation.validation';
import AppError from '../../core/errors/AppError';
import crypto from 'crypto';

/**
 * Detect boundary violation for a given position
 * This is called automatically when VMS data is saved
 */
export async function detectViolation(
  vesselId: string,
  latitude: number,
  longitude: number,
  tripId?: string
) {
  const geofenceRepo = createGeofenceRepository();
  const violationRepo = createViolationRepository();

  // Get all zones containing this point
  const zones = await geofenceRepo.getZonesContainingPoint(latitude, longitude);

  // Filter restricted zones
  const restrictedZones = zones.filter(z => z.zone_type === 'restricted');

  // Create violations for each restricted zone
  const violations = [];
  for (const zone of restrictedZones) {
    const violation = await violationRepo.create({
      id: crypto.randomUUID(),
      vesselId,
      tripId,
      zoneId: zone.id,
      violationTime: new Date(),
      latitude,
      longitude,
      violationType: 'restricted_zone',
      severity: 'high',
    });
    violations.push(violation);
  }

  return violations;
}

/**
 * Get violation by ID
 */
export async function getViolationById(id: string) {
  const repo = createViolationRepository();
  const violation = await repo.findById(id);

  if (!violation) {
    throw new AppError('Không tìm thấy vi phạm', 404);
  }

  return violation;
}

/**
 * Get all violations
 */
export async function getAllViolations(query: GetViolationsQuery) {
  const repo = createViolationRepository();
  
  const violations = await repo.findAll({
    ...query,
    startDate: query.startDate ? new Date(query.startDate) : undefined,
    endDate: query.endDate ? new Date(query.endDate) : undefined,
  });
  
  const total = await repo.count({
    ...query,
    startDate: query.startDate ? new Date(query.startDate) : undefined,
    endDate: query.endDate ? new Date(query.endDate) : undefined,
  });

  return {
    items: violations,
    total,
    limit: query.limit,
    offset: query.offset,
  };
}

/**
 * Acknowledge violation (Admin/Government only)
 */
export async function acknowledgeViolation(
  id: string,
  acknowledgedBy: string,
  data: AcknowledgeViolationBody
) {
  const repo = createViolationRepository();

  // Check if violation exists
  const existing = await repo.findById(id);
  if (!existing) {
    throw new AppError('Không tìm thấy vi phạm', 404);
  }

  if (existing.acknowledged) {
    throw new AppError('Vi phạm đã được xác nhận', 400);
  }

  const violation = await repo.acknowledge(id, acknowledgedBy, data.resolutionNotes);
  return violation;
}

/**
 * Get violations by vessel
 */
export async function getViolationsByVessel(vesselId: string, query: Partial<GetViolationsQuery>) {
  return getAllViolations({
    ...query,
    vesselId,
    limit: query.limit || 50,
    offset: query.offset || 0,
  });
}

/**
 * Get violations by trip
 */
export async function getViolationsByTrip(tripId: string, query: Partial<GetViolationsQuery>) {
  return getAllViolations({
    ...query,
    tripId,
    limit: query.limit || 50,
    offset: query.offset || 0,
  });
}

/**
 * FL4: Create out-of-bounds violation (returns violation object)
 */
export async function createOutOfBoundsViolation(
  vesselId: string,
  latitude: number,
  longitude: number,
  tripId?: string
) {
  const repo = createViolationRepository();
  
  // Create violation (endTime = null means still active)
  const violation = await repo.create({
    id: crypto.randomUUID(),
    vesselId,
    tripId,
    zoneId: 'SYSTEM', // Placeholder
    violationTime: new Date(),
    latitude,
    longitude,
    violationType: 'boundary_cross',
    severity: 'medium',
  });
  
  return violation;
}

/**
 * FL4 Level 2: Escalate violation severity to CRITICAL
 */
export async function escalateViolationSeverity(violationId: string) {
  const repo = createViolationRepository();
  return await repo.update(violationId, { severity: 'critical' });
}

/**
 * FL4 Recovery: Close violation when vessel returns
 */
export async function closeViolation(violationId: string) {
  const repo = createViolationRepository();
  return await repo.update(violationId, { 
    acknowledged: true,
    resolutionNotes: 'Auto-resolved: Vessel returned to allowed zone'
  });
}

/**
 * Get violation statistics for a vessel
 * Used by dashboard to show violation counts
 */
export async function getViolationStats(vesselId: string) {
  const repo = createViolationRepository();
  
  // Total violations count
  const total = await repo.count({ vesselId });
  
  // Unresolved violations (not acknowledged)
  const unresolved = await repo.count({ 
    vesselId,
    acknowledged: false 
  });
  
  // Get 5 most recent violations
  const recent = await repo.findAll({
    vesselId,
    limit: 5,
    offset: 0,
  });
  
  return {
    total,
    unresolved,
    recent,
  };
}
