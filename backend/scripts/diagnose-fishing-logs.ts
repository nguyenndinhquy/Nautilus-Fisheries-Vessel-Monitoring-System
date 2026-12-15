import prisma from '../src/core/config/db.config';

async function diagnoseFishingLogs() {
  try {
    console.log('🔍 Diagnosing Fishing Logs Issue...\n');
    
    // 1. Check species table
    const speciesCount = await prisma.species.count();
    console.log(`✅ Species table: ${speciesCount} records`);
    
    // 2. Check fishing logs table
    const logsCount = await prisma.fishingLog.count();
    console.log(`📝 Fishing logs table: ${logsCount} records`);
    
    // 3. Check trips
    const tripsCount = await prisma.trip.count();
    const activeTrips = await prisma.trip.findMany({
      where: { tripStatus: 'in_progress' },
      select: { id: true, tripCode: true, vesselId: true }
    });
    console.log(`⛵ Trips table: ${tripsCount} records (${activeTrips.length} active)`);
    
    if (activeTrips.length > 0) {
      const trip = activeTrips[0];
      console.log(`\n🎯 Testing with active trip: ${trip.tripCode} (${trip.id})\n`);
      
      // 4. Test raw query similar to repository
      const result = await prisma.$queryRawUnsafe(`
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
        WHERE fl.trip_id = $1::uuid
        ORDER BY fl.log_time DESC
        LIMIT 20 OFFSET 0
      `, trip.id);
      
      console.log(`✅ Query executed successfully!`);
      console.log(`📊 Found ${Array.isArray(result) ? result.length : 0} fishing logs for trip ${trip.tripCode}\n`);
      
      if (Array.isArray(result) && result.length > 0) {
        console.log('Sample log:');
        const log: any = result[0];
        console.log(`  - Time: ${log.log_time}`);
        console.log(`  - Species: ${log.species_code} (${log.species_name || 'N/A'})`);
        console.log(`  - Catch: ${log.catch_weight_kg} kg`);
      }
    } else {
      console.log('\n⚠️  No active trips found!');
    }
    
  } catch (error: any) {
    console.error('\n❌ ERROR:');
    console.error(`Message: ${error.message}`);
    console.error(`Code: ${error.code}`);
    if (error.stack) {
      console.error(`\nStack trace:`);
      console.error(error.stack.substring(0, 500));
    }
  } finally {
    await prisma.$disconnect();
  }
}

diagnoseFishingLogs();
