import prisma from '../../core/config/db.config';
import AppError from '../../core/errors/AppError';

/**
 * Get catch distribution by species for a vessel
 * Used for Pie Chart visualization in Reports & Statistics
 */
export async function getCatchBySpecies(vesselId: string, year?: number) {
  // Use current year if not specified
  const targetYear = year || new Date().getFullYear();
  const startOfYear = new Date(targetYear, 0, 1);
  const endOfYear = new Date(targetYear, 11, 31, 23, 59, 59);

  // Aggregate catch weight by species using groupBy
  const catchData = await prisma.fishingLog.groupBy({
    by: ['speciesCode'],
    where: {
      trip: {
        vesselId,
        tripStatus: 'completed',
        deletedAt: null,
      },
      logTime: {
        gte: startOfYear,
        lte: endOfYear,
      },
    },
    _sum: {
      catchWeightKg: true,
    },
    orderBy: {
      _sum: {
        catchWeightKg: 'desc',
      },
    },
  });

  // If no data, return empty array
  if (!catchData || catchData.length === 0) {
    return [];
  }

  // Get species names from Species table
  const speciesCodes = catchData.map(item => item.speciesCode).filter(code => code !== null);
  const speciesMap = await prisma.species.findMany({
    where: {
      code: { in: speciesCodes as string[] },
    },
    select: {
      code: true,
      speciesName: true,
    },
  });

  const speciesNameMap = new Map(speciesMap.map(s => [s.code, s.speciesName]));

  // Map to chart format: [{ name, value }]
  const chartData = catchData.map(item => {
    const code = item.speciesCode || 'UNKNOWN';
    const speciesName = speciesNameMap.get(code) || code;
    const weight = item._sum.catchWeightKg || 0;

    return {
      name: `${speciesName} (${code})`,
      value: Number(weight),
    };
  });

  return chartData;
}
