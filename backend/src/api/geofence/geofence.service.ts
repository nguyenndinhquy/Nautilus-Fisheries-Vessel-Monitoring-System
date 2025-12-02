import { createGeofenceRepository } from './geofence.repository';
import {
  CreateGeofenceBody,
  UpdateGeofenceBody,
  GetGeofencesQuery,
  CheckPointBody,
} from './geofence.validation';
import AppError from '../../core/errors/AppError';
import crypto from 'crypto';

/**
 * Validate WKT polygon format
 */
function validateWKT(wkt: string) {
  // Basic WKT validation for POLYGON
  if (!wkt.toUpperCase().startsWith('POLYGON')) {
    throw new AppError('Geometry phải là định dạng POLYGON', 400);
  }
  
  // Check for basic structure
  if (!wkt.includes('((') || !wkt.includes('))')) {
    throw new AppError('Định dạng WKT không hợp lệ', 400);
  }
}

/**
 * Create geofence zone
 */
export async function createGeofence(data: CreateGeofenceBody) {
  const repo = createGeofenceRepository();

  // Validate WKT format
  validateWKT(data.geom);

  // Validate date range
  if (data.effectiveDate && data.expiryDate) {
    const effective = new Date(data.effectiveDate);
    const expiry = new Date(data.expiryDate);
    
    if (expiry <= effective) {
      throw new AppError('Ngày hết hạn phải sau ngày hiệu lực', 400);
    }
  }

  const geofence = await repo.create({
    id: crypto.randomUUID(),
    zoneName: data.zoneName,
    zoneType: data.zoneType,
    countryCode: data.countryCode,
    geom: data.geom,
    regulations: data.regulations,
    effectiveDate: data.effectiveDate ? new Date(data.effectiveDate) : undefined,
    expiryDate: data.expiryDate ? new Date(data.expiryDate) : undefined,
  });

  return geofence;
}

/**
 * Get geofence zone by ID
 */
export async function getGeofenceById(id: string) {
  const repo = createGeofenceRepository();
  const geofence = await repo.findById(id);

  if (!geofence) {
    throw new AppError('Không tìm thấy vùng địa lý', 404);
  }

  return geofence;
}

/**
 * Get all geofence zones
 */
export async function getAllGeofences(query: GetGeofencesQuery) {
  const repo = createGeofenceRepository();
  const geofences = await repo.findAll(query);
  const total = await repo.count(query);

  return {
    items: geofences,
    total,
    limit: query.limit,
    offset: query.offset,
  };
}

/**
 * Update geofence zone
 */
export async function updateGeofence(id: string, data: UpdateGeofenceBody) {
  const repo = createGeofenceRepository();

  // Check if geofence exists
  const existing = await repo.findById(id);
  if (!existing) {
    throw new AppError('Không tìm thấy vùng địa lý', 404);
  }

  // Validate WKT if provided
  if (data.geom) {
    validateWKT(data.geom);
  }

  // Validate date range if both provided
  const effectiveDate = data.effectiveDate ? new Date(data.effectiveDate) : undefined;
  const expiryDate = data.expiryDate ? new Date(data.expiryDate) : undefined;

  if (effectiveDate && expiryDate && expiryDate <= effectiveDate) {
    throw new AppError('Ngày hết hạn phải sau ngày hiệu lực', 400);
  }

  const updated = await repo.update(id, {
    ...data,
    effectiveDate,
    expiryDate,
  });

  return updated;
}

/**
 * Delete geofence zone
 */
export async function deleteGeofence(id: string) {
  const repo = createGeofenceRepository();

  const existing = await repo.findById(id);
  if (!existing) {
    throw new AppError('Không tìm thấy vùng địa lý', 404);
  }

  await repo.delete(id);
  return { message: 'Xóa vùng địa lý thành công' };
}

/**
 * Check if coordinates are in any zones
 */
export async function checkPoint(data: CheckPointBody) {
  const repo = createGeofenceRepository();
  const zones = await repo.getZonesContainingPoint(data.latitude, data.longitude);

  return {
    latitude: data.latitude,
    longitude: data.longitude,
    inZones: zones,
    count: zones.length,
  };
}
