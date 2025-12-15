import prisma from '../src/core/config/db.config';
import { createFishingLogBodySchema } from '../src/api/trips/fishing-logs/fishing-logs.validation';

/**
 * Test script for OTH (Other) species validation
 */
async function testOTHValidation() {
  console.log('🧪 Testing OTH Species Validation...\n');

  try {
    // Test 1: Valid OTH with notes ✅
    console.log('Test 1: Valid OTH species with notes');
    const validData = {
      tripId: '00000000-0000-0000-0000-000000000001',
      logTime: new Date().toISOString(),
      latitude: 16.0544,
      longitude: 108.2022,
      speciesCode: 'OTH',
      catchWeightKg: 45.5,
      notes: 'Loài: Cá bông lau địa phương',
    };

    const validResult = createFishingLogBodySchema.safeParse({ body: validData });
    if (validResult.success) {
      console.log('  ✅ PASS: Validation successful');
    } else {
      console.log('  ❌ FAIL: Should have passed validation');
      console.log('  Errors:', validResult.error.errors);
    }
    console.log();

    // Test 2: Invalid OTH without notes ❌
    console.log('Test 2: Invalid OTH species WITHOUT notes');
    const invalidData = {
      tripId: '00000000-0000-0000-0000-000000000001',
      logTime: new Date().toISOString(),
      latitude: 16.0544,
      longitude: 108.2022,
      speciesCode: 'OTH',
      catchWeightKg: 45.5,
      // notes: missing!
    };

    const invalidResult = createFishingLogBodySchema.safeParse({ body: invalidData });
    if (!invalidResult.success) {
      console.log('  ✅ PASS: Correctly rejected (notes required)');
      console.log('  Error message:', invalidResult.error.errors[0]?.message);
    } else {
      console.log('  ❌ FAIL: Should have been rejected');
    }
    console.log();

    // Test 3: Invalid OTH with empty notes ❌
    console.log('Test 3: Invalid OTH species with EMPTY notes');
    const emptyNotesData = {
      tripId: '00000000-0000-0000-0000-000000000001',
      logTime: new Date().toISOString(),
      latitude: 16.0544,
      longitude: 108.2022,
      speciesCode: 'OTH',
      catchWeightKg: 45.5,
      notes: '   ', // whitespace only
    };

    const emptyResult = createFishingLogBodySchema.safeParse({ body: emptyNotesData });
    if (!emptyResult.success) {
      console.log('  ✅ PASS: Correctly rejected (notes empty)');
      console.log('  Error message:', emptyResult.error.errors[0]?.message);
    } else {
      console.log('  ❌ FAIL: Should have been rejected');
    }
    console.log();

    // Test 4: Valid regular species without notes ✅
    console.log('Test 4: Valid regular species (TUN) without notes');
    const regularSpeciesData = {
      tripId: '00000000-0000-0000-0000-000000000001',
      logTime: new Date().toISOString(),
      latitude: 16.0544,
      longitude: 108.2022,
      speciesCode: 'TUN',
      catchWeightKg: 120.5,
      // notes: optional for regular species
    };

    const regularResult = createFishingLogBodySchema.safeParse({ body: regularSpeciesData });
    if (regularResult.success) {
      console.log('  ✅ PASS: Regular species works without notes');
    } else {
      console.log('  ❌ FAIL: Regular species should not require notes');
      console.log('  Errors:', regularResult.error.errors);
    }
    console.log();

    // Verify OTH species exists in database
    console.log('═'.repeat(50));
    console.log('📊 Database Verification');
    console.log('═'.repeat(50));
    
    const othSpecies = await prisma.species.findUnique({
      where: { code: 'OTH' },
    });

    if (othSpecies) {
      console.log('✅ OTH species exists in database');
      console.log(`   Name: ${othSpecies.speciesName}`);
      console.log(`   Scientific: ${othSpecies.scientificName}`);
      console.log(`   Category: ${othSpecies.category}`);
    } else {
      console.log('❌ OTH species NOT FOUND in database!');
      console.log('   Run: npx tsx scripts/add-other-species.ts');
    }
    console.log();

    console.log('═'.repeat(50));
    console.log('✨ All validation tests completed!');
    console.log('═'.repeat(50));

  } catch (error: any) {
    console.error('❌ Error during testing:');
    console.error(error.message);
  } finally {
    await prisma.$disconnect();
  }
}

testOTHValidation();
