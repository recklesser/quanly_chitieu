import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/transaction.dart';

/// Đồng bộ giao dịch với Firestore để dùng chung giữa các thiết bị.
/// Dữ liệu lưu ở: users/{account}/transactions/{id}
class FirebaseSync {
  final _fs = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String account) =>
      _fs.collection('users').doc(account).collection('transactions');

  // Tải toàn bộ giao dịch cục bộ lên Firestore
  Future<void> upload(String account, List<TxModel> items) async {
    final col = _col(account);
    // Xóa dữ liệu cũ trên cloud rồi ghi lại toàn bộ (đơn giản, tránh lệch)
    final old = await col.get();
    final batch = _fs.batch();
    for (final d in old.docs) {
      batch.delete(d.reference);
    }
    for (final tx in items) {
      batch.set(col.doc(tx.id.toString()), tx.toMap());
    }
    await batch.commit();
  }

  // Lấy toàn bộ giao dịch từ Firestore về
  Future<List<TxModel>> download(String account) async {
    final snap = await _col(account).get();
    return snap.docs.map((d) => TxModel.fromMap(d.data())).toList();
  }
}
