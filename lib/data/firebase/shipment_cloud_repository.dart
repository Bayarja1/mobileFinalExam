import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/app_user.dart';
import '../../models/cloud_shipment.dart';
import '../../models/shipment.dart';
import '../../models/shipment_status.dart';

class ShipmentCloudRepository {
  ShipmentCloudRepository(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  static const _timeout = Duration(seconds: 15);

  bool get isSignedIn => _auth.currentUser != null;

  CollectionReference<Map<String, dynamic>> get _shipments => _db.collection('shipments');

  /// Rules бусдын баримтыг уншуулахгүй: permission-denied бол код эзэнтэй гэсэн үг.
  Future<bool> isTrackCodeTaken(String code) async {
    if (_auth.currentUser == null) return false;
    try {
      return (await _shipments.doc(code).get().timeout(_timeout)).exists;
    } on FirebaseException catch (e) {
      return e.code == 'permission-denied';
    } on Exception {
      return false;
    }
  }

  Future<List<CloudShipment>> fetchAll(AppUser user) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('Үүлэнд нэвтрээгүй');
    final query = user.isAdmin ? _shipments : _shipments.where('ownerUid', isEqualTo: uid);
    // Server: хуучирсан кэшээс уншаад локал ачааг буруу устгахаас сэргийлнэ.
    final snap = await query.get(const GetOptions(source: Source.server)).timeout(_timeout);
    return [for (final d in snap.docs) _fromFirestore(d.id, d.data())];
  }

  Future<bool> upload(AppUser user, Shipment s, List<StatusEntry> history) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return false;
    final doc = _shipments.doc(s.trackCode);
    final remote = (await doc.get().timeout(_timeout)).data();
    if (user.isAdmin) {
      if (remote == null) return false;
      await _uploadProgress(doc, remote, s, history);
      return true;
    }
    if (remote == null) {
      await doc.set(_toFirestore(uid, s)).timeout(_timeout);
      return s.status == ShipmentStatus.registered;
    }
    final status = ShipmentStatus.values.byName(remote['status'] as String);
    if (status == ShipmentStatus.registered && remote['description'] != s.description) {
      await doc.update({'description': s.description}).timeout(_timeout);
    }
    // Утсан дээрх явц үүлнээс түрүүлсэн бол админ илгээх хүртэл хүлээнэ.
    return status.index > s.status.index ||
        (status == s.status && remote['weightGrams'] == s.weightGrams);
  }

  Future<void> delete(String trackCode) async {
    if (_auth.currentUser == null) return;
    try {
      await _shipments.doc(trackCode).delete().timeout(_timeout);
    } on Exception {
      return;
    }
  }

  Future<void> _uploadProgress(
    DocumentReference<Map<String, dynamic>> doc,
    Map<String, dynamic> remote,
    Shipment s,
    List<StatusEntry> history,
  ) async {
    var status = ShipmentStatus.values.byName(remote['status'] as String);
    var weight = remote['weightGrams'];
    while (true) {
      if (status == ShipmentStatus.arrivedWarehouse && weight != s.weightGrams) {
        await doc.update({'weightGrams': s.weightGrams, 'price': s.price}).timeout(_timeout);
        weight = s.weightGrams;
      }
      if (status.index >= s.status.index) return;
      status = status.next!;
      final at = history.firstWhere((h) => h.status == status).changedAt;
      await doc
          .update({'status': status.name, 'history.${status.name}': Timestamp.fromDate(at)})
          .timeout(_timeout);
    }
  }

  Map<String, Object?> _toFirestore(String uid, Shipment s) => {
    'ownerUid': uid,
    'ownerName': s.ownerName,
    'ownerPhone': s.ownerPhone,
    'description': s.description,
    'status': ShipmentStatus.registered.name,
    'weightGrams': null,
    'price': null,
    'createdAt': Timestamp.fromDate(s.createdAt),
    'history': {ShipmentStatus.registered.name: Timestamp.fromDate(s.createdAt)},
  };

  CloudShipment _fromFirestore(String trackCode, Map<String, dynamic> map) => CloudShipment(
    trackCode: trackCode,
    ownerName: map['ownerName'] as String,
    ownerPhone: map['ownerPhone'] as String,
    description: map['description'] as String,
    status: ShipmentStatus.values.byName(map['status'] as String),
    weightGrams: (map['weightGrams'] as num?)?.toInt(),
    price: (map['price'] as num?)?.toInt(),
    createdAt: (map['createdAt'] as Timestamp).toDate(),
    history: [
      for (final status in ShipmentStatus.values)
        if ((map['history'] as Map)[status.name] case final Timestamp at)
          StatusEntry(status: status, changedAt: at.toDate()),
    ],
  );
}
