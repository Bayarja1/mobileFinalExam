import '../models/app_user.dart';
import '../models/shipment.dart';
import '../models/shipment_status.dart';

bool canView(AppUser user, Shipment s) => user.isAdmin || s.ownerId == user.id;

bool canCreate(AppUser user) => !user.isAdmin;

bool canModify(AppUser user, Shipment s) =>
    !user.isAdmin && s.ownerId == user.id && s.status == ShipmentStatus.registered;

bool canWeigh(AppUser user, Shipment s) =>
    user.isAdmin && s.status == ShipmentStatus.arrivedWarehouse;

bool canAdvance(AppUser user, Shipment s) => user.isAdmin && s.advanceError == null;
