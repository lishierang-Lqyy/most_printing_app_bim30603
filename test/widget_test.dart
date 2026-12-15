import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:most_printing_app/main.dart';
import 'package:most_printing_app/models/user_model.dart';
import 'package:most_printing_app/services/auth_service.dart';
import 'package:most_printing_app/services/location_service.dart';
import 'package:most_printing_app/services/order_service.dart';
import 'package:most_printing_app/services/payment_service.dart';

void main() {
  testWidgets('Most Printing App smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MostPrintingApp());
    expect(find.byType(MostPrintingApp), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  test('Orders and payments start empty without demo data', () async {
    SharedPreferences.setMockInitialValues({});
    await OrderService().init();
    await PaymentService().init();

    expect(OrderService().allOrders, isEmpty);
    expect(PaymentService().allPayments, isEmpty);
  });

  test('Shop address, phone, and opening hours match Most Printing Enterprise', () {
    expect(
      LocationService.shopAddress,
      "31, Jalan Universiti 1, Bandar Universiti, 86400 Parit Raja, Johor Darul Ta'zim",
    );
    expect(LocationService.shopPhone, '019-400 2456');
    expect(
      LocationService.shopOpeningHours,
      'Sun - Thu: 9:00 AM - 10:00 PM\nFri: 9:00 AM - 7:00 PM\nSat: Closed',
    );
    // Sunday 9:30 AM -> Open
    expect(LocationService.isShopOpen(DateTime(2026, 12, 6, 9, 30)), isTrue);
    // Thursday 9:45 PM (21:45) -> Open
    expect(LocationService.isShopOpen(DateTime(2026, 12, 3, 21, 45)), isTrue);
    // Thursday 10:00 PM (22:00) -> Closed
    expect(LocationService.isShopOpen(DateTime(2026, 12, 3, 22, 0)), isFalse);
    // Friday 6:30 PM (18:30) -> Open
    expect(LocationService.isShopOpen(DateTime(2026, 12, 4, 18, 30)), isTrue);
    // Friday 7:00 PM (19:00) -> Closed
    expect(LocationService.isShopOpen(DateTime(2026, 12, 4, 19, 0)), isFalse);
    // Saturday 12:00 PM -> Closed
    expect(LocationService.isShopOpen(DateTime(2026, 12, 5, 12, 0)), isFalse);
  });

  test('Register, sign out, and sign in remembers and authenticates user', () async {
    SharedPreferences.setMockInitialValues({});
    final auth = AuthService();
    await auth.init();

    expect(auth.isAuthenticated, isFalse);

    // Unregistered login fails
    final badLogin = await auth.login('nobody@uthm.edu.my', '1234');
    expect(badLogin.success, isFalse);

    // Register a new user
    final reg = await auth.register(
      name: 'My Account',
      email: 'me@uthm.edu.my',
      password: 'password123',
      phone: '012-3456789',
      role: UserRole.customer,
      matricNumber: 'AI220001',
    );
    expect(reg.success, isTrue);
    expect(auth.isAuthenticated, isTrue);
    expect(auth.currentUser?.name, 'My Account');

    // Sign out keeps remembered email
    await auth.logout();
    expect(auth.isAuthenticated, isFalse);
    expect(auth.rememberedEmail, 'me@uthm.edu.my');

    // Wrong password fails
    final wrongPass = await auth.login('me@uthm.edu.my', 'wrong');
    expect(wrongPass.success, isFalse);

    // Correct password signs back into exact registered user
    final goodLogin = await auth.login('me@uthm.edu.my', 'password123', rememberMe: true);
    expect(goodLogin.success, isTrue);
    expect(auth.currentUser?.name, 'My Account');
    expect(auth.currentUser?.matricNumber, 'AI220001');
  });
}
