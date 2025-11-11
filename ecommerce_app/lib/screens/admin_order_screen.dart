import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // We'll use this for dates again

class AdminOrderScreen extends StatefulWidget {
  const AdminOrderScreen({super.key});

  @override
  State<AdminOrderScreen> createState() => _AdminOrderScreenState();
  
}

class _AdminOrderScreenState extends State<AdminOrderScreen> {
  // 1. Get an instance of Firestore
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

// 2. This is the function that updates the status in Firestore
// 2. This is the function that updates the status in Firestore
Future<void> _updateOrderStatus(String orderId, String newStatus, String userId) async {
  // Special case for Cancelled
  if (newStatus == 'Cancelled') {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm Cancellation'),
        content: const Text('Are you sure you want to cancel this order?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (confirm != true) return; 

    try {
      await _firestore.collection('orders').doc(orderId).delete();

      await _firestore.collection('notifications').add({
        'userId': userId,
        'title': 'Order Cancelled',
        'body': 'Your order ($orderId) has been cancelled.',
        'orderId': orderId,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order cancelled and deleted successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to cancel order: $e')),
      );
    }

    return;
  }

  
  try {
    await _firestore.collection('orders').doc(orderId).update({
      'status': newStatus,
    });

    await _firestore.collection('notifications').add({
      'userId': userId,
      'title': 'Order Status Updated',
      'body': 'Your order ($orderId) has been updated to "$newStatus".',
      'orderId': orderId,
      'createdAt': FieldValue.serverTimestamp(),
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Order status updated!')),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to update status: $e')),
    );
  }
}

// --- THIS IS THE FIXED FUNCTION ---
void _showStatusDialog(String orderId, String currentStatus, String userId) {
  showDialog(
    context: context, // This is the main screen's context
    builder: (dialogContext) {
      const statuses = ['Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled'];

      return AlertDialog(
        title: const Text('Update Order Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: statuses.map((status) {
            return ListTile(
              title: Text(status),
              trailing: currentStatus == status ? const Icon(Icons.check) : null,
              onTap: () async {
                if (status == 'Cancelled') {
                  // Await confirmation inside _updateOrderStatus
                  await _updateOrderStatus(orderId, status, userId);
                  Navigator.of(dialogContext).pop(); 
                } else {
                  await _updateOrderStatus(orderId, status, userId);
                  Navigator.of(dialogContext).pop(); 
                }
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      );
    },
  );
}

@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text('Manage Orders'),
    ),
    body: StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('orders')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No orders found.'));
        }

        final orders = snapshot.data!.docs;

        return ListView.builder(
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final order = orders[index];
            final orderData = order.data() as Map<String, dynamic>;
            final Timestamp? timestamp = orderData['createdAt'];
            final String formattedDate = timestamp != null
                ? DateFormat('MM/dd/yyyy hh:mm a').format(timestamp.toDate())
                : 'No date';
            final String status = orderData['status'] ?? 'Unknown';
            final double totalPrice = (orderData['totalPrice'] ?? 0.0) as double;
            final String userId = orderData['userId'] ?? 'Unknown User';

            return FutureBuilder<DocumentSnapshot>(
              future: _firestore.collection('users').doc(userId).get(),
              builder: (context, userSnapshot) {
                String username = 'N/A';
                String address = 'N/A';
                String contact = 'N/A';

                if (userSnapshot.hasData && userSnapshot.data!.exists) {
                  final userData =
                      userSnapshot.data!.data() as Map<String, dynamic>;
                  username = userData['username'] ?? 'N/A';
                  address = userData['address'] ?? 'N/A';
                  contact = userData['contact'] ?? 'N/A';
                }

                return Card(
                  margin: const EdgeInsets.all(8.0),
                  child: ListTile(
                    title: Text(
                      'Order ID: ${order.id}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    subtitle: Text(
                      'User: $userId\n'
                      'Username: $username\n'
                      'Address: $address\n'
                      'Contact: $contact\n'
                      'Total: ₱${totalPrice.toStringAsFixed(2)} | Date: $formattedDate',
                    ),
                    isThreeLine: false,
                    trailing: Chip(
                      label: Text(
                        status,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold),
                      ),
                      backgroundColor: status == 'Pending'
                          ? Colors.orange
                          : status == 'Processing'
                              ? Colors.blue
                              : status == 'Shipped'
                                  ? Colors.deepPurple
                                  : status == 'Delivered'
                                      ? Colors.green
                                      : Colors.red,
                    ),
                    onTap: () {
                      _showStatusDialog(order.id, status, userId);
                    },
                  ),
                );
              },
            );
          },
        );
      },
    ),
  );
}
}