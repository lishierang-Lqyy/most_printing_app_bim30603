import 'package:flutter/material.dart';
import '../../models/print_order_model.dart';
import '../../services/order_service.dart';
import '../../services/payment_service.dart';
import '../../theme/app_theme.dart';
import 'order_tracking_screen.dart';

class OrderSummaryCheckoutScreen extends StatefulWidget {
  final PrintOrder draftOrder;

  const OrderSummaryCheckoutScreen({super.key, required this.draftOrder});

  @override
  State<OrderSummaryCheckoutScreen> createState() => _OrderSummaryCheckoutScreenState();
}

class _OrderSummaryCheckoutScreenState extends State<OrderSummaryCheckoutScreen> {
  String _paymentMethod = 'Mock Stripe / Card'; // 'Mock Stripe / Card', 'FPX Online', 'Cash on Pickup'
  final _cardNumberController = TextEditingController(text: '4242 4242 4242 4242');
  final _cardExpiryController = TextEditingController(text: '12/28');
  final _cardCvcController = TextEditingController(text: '123');
  bool _isProcessing = false;

  @override
  void dispose() {
    _cardNumberController.dispose();
    _cardExpiryController.dispose();
    _cardCvcController.dispose();
    super.dispose();
  }

  Future<void> _handlePaymentAndSubmit() async {
    setState(() => _isProcessing = true);

    try {
      final order = widget.draftOrder;

      // Process Mock Payment if online method
      if (_paymentMethod == 'Mock Stripe / Card' || _paymentMethod == 'FPX Online') {
        final payment = await PaymentService().processSandboxPayment(
          orderId: order.id,
          amount: order.totalPrice,
          customerName: order.customerName,
          method: _paymentMethod,
          cardNumber: _cardNumberController.text,
        );

        order.paymentStatus = 'Paid';
        order.paymentMethod = _paymentMethod;

        // Save order
        await OrderService().createOrder(order);

        setState(() => _isProcessing = false);

        if (mounted) {
          _showSuccessDialog(
            order: order,
            token: payment.mockPaymentToken,
            txnId: payment.id,
          );
        }
      } else {
        // Cash on Pickup
        order.paymentStatus = 'Unpaid';
        order.paymentMethod = 'Cash on Pickup';
        await OrderService().createOrder(order);

        setState(() => _isProcessing = false);

        if (mounted) {
          _showSuccessDialog(
            order: order,
            token: 'cash_at_counter_pending',
            txnId: 'COUNTER-${order.id}',
          );
        }
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Payment error: $e')),
        );
      }
    }
  }

  void _showSuccessDialog({
    required PrintOrder order,
    required String token,
    required String txnId,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          contentPadding: const EdgeInsets.all(24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle, size: 50, color: Colors.green),
              ),
              const SizedBox(height: 16),
              const Text(
                'Order Placed Successfully!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Order ID: ${order.id}',
                style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.primaryColor),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Transaction Ref:', style: TextStyle(fontSize: 11)),
                        Text(txnId, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Sandbox Token:', style: TextStyle(fontSize: 11)),
                        Text(
                          token.length > 18 ? '${token.substring(0, 18)}...' : token,
                          style: const TextStyle(fontSize: 11, color: Colors.blueGrey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Amount Paid:', style: TextStyle(fontSize: 11)),
                        Text(
                          'RM ${order.totalPrice.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 45),
                ),
                onPressed: () {
                  Navigator.of(ctx).pop(); // dismiss dialog
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => OrderTrackingScreen(order: order),
                    ),
                  );
                },
                child: const Text('Track My Order'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.draftOrder;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Summary & Checkout'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Specs Review Card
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
                          'Printing Specifications',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            order.id,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    _buildRow('Document:', order.fileName),
                    _buildRow('Color Mode:', order.colorMode),
                    _buildRow('Paper Spec:', '${order.paperSize} (${order.paperGsm})'),
                    _buildRow('Layout:', order.isDoubleSided ? 'Double-sided (Duplex)' : 'Single-sided'),
                    _buildRow('Page Count:', '${order.totalPages} pages per copy'),
                    _buildRow('Copies:', '${order.copies} set(s)'),
                    _buildRow('Binding Style:', order.bindingType),
                    if (order.specialNotes.isNotEmpty)
                      _buildRow('Instructions:', order.specialNotes),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Payable:',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'RM ${order.totalPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 20,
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
            const SizedBox(height: 20),

            // Payment Options
            const Text(
              'Select Payment Method',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            RadioGroup<String>(
              groupValue: _paymentMethod,
              onChanged: (val) {
                if (val != null) setState(() => _paymentMethod = val);
              },
              child: Column(
                children: [
                  // Option 1: Mock Stripe
                  RadioListTile<String>(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: _paymentMethod == 'Mock Stripe / Card'
                            ? AppTheme.primaryColor
                            : Colors.grey.shade300,
                      ),
                    ),
                    tileColor: Colors.white,
                    value: 'Mock Stripe / Card',
                    title: const Row(
                      children: [
                        Icon(Icons.credit_card, color: AppTheme.primaryColor, size: 20),
                        SizedBox(width: 8),
                        Text('Credit / Debit Card (Stripe Sandbox)',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      ],
                    ),
                    subtitle: const Text('Capture and validate mock test tokens',
                        style: TextStyle(fontSize: 11)),
                  ),
                  if (_paymentMethod == 'Mock Stripe / Card') ...[
                    const SizedBox(height: 10),
                    Card(
                      color: Colors.grey.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.shield_outlined, size: 14, color: Colors.brown),
                                  SizedBox(width: 4),
                                  Text(
                                    'Stripe Test Environment (Mock Sandbox Mode)',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.brown),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _cardNumberController,
                              decoration: const InputDecoration(
                                labelText: 'Card Number',
                                prefixIcon: Icon(Icons.payment),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _cardExpiryController,
                                    decoration: const InputDecoration(labelText: 'Expiry (MM/YY)'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextFormField(
                                    controller: _cardCvcController,
                                    decoration: const InputDecoration(labelText: 'CVC / CVV'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),

                  // Option 2: FPX Online
                  RadioListTile<String>(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: _paymentMethod == 'FPX Online'
                            ? AppTheme.primaryColor
                            : Colors.grey.shade300,
                      ),
                    ),
                    tileColor: Colors.white,
                    value: 'FPX Online',
                    title: const Row(
                      children: [
                        Icon(Icons.account_balance, color: AppTheme.secondaryColor, size: 20),
                        SizedBox(width: 8),
                        Text('Online Banking (FPX / DuitNow)',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      ],
                    ),
                    subtitle: const Text('Maybank2u, CIMB Clicks, Bank Islam, etc.',
                        style: TextStyle(fontSize: 11)),
                  ),
                  const SizedBox(height: 10),

                  // Option 3: Cash on Pickup
                  RadioListTile<String>(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: _paymentMethod == 'Cash on Pickup'
                            ? AppTheme.primaryColor
                            : Colors.grey.shade300,
                      ),
                    ),
                    tileColor: Colors.white,
                    value: 'Cash on Pickup',
                    title: const Row(
                      children: [
                        Icon(Icons.point_of_sale, color: Colors.blueGrey, size: 20),
                        SizedBox(width: 8),
                        Text('Cash on Pickup at Shop Counter',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      ],
                    ),
                    subtitle: const Text('Pay manually when collecting documents',
                        style: TextStyle(fontSize: 11)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Confirm Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: _isProcessing ? null : _handlePaymentAndSubmit,
              child: _isProcessing
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        ),
                        SizedBox(width: 12),
                        Text('Validating Sandbox Token...'),
                      ],
                    )
                  : Text('Confirm Order • RM ${order.totalPrice.toStringAsFixed(2)}'),
            ),
            const SizedBox(height: 30),
          ],
        ),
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
            width: 110,
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
