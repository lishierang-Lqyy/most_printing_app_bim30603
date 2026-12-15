import 'package:flutter/material.dart';
import '../../models/print_order_model.dart';
import '../../services/order_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';
import 'staff_order_detail_screen.dart';

class StaffOrdersScreen extends StatefulWidget {
  const StaffOrdersScreen({super.key});

  @override
  State<StaffOrdersScreen> createState() => _StaffOrdersScreenState();
}

class _StaffOrdersScreenState extends State<StaffOrdersScreen> {
  String _selectedFilter = 'All';
  final _searchController = TextEditingController();

  final List<String> _filters = [
    'All',
    'Pending',
    'Printing',
    'Ready for Pick-up',
    'Completed',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orderService = OrderService();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset(
                  'assets/images/most_printing_logo.jpg',
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.print,
                    color: AppTheme.primaryColor,
                    size: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Operator Job Queue',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: ListenableBuilder(
        listenable: orderService,
        builder: (context, _) {
          List<PrintOrder> orders = orderService.allOrders;

          // Filter by status
          if (_selectedFilter != 'All') {
            orders = orders.where((o) => o.status == _selectedFilter).toList();
          }

          // Search query
          final query = _searchController.text.trim().toLowerCase();
          if (query.isNotEmpty) {
            orders = orders.where((o) {
              return o.id.toLowerCase().contains(query) ||
                  o.customerName.toLowerCase().contains(query) ||
                  o.fileName.toLowerCase().contains(query);
            }).toList();
          }

          final pendingCount = orderService.allOrders.where((o) => o.status == 'Pending').length;
          final printingCount = orderService.allOrders.where((o) => o.status == 'Printing').length;

          return Column(
            children: [
              // Search & Quick Counters
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search by Order ID, student name, or file...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                ),
              ),

              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: _filters.map((filter) {
                    final isSelected = _selectedFilter == filter;
                    String label = filter;
                    if (filter == 'Pending' && pendingCount > 0) {
                      label = 'Pending ($pendingCount)';
                    } else if (filter == 'Printing' && printingCount > 0) {
                      label = 'Printing ($printingCount)';
                    }

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(label),
                        selected: isSelected,
                        onSelected: (val) {
                          setState(() => _selectedFilter = filter);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Orders List
              Expanded(
                child: orders.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inbox_outlined, size: 48, color: Colors.grey.shade400),
                            const SizedBox(height: 8),
                            Text(
                              'No print orders found',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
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
                                    builder: (_) => StaffOrderDetailScreen(order: order),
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
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                        StatusBadge(status: order.status),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      order.fileName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(Icons.person, size: 14, color: Colors.grey),
                                        const SizedBox(width: 4),
                                        Text(
                                          order.customerName,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade700,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '(${order.customerPhone})',
                                          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Specs: ${order.colorMode} • ${order.paperSize} (${order.paperGsm}) • ${order.totalPages} pgs × ${order.copies} set(s)',
                                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                    ),
                                    if (order.bindingType != 'None')
                                      Text(
                                        'Binding: ${order.bindingType}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppTheme.secondaryColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    const Divider(height: 16),

                                    // Action Bar on Card
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            StatusBadge(status: order.paymentStatus),
                                            const SizedBox(width: 8),
                                            Text(
                                              'RM ${order.totalPrice.toStringAsFixed(2)}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: AppTheme.primaryColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                        _buildQuickStatusButton(context, order),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQuickStatusButton(BuildContext context, PrintOrder order) {
    if (order.status == 'Pending') {
      return FilledButton.tonal(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          visualDensity: VisualDensity.compact,
        ),
        onPressed: () {
          OrderService().updateOrderStatus(order.id, 'Printing');
        },
        child: const Text('Start Printing', style: TextStyle(fontSize: 12)),
      );
    } else if (order.status == 'Printing') {
      return FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: Colors.teal.shade700,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          visualDensity: VisualDensity.compact,
        ),
        onPressed: () {
          OrderService().updateOrderStatus(order.id, 'Ready for Pick-up');
        },
        child: const Text('Mark Ready', style: TextStyle(fontSize: 12)),
      );
    } else if (order.status == 'Ready for Pick-up') {
      return FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: Colors.green.shade700,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          visualDensity: VisualDensity.compact,
        ),
        onPressed: () {
          OrderService().updateOrderStatus(order.id, 'Completed');
        },
        child: const Text('Complete Job', style: TextStyle(fontSize: 12)),
      );
    } else {
      return const Text(
        'Archived',
        style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold),
      );
    }
  }
}
