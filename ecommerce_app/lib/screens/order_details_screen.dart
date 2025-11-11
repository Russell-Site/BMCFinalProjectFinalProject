import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OrderDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> orderData;

  const OrderDetailsScreen({super.key, required this.orderData});
  
  @override
  Widget build(BuildContext context) {
    final items = orderData['items'] as List<dynamic>? ?? [];
    final timestamp = orderData['createdAt'];
    final formattedDate = timestamp != null
        ? DateFormat('MMM d, yyyy • h:mm a').format(timestamp.toDate())
        : 'Unknown date';

    double computedTotal = 0;
    for (var item in items) {
      final price = (item['price'] ?? 0).toDouble();
      final qty = (item['quantity'] ?? 1).toInt();
      computedTotal += price * qty;
    }
    final totalAmount =
        (orderData['totalAmount'] ?? computedTotal).toDouble();

    const vatRate = 0.12; // 12% VAT
    final vatAmount = totalAmount * vatRate;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Text('Travel G&A Shop: ',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Date: $formattedDate'),
            const SizedBox(height: 8),
            Text('Status: ${orderData['status'] ?? 'Pending'}',
                style: TextStyle(
                  color: orderData['status'] == 'Completed' ||
                          orderData['status'] == 'Delivered'
                      ? Colors.green
                      : Colors.orange,
                  fontWeight: FontWeight.w600,
                )),
            const Divider(height: 30),

            // Items List without pictures, click opens a dialog
            const Text('Items Ordered:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...items.map((item) {
              final name = item['name'] ?? 'Unnamed item';
              final price = (item['price'] ?? 0).toDouble();
              final quantity = (item['quantity'] ?? 1).toInt();
              final total = price * quantity;

              return ListTile(
                title: Text(name),
                subtitle: Text('₱$price x $quantity'),
                trailing: Text('₱${total.toStringAsFixed(2)}'),
                onTap: () {
                  // Show details in a popup dialog
                  showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: Text(name),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Price: ₱${price.toStringAsFixed(2)}'),
                              Text('Quantity: $quantity'),
                              Text('Item Total: ₱${total.toStringAsFixed(2)}'),
                              const SizedBox(height: 8),
                              Text('VAT (12%): ₱${(total * vatRate).toStringAsFixed(2)}'),
                              Text('Total with VAT: ₱${(total + total * vatRate).toStringAsFixed(2)}'),
                            ],
                          ),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Close'))
                          ],
                        );
                      });
                },
              );
            }),

            const Divider(height: 30),
            Text('Total: ₱${totalAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            Text('VAT (12%): ₱${vatAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w500)),
            Text('Total with VAT: ₱${(totalAmount + vatAmount).toStringAsFixed(2)}',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
