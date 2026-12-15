import 'package:flutter/material.dart';
import '../../models/print_order_model.dart';
import '../../services/location_service.dart';
import '../../services/order_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';

class OrderTrackingScreen extends StatelessWidget {
  final PrintOrder order;

  const OrderTrackingScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final orderService = OrderService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Status & Tracking'),
      ),
      body: ListenableBuilder(
        listenable: orderService,
        builder: (context, _) {
          // Fetch refreshed version if available
          final currentOrder = orderService.getOrderById(order.id) ?? order;

          int stepIndex = 0;
          switch (currentOrder.status) {
            case 'Pending':
              stepIndex = 0;
              break;
            case 'Printing':
              stepIndex = 1;
              break;
            case 'Ready for Pick-up':
              stepIndex = 2;
              break;
            case 'Completed':
              stepIndex = 3;
              break;
            default:
              stepIndex = 0;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Status Banner
                Card(
                  color: AppTheme.primaryColor,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              currentOrder.id,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            StatusBadge(status: currentOrder.status, isLarge: true),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          currentOrder.fileName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Submitted on ${currentOrder.createdAt.day}/${currentOrder.createdAt.month}/${currentOrder.createdAt.year} at ${currentOrder.createdAt.hour.toString().padLeft(2, '0')}:${currentOrder.createdAt.minute.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Live Progress Stepper
                const Text(
                  'Production Workflow Progress',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Column(
                      children: [
                        _buildStepItem(
                          stepNum: 1,
                          title: 'Order Received (Pending)',
                          subtitle: 'Document queued in Most Printing system',
                          isPassed: stepIndex >= 0,
                          isCurrent: stepIndex == 0,
                        ),
                        _buildStepLine(isPassed: stepIndex >= 1),
                        _buildStepItem(
                          stepNum: 2,
                          title: 'Printing & Processing',
                          subtitle: 'Document is currently being printed & binded',
                          isPassed: stepIndex >= 1,
                          isCurrent: stepIndex == 1,
                        ),
                        _buildStepLine(isPassed: stepIndex >= 2),
                        _buildStepItem(
                          stepNum: 3,
                          title: 'Ready for Pick-up',
                          subtitle: 'Your prints are ready at the counter!',
                          isPassed: stepIndex >= 2,
                          isCurrent: stepIndex == 2,
                        ),
                        _buildStepLine(isPassed: stepIndex >= 3),
                        _buildStepItem(
                          stepNum: 4,
                          title: 'Order Completed',
                          subtitle: 'Collected and verified by customer',
                          isPassed: stepIndex >= 3,
                          isCurrent: stepIndex == 3,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Pick-up QR Code Simulation
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Text(
                          'Show at Counter to Collect',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.qr_code_2, size: 90, color: AppTheme.primaryColor),
                                Text(
                                  currentOrder.id,
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Counter Pick-up Location:\n${LocationService.shopAddress}\nTel: ${LocationService.shopPhone}',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Order Details Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Order Specifications',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const Divider(height: 16),
                        _buildDetailRow('Color Mode', currentOrder.colorMode),
                        _buildDetailRow('Paper', '${currentOrder.paperSize} (${currentOrder.paperGsm})'),
                        _buildDetailRow('Pages & Copies', '${currentOrder.totalPages} pages × ${currentOrder.copies} copy'),
                        _buildDetailRow('Binding', currentOrder.bindingType),
                        _buildDetailRow('Payment Method', currentOrder.paymentMethod),
                        _buildDetailRow('Payment Status', currentOrder.paymentStatus),
                        const Divider(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total Amount', style: TextStyle(fontWeight: FontWeight.bold)),
                            Text(
                              'RM ${currentOrder.totalPrice.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ],
                        ),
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

  Widget _buildStepItem({
    required int stepNum,
    required String title,
    required String subtitle,
    required bool isPassed,
    required bool isCurrent,
  }) {
    Color iconBg = isPassed
        ? (isCurrent ? AppTheme.secondaryColor : AppTheme.primaryColor)
        : Colors.grey.shade300;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: iconBg,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isPassed && !isCurrent
                ? const Icon(Icons.check, size: 18, color: Colors.white)
                : Text(
                    '$stepNum',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: isPassed ? AppTheme.textPrimary : Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: isPassed ? Colors.grey.shade700 : Colors.grey.shade400,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine({required bool isPassed}) {
    return Container(
      margin: const EdgeInsets.only(left: 15),
      width: 2,
      height: 24,
      color: isPassed ? AppTheme.primaryColor : Colors.grey.shade300,
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
