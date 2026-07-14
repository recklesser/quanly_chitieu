import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recurring.dart';
import '../models/transaction.dart';
import '../providers/tx_provider.dart';
import '../utils/category_style.dart';
import '../utils/format.dart';

class RecurringScreen extends StatelessWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Giao dịch định kỳ')),
      body: Consumer<TxProvider>(
        builder: (context, prov, _) {
          final list = prov.recurring;
          if (list.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.event_repeat,
                      size: 72, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text('Chưa có khoản định kỳ nào',
                      style:
                          TextStyle(color: Colors.grey.shade600, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text('Vd: tiền nhà, lương, Netflix... tự tạo mỗi tháng',
                      style: TextStyle(
                          color: Colors.grey.shade500, fontSize: 12)),
                ],
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.only(top: 8, bottom: 90),
            children: list.map((r) {
              final isIncome = r.type == TxType.income;
              return Card(
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: CategoryStyle.badge(r.category),
                  title: Text(r.title,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${r.category} · ngày ${r.dayOfMonth} hằng tháng'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${isIncome ? '+' : '-'}${formatMoney(r.amount)}',
                        style: TextStyle(
                          color:
                              isIncome ? const Color(0xFF00A86B) : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => prov.removeRecurring(r.id!),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Thêm định kỳ'),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    showDialog(context: context, builder: (_) => const _AddRecurringDialog());
  }
}

class _AddRecurringDialog extends StatefulWidget {
  const _AddRecurringDialog();

  @override
  State<_AddRecurringDialog> createState() => _AddRecurringDialogState();
}

class _AddRecurringDialogState extends State<_AddRecurringDialog> {
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  TxType _type = TxType.expense;
  late String _category;
  int _day = 1;

  List<String> get _cats =>
      _type == TxType.income ? Categories.income : Categories.expense;

  @override
  void initState() {
    super.initState();
    _category = _cats.first;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleCtrl.text.trim();
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    if (title.isEmpty || amount <= 0) return;
    context.read<TxProvider>().addRecurring(Recurring(
          title: title,
          amount: amount,
          category: _category,
          type: _type,
          dayOfMonth: _day,
          startYm: Recurring.ymOf(DateTime.now()),
        ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Thêm khoản định kỳ'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SegmentedButton<TxType>(
              segments: const [
                ButtonSegment(value: TxType.expense, label: Text('Chi')),
                ButtonSegment(value: TxType.income, label: Text('Thu')),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() {
                _type = s.first;
                _category = _cats.first;
              }),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                  labelText: 'Tên (vd: Tiền nhà)',
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Số tiền',
                  suffixText: '₫',
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                  labelText: 'Danh mục', border: OutlineInputBorder()),
              items: _cats
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _day,
              decoration: const InputDecoration(
                  labelText: 'Ngày trong tháng',
                  border: OutlineInputBorder()),
              items: List.generate(31, (i) => i + 1)
                  .map((d) =>
                      DropdownMenuItem(value: d, child: Text('Ngày $d')))
                  .toList(),
              onChanged: (v) => setState(() => _day = v!),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy')),
        ElevatedButton(onPressed: _save, child: const Text('Thêm')),
      ],
    );
  }
}
