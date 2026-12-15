import 'package:flutter/material.dart';
import '../../models/print_order_model.dart';
import '../../services/location_service.dart';
import '../../services/order_service.dart';
import '../../widgets/status_badge.dart';

class StaffOrderDetailScreen extends StatelessWidget {
  final PrintOrder order;

  const StaffOrderDetailScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final orderService = OrderService();

    return Scaffold(
      appBar: AppBar(
        title: Text('Order Details (${order.id})'),
      ),
      body: ListenableBuilder(
        listenable: orderService,
        builder: (context, _) {
          final currentOrder = orderService.getOrderById(order.id) ?? order;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Status Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Current Job Status:',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            StatusBadge(status: currentOrder.status, isLarge: true),
                          ],
                        ),
                        const SizedBox(height: 14),
                        // Quick Status Update Dropdown
                        DropdownButtonFormField<String>(
                          initialValue: currentOrder.status,
                          decoration: const InputDecoration(
                            labelText: 'Update Job Status',
                            prefixIcon: Icon(Icons.sync),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'Pending', child: Text('Pending (In Queue)')),
                            DropdownMenuItem(value: 'Printing', child: Text('Printing & Processing')),
                            DropdownMenuItem(value: 'Ready for Pick-up', child: Text('Ready for Pick-up')),
                            DropdownMenuItem(value: 'Completed', child: Text('Completed & Picked up')),
                            DropdownMenuItem(value: 'Cancelled', child: Text('Cancelled')),
                          ],
                          onChanged: (newStatus) {
                            if (newStatus != null) {
                              orderService.updateOrderStatus(currentOrder.id, newStatus);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Status updated to: $newStatus')),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Customer Information Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Customer Contact',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const Divider(height: 16),
                        _buildRow('Customer Name:', currentOrder.customerName),
                        _buildRow('Phone Number:', currentOrder.customerPhone),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 40),
                          ),
                          onPressed: () {
                            LocationService().openWhatsApp(
                              message: 'Hi ${currentOrder.customerName}, regarding your order ${currentOrder.id} at Most Printing...',
                            );
                          },
                          icon: const Icon(Icons.chat, size: 16, color: Colors.green),
                          label: const Text('Contact Customer via WhatsApp'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Full Print Specs Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Printing Specifications',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const Divider(height: 16),
                        _buildRow('File / Title:', currentOrder.fileName),
                        _buildRow('Color Mode:', currentOrder.colorMode),
                        _buildRow('Paper Spec:', '${currentOrder.paperSize} (${currentOrder.paperGsm})'),
                        _buildRow('Printing Side:', currentOrder.isDoubleSided ? 'Double-sided (Duplex)' : 'Single-sided'),
                        _buildRow('Pages per copy:', '${currentOrder.totalPages} pages'),
                        _buildRow('Number of copies:', '${currentOrder.copies} set(s)'),
                        _buildRow('Total Paper Needed:', '${(currentOrder.isDoubleSided ? (currentOrder.totalPages / 2).ceil() : currentOrder.totalPages) * currentOrder.copies} sheets'),
                        _buildRow('Binding Finishing:', currentOrder.bindingType),
                        if (currentOrder.specialNotes.isNotEmpty)
                          _buildRow('Special Notes:', currentOrder.specialNotes),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Payment Status & Action Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Payment Information',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            StatusBadge(status: currentOrder.paymentStatus),
                          ],
                        ),
                        const Divider(height: 16),
                        _buildRow('Payment Method:', currentOrder.paymentMethod),
                        _buildRow('Total Amount:', 'RM ${currentOrder.totalPrice.toStringAsFixed(2)}'),
                        if (currentOrder.paymentStatus != 'Paid') ...[
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green.shade700,
                              minimumSize: const Size(double.infinity, 44),
                            ),
                            onPressed: () {
                              orderService.updateOrderPaymentStatus(
                                currentOrder.id,
                                'Paid',
                                'Cash on Pickup (Verified at Counter)',
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Payment marked as PAID!')),
                              );
                            },
                            icon: const Icon(Icons.check_circle_outline),
                            label: const Text('Mark as Paid (Counter Cash Received)'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
