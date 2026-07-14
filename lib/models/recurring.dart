import 'transaction.dart';

/// Khoản thu/chi cố định lặp lại hằng tháng
class Recurring {
  int? id;
  String title;
  double amount;
  String category;
  TxType type;
  int dayOfMonth; // ngày trong tháng sẽ tạo giao dịch (1-31)
  int startYm; // tháng bắt đầu, mã hóa year*12 + (month-1)
  int lastGenYm; // tháng gần nhất đã tạo (-1 = chưa tạo lần nào)

  Recurring({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.type,
    required this.dayOfMonth,
    required this.startYm,
    this.lastGenYm = -1,
  });

  // Mã hóa / giải mã tháng
  static int ymOf(DateTime d) => d.year * 12 + (d.month - 1);
  static DateTime dateOfYm(int ym) => DateTime(ym ~/ 12, ym % 12 + 1);

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'amount': amount,
        'category': category,
        'type': type == TxType.income ? 'income' : 'expense',
        'dayOfMonth': dayOfMonth,
        'startYm': startYm,
        'lastGenYm': lastGenYm,
      };

  factory Recurring.fromMap(Map<String, dynamic> m) => Recurring(
        id: m['id'] as int?,
        title: m['title'] as String,
        amount: (m['amount'] as num).toDouble(),
        category: m['category'] as String,
        type: m['type'] == 'income' ? TxType.income : TxType.expense,
        dayOfMonth: m['dayOfMonth'] as int,
        startYm: m['startYm'] as int,
        lastGenYm: m['lastGenYm'] as int,
      );
}
