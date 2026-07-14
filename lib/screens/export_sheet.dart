import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../services/export_service.dart';

/// Hiển thị bảng chọn định dạng xuất (PDF / CSV) rồi thực hiện xuất
Future<void> showExportSheet(BuildContext context, List<TxModel> items) async {
  final messenger = ScaffoldMessenger.of(context);

  Future<void> run(Future<String> Function() task, String ok) async {
    // Hiện loading vì tải font PDF cần chút thời gian
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      await task();
      if (context.mounted) Navigator.pop(context); // đóng loading
      messenger.showSnackBar(
          SnackBar(content: Text(ok), backgroundColor: Colors.green));
    } catch (e) {
      if (context.mounted) Navigator.pop(context);
      messenger.showSnackBar(SnackBar(content: Text('Lỗi xuất file: $e')));
    }
  }

  await showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Xuất báo cáo',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFFDECEC),
              child: Icon(Icons.picture_as_pdf, color: Colors.red),
            ),
            title: const Text('Xuất PDF'),
            subtitle: const Text('Báo cáo có bảng màu, tổng kết — đẹp để in/nộp'),
            onTap: () {
              Navigator.pop(ctx);
              run(() => ExportService.exportPdf(items), 'Đã xuất file PDF');
            },
          ),
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFE7F4EA),
              child: Icon(Icons.grid_on, color: Color(0xFF16A34A)),
            ),
            title: const Text('Xuất CSV'),
            subtitle: const Text('Mở bằng Excel để tính toán thêm'),
            onTap: () {
              Navigator.pop(ctx);
              run(() => ExportService.exportCsv(items), 'Đã xuất file CSV');
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}
