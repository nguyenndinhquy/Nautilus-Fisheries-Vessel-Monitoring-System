import prisma from '../../../core/config/db.config';
import { Prisma, PrismaClient } from '@prisma/client';

type Tx = Prisma.TransactionClient | PrismaClient;

const client = (tx?: Tx) => tx ?? prisma;

export function createFishingLogRepository(tx?: Tx) {
  const db = client(tx);

  return {
    // Create with PostGIS geometry
    async create(data: {
      id: string;
      tripId: string;
      logTime: Date;
      latitude: number;
      longitude: number;
      gpsAccuracyMeters?: number;
      speciesCode?: string;
      catchWeightKg: number;
      fishingMethod?: string;
      depthMeters?: number;
      waterTemperatureC?: number;
      photoUrl?: string;
      notes?: string;
      clientTimestamp?: Date;
      createdBy: string;
    }) {
      const wkt = `POINT(${data.longitude} ${data.latitude})`;
      
      // Use raw SQL for PostGIS geometry insertion
      await db.$executeRaw`
        INSERT INTO fishing_logs (
          id, trip_id, log_time, latitude, longitude, geom,
          gps_accuracy_meters, species_code, catch_weight_kg, fishing_method,
          depth_meters, water_temperature_c, photo_url, notes,
          client_timestamp, created_by, created_at, server_timestamp
        ) VALUES (
          ${data.id}::uuid, ${data.tripId}::uuid, ${data.logTime}, 
          ${data.latitude}, ${data.longitude}, 
          ST_GeomFromText(${wkt}, 4326),
          ${data.gpsAccuracyMeters}, ${data.speciesCode}, ${data.catchWeightKg},
          ${data.fishingMethod}, ${data.depthMeters}, ${data.waterTemperatureC},
          ${data.photoUrl}, ${data.notes}, ${data.clientTimestamp},
          ${data.createdBy}::uuid, NOW(), NOW()
        )
      `;

      // Fetch the created record
      return this.findById(data.id);
    },

    // Read
    async findById(id: string) {
      const result: any = await db.$queryRaw`
        SELECT 
          fl.id, fl.trip_id, fl.log_time, fl.latitude, fl.longitude,
          ST_AsText(fl.geom) as geom_wkt,
          fl.gps_accuracy_meters, fl.species_code, fl.catch_weight_kg,
          fl.fishing_method, fl.depth_meters, fl.water_temperature_c,
          fl.photo_url, fl.notes, fl.sync_status,
          fl.client_timestamp, fl.server_timestamp, fl.created_by, fl.created_at,
          s.species_name, s.scientific_name, s.category
        FROM fishing_logs fl
        LEFT JOIN species s ON fl.species_code = s.code
        WHERE fl.id = ${id}::uuid
        LIMIT 1
      `;

      return result[0] || null;
    },

    async findAll(filter?: {
      tripId?: string;
      speciesCode?: string;
      startDate?: string;
      endDate?: string;
      syncStatus?: string;
      limit?: number;
      offset?: number;
    }) {
      let whereConditions: string[] = [];
      let params: any[] = [];
      let paramIndex = 1;

      if (filter?.tripId) {
        whereConditions.push(`fl.trip_id = $${paramIndex}::uuid`);
        params.push(filter.tripId);
        paramIndex++;
      }

      if (filter?.speciesCode) {
        whereConditions.push(`fl.species_code = $${paramIndex}`);
        params.push(filter.speciesCode);
        paramIndex++;
      }

      if (filter?.startDate || filter?.endDate) {
        if (filter.startDate) {
          whereConditions.push(`fl.log_time >= $${paramIndex}::date`);
          params.push(filter.startDate);
          paramIndex++;
        }
        if (filter.endDate) {
          whereConditions.push(`fl.log_time <= $${paramIndex}::date`);
          params.push(filter.endDate);
          paramIndex++;
        }
      }

      if (filter?.syncStatus) {
        whereConditions.push(`fl.sync_status = $${paramIndex}`);
        params.push(filter.syncStatus);
        paramIndex++;
      }

      const whereClause = whereConditions.length > 0 ? `WHERE ${whereConditions.join(' AND ')}` : '';
      const limit = filter?.limit || 20;
      const offset = filter?.offset || 0;

      const query = `
        SELECT 
          fl.id, fl.trip_id, fl.log_time, fl.latitude, fl.longitude,
          ST_AsText(fl.geom) as geom_wkt,
          fl.gps_accuracy_meters, fl.species_code, fl.catch_weight_kg,
          fl.fishing_method, fl.depth_meters, fl.water_temperature_c,
          fl.photo_url, fl.notes, fl.sync_status,
          fl.client_timestamp, fl.server_timestamp, fl.created_by, fl.created_at,
          s.species_name, s.scientific_name
        FROM fishing_logs fl
        LEFT JOIN species s ON fl.species_code = s.code
        ${whereClause}
        ORDER BY fl.log_time DESC
        LIMIT $${paramIndex} OFFSET $${paramIndex + 1}
      `;

      params.push(limit, offset);

      const result = await db.$queryRawUnsafe(query, ...params);
      return result as any[];
    },

    async count(filter?: {
      tripId?: string;
      speciesCode?: string;
      startDate?: string;
      endDate?: string;
      syncStatus?: string;
    }) {
      let whereConditions: string[] = [];
      let params: any[] = [];
      let paramIndex = 1;

      if (filter?.tripId) {
        whereConditions.push(`trip_id = $${paramIndex}::uuid`);
        params.push(filter.tripId);
        paramIndex++;
      }

      if (filter?.speciesCode) {
        whereConditions.push(`species_code = $${paramIndex}`);
        params.push(filter.speciesCode);
        paramIndex++;
      }

      if (filter?.startDate || filter?.endDate) {
        if (filter.startDate) {
          whereConditions.push(`log_time >= $${paramIndex}::date`);
          params.push(filter.startDate);
          paramIndex++;
        }
        if (filter.endDate) {
          whereConditions.push(`log_time <= $${paramIndex}::date`);
          params.push(filter.endDate);
          paramIndex++;
        }
      }

      if (filter?.syncStatus) {
        whereConditions.push(`sync_status = $${paramIndex}`);
        params.push(filter.syncStatus);
        paramIndex++;
      }

      const whereClause = whereConditions.length > 0 ? `WHERE ${whereConditions.join(' AND ')}` : '';
      const query = `SELECT COUNT(*)::int as count FROM fishing_logs ${whereClause}`;

      const result: any = await db.$queryRawUnsafe(query, ...params);
      return result[0]?.count || 0;
    },

    // Update
    async update(id: string, data: {
      logTime?: Date;
      latitude?: number;
      longitude?: number;
      gpsAccuracyMeters?: number;
      speciesCode?: string;
      catchWeightKg?: number;
      fishingMethod?: string;
      depthMeters?: number;
      waterTemperatureC?: number;
      photoUrl?: string;
      notes?: string;
    }) {
      const updateFields: string[] = [];
      const params: any[] = [];
      let paramIndex = 1;

      if (data.logTime !== undefined) {
        updateFields.push(`log_time = $${paramIndex}`);
        params.push(data.logTime);
        paramIndex++;
      }

      if (data.latitude !== undefined && data.longitude !== undefined) {
        const wkt = `POINT(${data.longitude} ${data.latitude})`;
        updateFields.push(`latitude = $${paramIndex}`);
        params.push(data.latitude);
        paramIndex++;
        updateFields.push(`longitude = $${paramIndex}`);
        params.push(data.longitude);
        paramIndex++;
        updateFields.push(`geom = ST_GeomFromText($${paramIndex}, 4326)`);
        params.push(wkt);
        paramIndex++;
      }

      if (data.gpsAccuracyMeters !== undefined) {
        updateFields.push(`gps_accuracy_meters = $${paramIndex}`);
        params.push(data.gpsAccuracyMeters);
        paramIndex++;
      }

      if (data.speciesCode !== undefined) {
        updateFields.push(`species_code = $${paramIndex}`);
        params.push(data.speciesCode);
        paramIndex++;
      }

      if (data.catchWeightKg !== undefined) {
        updateFields.push(`catch_weight_kg = $${paramIndex}`);
        params.push(data.catchWeightKg);
        paramIndex++;
      }

      if (data.fishingMethod !== undefined) {
        updateFields.push(`fishing_method = $${paramIndex}`);
        params.push(data.fishingMethod);
        paramIndex++;
      }

      if (data.depthMeters !== undefined) {
        updateFields.push(`depth_meters = $${paramIndex}`);
        params.push(data.depthMeters);
        paramIndex++;
      }

      if (data.waterTemperatureC !== undefined) {
        updateFields.push(`water_temperature_c = $${paramIndex}`);
        params.push(data.waterTemperatureC);
        paramIndex++;
      }

      if (data.photoUrl !== undefined) {
        updateFields.push(`photo_url = $${paramIndex}`);
        params.push(data.photoUrl);
        paramIndex++;
      }

      if (data.notes !== undefined) {
        updateFields.push(`notes = $${paramIndex}`);
        params.push(data.notes);
        paramIndex++;
      }

      if (updateFields.length === 0) {
        return this.findById(id);
      }

      const query = `
        UPDATE fishing_logs
        SET ${updateFields.join(', ')}
        WHERE id = $${paramIndex}::uuid
      `;
      params.push(id);

      await db.$executeRawUnsafe(query, ...params);
      return this.findById(id);
    },

    // Delete
    async delete(id: string) {
      return db.fishingLog.delete({
        where: { id },
      });
    },

    // Get catch report by trip (aggregate by species)
    async getCatchReportByTrip(tripId: string) {
      const result: any = await db.$queryRaw`
        SELECT 
          fl.species_code,
          s.species_name,
          s.scientific_name,
          SUM(fl.catch_weight_kg) as total_catch_kg,
          COUNT(fl.id) as log_count
        FROM fishing_logs fl
        LEFT JOIN species s ON fl.species_code = s.code
        WHERE fl.trip_id = ${tripId}::uuid
        GROUP BY fl.species_code, s.species_name, s.scientific_name
        ORDER BY total_catch_kg DESC
      `;

      return result;
    },
  };
}
