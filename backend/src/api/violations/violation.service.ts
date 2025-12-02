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
