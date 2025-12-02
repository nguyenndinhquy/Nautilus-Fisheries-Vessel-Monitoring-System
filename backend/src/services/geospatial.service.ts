import prisma from '../core/config/db.config';

/**
 * Check if vessel is within allowed boundary zones (FL4)
 * Optimized with LIMIT 1 for performance
 */
export async function isWithinAllowedZones(
  latitude: number,
  longitude: number
): Promise<boolean> {
  const result: any[] = await prisma.$queryRaw`
    SELECT 1 
    FROM geofence_zones
    WHERE zone_type = 'allowed_boundary'
    AND is_active = true
    AND ST_Contains(
      ST_GeomFromText(geom, 4326),
      ST_GeomFromText(${`POINT(${longitude} ${latitude})`}, 4326)
    )
    LIMIT 1
  `;
  
  return result.length > 0;
}

/**
 * Check if vessel is in storm/danger zones (FL5)
 */
export async function checkStormZones(
  latitude: number,
  longitude: number
): Promise<any[]> {
  const result: any = await prisma.$queryRaw`
    SELECT id, zone_name, zone_type, regulations
    FROM geofence_zones
    WHERE zone_type IN ('storm_area', 'dangerous_weather')
    AND is_active = true
    AND ST_Intersects(
      ST_GeomFromText(geom, 4326),
      ST_GeomFromText(${`POINT(${longitude} ${latitude})`}, 4326)
    )
  `;
  
  return result;
}

/**
 * Get active violation for vessel (endTime = null)
 */
export async function getActiveViolation(vesselId: string) {
  return await prisma.boundaryViolation.findFirst({
    where: {
      vesselId,
      acknowledged: false, // Still active/unresolved
    },
    orderBy: {
      violationTime: 'desc',
    },
  });
}
