import prisma from '../../core/config/db.config';
import { Prisma, PrismaClient, ZoneType } from '@prisma/client';
import crypto from 'crypto';

type Tx = Prisma.TransactionClient | PrismaClient;

const client = (tx?: Tx) => tx ?? prisma;

export function createGeofenceRepository(tx?: Tx) {
  const db = client(tx);

  return {
    /**
     * Create geofence zone with PostGIS polygon
     */
    async create(data: {
      id: string;
      zoneName: string;
      zoneType: ZoneType;
      countryCode?: string;
      geom: string; // WKT format
      regulations?: string;
      effectiveDate?: Date;
      expiryDate?: Date;
    }) {
      // Insert with PostGIS geometry
      await db.$executeRaw`
        INSERT INTO geofence_zones (
          id, zone_name, zone_type, country_code, geom,
          regulations, effective_date, expiry_date, created_at, updated_at
        ) VALUES (
          ${data.id}::uuid,
          ${data.zoneName},
          ${data.zoneType}::zone_type,
          ${data.countryCode},
          ST_GeomFromText(${data.geom}, 4326),
          ${data.regulations},
          ${data.effectiveDate},
          ${data.expiryDate},
          NOW(),
          NOW()
        )
      `;

      return this.findById(data.id);
    },

    /**
     * Find zone by ID
     */
    async findById(id: string) {
      const result: any = await db.$queryRaw`
        SELECT 
          id, zone_name, zone_type, country_code,
          ST_AsText(geom) as geom_wkt,
          regulations, is_active,
          effective_date, expiry_date,
          created_at, updated_at
        FROM geofence_zones
        WHERE id = ${id}::uuid
        LIMIT 1
      `;

      return result[0] || null;
    },

    /**
     * Find all zones with filters
     */
    async findAll(filter?: {
      zoneType?: ZoneType;
      countryCode?: string;
      isActive?: boolean;
      limit?: number;
      offset?: number;
    }) {
      let whereConditions: string[] = [];
      let params: any[] = [];
      let paramIndex = 1;

      if (filter?.zoneType) {
        whereConditions.push(`zone_type = $${paramIndex}::zone_type`);
        params.push(filter.zoneType);
        paramIndex++;
      }

      if (filter?.countryCode) {
        whereConditions.push(`country_code = $${paramIndex}`);
        params.push(filter.countryCode);
        paramIndex++;
      }

      if (filter?.isActive !== undefined) {
        whereConditions.push(`is_active = $${paramIndex}`);
        params.push(filter.isActive);
        paramIndex++;
      }

      const whereClause = whereConditions.length > 0 ? `WHERE ${whereConditions.join(' AND ')}` : '';
      const limit = filter?.limit || 50;
      const offset = filter?.offset || 0;

      const query = `
        SELECT 
          id, zone_name, zone_type, country_code,
          ST_AsText(geom) as geom_wkt,
          regulations, is_active,
          effective_date, expiry_date,
          created_at, updated_at
        FROM geofence_zones
        ${whereClause}
        ORDER BY created_at DESC
        LIMIT $${paramIndex} OFFSET $${paramIndex + 1}
      `;

      params.push(limit, offset);

      const result = await db.$queryRawUnsafe(query, ...params);
      return result as any[];
    },

    /**
     * Count zones
     */
    async count(filter?: {
      zoneType?: ZoneType;
      countryCode?: string;
      isActive?: boolean;
    }) {
      let whereConditions: string[] = [];
      let params: any[] = [];
      let paramIndex = 1;

      if (filter?.zoneType) {
        whereConditions.push(`zone_type = $${paramIndex}::zone_type`);
        params.push(filter.zoneType);
        paramIndex++;
      }

      if (filter?.countryCode) {
        whereConditions.push(`country_code = $${paramIndex}`);
        params.push(filter.countryCode);
        paramIndex++;
      }

      if (filter?.isActive !== undefined) {
        whereConditions.push(`is_active = $${paramIndex}`);
        params.push(filter.isActive);
        paramIndex++;
      }

      const whereClause = whereConditions.length > 0 ? `WHERE ${whereConditions.join(' AND ')}` : '';
      const query = `SELECT COUNT(*)::int as count FROM geofence_zones ${whereClause}`;

      const result: any = await db.$queryRawUnsafe(query, ...params);
      return result[0]?.count || 0;
    },

    /**
     * Update zone
     */
    async update(id: string, data: {
      zoneName?: string;
      zoneType?: ZoneType;
      countryCode?: string;
      geom?: string;
      regulations?: string;
      isActive?: boolean;
      effectiveDate?: Date;
      expiryDate?: Date;
    }) {
      const updateFields: string[] = [];
      const params: any[] = [];
      let paramIndex = 1;

      if (data.zoneName !== undefined) {
        updateFields.push(`zone_name = $${paramIndex}`);
        params.push(data.zoneName);
        paramIndex++;
      }

      if (data.zoneType !== undefined) {
        updateFields.push(`zone_type = $${paramIndex}::zone_type`);
        params.push(data.zoneType);
        paramIndex++;
      }

      if (data.countryCode !== undefined) {
        updateFields.push(`country_code = $${paramIndex}`);
        params.push(data.countryCode);
        paramIndex++;
      }

      if (data.geom !== undefined) {
        updateFields.push(`geom = ST_GeomFromText($${paramIndex}, 4326)`);
        params.push(data.geom);
        paramIndex++;
      }

      if (data.regulations !== undefined) {
        updateFields.push(`regulations = $${paramIndex}`);
        params.push(data.regulations);
        paramIndex++;
      }

      if (data.isActive !== undefined) {
        updateFields.push(`is_active = $${paramIndex}`);
        params.push(data.isActive);
        paramIndex++;
      }

      if (data.effectiveDate !== undefined) {
        updateFields.push(`effective_date = $${paramIndex}`);
        params.push(data.effectiveDate);
        paramIndex++;
      }

      if (data.expiryDate !== undefined) {
        updateFields.push(`expiry_date = $${paramIndex}`);
        params.push(data.expiryDate);
        paramIndex++;
      }

      if (updateFields.length === 0) {
        return this.findById(id);
      }

      updateFields.push('updated_at = NOW()');

      const query = `
        UPDATE geofence_zones
        SET ${updateFields.join(', ')}
        WHERE id = $${paramIndex}::uuid
      `;
      params.push(id);

      await db.$executeRawUnsafe(query, ...params);
      return this.findById(id);
    },

    /**
     * Delete zone (soft delete by setting is_active = false)
     */
    async delete(id: string) {
      await db.$executeRaw`
        UPDATE geofence_zones
        SET is_active = false, updated_at = NOW()
        WHERE id = ${id}::uuid
      `;
    },

    /**
     * Check if a point is within a specific zone
     */
    async checkPointInZone(latitude: number, longitude: number, zoneId: string) {
      const result: any = await db.$queryRaw`
        SELECT 
          id, zone_name, zone_type
        FROM geofence_zones
        WHERE ST_Within(
          ST_GeomFromText(${`POINT(${longitude} ${latitude})`}, 4326),
          ST_GeomFromText(geom, 4326)
        )
        AND id = ${zoneId}::uuid
        AND is_active = true
      `;

      return result[0] || null;
    },

    /**
     * Get all zones containing a point
     */
    async getZonesContainingPoint(latitude: number, longitude: number) {
      const result: any = await db.$queryRaw`
        SELECT 
          id, zone_name, zone_type, regulations
        FROM geofence_zones
        WHERE ST_Contains(
          ST_GeomFromText(geom, 4326),
          ST_GeomFromText(${`POINT(${longitude} ${latitude})`}, 4326)
        )
        AND is_active = true
        ORDER BY zone_type
      `;

      return result as any[];
    },
  };
}
