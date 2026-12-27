import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/app_exception.dart';
import '../core/format.dart';
import '../core/pricing.dart';
import '../core/shipment_status.dart';
import '../data/shipment_repository.dart';
import '../models/shipment.dart';
import '../models/status_event.dart';
import '../providers/admin_shipments_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/user_shipments_provider.dart';
import '../theme.dart';
import '../widgets/async_list.dart';
import '../widgets/page_scaffold.dart';
import '../widgets/status_chip.dart';
import '../widgets/status_timeline.dart';
import '../widgets/weigh_dialog.dart';

class ShipmentDetailScreen extends StatefulWidget {
  const ShipmentDetailScreen({super.key, required this.shipmentId});
  final int shipmentId;

  @override
  State<ShipmentDetailScreen> createState() => _ShipmentDetailScreenState();
}

class _ShipmentDetailScreenState extends State<ShipmentDetailScreen> {
  Shipment? _shipment;
  List<StatusEvent> _history = const [];
  bool _loaded = false;
  String? _error;
  // build dotor context.read duudahgui gej initState-d neg udaa avna
  late final bool _isAdmin;

  @override
  void initState() {
    super.initState();
    _isAdmin = context.read<AuthProvider>().user?.isAdmin ?? false;
    _load();
  }

  // initState-ees duudagdah tul await-aas omno setState hiihgui
  Future<void> _load() async {
    final repo = context.read<ShipmentRepository>();
    // admin buh achaag harna, user zovhon ooriihiig
    final ownerId = _isAdmin ? null : context.read<AuthProvider>().user?.id;
    try {
      final s = await repo.findById(widget.shipmentId, ownerId: ownerId);
      final h = s == null ? <StatusEvent>[] : await repo.history(s.id!);
      if (!mounted) return;
      setState(() {
        _shipment = s;
        _history = h;
        _error = null;
        _loaded = true;
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Алдаа гарлаа');
    }
  }

  Future<void> _edit() async {
    await context.push('/user/shipment/${widget.shipmentId}/edit');
    if (mounted) _load();
  }

  Future<void> _delete() async {
    if (!await confirmDelete(context) || !mounted) return;
    await _run(() async {
      await context.read<UserShipmentsProvider>().remove(widget.shipmentId);
      if (mounted) context.pop();
    });
  }

  Future<void> _weigh() async {
    final w = await showWeighDialog(context, initial: _shipment?.weightKg);
    if (w == null || !mounted) return;
    final admin = context.read<AdminShipmentsProvider>();
    await _run(() => admin.weigh(widget.shipmentId, w));
    if (mounted) _load();
  }

  Future<void> _advance() async {
    final admin = context.read<AdminShipmentsProvider>();
    await _run(() => admin.advance(widget.shipmentId));
    if (mounted) _load();
  }

  Future<void> _markPaid() async {
    await _run(
      () => context.read<AdminShipmentsProvider>().markPaid(widget.shipmentId),
    );
    if (mounted) _load();
  }

  // duremd zorison bol AppException -> SnackBar
  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on AppException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Widget _body(Shipment? s) {
    if (_error != null) {
      return StateView(
        icon: Icons.wifi_off,
        title: 'Алдаа гарлаа',
        action: OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: const Size(160, 44)),
          onPressed: _load,
          child: const Text('Дахин оролдох'),
        ),
      );
    }
    if (!_loaded) {
      return const StateView(icon: null, title: 'Ачаалж байна...');
    }
    if (s == null) {
      return const StateView(icon: Icons.search_off, title: 'Ачаа олдсонгүй');
    }
    return ListView(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        _InfoCard(s),
        if (_isAdmin) ...[
          const SizedBox(height: 12),
          GlassCard(
            child: Row(
              children: [
                const Icon(Icons.person_outline),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${s.ownerName}, ${s.ownerPhone}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            'Төлөвийн түүх',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
        ),
        GlassCard(
          padding: const EdgeInsets.fromLTRB(20, 23, 20, 5),
          child: StatusTimeline(history: _history, current: s.status),
        ),
        const SizedBox(height: 14),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
          child: Column(
            children: [
              _FactRow(
                Icons.payments_outlined,
                'Төлбөр',
                s.price == null ? '—' : formatMnt(s.price!),
              ),
              const Divider(height: 1, color: Color(0xFFE9E6E7)),
              _FactRow(
                Icons.scale_outlined,
                'Жин',
                s.weightKg == null ? '—' : formatKg(s.weightKg!),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _shipment;
    return PageScaffold(
      title: 'Дэлгэрэнгүй',
      body: _body(s),
      bottom: s == null
          ? null
          : _isAdmin
          ? _adminActions(s)
          : _userActions(s),
    );
  }

  // zovhon "Burtguulsen" uyd zasah, ustgah tovch garna
  Widget? _userActions(Shipment s) {
    if (!canEdit(s.status)) return null;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: _delete,
            child: const Text('Устгах'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton(onPressed: _edit, child: const Text('Засах')),
        ),
      ],
    );
  }

  Widget? _adminActions(Shipment s) {
    final next = s.status.next;
    if (next == null && (s.isPaid || s.price == null)) return null;
    final blocked = advanceError(s.status, s.weightKg);
    final canMarkPaid = s.price != null && !s.isPaid;
    final canEnterWeight = next != null && canWeigh(s.status);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canMarkPaid || canEnterWeight) ...[
          Row(
            children: [
              if (canMarkPaid)
                Expanded(
                  child: Tooltip(
                    message: 'Төлбөр төлөгдсөн гэж тэмдэглэх',
                    child: OutlinedButton.icon(
                      onPressed: _markPaid,
                      icon: const Icon(Icons.check_circle_outline, size: 19),
                      label: Text(next == null ? 'Төлбөр төлөгдсөн' : 'Төлсөн'),
                    ),
                  ),
                ),
              if (canMarkPaid && canEnterWeight) const SizedBox(width: 10),
              if (canEnterWeight)
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('weigh_button'),
                    onPressed: _weigh,
                    icon: const Icon(Icons.scale_outlined, size: 19),
                    label: const Text('Жин оруулах'),
                  ),
                ),
            ],
          ),
          if (next != null) const SizedBox(height: 10),
        ],
        if (next != null) ...[
          FilledButton(
            key: const Key('advance_button'),
            style: FilledButton.styleFrom(
              disabledBackgroundColor: AppColors.danger,
              disabledForegroundColor: Colors.white,
            ),
            onPressed: blocked == null ? _advance : null,
            child: Text(blocked ?? 'Дараагийн төлөв: ${next.label}'),
          ),
        ],
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard(this.s);
  final Shipment s;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(22, 22, 20, 23),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.trackCode,
                  style: AppText.track.copyWith(fontSize: 25),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                width: 65,
                height: 65,
                decoration: BoxDecoration(
                  color: AppColors.tint,
                  borderRadius: BorderRadius.circular(19),
                ),
                child: const Icon(Icons.inventory_2_outlined, size: 34),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            s.description,
            style: const TextStyle(color: AppColors.muted, fontSize: 15),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              StatusChip(s.status),
              const Spacer(),
              if (s.price != null)
                Text(
                  s.isPaid ? 'Төлөгдсөн' : 'Төлөгдөөгүй',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: s.isPaid ? const Color(0xFF348757) : AppColors.muted,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 62,
      child: Row(
        children: [
          Icon(icon, size: 22),
          const SizedBox(width: 15),
          Expanded(
            child: Text(label, style: const TextStyle(color: AppColors.muted)),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
