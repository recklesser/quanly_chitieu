import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/recurring.dart';
import '../models/transaction.dart';
import '../services/firebase_sync.dart';

/// Số liệu thu-chi của một tháng (dùng cho biểu đồ xu hướng)
class MonthlyStat {
  final DateTime month;
  final double income;
  final double expense;
  MonthlyStat({required this.month, required this.income, required this.expense});
}

/// Quản lý trạng thái danh sách giao dịch bằng Provider (ChangeNotifier)
class TxProvider with ChangeNotifier {
  final _db = DBHelper.instance;
  final _sync = FirebaseSync();
  List<TxModel> _all = [];

  // Tháng đang được chọn để lọc (mặc định tháng hiện tại)
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime get selectedMonth => _selectedMonth;

  // Bộ lọc tìm kiếm và loại giao dịch
  String _search = '';
  TxType? _filterType; // null = tất cả
  String get search => _search;
  TxType? get filterType => _filterType;

  // Toàn bộ giao dịch (mọi tháng)
  List<TxModel> get all => List.unmodifiable(_all);

  // Giao dịch trong tháng đang chọn, đã áp dụng tìm kiếm + lọc loại
  List<TxModel> get items => _all.where((t) {
        final sameMonth = t.date.year == _selectedMonth.year &&
            t.date.month == _selectedMonth.month;
        final matchType = _filterType == null || t.type == _filterType;
        final matchSearch = _search.isEmpty ||
            t.title.toLowerCase().contains(_search.toLowerCase()) ||
            t.category.toLowerCase().contains(_search.toLowerCase());
        return sameMonth && matchType && matchSearch;
      }).toList();

  void setSearch(String q) {
    _search = q;
    notifyListeners();
  }

  void setFilterType(TxType? type) {
    _filterType = type;
    notifyListeners();
  }

  // Tổng thu & chi của 6 tháng gần nhất (cho biểu đồ xu hướng)
  List<MonthlyStat> monthlyTrend({int months = 6}) {
    final now = DateTime.now();
    final result = <MonthlyStat>[];
    for (int i = months - 1; i >= 0; i--) {
      final m = DateTime(now.year, now.month - i);
      final inMonth = _all.where(
          (t) => t.date.year == m.year && t.date.month == m.month);
      final income = inMonth
          .where((t) => t.type == TxType.income)
          .fold(0.0, (s, t) => s + t.amount);
      final expense = inMonth
          .where((t) => t.type == TxType.expense)
          .fold(0.0, (s, t) => s + t.amount);
      result.add(MonthlyStat(month: m, income: income, expense: expense));
    }
    return result;
  }

  // Danh sách các tháng có dữ liệu (để hiển thị bộ chọn)
  List<DateTime> get availableMonths {
    final set = <String, DateTime>{};
    for (final t in _all) {
      final m = DateTime(t.date.year, t.date.month);
      set['${m.year}-${m.month}'] = m;
    }
    final cur = DateTime(DateTime.now().year, DateTime.now().month);
    set['${cur.year}-${cur.month}'] = cur;
    final list = set.values.toList()..sort((a, b) => b.compareTo(a));
    return list;
  }

  double get totalIncome => items
      .where((t) => t.type == TxType.income)
      .fold(0.0, (s, t) => s + t.amount);

  double get totalExpense => items
      .where((t) => t.type == TxType.expense)
      .fold(0.0, (s, t) => s + t.amount);

  double get balance => totalIncome - totalExpense;

  Map<String, double> get expenseByCategory {
    final map = <String, double>{};
    for (final t in items.where((t) => t.type == TxType.expense)) {
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    return map;
  }

  void setMonth(DateTime m) {
    _selectedMonth = DateTime(m.year, m.month);
    notifyListeners();
  }

  // ---------- Giao dịch định kỳ ----------
  List<Recurring> _recurring = [];
  List<Recurring> get recurring => List.unmodifiable(_recurring);

  Future<void> load() async {
    await _generateDueRecurring(); // tạo giao dịch định kỳ đến hạn trước
    _all = await _db.getAll();
    _recurring = await _db.getRecurring();
    notifyListeners();
  }

  // Với mỗi khoản định kỳ, tạo giao dịch cho các tháng chưa tạo (đến tháng hiện tại)
  Future<void> _generateDueRecurring() async {
    final list = await _db.getRecurring();
    final nowYm = Recurring.ymOf(DateTime.now());
    for (final r in list) {
      final from = r.lastGenYm < 0 ? r.startYm : r.lastGenYm + 1;
      if (from > nowYm) continue;
      for (int ym = from; ym <= nowYm; ym++) {
        final m = Recurring.dateOfYm(ym);
        final lastDay = DateTime(m.year, m.month + 1, 0).day;
        final day = r.dayOfMonth > lastDay ? lastDay : r.dayOfMonth;
        await _db.insert(TxModel(
          title: r.title,
          amount: r.amount,
          category: r.category,
          type: r.type,
          date: DateTime(m.year, m.month, day),
        ));
      }
      r.lastGenYm = nowYm;
      await _db.updateRecurring(r);
    }
  }

  Future<void> addRecurring(Recurring r) async {
    await _db.insertRecurring(r);
    await load(); // sẽ tự sinh giao dịch cho các tháng đến hạn
  }

  Future<void> removeRecurring(int id) async {
    await _db.deleteRecurring(id);
    await load();
  }

  Future<void> add(TxModel tx) async {
    await _db.insert(tx);
    await load();
  }

  Future<void> edit(TxModel tx) async {
    await _db.update(tx);
    await load();
  }

  Future<void> remove(int id) async {
    await _db.delete(id);
    await load();
  }

  // ---------- Đồng bộ Firebase ----------
  Future<void> uploadToCloud(String account) async {
    await _sync.upload(account, _all);
  }

  Future<void> downloadFromCloud(String account) async {
    final items = await _sync.download(account);
    await _db.replaceAll(items);
    await load();
  }
}
