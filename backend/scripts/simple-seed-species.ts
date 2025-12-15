import prisma from '../src/core/config/db.config';

async function seedSpecies() {
  try {
    console.log('🐟 Seeding species table...\n');
    
    // Check current count
    const existingCount = await prisma.species.count();
    console.log(`Current species count: ${existingCount}`);
    
    if (existingCount > 0) {
      console.log('⚠️  Species already exist. Skipping...\n');
      return;
    }
    
    // Create species
    const species = await Promise.all([
      prisma.species.create({
        data: {
          code: 'TUN',
          speciesName: 'Cá ngừ',
          scientificName: 'Thunnus spp.',
          category: 'Pelagic',
        },
      }),
      prisma.species.create({
        data: {
          code: 'SQD',
          speciesName: 'Mực ống',
          scientificName: 'Loligo spp.',
          category: 'Cephalopod',
        },
      }),
      prisma.species.create({
        data: {
          code: 'SHR',
          speciesName: 'Tôm',
          scientificName: 'Penaeus spp.',
          category: 'Crustacean',
        },
      }),
      prisma.species.create({
        data: {
          code: 'MAC',
          speciesName: 'Cá thu',
          scientificName: 'Scomber spp.',
          category: 'Pelagic',
        },
      }),
      prisma.species.create({
        data: {
          code: 'SNP',
          speciesName: 'Cá hồng',
          scientificName: 'Lutjanus spp.',
          category: 'Demersal',
        },
      }),
    ]);
    
    console.log(`✅ Created ${species.length} species successfully!\n`);
    
    // Display created species
    species.forEach(s => {
      console.log(`  - ${s.code}: ${s.speciesName} (${s.scientificName})`);
    });
    
  } catch (error: any) {
    console.error('❌ Error seeding species:');
    console.error(error.message);
  } finally {
    await prisma.$disconnect();
  }
}

seedSpecies();
