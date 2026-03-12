import 'package:flutter/material.dart';

class TicketViewScreen extends StatelessWidget {
  final Map<String, dynamic> booking;

  const TicketViewScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ticket')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Ticket: ${booking['id'] ?? ''}', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Passenger(s): ${booking['passengerCount'] ?? 1}'),
                    const SizedBox(height: 8),
                    Text('Route: ${booking['from'] ?? ''} → ${booking['to'] ?? ''}'),
                    const SizedBox(height: 8),
                    Text('Date: ${booking['departDate'] ?? ''}'),
                    const SizedBox(height: 8),
                    Text('Time: ${booking['departTime'] ?? ''}'),
                    const SizedBox(height: 8),
                    Text('Seats: ${booking['seatNo'] ?? ''}'),
                    const SizedBox(height: 8),
                    Text('Total: \$${booking['totalAmount'] ?? ''}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                // Placeholder: share or save ticket
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ticket shared')),
                );
              },
              icon: const Icon(Icons.share),
              label: const Text('Share Ticket'),
            ),
          ],
        ),
      ),
    );
  }
}
