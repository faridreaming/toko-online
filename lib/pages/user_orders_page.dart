import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../tw_colors.dart';
import '../widgets/product_image_view.dart';

class UserOrdersPage extends StatelessWidget {
  const UserOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthProvider>().user?.uid;
    if (userId == null) {
      return const Center(child: Text('User tidak ditemukan'));
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.receipt_long, size: 64, color: TWColors.gray300),
                SizedBox(height: 12),
                Text(
                  'Belum ada pesanan',
                  style: TextStyle(color: TWColors.gray500, fontSize: 16),
                ),
              ],
            ),
          );
        }

        final orders = snapshot.data!.docs.toList();
        orders.sort((a, b) {
          final aTs =
              (a.data() as Map<String, dynamic>)['createdAt'] as Timestamp?;
          final bTs =
              (b.data() as Map<String, dynamic>)['createdAt'] as Timestamp?;
          return (bTs?.millisecondsSinceEpoch ?? 0).compareTo(
            aTs?.millisecondsSinceEpoch ?? 0,
          );
        });

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final data = orders[index].data() as Map<String, dynamic>;
            return OrderCardTile(
              data: data,
              orderId: orders[index].id,
              isAdmin: false,
            );
          },
        );
      },
    );
  }
}

class OrderCardTile extends StatelessWidget {
  final Map<String, dynamic> data;
  final String orderId;
  final bool isAdmin;

  const OrderCardTile({
    super.key,
    required this.data,
    required this.orderId,
    required this.isAdmin,
  });

  @override
  Widget build(BuildContext context) {
    final items = (data['items'] as List?) ?? [];
    final total = (data['totalPrice'] ?? 0).toDouble();
    final status = (data['status'] ?? 'pending').toString();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order #${orderId.substring(0, 6).toUpperCase()}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: TWColors.gray800,
                  ),
                ),
                _StatusChip(status: status),
              ],
            ),
            const SizedBox(height: 8),
            if (isAdmin)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '${data['customerName'] ?? '-'} • ${data['userEmail'] ?? '-'}',
                  style: const TextStyle(color: TWColors.gray600),
                ),
              ),
            ...items.take(3).map((item) {
              final m = (item as Map).cast<String, dynamic>();
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: ProductImageView(
                        imageUrl: (m['imageUrl'] ?? '').toString(),
                        imageBase64: (m['imageBase64'] ?? '').toString(),
                        width: 40,
                        height: 40,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${m['productName'] ?? '-'} x${m['quantity'] ?? 0}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: TWColors.gray700),
                      ),
                    ),
                    Text(
                      'Rp ${_formatPrice((m['subtotal'] ?? 0).toDouble())}',
                      style: const TextStyle(
                        color: TWColors.gray700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }),
            if (items.length > 3)
              Text(
                '+${items.length - 3} item lainnya',
                style: const TextStyle(color: TWColors.gray500, fontSize: 12),
              ),
            const Divider(color: TWColors.gray200),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  'Rp ${_formatPrice(total)}',
                  style: const TextStyle(
                    color: TWColors.emerald700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatPrice(double price) {
    final parts = price.toStringAsFixed(0).split('');
    final buffer = StringBuffer();
    for (int i = 0; i < parts.length; i++) {
      if (i > 0 && (parts.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(parts[i]);
    }
    return buffer.toString();
  }
}

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    switch (status) {
      case 'processed':
        bg = TWColors.sky100;
        fg = TWColors.sky700;
        break;
      case 'completed':
        bg = TWColors.green100;
        fg = TWColors.green700;
        break;
      case 'cancelled':
        bg = TWColors.red100;
        fg = TWColors.red700;
        break;
      default:
        bg = TWColors.amber100;
        fg = TWColors.amber700;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}
