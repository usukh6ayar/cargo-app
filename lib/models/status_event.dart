import '../core/shipment_status.dart';

// status_history husnegtiin neg mor
class StatusEvent {
  final int? id;
  final int shipmentId;
  final ShipmentStatus status;
  final DateTime changedAt;

  const StatusEvent({
    this.id,
    required this.shipmentId,
    required this.status,
    required this.changedAt,
  });

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'shipment_id': shipmentId,
    'status': status.index,
    'changed_at': changedAt.toIso8601String(),
  };

  factory StatusEvent.fromMap(Map<String, Object?> map) => StatusEvent(
    id: map['id'] as int,
    shipmentId: map['shipment_id'] as int,
    status: ShipmentStatus.fromIndex(map['status'] as int),
    changedAt: DateTime.parse(map['changed_at'] as String),
  );
}
