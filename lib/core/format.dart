// 2.4 -> "2.4 кг", 11.0 -> "11 кг"
String formatKg(double kg) {
  final text = kg == kg.roundToDouble() ? kg.toInt().toString() : '$kg';
  return '$text кг';
}

String _two(int n) => n.toString().padLeft(2, '0');

// "12-р сарын 14, 10:20"
String formatDateMn(DateTime d) =>
    '${d.month}-р сарын ${d.day}, ${_two(d.hour)}:${_two(d.minute)}';
