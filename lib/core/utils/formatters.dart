/// Formats an amount in VND with dot separators, e.g. 199000 -> "199.000₫".
String formatVnd(num amount) {
  final digits = amount.toInt().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }
  return '$buffer₫';
}

/// Compact sold count, e.g. 768 -> "768", 1358 -> "1,4k", 2110 -> "2,1k".
String formatSold(int sold) {
  if (sold < 1000) return '$sold';
  final k = sold / 1000;
  return '${k.toStringAsFixed(1).replaceAll('.', ',')}k';
}

/// Formats a date-time as "dd/MM/yyyy HH:mm" in local time.
String formatDateTime(DateTime dateTime) {
  final local = dateTime.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(local.day)}/${two(local.month)}/${local.year} '
      '${two(local.hour)}:${two(local.minute)}';
}
