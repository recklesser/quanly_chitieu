import 'package:intl/intl.dart';

/// Định dạng tiền tệ VND, ví dụ: 1.500.000 ₫
final _currency = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
String formatMoney(double v) => _currency.format(v);

/// Định dạng ngày, ví dụ: 13/07/2026
final _date = DateFormat('dd/MM/yyyy');
String formatDate(DateTime d) => _date.format(d);
