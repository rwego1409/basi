import 'package:flutter/material.dart';

class RescheduleScreen extends StatefulWidget {
  final Map<String, dynamic> booking;

  const RescheduleScreen({super.key, required this.booking});

  @override
  State<RescheduleScreen> createState() => _RescheduleScreenState();
}

class _RescheduleScreenState extends State<RescheduleScreen> {
  DateTime? _selectedDate;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _submit() {
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a new date to reschedule')),
      );
      return;
    }
    // For now, just show confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Rescheduled to ${_selectedDate!.toLocal().toIso8601String().split('T').first}')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    return Scaffold(
      appBar: AppBar(title: const Text('Reschedule Booking')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Booking: ${booking['id'] ?? ''}', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Text('From: ${booking['from'] ?? ''} → ${booking['to'] ?? ''}'),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.date_range),
              label: Text(_selectedDate == null ? 'Choose New Date' : 'Change Date'),
            ),
            if (_selectedDate != null) ...[
              const SizedBox(height: 12),
              Text('Selected: ${_selectedDate!.toLocal().toIso8601String().split('T').first}'),
            ],
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                child: const Text('Confirm Reschedule'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
