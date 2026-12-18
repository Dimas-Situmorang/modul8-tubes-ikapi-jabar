import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/order_record.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _database;
  Future<Database> get database async => _database ??= await _open();
  Future<Database> _open() async {
    final file = p.join(await getDatabasesPath(), 'ikapi_orders.db');
    return openDatabase(
      file,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE pesanan_buku(id INTEGER PRIMARY KEY AUTOINCREMENT, judul TEXT NOT NULL, total_item INTEGER NOT NULL, waktu TEXT NOT NULL)',
        );
      },
    );
  }

  Future<int> create(OrderRecord row) async =>
      (await database).insert('pesanan_buku', row.toMap()..remove('id'));
  Future<List<OrderRecord>> readAll() async => (await (await database).query(
    'pesanan_buku',
    orderBy: 'waktu DESC, id DESC',
  )).map(OrderRecord.fromMap).toList();
  Future<int> updateCount(int id, int count) async => (await database).update(
    'pesanan_buku',
    {'total_item': count},
    where: 'id = ?',
    whereArgs: [id],
  );
  Future<int> delete(int id) async =>
      (await database).delete('pesanan_buku', where: 'id = ?', whereArgs: [id]);
}
