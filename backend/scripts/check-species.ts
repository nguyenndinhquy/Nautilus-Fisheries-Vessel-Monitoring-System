import prisma from '../src/core/config/db.config';

async function checkSpeciesTable() {
  try {
    console.log('🔍 Checking species table...\n');
    
    // Check if table exists and count records
    const count = await prisma.species.count();
    console.log(`✅ Species table exists!`);
    console.log(`📊 Total species records: ${count}\n`);
    
    if (count === 0) {
      console.log('⚠️  WARNING: Species table is EMPTY!');
      console.log('💡 This might cause fishing logs to fail.\n');
    } else {
      // Show first 5 species
      const species = await prisma.species.findMany({
        take: 5,
        orderBy: { code: 'asc' }
      });
      
      console.log('📋 First 5 species:');
      species.forEach(s => {
        console.log(`  - ${s.code}: ${s.speciesName} (${s.scientificName || 'N/A'})`);
      });
    }
    
  } catch (error: any) {
    console.error('❌ Error checking species table:');
    console.error(error.message);
    
    if (error.code === 'P2021') {
      console.log('\n⚠️  Species table does NOT exist in database!');
    }
  } finally {
    await prisma.$disconnect();
  }
}

checkSpeciesTable();
