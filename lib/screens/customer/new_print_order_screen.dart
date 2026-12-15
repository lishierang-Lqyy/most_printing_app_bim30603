import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../models/print_order_model.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import 'order_summary_checkout_screen.dart';

class NewPrintOrderScreen extends StatefulWidget {
  const NewPrintOrderScreen({super.key});

  @override
  State<NewPrintOrderScreen> createState() => _NewPrintOrderScreenState();
}

class _NewPrintOrderScreenState extends State<NewPrintOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _docNameController = TextEditingController(text: 'Final_Assignment_Group4.pdf');
  final _notesController = TextEditingController();

  String? _pickedFileName;
  String? _pickedFilePath;

  String _colorMode = 'Black & White'; // 'Black & White' or 'Full Color'
  String _paperSize = 'A4'; // 'A4', 'A3', 'B5'
  String _paperGsm = '80gsm'; // '70gsm', '80gsm', '100gsm Art Paper'
  bool _isDoubleSided = false;
  int _totalPages = 15;
  int _copies = 1;
  String _bindingType = 'Comb Binding'; // 'None', 'Stapler', 'Comb Binding', 'Spiral Wire-O', 'Hardcover'

  @override
  void dispose() {
    _docNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  double get _currentEstimatedPrice {
    return PrintOrder.calculatePrice(
      paperSize: _paperSize,
      paperGsm: _paperGsm,
      colorMode: _colorMode,
      isDoubleSided: _isDoubleSided,
      totalPages: _totalPages,
      copies: _copies,
      bindingType: _bindingType,
    );
  }

  Future<void> _pickFile() async {
    try {
      final List<PlatformFile> files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'ppt', 'pptx', 'jpg', 'png'],
      );

      if (files.isNotEmpty) {
        final file = files.first;
        setState(() {
          _pickedFileName = file.name;
          _pickedFilePath = file.path;
          _docNameController.text = file.name;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Attached: ${file.name}'),
              backgroundColor: AppTheme.primaryColor,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('File picker cancelled or error: $e');
    }
  }

  void _proceedToCheckout() {
    if (!_formKey.currentState!.validate()) return;

    final user = AuthService().currentUser;
    final String orderId = 'MP-${DateTime.now().year}${DateTime.now().month.toString().padLeft(2, '0')}-${(DateTime.now().millisecondsSinceEpoch % 9000) + 1000}';

    final draftOrder = PrintOrder(
      id: orderId,
      userId: user?.id ?? '',
      customerName: user?.name ?? 'Customer',
      customerPhone: user?.phoneNumber ?? '',
      fileName: _docNameController.text.trim(),
      fileUrlOrPath: _pickedFilePath,
      paperSize: _paperSize,
      paperGsm: _paperGsm,
      colorMode: _colorMode,
      isDoubleSided: _isDoubleSided,
      totalPages: _totalPages,
      copies: _copies,
      bindingType: _bindingType,
      specialNotes: _notesController.text.trim(),
      totalPrice: _currentEstimatedPrice,
      status: 'Pending',
      paymentStatus: 'Unpaid',
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrderSummaryCheckoutScreen(draftOrder: draftOrder),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final estPrice = _currentEstimatedPrice;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configure Print Order'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Step 1: Upload File or Document Name
              _buildSectionHeader('1. Document Upload / Name', Icons.cloud_upload_outlined),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                        ),
                        onPressed: _pickFile,
                        icon: const Icon(Icons.attach_file),
                        label: Text(_pickedFileName != null
                            ? 'Change File: $_pickedFileName'
                            : 'Upload PDF / Document (Browse)'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _docNameController,
                        decoration: const InputDecoration(
                          labelText: 'Document Title / File Name',
                          prefixIcon: Icon(Icons.description_outlined),
                          hintText: 'e.g. Chapter_1_Literature.pdf',
                        ),
                        validator: (val) => val == null || val.trim().isEmpty
                            ? 'Please provide document title'
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Step 2: Print Color & Size
              _buildSectionHeader('2. Print Color & Paper Size', Icons.palette_outlined),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Color Mode',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              avatar: const Icon(Icons.format_color_reset, size: 16),
                              label: const Text('Black & White (RM0.10)'),
                              selected: _colorMode == 'Black & White',
                              onSelected: (val) {
                                if (val) setState(() => _colorMode = 'Black & White');
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ChoiceChip(
                              avatar: const Icon(Icons.color_lens, size: 16),
                              label: const Text('Full Color (RM0.60)'),
                              selected: _colorMode == 'Full Color',
                              onSelected: (val) {
                                if (val) setState(() => _colorMode = 'Full Color');
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Paper Size
                      const Text(
                        'Paper Size',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: ['A4', 'A3', 'B5'].map((size) {
                          return ChoiceChip(
                            label: Text(size),
                            selected: _paperSize == size,
                            onSelected: (val) {
                              if (val) setState(() => _paperSize = size);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),

                      // Paper GSM
                      const Text(
                        'Paper Quality (GSM)',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: ['70gsm', '80gsm', '100gsm Art Paper'].map((gsm) {
                          return ChoiceChip(
                            label: Text(gsm),
                            selected: _paperGsm == gsm,
                            onSelected: (val) {
                              if (val) setState(() => _paperGsm = gsm);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),

                      // Double Sided Switch
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Double-sided Printing (Duplex)',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        subtitle: const Text('Save paper • 10% discount applied',
                            style: TextStyle(fontSize: 12)),
                        value: _isDoubleSided,
                        onChanged: (val) => setState(() => _isDoubleSided = val),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Step 3: Pages & Copies
              _buildSectionHeader('3. Page Count & Quantity', Icons.copy_outlined),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      // Total Pages
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Pages per Copy',
                                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                              Text('Total document pages',
                                  style: TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                          Row(
                            children: [
                              IconButton.outlined(
                                icon: const Icon(Icons.remove, size: 16),
                                onPressed: _totalPages > 1
                                    ? () => setState(() => _totalPages--)
                                    : null,
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                child: Text('$_totalPages',
                                    style: const TextStyle(
                                        fontSize: 16, fontWeight: FontWeight.bold)),
                              ),
                              IconButton.outlined(
                                icon: const Icon(Icons.add, size: 16),
                                onPressed: () => setState(() => _totalPages++),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Divider(height: 20),

                      // Copies
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Number of Copies',
                                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                              Text('Sets of documents',
                                  style: TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                          Row(
                            children: [
                              IconButton.outlined(
                                icon: const Icon(Icons.remove, size: 16),
                                onPressed: _copies > 1
                                    ? () => setState(() => _copies--)
                                    : null,
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                child: Text('$_copies',
                                    style: const TextStyle(
                                        fontSize: 16, fontWeight: FontWeight.bold)),
                              ),
                              IconButton.outlined(
                                icon: const Icon(Icons.add, size: 16),
                                onPressed: () => setState(() => _copies++),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Step 4: Binding Selection
              _buildSectionHeader('4. Binding & Finishing', Icons.book_outlined),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: _bindingType,
                        decoration: const InputDecoration(
                          labelText: 'Select Binding Style',
                          prefixIcon: Icon(Icons.menu_book),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'None',
                            child: Text('No Binding (Loose Sheets) - Free'),
                          ),
                          DropdownMenuItem(
                            value: 'Stapler',
                            child: Text('Corner Staple (+RM 0.50/copy)'),
                          ),
                          DropdownMenuItem(
                            value: 'Comb Binding',
                            child: Text('Comb Binding (Plastic Spine) (+RM 2.50/copy)'),
                          ),
                          DropdownMenuItem(
                            value: 'Spiral Wire-O',
                            child: Text('Wire-O Spiral Binding (+RM 4.00/copy)'),
                          ),
                          DropdownMenuItem(
                            value: 'Hardcover',
                            child: Text('Tape Hardcover (+RM 7.50/copy)'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _bindingType = val);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _notesController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Special Instructions (Optional)',
                          hintText: 'e.g., Color page 1 and page 12, staple on left...',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Live Instant Price Estimation Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Estimated Total Price:',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          'RM ${estPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Includes $_totalPages pages × $_copies copy + $_bindingType ($_colorMode, $_paperSize)',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Submit Button
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: _proceedToCheckout,
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Proceed to Checkout & Payment'),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.primaryColor),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
