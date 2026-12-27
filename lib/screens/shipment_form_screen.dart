import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/app_exception.dart';
import '../core/validators.dart';
import '../data/shipment_repository.dart';
import '../models/shipment.dart';
import '../providers/user_shipments_provider.dart';
import '../theme.dart';
import '../widgets/async_list.dart';
import '../widgets/page_scaffold.dart';

// shipmentId null = nemeh, ugui bol zasah
class ShipmentFormScreen extends StatefulWidget {
  const ShipmentFormScreen({super.key, this.shipmentId});
  final int? shipmentId;

  @override
  State<ShipmentFormScreen> createState() => _ShipmentFormScreenState();
}

class _ShipmentFormScreenState extends State<ShipmentFormScreen> {
  static const _scanner = MethodChannel('cargo/barcode_scanner');
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _track;
  late final TextEditingController _desc;
  Shipment? _initial;
  String? _trackError; // DB-ees irsen davhardliin aldaa
  bool _busy = false;

  bool get _valid =>
      validateTrackCode(_track.text) == null &&
      validateDescription(_desc.text) == null &&
      _trackError == null;

  bool get _isEdit => widget.shipmentId != null;

  Future<void> _scan() async {
    try {
      final code = await _scanner.invokeMethod<String>('scan');
      if (!mounted || code == null || code.isEmpty) return;
      final normalized = normalizeTrackCode(code);
      _track.value = TextEditingValue(
        text: normalized,
        selection: TextSelection.collapsed(offset: normalized.length),
      );
      setState(() => _trackError = null);
      _formKey.currentState?.validate();
    } on Exception catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Камер нээж чадсангүй. Кодоо гараар оруулна уу.'),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _initial = context.read<UserShipmentsProvider>().byId(widget.shipmentId!);
    }
    _track = TextEditingController(text: _initial?.trackCode);
    _desc = TextEditingController(text: _initial?.description);
  }

  @override
  void dispose() {
    _track.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final p = context.read<UserShipmentsProvider>();
    try {
      if (_isEdit) {
        await p.edit(_initial!.id!, _track.text, _desc.text);
      } else {
        await p.add(_track.text, _desc.text);
      }
      if (mounted) context.go('/user');
    } on AppException catch (e) {
      if (!mounted) return;
      if (e.message == ShipmentRepository.duplicateTrack) {
        setState(() => _trackError = e.message);
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _isEdit ? 'Ачаа засах' : 'Ачаа нэмэх';
    if (_isEdit && _initial == null) {
      return PageScaffold(
        title: title,
        body: const StateView(icon: Icons.search_off, title: 'Ачаа олдсонгүй'),
      );
    }
    return PageScaffold(
      title: title,
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
          children: [
            TextFormField(
              key: const Key('track_field'),
              controller: _track,
              maxLength: 20,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [UpperCaseTextFormatter()],
              decoration: InputDecoration(
                hintText: 'Трак код',
                helperText: '8–20 тэмдэгт, зөвхөн латин үсэг, тоо',
                counterText: '',
                prefixIcon: const Icon(Icons.inventory_2_outlined),
                suffixIcon: IconButton(
                  tooltip: 'QR эсвэл баркод уншуулах',
                  onPressed: _scan,
                  icon: const Icon(Icons.qr_code_scanner),
                ),
              ),
              forceErrorText: _trackError,
              // kodoo oorchilmogts davhardliin aldaa arilna
              onChanged: (_) {
                setState(() {
                  _trackError = null;
                });
              },
              validator: validateTrackCode,
            ),
            const SizedBox(height: 15),
            TextFormField(
              key: const Key('desc_field'),
              controller: _desc,
              minLines: 3,
              maxLines: 5,
              maxLength: 200,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Барааны тайлбар',
                helperText: 'Хоосон байж болохгүй',
                prefixIcon: Padding(
                  padding: EdgeInsets.only(bottom: 46),
                  child: Icon(Icons.description_outlined),
                ),
              ),
              validator: validateDescription,
            ),
            const SizedBox(height: 14),
            const Text(
              'Жин, төлбөрийг агуулахад хүлээн авсны дараа тооцно.',
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        ),
      ),
      bottom: FilledButton(
        key: const Key('save_shipment'),
        onPressed: _busy || !_valid ? null : _save,
        child: _busy
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Хадгалах'),
      ),
    );
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}
