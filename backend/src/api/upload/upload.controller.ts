import { Request, Response, NextFunction } from 'express';
import AppError from '../../core/errors/AppError';

/**
 * Upload file
 * POST /api/upload
 */
export const uploadFile = async (req: Request, res: Response, next: NextFunction) => {
  try {
    if (!req.file) {
      throw new AppError('Không có file nào được upload', 400);
    }

    // Return file URL
    const fileUrl = `/uploads/${req.file.filename}`;

    return res.status(201).json({
      status: 'success',
      data: {
        url: fileUrl,
        filename: req.file.filename,
        originalName: req.file.originalname,
        size: req.file.size,
        mimetype: req.file.mimetype,
      },
    });
  } catch (err) {
    next(err);
  }
};
