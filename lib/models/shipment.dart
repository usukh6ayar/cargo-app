import '../core/shipment_status.dart';

class Shipment {
  final int? id;
  final int ownerId;
  final String trackCode;
  final String description;
  final double? weightKg;
  final int? price;
  final bool isPaid;
  final ShipmentStatus status;
  final DateTime createdAt;
  final bool synced; // Firestore-d ochson eseh

  // admin jagsaaltad JOIN-oor irne
  final String? ownerName;
  final String? ownerPhone;

  const Shipment({
    this.id,
    required this.ownerId,
    required this.trackCode,
    required this.description,
    this.weightKg,
    this.price,
    this.isPaid = false,
    this.status = ShipmentStatus.registered,
    required this.createdAt,
    this.synced = false,
    this.ownerName,
    this.ownerPhone,
  });

  // Firestore durem neg udaad neg shat zovshoordog tul ilgeehed ashiglana
  Shipment atStep(ShipmentStatus step, {bool weighed = true}) => Shipment(
    id: id,
    ownerId: ownerId,
    trackCode: trackCode,
    description: description,
    weightKg: weighed ? weightKg : null,
    price: weighed ? price : null,
    isPaid: weighed && isPaid,
    status: step,
    createdAt: createdAt,
  );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'owner_id': ownerId,
    'track_code': trackCode,
    'description': description,
    'weight_kg': weightKg,
    'price': price,
    'is_paid': isPaid ? 1 : 0,
    'status': status.index,
    'created_at': createdAt.toIso8601String(),
  };

  factory Shipment.fromMap(Map<String, Object?> map) => Shipment(
    id: map['id'] as int,
    ownerId: map['owner_id'] as int,
    trackCode: map['track_code'] as String,
    description: map['description'] as String,
    weightKg: (map['weight_kg'] as num?)?.toDouble(),
    price: map['price'] as int?,
    isPaid: (map['is_paid'] as int? ?? 0) == 1,
    status: ShipmentStatus.fromIndex(map['status'] as int),
    createdAt: DateTime.parse(map['created_at'] as String),
    synced: map['synced'] == 1,
    ownerName: map['owner_name'] as String?,
    ownerPhone: map['owner_phone'] as String?,
  );
}
