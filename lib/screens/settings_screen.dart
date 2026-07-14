import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../providers/tx_provider.dart';
import '../services/auth_service.dart';
import '../utils/format.dart';
import 'export_sheet.dart';
import 'recurring_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt'), centerTitle: true),
      body: Consumer2<SettingsProvider, TxProvider>(
        builder: (context, settings, tx, _) {
          return ListView(
            children: [
              // ----- Giao diện -----
              const _SectionTitle('Giao diện'),
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode),
                title: const Text('Chế độ tối (Dark mode)'),
                value: settings.darkMode,
                onChanged: settings.toggleDark,
              ),
              const Divider(),

              // ----- Ngân sách -----
              const _SectionTitle('Ngân sách tháng'),
              ListTile(
                leading: const Icon(Icons.account_balance_wallet),
                title: const Text('Hạn mức chi tiêu / tháng'),
                subtitle: Text(settings.monthlyBudget > 0
                    ? formatMoney(settings.monthlyBudget)
                    : 'Chưa đặt'),
                trailing: const Icon(Icons.edit),
                onTap: () => _editBudget(context, settings),
              ),
              const Divider(),

              // ----- Giao dịch định kỳ -----
              const _SectionTitle('Tự động'),
              ListTile(
                leading: const Icon(Icons.event_repeat),
                title: const Text('Giao dịch định kỳ'),
                subtitle: Text(tx.recurring.isEmpty
                    ? 'Tự tạo khoản cố định mỗi tháng'
                    : '${tx.recurring.length} khoản đang chạy'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RecurringScreen()),
                ),
              ),
              const Divider(),

              // ----- Tài khoản & đồng bộ Firebase -----
              const _SectionTitle('Tài khoản & đồng bộ'),
              ListTile(
                leading: const Icon(Icons.person),
                title: Text(FirebaseAuth.instance.currentUser?.email ??
                    'Chưa đăng nhập'),
                subtitle: const Text('Đăng nhập bằng Firebase Auth'),
                trailing: TextButton.icon(
                  onPressed: () => AuthService().signOut(),
                  icon: const Icon(Icons.logout, size: 18),
                  label: const Text('Đăng xuất'),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.cloud_upload),
                title: const Text('Tải dữ liệu lên cloud'),
                subtitle: const Text('Sao lưu giao dịch lên tài khoản của bạn'),
                onTap: () => _upload(context, tx),
              ),
              ListTile(
                leading: const Icon(Icons.cloud_download),
                title: const Text('Tải dữ liệu từ cloud về'),
                subtitle: const Text('Ghi đè dữ liệu trên máy này'),
                onTap: () => _download(context, tx),
              ),
              const Divider(),

              // ----- Xuất báo cáo -----
              const _SectionTitle('Báo cáo'),
              ListTile(
                leading: const Icon(Icons.file_download),
                title: const Text('Xuất báo cáo (PDF / CSV)'),
                subtitle: const Text('Toàn bộ giao dịch'),
                onTap: () => _export(context, tx),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _editBudget(BuildContext context, SettingsProvider s) async {
    final ctrl = TextEditingController(
        text: s.monthlyBudget > 0 ? s.monthlyBudget.toStringAsFixed(0) : '');
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đặt ngân sách tháng'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Số tiền', suffixText: '₫', border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              s.setBudget(double.tryParse(ctrl.text.trim()) ?? 0);
              Navigator.pop(ctx);
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  Future<void> _upload(BuildContext context, TxProvider tx) async {
    final messenger = ScaffoldMessenger.of(context);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      await tx.uploadToCloud(uid);
      messenger.showSnackBar(const SnackBar(
          content: Text('Đã tải dữ liệu lên cloud'),
          backgroundColor: Colors.green));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    }
  }

  Future<void> _download(BuildContext context, TxProvider tx) async {
    final messenger = ScaffoldMessenger.of(context);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      await tx.downloadFromCloud(uid);
      messenger.showSnackBar(const SnackBar(
          content: Text('Đã tải dữ liệu từ cloud về'),
          backgroundColor: Colors.green));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    }
  }

  Future<void> _export(BuildContext context, TxProvider tx) async {
    if (tx.all.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chưa có dữ liệu để xuất')));
      return;
    }
    await showExportSheet(context, tx.all);
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(text,
          style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary)),
    );
  }
}
