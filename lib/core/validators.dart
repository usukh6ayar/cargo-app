import 'constants.dart';

// buh validator: null = zov, ugui bol aldaanii message (TextFormField-d shuud ashiglana)

String? validateName(String? value) {
  if (value == null || value.trim().isEmpty) return 'Нэрээ оруулна уу';
  return null;
}

final _phoneRe = RegExp(r'^[6-9]\d{7}$');

String? validatePhone(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Утсаа оруулна уу';
  if (!_phoneRe.hasMatch(v)) return '8 оронтой, 6–9-өөр эхэлнэ';
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.length < 6) {
    return 'Нууц үг 6-аас доошгүй тэмдэгт байна';
  }
  return null;
}

final _trackRe = RegExp(r'^[A-Za-z0-9]+$');

String normalizeTrackCode(String value) => value.trim().toUpperCase();

String? validateTrackCode(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Трак кодоо оруулна уу';
  if (!_trackRe.hasMatch(v)) return 'Зөвхөн латин үсэг, тоо';
  if (v.length < 8 || v.length > 20) return '8–20 тэмдэгт байна';
  return null;
}

String? validateDescription(String? value) {
  if (value == null || value.trim().isEmpty) return 'Хоосон байж болохгүй';
  return null;
}

// "2,4" gej bichsen ch unshina
double? parseWeight(String? value) =>
    double.tryParse((value ?? '').trim().replaceAll(',', '.'));

String? validateWeight(String? value) {
  final w = parseWeight(value);
  if (w == null) return 'Жингээ тоогоор оруулна уу';
  if (w <= 0 || w > maxWeightKg) return '0 < жин ≤ 1000';
  return null;
}
