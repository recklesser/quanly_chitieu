import 'package:flutter/material.dart';

/// Icon + màu đại diện cho từng danh mục (dùng chung cho danh sách & biểu đồ)
class CategoryStyle {
  final IconData icon;
  final Color color;
  const CategoryStyle(this.icon, this.color);

  static const _map = {
    // Chi tiêu — icon biểu cảm, màu rực rỡ
    'Ăn uống': CategoryStyle(Icons.lunch_dining, Color(0xFFFF6B35)),
    'Di chuyển': CategoryStyle(Icons.directions_car_filled, Color(0xFF2E86FF)),
    'Mua sắm': CategoryStyle(Icons.shopping_cart, Color(0xFFFF3D8B)),
    'Hóa đơn': CategoryStyle(Icons.receipt_long, Color(0xFF12C2A5)),
    'Giải trí': CategoryStyle(Icons.sports_esports, Color(0xFF9B51E0)),
    'Sức khỏe': CategoryStyle(Icons.favorite, Color(0xFFFF5252)),
    // Thu nhập
    'Lương': CategoryStyle(Icons.payments, Color(0xFF22C55E)),
    'Thưởng': CategoryStyle(Icons.card_giftcard, Color(0xFFFFB020)),
    'Đầu tư': CategoryStyle(Icons.trending_up, Color(0xFF4C6FFF)),
    'Khác': CategoryStyle(Icons.auto_awesome, Color(0xFF64748B)),
  };

  static CategoryStyle of(String category) =>
      _map[category] ?? const CategoryStyle(Icons.auto_awesome, Color(0xFF64748B));

  static Color colorFor(String category) => of(category).color;

  /// Ô icon nổi bật: nền màu đặc + icon trắng + đổ bóng nhẹ
  static Widget badge(String category, {double size = 46, double radius = 14}) {
    final s = of(category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [s.color, Color.lerp(s.color, Colors.white, 0.25)!],
        ),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: s.color.withValues(alpha: 0.45),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(s.icon, color: Colors.white, size: size * 0.5),
    );
  }
}
