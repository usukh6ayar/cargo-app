import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../core/password.dart';

// README-d bichne
const seedAdminPhone = '99000000';
const seedAdminPassword = 'admin123';

class AppDatabase {
  static const _fileName = 'cargo.db';
  static const _version = 3;

  // test-d inMemoryDatabasePath, databaseFactoryFfi damjuulna
  static Future<Database> open({String? path, DatabaseFactory? factory}) async {
    final f = factory ?? databaseFactory;
    final dbPath = path ?? p.join(await f.getDatabasesPath(), _fileName);
    return f.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: _version,
        onConfigure: _onConfigure,
        onCreate: _onCreate,
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute(
              'ALTER TABLE shipments ADD COLUMN is_paid INTEGER NOT NULL DEFAULT 0',
            );
          }
          if (oldVersion < 3) {
            await db.execute(
              'ALTER TABLE shipments ADD COLUMN synced INTEGER NOT NULL DEFAULT 0',
            );
          }
        },
      ),
    );
  }

  // sqlite-d foreign key default-oor untraastai baidag
  static Future<void> _onConfigure(Database db) =>
      db.execute('PRAGMA foreign_keys = ON');

  static Future<void> _onCreate(Database db, int version) async {
    final batch = db.batch();

    batch.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        salt TEXT NOT NULL,
        role TEXT NOT NULL CHECK(role IN ('user', 'admin'))
      )
    ''');

    batch.execute('''
      CREATE TABLE shipments(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        owner_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        track_code TEXT NOT NULL UNIQUE,
        description TEXT NOT NULL,
        weight_kg REAL CHECK(weight_kg IS NULL OR (weight_kg > 0 AND weight_kg <= 1000)),
        price INTEGER,
        is_paid INTEGER NOT NULL DEFAULT 0,
        synced INTEGER NOT NULL DEFAULT 0,
        status INTEGER NOT NULL DEFAULT 0 CHECK(status BETWEEN 0 AND 4),
        created_at TEXT NOT NULL
      )
    ''');

    batch.execute('''
      CREATE TABLE status_history(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        shipment_id INTEGER NOT NULL REFERENCES shipments(id) ON DELETE CASCADE,
        status INTEGER NOT NULL CHECK(status BETWEEN 0 AND 4),
        changed_at TEXT NOT NULL
      )
    ''');

    batch.execute('CREATE INDEX idx_shipments_owner ON shipments(owner_id)');
    batch.execute(
      'CREATE INDEX idx_history_shipment ON status_history(shipment_id)',
    );

    // turshiltiin admin DB anh uusehed beleh baina
    final salt = generateSalt();
    batch.insert('users', {
      'name': 'Админ',
      'phone': seedAdminPhone,
      'password_hash': hashPassword(seedAdminPassword, salt),
      'salt': salt,
      'role': 'admin',
    });

    await batch.commit(noResult: true);
  }
}
