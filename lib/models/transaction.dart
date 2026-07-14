/// Loại giao dịch: thu nhập hoặc chi tiêu
enum TxType { income, expense }

/// Model một giao dịch thu/chi
class TxModel {
  int? id;
  String title;
  double amount;
  String category;
  TxType type;
  DateTime date;

  TxModel({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.type,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'amount': amount,
        'category': category,
        'type': type == TxType.income ? 'income' : 'expense',
        'date': date.millisecondsSinceEpoch,
      };

  factory TxModel.fromMap(Map<String, dynamic> m) => TxModel(
        id: m['id'] as int?,
        title: m['title'] as String,
        amount: (m['amount'] as num).toDouble(),
        category: m['category'] as String,
        type: m['type'] == 'income' ? TxType.income : TxType.expense,
        date: DateTime.fromMillisecondsSinceEpoch(m['date'] as int),
      );
}

/// Danh mục mẫu cho chi tiêu và thu nhập
class Categories {
  static const expense = [
    'Ăn uống',
    'Di chuyển',
    'Mua sắm',
    'Hóa đơn',
    'Giải trí',
    'Sức khỏe',
    'Khác',
  ];
  static const income = [
    'Lương',
    'Thưởng',
    'Đầu tư',
    'Khác',
  ];
}
