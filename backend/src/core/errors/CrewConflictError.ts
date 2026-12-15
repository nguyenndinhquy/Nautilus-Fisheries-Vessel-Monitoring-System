import AppError from './AppError';

export interface CrewConflict {
  crewId: string;
  crewName: string;
  conflictTrip: string;
}

/**
 * Custom error for crew assignment conflicts
 * Thrown when trying to assign crew members who are already on in-progress trips
 */
class CrewConflictError extends AppError {
  conflicts: CrewConflict[];

  constructor(message: string, conflicts: CrewConflict[]) {
    super(message, 409);
    this.conflicts = conflicts;
    this.name = 'CrewConflictError';
  }
}

export default CrewConflictError;
