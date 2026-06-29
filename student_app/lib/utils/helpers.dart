import 'package:intl/intl.dart';

String formatCurrency(num amount) {
  final formatter = NumberFormat.currency(locale: 'en_ET', symbol: 'ETB', decimalDigits: 2);
  return formatter.format(amount);
}

String formatDate(String isoDate) {
  try {
    final date = DateTime.parse(isoDate);
    return DateFormat('MMM dd, yyyy').format(date);
  } catch (_) {
    return isoDate;
  }
}

String formatTime(String time24) {
  try {
    final parts = time24.split(':');
    if (parts.length >= 2) {
      final hour = int.parse(parts[0]);
      final minute = parts[1];
      final period = hour >= 12 ? 'PM' : 'AM';
      final hour12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
      return '$hour12:$minute $period';
    }
  } catch (_) {}
  return time24;
}

String dayOfWeekName(int day) {
  const days = ['', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  if (day >= 1 && day <= 7) return days[day];
  return '';
}

String capitalize(String s) {
  if (s.isEmpty) return s;
  return s[0].toUpperCase() + s.substring(1);
}
