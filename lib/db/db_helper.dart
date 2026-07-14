import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/recurring.dart';
import '../models/transaction.dart';

/// Thao tác cơ sở dữ liệu SQLite cho giao dịch
class DBHelper {
  DBHelper._();
  static final DBHelper instance = DBHelper._();
  static Database? _db;

  Future<Database> get database async {
    _db ??= await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'chitieu.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: (db, v) async {
        await db.execute('''
          CREATE TABLE transactions(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            amount REAL NOT NULL,
            category TEXT NOT NULL,
            type TEXT NOT NULL,
            date INTEGER NOT NULL
          )
        ''');
        await db.execute(_createRecurring);
      },
      onUpgrade: (db, oldV, newV) async {
        if (oldV < 2) await db.execute(_createRecurring);
      },
    );
  }

  static const _createRecurring = '''
    CREATE TABLE recurring(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      amount REAL NOT NULL,
      category TEXT NOT NULL,
      type TEXT NOT NULL,
      dayOfMonth INTEGER NOT NULL,
      startYm INTEGER NOT NULL,
      lastGenYm INTEGER NOT NULL DEFAULT -1
    )
  ''';

  Future<int> insert(TxModel tx) async {
    final db = await database;
    return db.insert('transactions', tx.toMap());
  }

  Future<int> update(TxModel tx) async {
    final db = await database;
    return db.update('transactions', tx.toMap(),
        where: 'id = ?', whereArgs: [tx.id]);
  }

  Future<int> delete(int id) async {
    final db = await database;
    return db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<TxModel>> getAll() async {
    final db = await database;
    final rows = await db.query('transactions', orderBy: 'date DESC');
    return rows.map((e) => TxModel.fromMap(e)).toList();
  }

  // Thay toàn bộ dữ liệu cục bộ (dùng khi tải từ Firestore về)
  Future<void> replaceAll(List<TxModel> items) async {
    final db = await database;
    final batch = db.batch();
    batch.delete('transactions');
    for (final tx in items) {
      batch.insert('transactions', tx.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  // ---------- Giao dịch định kỳ ----------
  Future<int> insertRecurring(Recurring r) async {
    final db = await database;
    return db.insert('recurring', r.toMap());
  }

  Future<int> deleteRecurring(int id) async {
    final db = await database;
    return db.delete('recurring', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateRecurring(Recurring r) async {
    final db = await database;
    return db.update('recurring', r.toMap(),
        where: 'id = ?', whereArgs: [r.id]);
  }

  Future<List<Recurring>> getRecurring() async {
    final db = await database;
    final rows = await db.query('recurring', orderBy: 'id DESC');
    return rows.map((e) => Recurring.fromMap(e)).toList();
  }
}
