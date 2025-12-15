import prisma from '../src/core/config/db.config';
import crypto from 'crypto';

/**
 * Generate comprehensive test data for fishing logs system
 */
async function generateTestData() {
  console.log('🌊 Generating comprehensive test data...\n');

  try {
    // Get existing resources
    const vessels = await prisma.vessel.findMany({ take: 3 });
    const species = await prisma.species.findMany();
    const captain = await prisma.user.findFirst({ where: { role: 'captain' } });

    if (!captain) {
      throw new Error('No captain found. Please run seed first.');
    }

    console.log(`📊 Found: ${vessels.length} vessels, ${species.length} species\n`);

    // ====================================
    // 1. CREATE ADDITIONAL SPECIES
    // ====================================
    console.log('🐟 Creating additional species...');
    
    const additionalSpecies = [
      { code: 'COD', name: 'Cá tuyết', scientific: 'Gadus morhua', category: 'Demersal' },
      { code: 'SAL', name: 'Cá hồi', scientific: 'Salmo salar', category: 'Anadromous' },
      { code: 'HER', name: 'Cá trích', scientific: 'Clupea harengus', category: 'Pelagic' },
      { code: 'ANC', name: 'Cá cơm', scientific: 'Engraulis encrasicolus', category: 'Pelagic' },
      { code: 'SWO', name: 'Cá kiếm', scientific: 'Xiphias gladius', category: 'Pelagic' },
      { code: 'OCT', name: 'Bạch tuộc', scientific: 'Octopus vulgaris', category: 'Cephalopod' },
      { code: 'CRB', name: 'Cua', scientific: 'Cancer pagurus', category: 'Crustacean' },
      { code: 'LOB', name: 'Tôm hùm', scientific: 'Homarus gammarus', category: 'Crustacean' },
    ];

    for (const sp of additionalSpecies) {
      try {
        await prisma.species.create({
          data: {
            code: sp.code,
            speciesName: sp.name,
            scientificName: sp.scientific,
            category: sp.category,
          },
        });
        console.log(`  ✅ ${sp.code}: ${sp.name}`);
      } catch (e: any) {
        if (e.code === 'P2002') {
          console.log(`  ⏭️  ${sp.code} already exists`);
        }
      }
    }

    const allSpecies = await prisma.species.findMany();
    console.log(`\n✅ Total species: ${allSpecies.length}\n`);

    // ====================================
    // 2. CREATE MULTIPLE TRIPS
    // ====================================
    console.log('⛵ Creating diverse trips...');

    const tripStatuses = ['planned', 'in_progress', 'completed', 'completed', 'completed'];
    const ports = ['Đà Nẵng', 'Quảng Ngãi', 'Nha Trang', 'Vũng Tàu', 'Phú Quốc'];
    const trips = [];

    for (let i = 0; i < 10; i++) {
      const vessel = vessels[i % vessels.length];
      const status = tripStatuses[i % tripStatuses.length] as any;
      const daysAgo = i * 7 + 3;
      const port = ports[i % ports.length];

      const departureTime = new Date();
      departureTime.setDate(departureTime.getDate() - daysAgo);
      
      const expectedReturn = new Date(departureTime);
      expectedReturn.setDate(expectedReturn.getDate() + 6);

      const tripData: any = {
        id: crypto.randomUUID(),
        vesselId: vessel.id,
        tripCode: `TRIP-${port.substring(0, 2).toUpperCase()}-2025-${String(i + 100).padStart(3, '0')}`,
        departurePort: port,
        departureTime,
        expectedReturnTime: expectedReturn,
        tripStatus: status,
        approvalStatus: status === 'planned' ? 'pending' : 'approved',
      };

      if (status === 'completed') {
        tripData.actualReturnTime = new Date(expectedReturn);
        tripData.actualReturnTime.setHours(expectedReturn.getHours() - Math.random() * 12);
      }

      if (status !== 'planned') {
        tripData.approvedBy = captain.id;
        tripData.approvalNotes = 'Auto-approved for testing';
      }

      const trip = await prisma.trip.create({ data: tripData });
      trips.push(trip);
      console.log(`  ✅ ${trip.tripCode} - ${status}`);
    }

    console.log(`\n✅ Created ${trips.length} trips\n`);

    // ====================================
    // 3. CREATE FISHING LOGS FOR EACH TRIP
    // ====================================
    console.log('📝 Creating fishing logs...');

    let totalLogs = 0;
    const fishingMethods = ['Trawling', 'Longlining', 'Purse Seining', 'Gillnetting', 'Jigging', 'Pole and Line'];

    for (const trip of trips) {
      if (trip.tripStatus === 'planned') continue;

      // Generate 5-15 logs per trip
      const logCount = 5 + Math.floor(Math.random() * 10);
      const tripDuration = trip.expectedReturnTime.getTime() - trip.departureTime.getTime();

      for (let i = 0; i < logCount; i++) {
        // Random time during trip
        const logOffset = Math.random() * tripDuration;
        const logTime = new Date(trip.departureTime.getTime() + logOffset);

        // Random location (Vietnam waters: 8-23°N, 102-120°E)
        const latitude = 10 + Math.random() * 13;
        const longitude = 105 + Math.random() * 12;
        const wkt = `POINT(${longitude} ${latitude})`;

        // Random species and catch
        const randomSpecies = allSpecies[Math.floor(Math.random() * allSpecies.length)];
        const catchWeight = 10 + Math.random() * 300; // 10-310 kg

        try {
          await prisma.$executeRaw`
            INSERT INTO fishing_logs (
              id, trip_id, log_time, latitude, longitude, geom,
              gps_accuracy_meters, species_code, catch_weight_kg, fishing_method,
              depth_meters, water_temperature_c, notes,
              client_timestamp, created_by, created_at, server_timestamp, sync_status
            ) VALUES (
              ${crypto.randomUUID()}::uuid, 
              ${trip.id}::uuid, 
              ${logTime}, 
              ${latitude}, 
              ${longitude}, 
              ST_GeomFromText(${wkt}, 4326),
              ${3 + Math.random() * 5},
              ${randomSpecies.code},
              ${catchWeight},
              ${fishingMethods[Math.floor(Math.random() * fishingMethods.length)]},
              ${50 + Math.floor(Math.random() * 200)},
              ${24 + Math.random() * 6},
              ${Math.random() > 0.7 ? `Caught at ${new Date(logTime).toLocaleTimeString()}` : null},
              ${logTime},
              ${captain.id}::uuid,
              NOW(),
              NOW(),
              ${trip.tripStatus === 'completed' ? 'synced' : 'pending'}
            )
          `;
          totalLogs++;
        } catch (error) {
          console.error(`  ❌ Error creating log: ${error}`);
        }
      }

      console.log(`  ✅ ${trip.tripCode}: ${logCount} logs`);
    }

    console.log(`\n✅ Created ${totalLogs} fishing logs total\n`);

    // ====================================
    // 4. SUMMARY
    // ====================================
    console.log('═'.repeat(50));
    console.log('📊 DATA GENERATION SUMMARY');
    console.log('═'.repeat(50));
    
    const finalCounts = {
      species: await prisma.species.count(),
      vessels: await prisma.vessel.count(),
      trips: await prisma.trip.count(),
      fishingLogs: await prisma.fishingLog.count(),
      users: await prisma.user.count(),
    };

    console.log(`🐟 Species:       ${finalCounts.species}`);
    console.log(`🚢 Vessels:       ${finalCounts.vessels}`);
    console.log(`⛵ Trips:         ${finalCounts.trips}`);
    console.log(`📝 Fishing Logs:  ${finalCounts.fishingLogs}`);
    console.log(`👥 Users:         ${finalCounts.users}`);
    console.log('═'.repeat(50));

    // ====================================
    // 5. GENERATE SAMPLE QUERIES FOR TESTING
    // ====================================
    console.log('\n📋 SAMPLE TEST QUERIES:\n');

    const inProgressTrips = await prisma.trip.findMany({
      where: { tripStatus: 'in_progress' },
      take: 1,
      select: { id: true, tripCode: true }
    });

    const completedTrips = await prisma.trip.findMany({
      where: { tripStatus: 'completed' },
      take: 1,
      select: { id: true, tripCode: true }
    });

    if (inProgressTrips.length > 0) {
      console.log(`🔹 Get active trip logs:`);
      console.log(`   GET /api/fishing-logs?tripId=${inProgressTrips[0].id}`);
      console.log(`   Trip: ${inProgressTrips[0].tripCode}\n`);
    }

    if (completedTrips.length > 0) {
      console.log(`🔹 Get completed trip logs:`);
      console.log(`   GET /api/fishing-logs?tripId=${completedTrips[0].id}`);
      console.log(`   Trip: ${completedTrips[0].tripCode}\n`);
    }

    console.log(`🔹 Get catch report:`);
    if (completedTrips.length > 0) {
      console.log(`   GET /api/fishing-logs/catch-report?tripId=${completedTrips[0].id}\n`);
    }

    console.log(`🔹 Filter by species:`);
    console.log(`   GET /api/fishing-logs?speciesCode=TUN&limit=10\n`);

    console.log('✨ Test data generation completed!\n');

  } catch (error: any) {
    console.error('\n❌ ERROR during test data generation:');
    console.error(error.message);
    if (error.stack) {
      console.error(error.stack.substring(0, 500));
    }
  } finally {
    await prisma.$disconnect();
  }
}

generateTestData();
