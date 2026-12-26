import 'package:sqflite/sqflite.dart';

import '../../core/app_exception.dart';
import '../../models/app_user.dart';
import '../../models/cloud_shipment.dart';
import '../../models/shipment.dart';
import '../../models/shipment_status.dart';

class ShipmentDao {
  ShipmentDao(this._db);

  final Database _db;

  static const _select =
      'SELECT s.*, u.name AS owner_name, u.phone AS owner_phone '
      'FROM shipments s JOIN users u ON u.id = s.owner_id';

  Future<List<Shipment>> getAll({int? ownerId, String query = '', ShipmentStatus? status}) async {
    final where = <String>[];
    final args = <Object?>[];
    if (ownerId != null) {
      where.add('s.owner_id = ?');
      args.add(ownerId);
    }
    if (query.isNotEmpty) {
      where.add('(instr(s.track_code, ?) > 0 OR instr(u.phone, ?) > 0)');
      args.addAll([query, query]);
    }
    if (status != null) {
      where.add('s.status = ?');
      args.add(status.name);
    }
    final filter = where.isEmpty ? '' : ' WHERE ${where.join(' AND ')}';
    final rows = await _db.rawQuery('$_select$filter ORDER BY s.created_at DESC, s.id DESC', args);
    return rows.map(Shipment.fromMap).toList();
  }

  Future<Shipment?> getById(int id) async {
    final rows = await _db.rawQuery('$_select WHERE s.id = ?', [id]);
    return rows.isEmpty ? null : Shipment.fromMap(rows.single);
  }

  Future<List<StatusEntry>> getHistory(int id) async {
    final rows = await _db.query(
      'status_history',
      where: 'shipment_id = ?',
      whereArgs: [id],
      orderBy: 'id',
    );
    return rows.map(StatusEntry.fromMap).toList();
  }

  Future<Map<ShipmentStatus, int>> countByStatus({int? ownerId}) async {
    final rows = await _db.rawQuery(
      'SELECT status, COUNT(*) AS n FROM shipments'
      '${ownerId == null ? '' : ' WHERE owner_id = ?'} GROUP BY status',
      [?ownerId],
    );
    final counts = {for (final row in rows) row['status'] as String: row['n'] as int};
    return {for (final s in ShipmentStatus.values) s: counts[s.name] ?? 0};
  }

  Future<int> insert(int ownerId, String trackCode, String description, DateTime at) =>
      _guardDuplicate(
        () => _db.transaction((txn) async {
          final id = await txn.insert('shipments', {
            'owner_id': ownerId,
            'track_code': trackCode,
            'description': description,
            'status': ShipmentStatus.registered.name,
            'created_at': at.millisecondsSinceEpoch,
          });
          await _insertHistory(txn, id, ShipmentStatus.registered, at);
          return id;
        }),
      );

  Future<bool> updateDetails(int id, String trackCode, String description) => _guardDuplicate(
    () => _update(id, ShipmentStatus.registered, {
      'track_code': trackCode,
      'description': description,
    }),
  );

  Future<bool> updateWeight(int id, int grams, int price) =>
      _update(id, ShipmentStatus.arrivedWarehouse, {'weight_grams': grams, 'price': price});

  Future<bool> updateStatus(int id, ShipmentStatus from, ShipmentStatus to, DateTime at) =>
      _db.transaction((txn) async {
        if (!await _update(id, from, {'status': to.name}, txn)) return false;
        await _insertHistory(txn, id, to, at);
        return true;
      });

  Future<bool> delete(int id) async {
    final count = await _db.delete(
      'shipments',
      where: 'id = ? AND status = ?',
      whereArgs: [id, ShipmentStatus.registered.name],
    );
    return count > 0;
  }

  Future<List<Shipment>> getUnsynced({int? ownerId}) async {
    final rows = await _db.rawQuery(
      '$_select WHERE s.synced = 0${ownerId == null ? '' : ' AND s.owner_id = ?'}',
      [?ownerId],
    );
    return rows.map(Shipment.fromMap).toList();
  }

  Future<void> markSynced(Shipment s) => _db.update(
    'shipments',
    {'synced': 1},
    where:
        'id = ? AND status = ? AND track_code = ? AND description = ? '
        'AND IFNULL(weight_grams, 0) = ?',
    whereArgs: [s.id, s.status.name, s.trackCode, s.description, s.weightGrams ?? 0],
  );

  Future<void> merge(List<CloudShipment> remote, {int? ownerId}) => _db.transaction((txn) async {
    for (final r in remote) {
      await _mergeOne(txn, r);
    }
    final codes = {for (final r in remote) r.trackCode};
    final local = await txn.query(
      'shipments',
      columns: ['id', 'track_code'],
      where: 'synced = 1${ownerId == null ? '' : ' AND owner_id = ?'}',
      whereArgs: [?ownerId],
    );
    for (final row in local.where((row) => !codes.contains(row['track_code']))) {
      await txn.delete('shipments', where: 'id = ?', whereArgs: [row['id']]);
    }
  });

  Future<void> _mergeOne(Transaction txn, CloudShipment r) async {
    final rows = await txn.query(
      'shipments',
      columns: ['id', 'synced'],
      where: 'track_code = ?',
      whereArgs: [r.trackCode],
    );
    if (rows.isNotEmpty && rows.single['synced'] == 0) return;
    final values = {
      'owner_id': await _ownerId(txn, r),
      'track_code': r.trackCode,
      'description': r.description,
      'status': r.status.name,
      'weight_grams': r.weightGrams,
      'price': r.price,
      'created_at': r.createdAt.millisecondsSinceEpoch,
      'synced': 1,
    };
    final int id;
    if (rows.isEmpty) {
      id = await txn.insert('shipments', values);
    } else {
      id = rows.single['id'] as int;
      await txn.update('shipments', values, where: 'id = ?', whereArgs: [id]);
      await txn.delete('status_history', where: 'shipment_id = ?', whereArgs: [id]);
    }
    for (final h in r.history) {
      await _insertHistory(txn, id, h.status, h.changedAt);
    }
  }

  Future<int> _ownerId(Transaction txn, CloudShipment r) async {
    final rows = await txn.query('users', where: 'phone = ?', whereArgs: [r.ownerPhone]);
    if (rows.isNotEmpty) return rows.single['id'] as int;
    // Энэ утсан дээр нэвтэрч байгаагүй эзэн. '' hash-аар нэвтрэх боломжгүй.
    return txn.insert('users', {
      'name': r.ownerName,
      'phone': r.ownerPhone,
      'password_hash': '',
      'role': UserRole.customer.name,
    });
  }

  Future<bool> _update(
    int id,
    ShipmentStatus expected,
    Map<String, Object?> values, [
    DatabaseExecutor? txn,
  ]) async {
    final count = await (txn ?? _db).update(
      'shipments',
      {...values, 'synced': 0},
      where: 'id = ? AND status = ?',
      whereArgs: [id, expected.name],
    );
    return count > 0;
  }

  Future<void> _insertHistory(Transaction txn, int id, ShipmentStatus status, DateTime at) =>
      txn.insert('status_history', {
        'shipment_id': id,
        'status': status.name,
        'changed_at': at.millisecondsSinceEpoch,
      });

  Future<T> _guardDuplicate<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) throw const DuplicateTrackCodeException();
      rethrow;
    }
  }
}
