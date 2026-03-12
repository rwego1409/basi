import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../common/widgets/error_state_widget.dart';

class LuggageBookingScreen extends StatefulWidget {
  final Map<String, dynamic>? selectedBus;

  const LuggageBookingScreen({super.key, this.selectedBus});

  @override
  State<LuggageBookingScreen> createState() => _LuggageBookingScreenState();
}

class _LuggageBookingScreenState extends State<LuggageBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _senderNameController = TextEditingController();
  final TextEditingController _senderPhoneController = TextEditingController();
  final TextEditingController _receiverNameController = TextEditingController();
  final TextEditingController _receiverPhoneController = TextEditingController();
  final TextEditingController _luggageDescriptionController =
      TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  final TextEditingController _luggageValueController = TextEditingController();

  String? _selectedRoute;
  String? _selectedBus;
  String? _errorState;
  bool _isProcessing = false;
  int _currentStep = 0;

  final List<String> _routes = [
    'Dar es Salaam → Morogoro',
    'Dar es Salaam → Dodoma',
    'Dar es Salaam → Mbeya',
    'Dar es Salaam → Arusha',
  ];

  final Map<String, List<Map<String, dynamic>>> _busesByRoute = {
    'Dar es Salaam → Morogoro': [
      {
        'id': 'bus_001',
        'name': 'Express Coach',
        'departure': '08:00 AM',
        'arrival': '10:30 AM',
        'price': 500.0,
      },
      {
        'id': 'bus_002',
        'name': 'City Link',
        'departure': '02:00 PM',
        'arrival': '04:30 PM',
        'price': 450.0,
      },
    ],
    'Dar es Salaam → Dodoma': [
      {
        'id': 'bus_003',
        'name': 'Premium Travel',
        'departure': '06:00 AM',
        'arrival': '12:00 PM',
        'price': 800.0,
      },
    ],
    'Dar es Salaam → Mbeya': [
      {
        'id': 'bus_004',
        'name': 'Long Distance Express',
        'departure': '08:00 PM',
        'arrival': '06:00 AM+1',
        'price': 1200.0,
      },
    ],
    'Dar es Salaam → Arusha': [
      {
        'id': 'bus_005',
        'name': 'Northern Route Coach',
        'departure': '07:00 AM',
        'arrival': '02:00 PM',
        'price': 950.0,
      },
    ],
  };

  @override
  void dispose() {
    _senderNameController.dispose();
    _senderPhoneController.dispose();
    _receiverNameController.dispose();
    _receiverPhoneController.dispose();
    _luggageDescriptionController.dispose();
    _weightController.dispose();
    _destinationController.dispose();
    _luggageValueController.dispose();
    super.dispose();
  }

  void _submitBooking() {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields correctly')),
      );
      return;
    }

    if (_selectedRoute == null || _selectedBus == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select route and bus')),
      );
      return;
    }

    setState(() => _isProcessing = true);

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isProcessing = false);

        // Generate tracking reference
        final trackingRef = 'LGG${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Luggage booking confirmed!\nTracking: $trackingRef'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );

        Future.delayed(const Duration(seconds: 3), () {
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
        appBar: AppBar(title: const Text('Send Luggage')),
        body: NoNetworkErrorWidget(
          onRetry: () => setState(() => _errorState = null),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Luggage Receipt / Risiti ya Mizigo'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Route Selection
              Text(
                'Step 1: Select Route',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButton<String>(
                  value: _selectedRoute,
                  isExpanded: true,
                  underline: const SizedBox.shrink(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  hint: const Text('Choose a route'),
                  items: _routes.map((route) {
                    return DropdownMenuItem(value: route, child: Text(route));
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedRoute = value;
                      _selectedBus = null;
                    });
                  },
                ),
              ),
              const SizedBox(height: 32),

              // Bus Selection
              if (_selectedRoute != null) ...[
                Text(
                  'Step 2: Select Bus',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                ..._busesByRoute[_selectedRoute]!.map((bus) {
                  bool isSelected = _selectedBus == bus['id'];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedBus = bus['id']),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFFF59E0B)
                                : const Color(0xFFE5E7EB),
                            width: isSelected ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          color: isSelected
                              ? const Color(0xFFFEF3C7)
                              : Colors.white,
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    bus['name'],
                                    style:
                                        theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${bus['departure']} - ${bus['arrival']}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              'TZS ${bus['price'].toStringAsFixed(0)}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFFF59E0B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
                const SizedBox(height: 32),
              ],

              // Sender Information
              Text(
                'Step 3: Sender Information',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _senderNameController,
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.person),
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _senderPhoneController,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.phone),
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 32),

              // Receiver Information
              Text(
                'Step 4: Receiver Information',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _receiverNameController,
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.person),
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _receiverPhoneController,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.phone),
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 32),

              // Luggage Destination
              Text(
                'Step 5: Destination',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _destinationController,
                decoration: InputDecoration(
                  labelText: 'Delivery Address / Location',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.location_on),
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 32),

              // Luggage Details
              Text(
                'Step 6: Luggage Details',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _luggageDescriptionController,
                decoration: InputDecoration(
                  labelText: 'Description (e.g., Box, Suitcase)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.luggage),
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _weightController,
                decoration: InputDecoration(
                  labelText: 'Weight (kg)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.scale),
                ),
                keyboardType: TextInputType.number,
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _luggageValueController,
                decoration: InputDecoration(
                  labelText: 'Estimated Value (TZS)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.attach_money),
                ),
                keyboardType: TextInputType.number,
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 48),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : _submitBooking,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF59E0B),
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
                          'Send Luggage',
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
      ),
    );
  }
}
