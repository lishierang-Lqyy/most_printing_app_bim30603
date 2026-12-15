import 'package:flutter/material.dart';
import '../../services/inventory_service.dart';
import '../../theme/app_theme.dart';
import 'staff_orders_screen.dart';
import 'payment_records_screen.dart';
import 'inventory_management_screen.dart';
import 'staff_profile_screen.dart';

class StaffMainScreen extends StatefulWidget {
  const StaffMainScreen({super.key});

  @override
  State<StaffMainScreen> createState() => _StaffMainScreenState();
}

class _StaffMainScreenState extends State<StaffMainScreen> {
  int _currentIndex = 0;

  final List<Widget> _views = const [
    StaffOrdersScreen(),
    PaymentRecordsScreen(),
    InventoryManagementScreen(),
    StaffProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final inventory = InventoryService();

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _views,
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: inventory,
        builder: (context, _) {
          final lowStockCount = inventory.lowStockCount;

          return NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              setState(() => _currentIndex = index);
            },
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.print_outlined),
                selectedIcon: Icon(Icons.print, color: AppTheme.primaryColor),
                label: 'Job Queue',
              ),
              const NavigationDestination(
                icon: Icon(Icons.payments_outlined),
                selectedIcon: Icon(Icons.payments, color: AppTheme.primaryColor),
                label: 'Payments',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: lowStockCount > 0,
                  label: Text('$lowStockCount'),
                  child: const Icon(Icons.inventory_2_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: lowStockCount > 0,
                  label: Text('$lowStockCount'),
                  child: const Icon(Icons.inventory_2, color: AppTheme.primaryColor),
                ),
                label: 'Inventory',
              ),
              const NavigationDestination(
                icon: Icon(Icons.account_circle_outlined),
                selectedIcon: Icon(Icons.account_circle, color: AppTheme.primaryColor),
                label: 'Staff Account',
              ),
            ],
          );
        },
      ),
    );
  }
}
