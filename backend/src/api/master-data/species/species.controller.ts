import { Request, Response, NextFunction } from 'express';
import prisma from '../../../core/config/db.config';

/**
 * Get all species
 * GET /api/species
 */
export const getAllSpecies = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const species = await prisma.species.findMany({
      orderBy: [
        { code: 'asc' },
      ],
      select: {
        code: true,
        speciesName: true,
        scientificName: true,
        category: true,
      },
    });

    return res.json({
      status: 'success',
      data: {
        items: species,
        total: species.length,
      },
    });
  } catch (err) {
    next(err);
  }
};

/**
 * Get species by code
 * GET /api/species/:code
 */
export const getSpeciesByCode = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { code } = req.params;

    const species = await prisma.species.findUnique({
      where: { code },
    });

    if (!species) {
      return res.status(404).json({
        status: 'error',
        message: `Không tìm thấy loài cá với mã "${code}"`,
      });
    }

    return res.json({
      status: 'success',
      data: species,
    });
  } catch (err) {
    next(err);
  }
};
