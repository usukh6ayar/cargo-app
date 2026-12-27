import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/pricing.dart';
import '../core/validators.dart';
import '../theme.dart';
import 'auth_scaffold.dart';

// Хадгалах darval jinge butsaana, Болих bol null
Future<double?> showWeighDialog(BuildContext context, {double? initial}) {
  return showGlassDialog<double>(
    context,
    (_) => _WeighDialog(initial: initial),
  );
}

class _WeighDialog extends StatefulWidget {
  const _WeighDialog({this.initial});
  final double? initial;

  @override
  State<_WeighDialog> createState() => _WeighDialogState();
}

class _WeighDialogState extends State<_WeighDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _weight = TextEditingController(
    text: widget.initial?.toString() ?? '',
  );

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  // bichih yavtsad une shuud haragdana (zov jin bish bol "—")
  String get _pricePreview {
    final w = parseWeight(_weight.text);
    if (validateWeight(_weight.text) != null || w == null) return '—';
    return formatMnt(calcPrice(w));
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, parseWeight(_weight.text));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Жин оруулах',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              const FieldLabel('Жин (кг)'),
              TextFormField(
                key: const Key('weight_field'),
                controller: _weight,
                autofocus: true,
                // zovhon tsifr, tseg, taslal ("2,4" ch bolno)
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(helperText: '0 < жин ≤ 1000'),
                validator: validateWeight,
                onChanged: (_) => setState(() {}),
                onFieldSubmitted: (_) => _save(),
              ),
              const Divider(height: 28),
              Row(
                children: [
                  const Text('Үнэ', style: TextStyle(color: AppColors.muted)),
                  const Spacer(),
                  Text(
                    _pricePreview,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFD5DEEC)),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Болих'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      key: const Key('weight_save'),
                      onPressed: _save,
                      child: const Text('Хадгалах'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
