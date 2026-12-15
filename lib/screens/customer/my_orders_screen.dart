import 'package:flutter/material.dart';
import '../../models/print_order_model.dart';
import '../../services/auth_service.dart';
import '../../services/order_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';
import 'new_print_order_screen.dart';
import 'order_tracking_screen.dart';

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;
    final orderService = OrderService();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Print Orders'),
          bottom: const TabBar(
            labelColor: AppTheme.primaryColor,
            indicatorColor: AppTheme.primaryColor,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: 'Active Jobs'),
              Tab(text: 'Past Completed'),
            ],
          ),
        ),
        body: ListenableBuilder(
          listenable: orderService,
          builder: (context, _) {
            final userOrders = orderService.getOrdersForUser(user?.id ?? '');
            final activeList = userOrders
                .where((o) => o.status != 'Completed' && o.status != 'Cancelled')
                .toList();
            final completedList = userOrders
                .where((o) => o.status == 'Completed' || o.status == 'Cancelled')
                .toList();

            return TabBarView(
              children: [
                _buildOrderList(context, activeList, isActiveTab: true),
                _buildOrderList(context, completedList, isActiveTab: false),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildOrderList(
    BuildContext context,
    List<PrintOrder> orders, {
    required bool isActiveTab,
  }) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isActiveTab ? Icons.hourglass_empty_rounded : Icons.history_rounded,
              size: 54,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            Text(
              isActiveTab ? 'No active print jobs' : 'No past orders yet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isActiveTab
                  ? 'Submit your assignments or documents anytime'
                  : 'Your completed print history will appear here',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
            if (isActiveTab) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const NewPrintOrderScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Create New Order'),
              ),
            ],
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => OrderTrackingScreen(order: order),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        order.id,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      StatusBadge(status: order.status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    order.fileName,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${order.colorMode} • ${order.paperSize} (${order.paperGsm}) • ${order.totalPages} pages × ${order.copies} copy',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  if (order.bindingType != 'None')
                    Text(
                      'Binding: ${order.bindingType}',
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                    ),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          StatusBadge(status: order.paymentStatus),
                          const SizedBox(width: 8),
                          Text(
                            order.paymentMethod,
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                          ),
                        ],
                      ),
                      Text(
                        'RM ${order.totalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 15,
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
        );
      },
    );
  }
}
