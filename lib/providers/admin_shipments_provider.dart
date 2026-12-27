import 'package:flutter/foundation.dart';

import '../core/shipment_status.dart';
import '../data/shipment_repository.dart';
import '../models/shipment.dart';

class AdminShipmentsProvider extends ChangeNotifier {
  AdminShipmentsProvider(this._repo);
  final ShipmentRepository _repo;

  List<Shipment>? _items;
  Map<ShipmentStatus, int> _counts = const {};
  String? _error;
  String _query = '';
  ShipmentStatus? _filter; // null = Бүгд
  int _requestId = 0;
  bool _disposed = false;

  List<Shipment>? get items => _items;
  String? get error => _error;
  String get query => _query;
  ShipmentStatus? get filter => _filter;

  int countOf(ShipmentStatus s) => _counts[s] ?? 0;
  int get totalCount => _counts.values.fold(0, (a, b) => a + b);

  // ehleed SQLite-iig haruulna, daraa n oor tohooromjiin oorchloltiig tatna
  Future<void> refresh() async {
    await load();
    if (await _repo.sync() && !_disposed) await load();
  }

  Future<void> load() async {
    // hurdan bichihed omnoh hailtiin hariu suuld irj magadgui -> zovhon suuliinhiig avna
    final id = ++_requestId;
    _error = null;
    _notify();
    try {
      final items = await _repo.listAll(query: _query, status: _filter);
      final counts = await _repo.countByStatus(query: _query);
      if (id != _requestId) return;
      _items = items;
      _counts = counts;
    } catch (e) {
      if (id == _requestId) _error = 'Алдаа гарлаа';
    }
    _notify();
  }

  void setQuery(String q) {
    _query = q;
    load();
  }

  void setFilter(ShipmentStatus? s) {
    _filter = s;
    load();
  }

  void clearFilters() {
    _query = '';
    _filter = null;
    load();
  }

  // AppException-iig delgets barij SnackBar-aar haruulna
  Future<void> weigh(int id, double weightKg) async {
    await _repo.weigh(id, weightKg);
    await load();
  }

  Future<void> advance(int id) async {
    await _repo.advance(id);
    await load();
  }

  Future<void> markPaid(int id) async {
    await _repo.markPaid(id);
    await load();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
