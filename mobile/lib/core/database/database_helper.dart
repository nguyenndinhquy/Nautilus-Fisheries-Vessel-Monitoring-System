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

      return await openDatabase(
        path,
        version: 3, // Updated for crew_members table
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

    // Trips table - NEW SCHEMA (Backend-aligned)
    await db.execute('''
      CREATE TABLE trips (
        id TEXT PRIMARY KEY,
        vesselId TEXT NOT NULL,
        tripCode TEXT UNIQUE,
        departurePort TEXT,
        departureTime TEXT NOT NULL,
        expectedReturnTime TEXT,
        actualReturnTime TEXT,
        tripStatus TEXT NOT NULL,
        approvalStatus TEXT NOT NULL,
        approvedBy TEXT,
        approvalNotes TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        deletedAt TEXT,
        syncStatus INTEGER DEFAULT 0,
        vesselName TEXT,
        vesselCode TEXT,
        captainName TEXT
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

    // Crew members table (for offline-first crew selection)
    await db.execute('''
      CREATE TABLE crew_members (
        id TEXT PRIMARY KEY,
        vesselId TEXT NOT NULL,
        fullName TEXT NOT NULL,
        roleOnVessel TEXT,
        phone TEXT,
        email TEXT,
        photoUrl TEXT,
        citizenId TEXT,
        dateOfBirth TEXT,
        address TEXT,
        certificationNumber TEXT,
        lastSyncTime TEXT NOT NULL,
        syncStatus INTEGER DEFAULT 1
      )
    ''');

    print('✅ Crew members table created');
  }

  /// Handle database upgrades
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    print('⬆️ Upgrading database from v$oldVersion to v$newVersion');

    // CLEAN SLATE STRATEGY: Drop and recreate trips table
    if (oldVersion < 2) {
      print('🔄 Migrating trips table to new schema...');

      // Drop old trips table (CLEAN SLATE)
      await db.execute('DROP TABLE IF EXISTS trips');
      print('🗑️ Dropped old trips table');

      // Create new trips table with updated schema
      await db.execute('''
        CREATE TABLE trips (
          id TEXT PRIMARY KEY,
          vesselId TEXT NOT NULL,
          tripCode TEXT UNIQUE,
          departurePort TEXT,
          departureTime TEXT NOT NULL,
          expectedReturnTime TEXT,
          actualReturnTime TEXT,
          tripStatus TEXT NOT NULL,
          approvalStatus TEXT NOT NULL,
          approvedBy TEXT,
          approvalNotes TEXT,
          createdAt TEXT NOT NULL,
          updatedAt TEXT NOT NULL,
          deletedAt TEXT,
          syncStatus INTEGER DEFAULT 0,
          vesselName TEXT,
          vesselCode TEXT,
          captainName TEXT
        )
      ''');
      print('✅ Created new trips table with v2 schema');
    }

    // Add crew_members table in v3
    if (oldVersion < 3) {
      print('🔄 Adding crew_members table...');
      await db.execute('''
        CREATE TABLE crew_members (
          id TEXT PRIMARY KEY,
          vesselId TEXT NOT NULL,
          fullName TEXT NOT NULL,
          roleOnVessel TEXT,
          phone TEXT,
          email TEXT,
          photoUrl TEXT,
          citizenId TEXT,
          dateOfBirth TEXT,
          address TEXT,
          certificationNumber TEXT,
          lastSyncTime TEXT NOT NULL,
          syncStatus INTEGER DEFAULT 1
        )
      ''');
      print('✅ Crew members table created');
    }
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
        orderBy:
            'departureTime DESC', // Fixed: departureTime is the actual column name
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

  // ========== CREW CRUD OPERATIONS ==========

  /// Insert or update crew member
  Future<int> upsertCrewMember(Map<String, dynamic> crew) async {
    try {
      final db = await database;
      print('💾 Upserting crew member: ${crew['id']}');

      final result = await db.insert(
        'crew_members',
        crew,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      print('✅ Crew member upserted successfully');
      return result;
    } catch (e) {
      print('❌ Error upserting crew member: $e');
      rethrow;
    }
  }

  /// Get all crew members for a vessel
  Future<List<Map<String, dynamic>>> getCrewByVessel(String vesselId) async {
    try {
      final db = await database;
      print('📖 Fetching crew for vessel: $vesselId');

      final crew = await db.query(
        'crew_members',
        where: 'vesselId = ?',
        whereArgs: [vesselId],
        orderBy: 'fullName ASC',
      );

      print('✅ Found ${crew.length} crew members');
      return crew;
    } catch (e) {
      print('❌ Error fetching crew: $e');
      rethrow;
    }
  }

  /// Get crew member by ID
  Future<Map<String, dynamic>?> getCrewById(String id) async {
    try {
      final db = await database;
      final result = await db.query(
        'crew_members',
        where: 'id = ?',
        whereArgs: [id],
      );

      return result.isNotEmpty ? result.first : null;
    } catch (e) {
      print('❌ Error fetching crew by ID: $e');
      rethrow;
    }
  }

  /// Clear all crew members for a vessel
  Future<void> clearCrewByVessel(String vesselId) async {
    try {
      final db = await database;
      print('🗑️ Clearing crew for vessel: $vesselId');

      await db.delete(
        'crew_members',
        where: 'vesselId = ?',
        whereArgs: [vesselId],
      );

      print('✅ Crew cleared for vessel');
    } catch (e) {
      print('❌ Error clearing crew: $e');
      rethrow;
    }
  }

  /// Update last sync time for crew
  Future<void> updateCrewSyncTime(String vesselId, DateTime syncTime) async {
    try {
      final db = await database;
      await db.update(
        'crew_members',
        {'lastSyncTime': syncTime.toIso8601String()},
        where: 'vesselId = ?',
        whereArgs: [vesselId],
      );
      print('✅ Updated sync time for vessel crew');
    } catch (e) {
      print('❌ Error updating crew sync time: $e');
      rethrow;
    }
  }
}
