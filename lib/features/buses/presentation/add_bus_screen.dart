import 'package:flutter/material.dart';

class AddBusScreen extends StatefulWidget {
  const AddBusScreen({super.key});

  @override
  State<AddBusScreen> createState() => _AddBusScreenState();
}

class _AddBusScreenState extends State<AddBusScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Bus Selection
  String? _selectedBus;
  String? _selectedTrip;
  DateTime? _selectedDate;
  String? _selectedDriver;
  List<String> _selectedConductors = [];
  
  bool _isProcessing = false;

  // Sample data - in real app, fetch from API
  final List<Map<String, String>> _buses = [
    {'id': '1', 'name': 'Express Luxury', 'company': 'FastTravel Co.', 'seats': '42', 'type': 'AC Sleeper'},
    {'id': '2', 'name': 'City Cruiser', 'company': 'Urban Rides', 'seats': '56', 'type': 'Non-AC Seater'},
    {'id': '3', 'name': 'Premium Travel', 'company': 'Elite Motors', 'seats': '48', 'type': 'AC Sleeper'},
  ];

  final List<Map<String, String>> _trips = [
    {'id': '1', 'route': 'Dar es Salaam → Morogoro', 'distance': '190 km', 'duration': '2h 30m'},
    {'id': '2', 'route': 'Dar es Salaam → Dodoma', 'distance': '450 km', 'duration': '6h 00m'},
    {'id': '3', 'route': 'Dar es Salaam → Mbeya', 'distance': '900 km', 'duration': '10h 00m'},
    {'id': '4', 'route': 'Dar es Salaam → Arusha', 'distance': '630 km', 'duration': '7h 00m'},
  ];

  final List<Map<String, String>> _drivers = [
    {'id': '1', 'name': 'John Mwangi', 'license': 'DL-2023-001', 'experience': '8 years'},
    {'id': '2', 'name': 'James Kariuki', 'license': 'DL-2023-002', 'experience': '5 years'},
    {'id': '3', 'name': 'Peter Omondi', 'license': 'DL-2023-003', 'experience': '10 years'},
  ];

  final List<Map<String, String>> _conductors = [
    {'id': '1', 'name': 'David Kipchoge', 'phone': '+255 789 123 456'},
    {'id': '2', 'name': 'Samuel Kipkemboi', 'phone': '+255 789 234 567'},
    {'id': '3', 'name': 'Moses Kiplagat', 'phone': '+255 789 345 678'},
    {'id': '4', 'name': 'Paul Kipchoge', 'phone': '+255 789 456 789'},
  ];

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _submitAddBus() {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    if (_selectedBus == null || _selectedTrip == null || _selectedDate == null || 
        _selectedDriver == null || _selectedConductors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all selections')),
      );
      return;
    }

    setState(() => _isProcessing = true);

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isProcessing = false);
        
        final bus = _buses.firstWhere((b) => b['id'] == _selectedBus);
        final trip = _trips.firstWhere((t) => t['id'] == _selectedTrip);
        final driver = _drivers.firstWhere((d) => d['id'] == _selectedDriver);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Bus added successfully!\n${bus['name']} - ${trip['route']}\nDate: ${_selectedDate?.toLocal().toString().split(' ')[0]}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );

        // Reset form
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() {
              _selectedBus = null;
              _selectedTrip = null;
              _selectedDate = null;
              _selectedDriver = null;
              _selectedConductors = [];
            });
            Navigator.pop(context);
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Bus to Schedule'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Step 1: Select Bus
              Text(
                'Step 1: Select Bus',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedBus,
                decoration: InputDecoration(
                  labelText: 'Choose Bus',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.directions_bus),
                ),
                items: _buses.map((bus) {
                  return DropdownMenuItem(
                    value: bus['id'],
                    child: Text('${bus['name']} (${bus['seats']} seats)'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedBus = value);
                },
                validator: (value) => value == null ? 'Please select a bus' : null,
              ),
              const SizedBox(height: 24),

              // Bus Details Display
              if (_selectedBus != null)
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ..._buses
                          .where((b) => b['id'] == _selectedBus)
                          .map((bus) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                bus['name']!,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Company: ${bus['company']}'),
                                  Text('Type: ${bus['type']}'),
                                ],
                              ),
                            ],
                          ))
                    ],
                  ),
                ),
              const SizedBox(height: 24),

              // Step 2: Select Trip
              Text(
                'Step 2: Select Trip/Route',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedTrip,
                decoration: InputDecoration(
                  labelText: 'Choose Trip',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.route),
                ),
                items: _trips.map((trip) {
                  return DropdownMenuItem(
                    value: trip['id'],
                    child: Text(trip['route']!),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedTrip = value);
                },
                validator: (value) => value == null ? 'Please select a trip' : null,
              ),
              const SizedBox(height: 24),

              // Step 3: Select Date
              Text(
                'Step 3: Select Departure Date',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () => _selectDate(context),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today),
                      const SizedBox(width: 12),
                      Text(
                        _selectedDate == null
                            ? 'Select a date'
                            : _selectedDate!.toLocal().toString().split(' ')[0],
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Step 4: Select Driver
              Text(
                'Step 4: Assign Driver',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedDriver,
                decoration: InputDecoration(
                  labelText: 'Choose Driver',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.person_4),
                ),
                items: _drivers.map((driver) {
                  return DropdownMenuItem(
                    value: driver['id'],
                    child: Text('${driver['name']} (${driver['experience']})'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedDriver = value);
                },
                validator: (value) => value == null ? 'Please select a driver' : null,
              ),
              const SizedBox(height: 24),

              // Step 5: Select Conductors
              Text(
                'Step 5: Assign Conductors (Select at least 1)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              ..._conductors.map((conductor) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: CheckboxListTile(
                    title: Text(conductor['name']!),
                    subtitle: Text(conductor['phone']!),
                    value: _selectedConductors.contains(conductor['id']),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value ?? false) {
                          _selectedConductors.add(conductor['id']!);
                        } else {
                          _selectedConductors.remove(conductor['id']);
                        }
                      });
                    },
                  ),
                );
              }),
              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : _submitAddBus,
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
                          'Add Bus to Schedule',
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
