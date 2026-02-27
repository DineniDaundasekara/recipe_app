class Helpers {
  static String formatDuration(int minutes) {
    if (minutes < 60) return '${minutes}m';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }

  static String adjustQuantity(String quantity, double multiplier) {
    final num? q = num.tryParse(quantity);
    if (q == null) return quantity;
    final adjusted = q * multiplier;
    if (adjusted == adjusted.roundToDouble()) return adjusted.toInt().toString();
    return adjusted.toStringAsFixed(1);
  }

  static bool isValidEmail(String email) =>
      RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);
}