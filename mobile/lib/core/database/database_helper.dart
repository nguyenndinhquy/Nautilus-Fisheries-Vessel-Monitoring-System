import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

/// SQLite database helper for offline-first data storage
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  /// Get database instance
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initialize database
  Future<Database> _initDatabase() async {
    try {
      final Directory documentsDirectory =
          await getApplicationDocumentsDirectory();
      final String path = join(documentsDirectory.path, 'fvmms.db');

      print('🗄️ Initializing database at: $path');

      return await openDatabase(
        path,
        version: 1,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
    } catch (e) {
      print('❌ Database initialization error: $e');
      rethrow;
    }
  }

  /// Create tables
  Future<void> _onCreate(Database db, int version) async {
    print('🔨 Creating database tables...');

    // Trips table
    await db.execute('''
      CREATE TABLE trips (
        id TEXT PRIMARY KEY,
        vesselId TEXT NOT NULL,
        vesselName TEXT,
        captainName TEXT,
        status TEXT NOT NULL,
        requestedAt TEXT NOT NULL,
        approvedAt TEXT,
        plannedDepartureDate TEXT NOT NULL,
        plannedReturnDate TEXT,
        actualDepartureDate TEXT,
        actualReturnDate TEXT,
        departurePort TEXT NOT NULL,
        fishingArea TEXT NOT NULL,
        crewMemberIds TEXT,
        crewCount INTEGER NOT NULL,
        tripPermitId TEXT,
        rejectionReason TEXT,
        logbookEnabled INTEGER DEFAULT 0,
        syncStatus INTEGER DEFAULT 0
      )
    ''');

    print('✅ Trips table created');

    // Fishing logs table
    await db.execute('''
      CREATE TABLE fishing_logs (
        id TEXT PRIMARY KEY,
        tripId TEXT NOT NULL,
        speciesCode TEXT,
        catchWeightKg REAL,
        latitude REAL,
        longitude REAL,
        logTime TEXT NOT NULL,
        notes TEXT,
        photoUrl TEXT,
        localPhotoPath TEXT,
        syncStatus INTEGER DEFAULT 0,
        FOREIGN KEY (tripId) REFERENCES trips (id) ON DELETE CASCADE
      )
    ''');

    print('✅ Fishing logs table created');
  }

  /// Handle database upgrades
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    print('⬆️ Upgrading database from v$oldVersion to v$newVersion');

    // Add migration logic here when needed
    // Example:
    // if (oldVersion < 2) {
    //   await db.execute('ALTER TABLE trips ADD COLUMN newColumn TEXT');
    // }
  }

  // ========== TRIP CRUD OPERATIONS ==========

  /// Insert trip
  Future<int> insertTrip(Map<String, dynamic> trip) async {
    try {
      final db = await database;
      print('💾 Inserting trip: ${trip['id']}');

      final result = await db.insert(
        'trips',
        trip,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      print('✅ Trip inserted successfully');
      return result;
    } catch (e) {
      print('❌ Error inserting trip: $e');
      rethrow;
    }
  }

  /// Get all trips
  Future<List<Map<String, dynamic>>> getAllTrips() async {
    try {
      final db = await database;
      print('📖 Fetching all trips from local database');

      final trips = await db.query(
        'trips',
        orderBy: 'plannedDepartureDate DESC',
      );

      print('✅ Found ${trips.length} trips in local database');
      return trips;
    } catch (e) {
      print('❌ Error fetching trips: $e');
      rethrow;
    }
  }

  /// Get trip by ID
  Future<Map<String, dynamic>?> getTripById(String id) async {
    try {
      final db = await database;
      print('🔍 Fetching trip: $id');

      final trips = await db.query('trips', where: 'id = ?', whereArgs: [id]);

      if (trips.isNotEmpty) {
        print('✅ Trip found');
        return trips.first;
      } else {
        print('⚠️ Trip not found');
        return null;
      }
    } catch (e) {
      print('❌ Error fetching trip: $e');
      rethrow;
    }
  }

  /// Get unsynced trips (for background sync)
  Future<List<Map<String, dynamic>>> getUnsyncedTrips() async {
    try {
      final db = await database;
      print('🔄 Fetching unsynced trips');

      final trips = await db.query(
        'trips',
        where: 'syncStatus = ?',
        whereArgs: [0],
      );

      print('✅ Found ${trips.length} unsynced trips');
      return trips;
    } catch (e) {
      print('❌ Error fetching unsynced trips: $e');
      rethrow;
    }
  }

  /// Update trip
  Future<int> updateTrip(Map<String, dynamic> trip) async {
    try {
      final db = await database;
      print('🔄 Updating trip: ${trip['id']}');

      final result = await db.update(
        'trips',
        trip,
        where: 'id = ?',
        whereArgs: [trip['id']],
      );

      print('✅ Trip updated successfully');
      return result;
    } catch (e) {
      print('❌ Error updating trip: $e');
      rethrow;
    }
  }

  /// Update trip sync status
  Future<int> updateTripSyncStatus(String id, int syncStatus) async {
    try {
      final db = await database;
      print('🔄 Updating sync status for trip: $id to $syncStatus');

      final result = await db.update(
        'trips',
        {'syncStatus': syncStatus},
        where: 'id = ?',
        whereArgs: [id],
      );

      print('✅ Sync status updated');
      return result;
    } catch (e) {
      print('❌ Error updating sync status: $e');
      rethrow;
    }
  }

  /// Delete trip
  Future<int> deleteTrip(String id) async {
    try {
      final db = await database;
      print('🗑️ Deleting trip: $id');

      final result = await db.delete('trips', where: 'id = ?', whereArgs: [id]);

      print('✅ Trip deleted');
      return result;
    } catch (e) {
      print('❌ Error deleting trip: $e');
      rethrow;
    }
  }

  /// Clear all trips (for testing/reset)
  Future<void> clearAllTrips() async {
    try {
      final db = await database;
      print('🗑️ Clearing all trips');

      await db.delete('trips');

      print('✅ All trips cleared');
    } catch (e) {
      print('❌ Error clearing trips: $e');
      rethrow;
    }
  }

  // ========== FISHING LOG CRUD OPERATIONS ==========

  /// Insert fishing log
  Future<int> insertFishingLog(Map<String, dynamic> log) async {
    try {
      final db = await database;
      print('💾 Inserting fishing log: ${log['id']}');

      final result = await db.insert(
        'fishing_logs',
        log,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      print('✅ Fishing log inserted successfully');
      return result;
    } catch (e) {
      print('❌ Error inserting fishing log: $e');
      rethrow;
    }
  }

  /// Get all fishing logs for a specific trip
  Future<List<Map<String, dynamic>>> getFishingLogsByTrip(String tripId) async {
    try {
      final db = await database;
      print('📖 Fetching fishing logs for trip: $tripId');

      final logs = await db.query(
        'fishing_logs',
        where: 'tripId = ?',
        whereArgs: [tripId],
        orderBy: 'logTime DESC',
      );

      print('✅ Found ${logs.length} fishing logs for trip');
      return logs;
    } catch (e) {
      print('❌ Error fetching fishing logs: $e');
      rethrow;
    }
  }

  /// Get all unsynced fishing logs (for background sync)
  Future<List<Map<String, dynamic>>> getUnsyncedFishingLogs() async {
    try {
      final db = await database;
      print('🔄 Fetching unsynced fishing logs');

      final logs = await db.query(
        'fishing_logs',
        where: 'syncStatus = ?',
        whereArgs: [0],
      );

      print('✅ Found ${logs.length} unsynced fishing logs');
      return logs;
    } catch (e) {
      print('❌ Error fetching unsynced fishing logs: $e');
      rethrow;
    }
  }

  /// Update fishing log
  Future<int> updateFishingLog(Map<String, dynamic> log) async {
    try {
      final db = await database;
      print('🔄 Updating fishing log: ${log['id']}');

      final result = await db.update(
        'fishing_logs',
        log,
        where: 'id = ?',
        whereArgs: [log['id']],
      );

      print('✅ Fishing log updated successfully');
      return result;
    } catch (e) {
      print('❌ Error updating fishing log: $e');
      rethrow;
    }
  }

  /// Update fishing log sync status
  Future<int> updateFishingLogSyncStatus(String id, int syncStatus) async {
    try {
      final db = await database;
      print('🔄 Updating sync status for fishing log: $id to $syncStatus');

      final result = await db.update(
        'fishing_logs',
        {'syncStatus': syncStatus},
        where: 'id = ?',
        whereArgs: [id],
      );

      print('✅ Sync status updated');
      return result;
    } catch (e) {
      print('❌ Error updating sync status: $e');
      rethrow;
    }
  }

  /// Delete fishing log
  Future<int> deleteFishingLog(String id) async {
    try {
      final db = await database;
      print('🗑️ Deleting fishing log: $id');

      final result = await db.delete(
        'fishing_logs',
        where: 'id = ?',
        whereArgs: [id],
      );

      print('✅ Fishing log deleted');
      return result;
    } catch (e) {
      print('❌ Error deleting fishing log: $e');
      rethrow;
    }
  }

  /// Get fishing log by ID
  Future<Map<String, dynamic>?> getFishingLogById(String id) async {
    try {
      final db = await database;
      print('🔍 Fetching fishing log: $id');

      final logs = await db.query(
        'fishing_logs',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (logs.isNotEmpty) {
        print('✅ Fishing log found');
        return logs.first;
      } else {
        print('⚠️ Fishing log not found');
        return null;
      }
    } catch (e) {
      print('❌ Error fetching fishing log: $e');
      rethrow;
    }
  }

  /// Clear all fishing logs for a trip (for testing/reset)
  Future<void> clearFishingLogsByTrip(String tripId) async {
    try {
      final db = await database;
      print('🗑️ Clearing all fishing logs for trip: $tripId');

      await db.delete('fishing_logs', where: 'tripId = ?', whereArgs: [tripId]);

      print('✅ All fishing logs cleared for trip');
    } catch (e) {
      print('❌ Error clearing fishing logs: $e');
      rethrow;
    }
  }

  /// Close database
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
    print('🔒 Database closed');
  }
}
