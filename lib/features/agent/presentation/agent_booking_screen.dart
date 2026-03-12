import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../common/widgets/error_state_widget.dart';

class AgentBookingScreen extends ConsumerStatefulWidget {
  const AgentBookingScreen({super.key});

  @override
  ConsumerState<AgentBookingScreen> createState() => _AgentBookingScreenState();
}

class _AgentBookingScreenState extends ConsumerState<AgentBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String? _selectedDate;
  String? _selectedBusId;
  String? _selectedSeat;
  String? _errorState;
  bool _isProcessing = false;

  // Sample available dates
  final List<String> _availableDates = [
    'Dec 15, 2024',
    'Dec 16, 2024',
    'Dec 17, 2024',
    'Dec 18, 2024',
    'Dec 19, 2024',
  ];

  // Sample buses by date with departure/arrival times
  final Map<String, List<Map<String, dynamic>>> _busesByDate = {
    'Dec 15, 2024': [
      {
        'id': 'bus_001',
        'name': 'Express Coach',
        'departure': '08:00 AM',
        'arrival': '02:00 PM',
        'price': 2500.0,
        'totalSeats': 48,
        'availableSeats': 12,
      },
      {
        'id': 'bus_002',
        'name': 'Luxury Travels',
        'departure': '10:30 AM',
        'arrival': '04:30 PM',
        'price': 3500.0,
        'totalSeats': 40,
        'availableSeats': 8,
      },
      {
        'id': 'bus_003',
        'name': 'Standard Coach',
        'departure': '02:00 PM',
        'arrival': '08:00 PM',
        'price': 2000.0,
        'totalSeats': 56,
        'availableSeats': 24,
      },
    ],
    'Dec 16, 2024': [
      {
        'id': 'bus_004',
        'name': 'Premium Express',
        'departure': '06:00 AM',
        'arrival': '12:00 PM',
        'price': 4000.0,
        'totalSeats': 32,
        'availableSeats': 5,
      },
      {
        'id': 'bus_005',
        'name': 'City Bus',
        'departure': '09:00 AM',
        'arrival': '03:00 PM',
        'price': 2200.0,
        'totalSeats': 60,
        'availableSeats': 30,
      },
    ],
    'Dec 17, 2024': [
      {
        'id': 'bus_006',
        'name': 'Comfort Coach',
        'departure': '07:30 AM',
        'arrival': '01:30 PM',
        'price': 2800.0,
        'totalSeats': 48,
        'availableSeats': 18,
      },
      {
        'id': 'bus_007',
        'name': 'Rapid Transport',
        'departure': '11:00 AM',
        'arrival': '05:00 PM',
        'price': 2600.0,
        'totalSeats': 52,
        'availableSeats': 22,
      },
    ],
    'Dec 18, 2024': [
      {
        'id': 'bus_008',
        'name': 'VIP Travels',
        'departure': '08:30 AM',
        'arrival': '02:30 PM',
        'price': 5000.0,
        'totalSeats': 28,
        'availableSeats': 10,
      },
    ],
    'Dec 19, 2024': [
      {
        'id': 'bus_009',
        'name': 'Budget Express',
        'departure': '06:00 AM',
        'arrival': '12:30 PM',
        'price': 1800.0,
        'totalSeats': 64,
        'availableSeats': 40,
      },
      {
        'id': 'bus_010',
        'name': 'Night Runner',
        'departure': '08:00 PM',
        'arrival': '02:00 AM+1',
        'price': 2000.0,
        'totalSeats': 48,
        'availableSeats': 16,
      },
    ],
  };

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  List<List<String>> _generateSeatsForBus(int totalSeats) {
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

  void _processBooking() {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields correctly')),
      );
      return;
    }

    if (_selectedDate == null) {
      setState(() => _errorState = 'select_date');
      return;
    }

    if (_selectedBusId == null) {
      setState(() => _errorState = 'select_bus');
      return;
    }

    if (_selectedSeat == null) {
      setState(() => _errorState = 'select_seat');
      return;
    }

    setState(() => _isProcessing = true);

    // Simulate booking process
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Booking confirmed for ${_firstNameController.text} ${_lastNameController.text}\n'
              'Bus: $_selectedBusId, Seat: $_selectedSeat, Date: $_selectedDate',
            ),
            backgroundColor: Colors.green,
          ),
        );
        // Reset form
        _formKey.currentState!.reset();
        _firstNameController.clear();
        _lastNameController.clear();
        _emailController.clear();
        _phoneController.clear();
        setState(() {
          _selectedDate = null;
          _selectedBusId = null;
          _selectedSeat = null;
          _errorState = null;
        });
      }
    });
  }

  Widget _buildTestErrorButton(
    ThemeData theme,
    String label,
    VoidCallback onPressed,
  ) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: theme.colorScheme.primary,
          side: BorderSide(color: theme.colorScheme.primary),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        child: Text(label, style: const TextStyle(fontSize: 12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Show error states
    if (_errorState == 'network') {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Book Ticket'),
          centerTitle: true,
        ),
        body: NoNetworkErrorWidget(
          onRetry: () => setState(() => _errorState = null),
        ),
      );
    }

    if (_errorState == 'server') {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Book Ticket'),
          centerTitle: true,
        ),
        body: ServerErrorWidget(
          onRetry: () => setState(() => _errorState = null),
        ),
      );
    }

    if (_errorState == 'select_date') {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Book Ticket'),
          centerTitle: true,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.calendar_today, size: 64, color: Colors.orange),
              const SizedBox(height: 16),
              const Text('Please select a travel date'),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => setState(() => _errorState = null),
                child: const Text('Back to Form'),
              ),
            ],
          ),
        ),
      );
    }

    if (_errorState == 'select_bus') {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Book Ticket'),
          centerTitle: true,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.directions_bus, size: 64, color: Colors.orange),
              const SizedBox(height: 16),
              const Text('Please select a bus'),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => setState(() => _errorState = null),
                child: const Text('Back to Form'),
              ),
            ],
          ),
        ),
      );
    }

    if (_errorState == 'select_seat') {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Book Ticket'),
          centerTitle: true,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.event_seat, size: 64, color: Colors.orange),
              const SizedBox(height: 16),
              const Text('Please select a seat'),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => setState(() => _errorState = null),
                child: const Text('Back to Form'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Ticket for Passenger'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Passenger Details Section
              _buildSectionHeader(theme, 'Passenger Details'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _firstNameController,
                decoration: _buildInputDecoration(theme, 'First Name', Icons.person),
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _lastNameController,
                decoration: _buildInputDecoration(theme, 'Last Name', Icons.person),
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                decoration: _buildInputDecoration(theme, 'Email', Icons.email),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Required';
                  if (!value!.contains('@')) return 'Invalid email';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                decoration: _buildInputDecoration(theme, 'Phone Number', Icons.phone),
                keyboardType: TextInputType.phone,
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 32),

              // Travel Date Selection
              _buildSectionHeader(theme, 'Select Travel Date'),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButton<String>(
                  value: _selectedDate,
                  isExpanded: true,
                  underline: const SizedBox.shrink(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  hint: const Text('Choose a date'),
                  items: _availableDates.map((date) {
                    return DropdownMenuItem(
                      value: date,
                      child: Text(date),
                    );
                  }).toList(),
                  onChanged: (newDate) {
                    setState(() {
                      _selectedDate = newDate;
                      _selectedBusId = null;
                      _selectedSeat = null;
                    });
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Bus Selection (shown after date selection)
              if (_selectedDate != null) ...[
                _buildSectionHeader(theme, 'Select Bus'),
                const SizedBox(height: 16),
                ..._busesByDate[_selectedDate]?.map((bus) {
                      bool isSelected = _selectedBusId == bus['id'];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedBusId = bus['id'];
                              _selectedSeat = null;
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isSelected
                                    ? theme.colorScheme.primary
                                    : const Color(0xFFE5E7EB),
                                width: isSelected ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            color: isSelected
                                ? theme.colorScheme.primary.withValues(alpha: 0.05)
                                : Colors.white,
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      bus['name'],
                                      style: theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      'PKR ${bus['price'].toStringAsFixed(0)}',
                                      style: theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.schedule, size: 16),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${bus['departure']} - ${bus['arrival']}',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.event_seat, size: 16),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${bus['availableSeats']} seats available',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: bus['availableSeats'] > 0
                                            ? Colors.green
                                            : Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList() ??
                    [],
                const SizedBox(height: 24),
              ],

              // Seat Selection (shown after bus selection)
              if (_selectedBusId != null) ...[
                _buildSectionHeader(theme, 'Select Seat'),
                const SizedBox(height: 16),
                _buildSeatGrid(theme),
                const SizedBox(height: 24),
              ],

              // Book Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : _processBooking,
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
                          'Complete Booking',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),

              // Test Error Buttons
              _buildTestErrorButton(
                theme,
                'Test Network Error',
                () => setState(() => _errorState = 'network'),
              ),
              const SizedBox(height: 8),
              _buildTestErrorButton(
                theme,
                'Test Server Error',
                () => setState(() => _errorState = 'server'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSeatGrid(ThemeData theme) {
    final selectedBus = _busesByDate[_selectedDate]?.firstWhere(
      (bus) => bus['id'] == _selectedBusId,
      orElse: () => <String, dynamic>{},
    );

    if (selectedBus == null || selectedBus.isEmpty) {
      return const SizedBox.shrink();
    }

    final seatRows = _generateSeatsForBus(selectedBus['totalSeats'] ?? 48);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: seatRows.fold<int>(0, (sum, row) => sum + row.length),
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
        final isSelected = _selectedSeat == seatNumber;

        return GestureDetector(
          onTap: () {
            setState(() => _selectedSeat = seatNumber);
          },
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? theme.colorScheme.primary : Colors.white,
              border: Border.all(
                color: isSelected
                    ? theme.colorScheme.primary
                    : const Color(0xFFE5E7EB),
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                seatNumber,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : Colors.black,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: const Color(0xFF1F2937),
      ),
    );
  }

  InputDecoration _buildInputDecoration(
    ThemeData theme,
    String label,
    IconData icon,
  ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: theme.colorScheme.primary),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
      ),
    );
  }
}
