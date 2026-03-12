import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../common/widgets/error_state_widget.dart';
import '../../../common/services/float_error_handler.dart';
import '../../float/logic/float_provider.dart';
import '../../float/presentation/stk_push_topup_screen.dart';

class BookingDetailScreen extends ConsumerStatefulWidget {
  final String busId;
  final Map<String, dynamic>? busData;

  const BookingDetailScreen({
    super.key,
    required this.busId,
    this.busData,
  });

  @override
  ConsumerState<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends ConsumerState<BookingDetailScreen> {
  late Map<String, dynamic> bus;
  String? _selectedSeat;
  bool _isProcessing = false;
  String? _errorState;
  
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _paymentController = TextEditingController();
  
  String? _selectedPaymentMethod;

  final List<String> _bookedSeats = ['5', '12', '18', '24', '31', '38', '42'];

  @override
  void initState() {
    super.initState();
    bus = widget.busData ?? _getDefaultBus();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _paymentController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _getDefaultBus() {
    return {
      'id': widget.busId,
      'name': 'Express Coach',
      'company': 'FastTravel Co.',
      'price': 850,
      'seats': 42,
      'type': 'AC Sleeper',
      'departure': '08:00 PM',
      'arrival': '06:00 AM',
      'date': '19 Nov 2025',
    };
  }

  List<List<String>> _generateSeats(int totalSeats) {
    List<List<String>> rows = [];
    int seatsPerRow = 4;

    for (int i = 0; i < totalSeats; i += seatsPerRow) {
      List<String> row = [];
      for (int j = 0; j < seatsPerRow && i + j < totalSeats; j++) {
        row.add('${i + j + 1}');
      }
      rows.add(row);
    }
    return rows;
  }

  void _completeBooking() {
    if (_selectedSeat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a seat')),
      );
      return;
    }

    // Get current float balance and booking cost
    final currentFloat = ref.read(floatProvider);
    final bookingCost = double.tryParse(
          widget.busData?['price']?.toString() ?? '0',
        ) ??
        0;

    // Validate sufficient balance
    final errorResult = FloatErrorHandler.validateSufficientBalance(
      currentFloat,
      bookingCost,
    );

    if (errorResult.hasError) {
      // Show insufficient balance dialog with top-up option
      FloatErrorHandler.showInsufficientBalanceDialog(
        context,
        errorResult,
        () {
          // Navigate to STK push top-up screen
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const STKPushTopupScreen(),
            ),
          );
        },
      );
      return;
    }

    setState(() => _isProcessing = true);

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isProcessing = false);

        // Deduct booking cost from float
        ref.read(floatProvider.notifier).subtractFloat(bookingCost);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Booking confirmed!\nSeat: $_selectedSeat'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            context.go('/home');
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_errorState == 'network') {
      return Scaffold(
        appBar: AppBar(title: const Text('Book Seat')),
        body: NoNetworkErrorWidget(
          onRetry: () => setState(() => _errorState = null),
        ),
      );
    }

    final seatRows = _generateSeats(bus['seats'] ?? 42);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Your Seat'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bus Info Card
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE5E7EB)),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bus['name'] ?? 'Bus',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              bus['company'] ?? '',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'PKR ${bus['price']}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Departure',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              bus['departure'] ?? '08:00 PM',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Arrival',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              bus['arrival'] ?? '06:00 AM',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Date',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              bus['date'] ?? '19 Nov',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Traveller Details Form
            Text(
              'Traveller Information',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Full Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email Address',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedPaymentMethod,
              onChanged: (value) => setState(() => _selectedPaymentMethod = value),
              decoration: InputDecoration(
                labelText: 'Payment Method',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.payment),
              ),
              items: const [
                DropdownMenuItem(value: 'card', child: Text('Credit Card')),
                DropdownMenuItem(value: 'mobile', child: Text('Mobile Money')),
                DropdownMenuItem(value: 'bank', child: Text('Bank Transfer')),
              ],
            ),
            const SizedBox(height: 32),

            // Seat Legend
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem(theme, Colors.grey, 'Booked'),
                const SizedBox(width: 32),
                _buildLegendItem(theme, const Color(0xFFE5E7EB), 'Available'),
                const SizedBox(width: 32),
                _buildLegendItem(
                  theme,
                  theme.colorScheme.primary,
                  'Selected',
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Seat Grid
            Center(
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemCount: seatRows.fold<int>(
                  0,
                  (sum, row) => sum + row.length,
                ),
                itemBuilder: (context, index) {
                  int row = 0;
                  int col = 0;
                  int count = 0;

                  for (int i = 0; i < seatRows.length; i++) {
                    if (count + seatRows[i].length > index) {
                      row = i;
                      col = index - count;
                      break;
                    }
                    count += seatRows[i].length;
                  }

                  final seatNumber = seatRows[row][col];
                  final isBooked = _bookedSeats.contains(seatNumber);
                  final isSelected = _selectedSeat == seatNumber;

                  return GestureDetector(
                    onTap: isBooked
                        ? null
                        : () => setState(() => _selectedSeat = seatNumber),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isBooked
                            ? Colors.grey
                            : isSelected
                                ? theme.colorScheme.primary
                                : const Color(0xFFE5E7EB),
                        borderRadius: BorderRadius.circular(8),
                        border: isSelected
                            ? Border.all(
                                color: theme.colorScheme.primary,
                                width: 2,
                              )
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          seatNumber,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isBooked || isSelected
                                ? Colors.white
                                : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),

            // Selected Seat Display
            if (_selectedSeat != null)
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: theme.colorScheme.primary),
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.event_seat),
                    const SizedBox(width: 12),
                    Text(
                      'Seat Selected: $_selectedSeat',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),

            // Book Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _completeBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isProcessing
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Text(
                        'Confirm Booking',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(ThemeData theme, Color color, String label) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
