import 'dart:async';

import '../core/app_exception.dart';
import '../core/permissions.dart';
import '../core/pricing.dart';
import '../core/validators.dart';
import '../models/app_user.dart';
import '../models/shipment.dart';
import '../models/shipment_status.dart';
import 'firebase/shipment_cloud_repository.dart';
import 'local/shipment_dao.dart';

class ShipmentRepository {
  ShipmentRepository(this._dao, {ShipmentCloudRepository? cloud}) : _cloud = cloud;

  final ShipmentDao _dao;
  final ShipmentCloudRepository? _cloud;

  final _changes = StreamController<void>.broadcast();

  Stream<void> get changes => _changes.stream;

  bool get isCloudConnected => _cloud?.isSignedIn ?? true;

  static const _forbidden = AppException('Энэ үйлдлийг хийх эрхгүй байна');
  static const _statusChanged = AppException('Төлөв аль хэдийн өөрчлөгдсөн байна');

  Future<List<Shipment>> list(AppUser user, {String query = '', ShipmentStatus? status}) =>
      _dao.getAll(
        ownerId: _ownerFilter(user),
        query: query.replaceAll(RegExp(r'\s'), '').toUpperCase(),
        status: status,
      );

  Future<Map<ShipmentStatus, int>> countByStatus(AppUser user) =>
      _dao.countByStatus(ownerId: _ownerFilter(user));

  Future<Shipment> get(AppUser user, int id) async {
    final shipment = await _dao.getById(id);
    if (shipment == null) throw const AppException('Ачаа олдсонгүй');
    if (!canView(user, shipment)) throw _forbidden;
    return shipment;
  }

  Future<List<StatusEntry>> history(AppUser user, int id) async {
    await get(user, id);
    return _dao.getHistory(id);
  }

  Future<void> create(AppUser user, String trackCode, String description) async {
    if (!canCreate(user)) throw _forbidden;
    final code = await _checkInput(trackCode, description);
    final id = await _dao.insert(user.id, code, description.trim(), DateTime.now());
    _afterWrite(user, id);
  }

  Future<void> update(AppUser user, int id, String trackCode, String description) async {
    final before = await get(user, id);
    if (!canModify(user, before)) throw _forbidden;
    final code = await _checkInput(trackCode, description, current: before.trackCode);
    if (!await _dao.updateDetails(id, code, description.trim())) throw _statusChanged;
    if (code != before.trackCode) await _cloud?.delete(before.trackCode);
    _afterWrite(user, id);
  }

  Future<void> delete(AppUser user, int id) async {
    final shipment = await get(user, id);
    if (!canModify(user, shipment)) throw _forbidden;
    if (!await _dao.delete(id)) throw _statusChanged;
    await _cloud?.delete(shipment.trackCode);
    _changes.add(null);
  }

  Future<void> setWeight(AppUser user, int id, int grams) async {
    if (!user.isAdmin) throw _forbidden;
    if (grams <= 0 || grams > maxWeightGrams) {
      throw const AppException('Жин 0-ээс их, 1000 кг хүртэл байна');
    }
    if (!canWeigh(user, await get(user, id)) ||
        !await _dao.updateWeight(id, grams, calculatePrice(grams))) {
      throw const AppException('Жинг зөвхөн «Агуулахад ирсэн» төлөвт бүртгэнэ');
    }
    _afterWrite(user, id);
  }

  /// [from]: товчийг хоёр удаа дарахад хоёр алхам урагшлахаас сэргийлнэ.
  Future<void> advance(AppUser user, int id, {required ShipmentStatus from}) async {
    if (!user.isAdmin) throw _forbidden;
    final shipment = await get(user, id);
    if (shipment.status != from) throw _statusChanged;
    final error = shipment.advanceError;
    if (error != null) throw AppException(error);
    if (!await _dao.updateStatus(id, from, from.next!, DateTime.now())) throw _statusChanged;
    _afterWrite(user, id);
  }

  Future<bool> sync(AppUser user) async {
    final cloud = _cloud;
    if (cloud == null) return true;
    try {
      var ok = true;
      for (final s in await _dao.getUnsynced(ownerId: _ownerFilter(user))) {
        ok = await _push(user, s.id) && ok;
      }
      await _dao.merge(await cloud.fetchAll(user), ownerId: _ownerFilter(user));
      _changes.add(null);
      return ok;
    } on Exception {
      return false;
    }
  }

  void _afterWrite(AppUser user, int id) {
    _changes.add(null);
    if (_cloud != null) unawaited(_push(user, id));
  }

  Future<bool> _push(AppUser user, int id) async {
    try {
      final s = await get(user, id);
      if (!await _cloud!.upload(user, s, await _dao.getHistory(id))) return false;
      await _dao.markSynced(s);
      return true;
    } on Exception {
      return false;
    }
  }

  int? _ownerFilter(AppUser user) => user.isAdmin ? null : user.id;

  Future<String> _checkInput(String trackCode, String description, {String? current}) async {
    final error = validateTrackCode(trackCode) ?? validateDescription(description);
    if (error != null) throw AppException(error);
    final code = normalizeTrackCode(trackCode);
    if (code != current && (await _cloud?.isTrackCodeTaken(code) ?? false)) {
      throw const DuplicateTrackCodeException();
    }
    return code;
  }

  void dispose() => _changes.close();
}
