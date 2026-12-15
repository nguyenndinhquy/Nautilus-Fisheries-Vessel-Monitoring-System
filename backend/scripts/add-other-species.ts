import prisma from '../src/core/config/db.config';

/**
 * Add "OTH" (Other/Unidentified) species to database
 * 
 * This script is IDEMPOTENT - safe to run multiple times
 * Uses upsert to avoid "Unique constraint failed" errors
 */
async function addOtherSpecies() {
  console.log('🐟 Adding "OTH" (Other) species...\n');

  try {
    const species = await prisma.species.upsert({
      where: { code: 'OTH' },
      update: {
        // Update fields if already exists (for schema evolution)
        speciesName: 'Loài khác / Chưa xác định',
        scientificName: 'Unidentified species',
        category: 'Other',
        updatedAt: new Date(),
      },
      create: {
        code: 'OTH',
        speciesName: 'Loài khác / Chưa xác định',
        scientificName: 'Unidentified species',
        category: 'Other',
      },
    });

    console.log('✅ OTH species ready!');
    console.log(`   Code: ${species.code}`);
    console.log(`   Name: ${species.speciesName}`);
    console.log(`   Scientific: ${species.scientificName}`);
    console.log(`   Category: ${species.category}`);
    console.log();

    // Display usage instructions
    console.log('📋 USAGE GUIDELINES:');
    console.log('   • Use speciesCode="OTH" for unidentified/unlisted species');
    console.log('   • MUST provide custom name in "notes" field');
    console.log('   • Format: "Loài: [Tên loài người dùng nhập]"');
    console.log();

    console.log('🔍 Testing query...');
    const allSpecies = await prisma.species.findMany({
      select: { code: true, speciesName: true },
      orderBy: { code: 'asc' },
    });

    console.log(`✅ Total species in database: ${allSpecies.length}`);
    console.log('   Available codes:', allSpecies.map(s => s.code).join(', '));
    console.log();

  } catch (error: any) {
    console.error('❌ Error adding OTH species:');
    console.error(error.message);
    process.exit(1);
  } finally {
    await prisma.$disconnect();
  }
}

addOtherSpecies();
