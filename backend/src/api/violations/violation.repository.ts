import prisma from '../../core/config/db.config';
import { Prisma, PrismaClient, ViolationType, Severity } from '@prisma/client';

type Tx = Prisma.TransactionClient | PrismaClient;

const client = (tx?: Tx) => tx ?? prisma;

export function createViolationRepository(tx?: Tx) {
  const db = client(tx);

  return {
    /**
     * Create boundary violation with PostGIS geometry
     */
    async create(data: {
      id: string;
      vesselId: string;
      tripId?: string;
      zoneId: string;
      violationTime: Date;
      latitude: number;
      longitude: number;
      violationType: ViolationType;
      severity: Severity;
    }) {
      const wkt = `POINT(${data.longitude} ${data.latitude})`;

      await db.$executeRaw`
        INSERT INTO boundary_violations (
          id, vessel_id, trip_id, zone_id, violation_time,
          latitude, longitude, geom, violation_type, severity,
          alert_sent, acknowledged, created_at
        ) VALUES (
          ${data.id}::uuid,
          ${data.vesselId}::uuid,
          ${data.tripId}::uuid,
          ${data.zoneId}::uuid,
          ${data.violationTime},
          ${data.latitude},
          ${data.longitude},
          ST_GeomFromText(${wkt}, 4326),
          ${data.violationType}::violation_type,
          ${data.severity}::severity,
          false,
          false,
          NOW()
        )
      `;

      return this.findById(data.id);
    },

    /**
     * Find violation by ID
     */
    async findById(id: string) {
      const result: any = await db.$queryRaw`
        SELECT 
          bv.id, bv.vessel_id, bv.trip_id, bv.zone_id,
          bv.violation_time, bv.latitude, bv.longitude,
          ST_AsText(bv.geom) as geom_wkt,
          bv.violation_type, bv.severity,
          bv.alert_sent, bv.acknowledged,
          bv.acknowledged_by, bv.acknowledged_at,
          bv.resolution_notes, bv.created_at,
          gz.zone_name, gz.zone_type,
          v.vessel_code, v.vessel_name
        FROM boundary_violations bv
        LEFT JOIN geofence_zones gz ON bv.zone_id = gz.id
        LEFT JOIN vessels v ON bv.vessel_id = v.id
        WHERE bv.id = ${id}::uuid
        LIMIT 1
      `;

      return result[0] || null;
    },

    /**
     * Find violations with filters
     */
    async findAll(filter?: {
      vesselId?: string;
      tripId?: string;
      zoneId?: string;
      severity?: Severity;
      acknowledged?: boolean;
      startDate?: Date;
      endDate?: Date;
      limit?: number;
      offset?: number;
    }) {
      let whereConditions: string[] = [];
      let params: any[] = [];
      let paramIndex = 1;

      if (filter?.vesselId) {
        whereConditions.push(`bv.vessel_id = $${paramIndex}::uuid`);
        params.push(filter.vesselId);
        paramIndex++;
      }

      if (filter?.tripId) {
        whereConditions.push(`bv.trip_id = $${paramIndex}::uuid`);
        params.push(filter.tripId);
        paramIndex++;
      }

      if (filter?.zoneId) {
        whereConditions.push(`bv.zone_id = $${paramIndex}::uuid`);
        params.push(filter.zoneId);
        paramIndex++;
      }

      if (filter?.severity) {
        whereConditions.push(`bv.severity = $${paramIndex}::severity`);
        params.push(filter.severity);
        paramIndex++;
      }

      if (filter?.acknowledged !== undefined) {
        whereConditions.push(`bv.acknowledged = $${paramIndex}`);
        params.push(filter.acknowledged);
        paramIndex++;
      }

      if (filter?.startDate) {
        whereConditions.push(`bv.violation_time >= $${paramIndex}`);
        params.push(filter.startDate);
        paramIndex++;
      }

      if (filter?.endDate) {
        whereConditions.push(`bv.violation_time <= $${paramIndex}`);
        params.push(filter.endDate);
        paramIndex++;
      }

      const whereClause = whereConditions.length > 0 ? `WHERE ${whereConditions.join(' AND ')}` : '';
      const limit = filter?.limit || 50;
      const offset = filter?.offset || 0;

      const query = `
        SELECT 
          bv.id, bv.vessel_id, bv.trip_id, bv.zone_id,
          bv.violation_time, bv.latitude, bv.longitude,
          ST_AsText(bv.geom) as geom_wkt,
          bv.violation_type, bv.severity,
          bv.alert_sent, bv.acknowledged,
          bv.acknowledged_by, bv.acknowledged_at,
          bv.resolution_notes, bv.created_at,
          gz.zone_name, gz.zone_type,
          v.vessel_code, v.vessel_name
        FROM boundary_violations bv
        LEFT JOIN geofence_zones gz ON bv.zone_id = gz.id
        LEFT JOIN vessels v ON bv.vessel_id = v.id
        ${whereClause}
        ORDER BY bv.violation_time DESC
        LIMIT $${paramIndex} OFFSET $${paramIndex + 1}
      `;

      params.push(limit, offset);

      const result = await db.$queryRawUnsafe(query, ...params);
      return result as any[];
    },

    /**
     * Count violations
     */
    async count(filter?: {
      vesselId?: string;
      tripId?: string;
      zoneId?: string;
      severity?: Severity;
      acknowledged?: boolean;
      startDate?: Date;
      endDate?: Date;
    }) {
      let whereConditions: string[] = [];
      let params: any[] = [];
      let paramIndex = 1;

      if (filter?.vesselId) {
        whereConditions.push(`vessel_id = $${paramIndex}::uuid`);
        params.push(filter.vesselId);
        paramIndex++;
      }

      if (filter?.tripId) {
        whereConditions.push(`trip_id = $${paramIndex}::uuid`);
        params.push(filter.tripId);
        paramIndex++;
      }

      if (filter?.zoneId) {
        whereConditions.push(`zone_id = $${paramIndex}::uuid`);
        params.push(filter.zoneId);
        paramIndex++;
      }

      if (filter?.severity) {
        whereConditions.push(`severity = $${paramIndex}::severity`);
        params.push(filter.severity);
        paramIndex++;
      }

      if (filter?.acknowledged !== undefined) {
        whereConditions.push(`acknowledged = $${paramIndex}`);
        params.push(filter.acknowledged);
        paramIndex++;
      }

      if (filter?.startDate) {
        whereConditions.push(`violation_time >= $${paramIndex}`);
        params.push(filter.startDate);
        paramIndex++;
      }

      if (filter?.endDate) {
        whereConditions.push(`violation_time <= $${paramIndex}`);
        params.push(filter.endDate);
        paramIndex++;
      }

      const whereClause = whereConditions.length > 0 ? `WHERE ${whereConditions.join(' AND ')}` : '';
      const query = `SELECT COUNT(*)::int as count FROM boundary_violations ${whereClause}`;

      const result: any = await db.$queryRawUnsafe(query, ...params);
      return result[0]?.count || 0;
    },

    /**
     * Acknowledge violation
     */
    async acknowledge(id: string, acknowledgedBy: string, resolutionNotes?: string) {
      await db.$executeRaw`
        UPDATE boundary_violations
        SET 
          acknowledged = true,
          acknowledged_by = ${acknowledgedBy}::uuid,
          acknowledged_at = NOW(),
          resolution_notes = ${resolutionNotes}
        WHERE id = ${id}::uuid
      `;

      return this.findById(id);
    },

    /**
     * Count violations by trip
     */
    async countByTrip(tripId: string): Promise<number> {
      const result: any = await db.$queryRaw`
        SELECT COUNT(*)::int as count
        FROM boundary_violations
        WHERE trip_id = ${tripId}::uuid
      `;

      return result[0]?.count || 0;
    },

    /**
     * Update violation (generic)
     */
    async update(id: string, data: Prisma.BoundaryViolationUpdateInput) {
      return db.boundaryViolation.update({
        where: { id },
        data,
      });
    },
  };
}
