import { createVesselRepository } from './management.repository';
import { CreateVesselBody, UpdateVesselBody, GetVesselQuery } from './management.validation';
import AppError from '../../../core/errors/AppError';
import { Prisma } from '@prisma/client';

export const createVessel = async (payload: CreateVesselBody) => {
  const repo = createVesselRepository();

  // Check if vessel code exists
  const existingVessel = await repo.findByVesselCode(payload.vesselCode);
  if (existingVessel) {
    throw new AppError(`Tàu với mã ${payload.vesselCode} đã tồn tại`, 409);
  }

  // Create vessel
  const vessel = await repo.create(payload as Prisma.VesselUncheckedCreateInput);
  return vessel;
};

export const getVesselById = async (id: string) => {
  const repo = createVesselRepository();
  const vessel = await repo.findById(id);
  if (!vessel) {
    throw new AppError('Không tìm thấy tàu', 404);
  }
  return vessel;
};

export const getAllVessels = async (query: GetVesselQuery) => {
  const repo = createVesselRepository();
  const vessels = await repo.findAll(query);
  const total = await repo.count(query);
  return {
    items: vessels,
    total,
    limit: query.limit,
    offset: query.offset,
  };
};

export const updateVessel = async (id: string, payload: UpdateVesselBody) => {
  const repo = createVesselRepository();
  
  // Check if vessel exists
  const existingVessel = await repo.findById(id);
  if (!existingVessel) {
    throw new AppError('Không tìm thấy tàu', 404);
  }

  const updatedVessel = await repo.update(id, payload);
  return updatedVessel;
};

export const deleteVessel = async (id: string) => {
  const repo = createVesselRepository();
  
  // Check if vessel exists
  const existingVessel = await repo.findById(id);
  if (!existingVessel) {
    throw new AppError('Không tìm thấy tàu', 404);
  }

  await repo.softDelete(id);
  return { message: 'Xóa tàu thành công' };
};
