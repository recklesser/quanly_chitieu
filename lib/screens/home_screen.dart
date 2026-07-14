import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/transaction.dart';
import '../providers/settings_provider.dart';
import '../providers/tx_provider.dart';
import '../utils/category_style.dart';
import '../utils/format.dart';
import 'add_screen.dart';
import 'export_sheet.dart';
import 'stats_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<TxProvider>(
          builder: (context, prov, _) {
            return ListView(
              padding: const EdgeInsets.only(bottom: 90),
              children: [
                const _Header(),
                _BalanceCard(prov: prov),
                const SizedBox(height: 8),
                const _QuickActions(),
                const _BudgetBar(),
                const _SearchFilterBar(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Hoạt động gần đây',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      const _MonthSelector(),
                    ],
                  ),
                ),
                if (prov.items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: _EmptyState(),
                  )
                else
                  ...prov.items.map((tx) => _TxTile(tx: tx, prov: prov)),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Thêm'),
      ),
    );
  }
}

/// Lời chào + avatar + chuông
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email ?? 'Bạn';
    final name = email.split('@').first;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: scheme.primary,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Xin chào,',
                    style:
                        TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                Text(name,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.notifications_none, color: scheme.primary),
          ),
        ],
      ),
    );
  }
}

/// Thẻ số dư kiểu thẻ tín dụng
class _BalanceCard extends StatelessWidget {
  final TxProvider prov;
  const _BalanceCard({required this.prov});

  @override
  Widget build(BuildContext context) {
    final hidden = context.watch<SettingsProvider>().hideBalance;
    return Container(
      height: 200,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3D6FE5), Color(0xFF7C95F0)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3D6FE5).withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Số dư tháng này',
                  style: TextStyle(color: Colors.white70, fontSize: 13)),
              // Nút ẩn/hiện số tiền
              InkWell(
                onTap: () =>
                    context.read<SettingsProvider>().toggleHideBalance(),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    hidden ? Icons.visibility_off : Icons.visibility,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              hidden ? '•••••••• ₫' : formatMoney(prov.balance),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold),
            ),
          ),
          const Spacer(),
          Row(
            children: [
              _mini('Thu', prov.totalIncome, Icons.arrow_downward, hidden),
              const SizedBox(width: 20),
              _mini('Chi', prov.totalExpense, Icons.arrow_upward, hidden),
            ],
          ),
          const SizedBox(height: 6),
          const Text('•••• •••• •••• 2026',
              style: TextStyle(
                  color: Colors.white70, letterSpacing: 2, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _mini(String label, double v, IconData icon, bool hidden) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 14, color: Colors.white),
        ),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(color: Colors.white70, fontSize: 11)),
            Text(hidden ? '••••••' : formatMoney(v),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }
}

/// Hàng nút hành động nhanh
class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _action(context, Icons.arrow_downward, 'Thu', const Color(0xFF00A86B),
              () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          const AddScreen(initialType: TxType.income)))),
          _action(context, Icons.arrow_upward, 'Chi', const Color(0xFFEF5350),
              () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          const AddScreen(initialType: TxType.expense)))),
          _action(context, Icons.bar_chart, 'Thống kê',
              const Color(0xFF3D6FE5), () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const StatsScreen()))),
          _action(context, Icons.file_download, 'Xuất', const Color(0xFFAB47BC),
              () => _export(context)),
        ],
      ),
    );
  }

  Widget _action(BuildContext context, IconData icon, String label,
      Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color, Color.lerp(color, Colors.white, 0.25)!],
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(height: 6),
          Text(label,
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Future<void> _export(BuildContext context) async {
    final tx = context.read<TxProvider>();
    if (tx.all.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chưa có dữ liệu để xuất')));
      return;
    }
    await showExportSheet(context, tx.all);
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(Icons.receipt_long_outlined,
            size: 72, color: Colors.grey.shade400),
        const SizedBox(height: 12),
        Text('Chưa có giao dịch trong tháng này',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 15)),
        const SizedBox(height: 4),
        Text('Nhấn nút “Thêm” để bắt đầu',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
      ],
    );
  }
}

/// Một dòng giao dịch (card có icon danh mục)
class _TxTile extends StatelessWidget {
  final TxModel tx;
  final TxProvider prov;
  const _TxTile({required this.tx, required this.prov});

  @override
  Widget build(BuildContext context) {
    final isIncome = tx.type == TxType.income;
    return Dismissible(
      key: ValueKey(tx.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        padding: const EdgeInsets.only(right: 24),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => prov.remove(tx.id!),
      child: Card(
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: CategoryStyle.badge(tx.category),
          title: Text(tx.title,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('${tx.category} · ${formatDate(tx.date)}',
              style: const TextStyle(fontSize: 12)),
          trailing: Text(
            '${isIncome ? '+' : '-'}${formatMoney(tx.amount)}',
            style: TextStyle(
              color: isIncome ? const Color(0xFF00A86B) : Colors.red,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddScreen(existing: tx)),
          ),
        ),
      ),
    );
  }
}

/// Thanh tìm kiếm + lọc theo loại
class _SearchFilterBar extends StatelessWidget {
  const _SearchFilterBar();

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<TxProvider>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        children: [
          TextField(
            onChanged: prov.setSearch,
            decoration: InputDecoration(
              hintText: 'Tìm theo tên hoặc danh mục...',
              prefixIcon: const Icon(Icons.search),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _chip(prov, 'Tất cả', null),
              const SizedBox(width: 8),
              _chip(prov, 'Thu nhập', TxType.income),
              const SizedBox(width: 8),
              _chip(prov, 'Chi tiêu', TxType.expense),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(TxProvider prov, String label, TxType? type) {
    return ChoiceChip(
      label: Text(label),
      selected: prov.filterType == type,
      onSelected: (_) => prov.setFilterType(type),
    );
  }
}

/// Bộ chọn tháng
class _MonthSelector extends StatelessWidget {
  const _MonthSelector();

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<TxProvider>();
    return PopupMenuButton<DateTime>(
      onSelected: prov.setMonth,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (_) => prov.availableMonths
          .map((m) => PopupMenuItem(
              value: m, child: Text('Tháng ${m.month}/${m.year}')))
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_month, size: 16),
            const SizedBox(width: 4),
            Text('Th ${prov.selectedMonth.month}/${prov.selectedMonth.year}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const Icon(Icons.arrow_drop_down, size: 18),
          ],
        ),
      ),
    );
  }
}

/// Thanh tiến độ ngân sách + cảnh báo khi vượt
class _BudgetBar extends StatelessWidget {
  const _BudgetBar();

  @override
  Widget build(BuildContext context) {
    final budget = context.watch<SettingsProvider>().monthlyBudget;
    final spent = context.watch<TxProvider>().totalExpense;
    if (budget <= 0) return const SizedBox.shrink();

    final ratio = (spent / budget).clamp(0.0, 1.0);
    final over = spent > budget;
    final color = over
        ? Colors.red
        : (ratio > 0.8 ? Colors.orange : const Color(0xFF00A86B));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.account_balance_wallet, size: 18, color: color),
                    const SizedBox(width: 6),
                    const Text('Ngân sách tháng',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
                Text('${formatMoney(spent)} / ${formatMoney(budget)}',
                    style: TextStyle(color: color, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 12,
                color: color,
                backgroundColor: Colors.grey.withValues(alpha: 0.2),
              ),
            ),
            if (over)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('⚠️ Đã vượt ngân sách tháng!',
                    style: TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ),
          ],
        ),
      ),
    );
  }
}
