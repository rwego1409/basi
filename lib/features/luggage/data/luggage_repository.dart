import '../domain/models/luggage_model.dart';

abstract class LuggageRepository {
  /// Fetch all luggages (mock data or API call)
  Future<List<Luggage>> fetchAllLuggages();

  /// Search luggage by reference or ID
  Future<List<Luggage>> searchLuggage(String query);

  /// Get luggage by ID
  Future<Luggage?> getLuggageById(String id);

  /// Create/book new luggage
  Future<Luggage> createLuggage(Luggage luggage);

  /// Update luggage tracking status
  Future<void> updateLuggageStatus(String luggageId, String newStatus);
}

class LuggageRepositoryImpl implements LuggageRepository {
  // Mock database
  static final List<Luggage> _mockLuggages = [
    Luggage(
      id: 'LGG1732081234567',
      reference: 'LGG001',
      sender: 'John Mwangi',
      senderPhone: '+255 789 123 456',
      receiver: 'David Kipchoge',
      receiverPhone: '+255 789 456 789',
      description: 'Box with books',
      weight: '15 kg',
      value: '50,000 TZS',
      route: 'Dar es Salaam → Morogoro',
      departure: '08:00 AM',
      arrival: '10:30 AM',
      status: 'Delivered',
      statusColorHex: 0xFF4CAF50,
      createdDate: '2025-11-20',
      deliveredDate: '2025-11-20',
      history: [
        TrackingEntry(
          time: '08:15 AM',
          location: 'Dar es Salaam Terminal',
          status: 'Picked up',
          iconName: 'check_circle',
        ),
        TrackingEntry(
          time: '09:00 AM',
          location: 'Highway',
          status: 'In Transit',
          iconName: 'local_shipping',
        ),
        TrackingEntry(
          time: '10:25 AM',
          location: 'Morogoro Terminal',
          status: 'Arrived',
          iconName: 'location_on',
        ),
        TrackingEntry(
          time: '10:30 AM',
          location: 'Morogoro',
          status: 'Delivered',
          iconName: 'verified',
        ),
      ],
    ),
    Luggage(
      id: 'LGG1732081234568',
      reference: 'LGG002',
      sender: 'James Kariuki',
      senderPhone: '+255 789 234 567',
      receiver: 'Samuel Kipkemboi',
      receiverPhone: '+255 789 567 890',
      description: 'Suitcase with clothes',
      weight: '20 kg',
      value: '80,000 TZS',
      route: 'Dar es Salaam → Dodoma',
      departure: '06:00 AM',
      arrival: '12:00 PM',
      status: 'In Transit',
      statusColorHex: 0xFF2196F3,
      createdDate: '2025-11-20',
      deliveredDate: null,
      history: [
        TrackingEntry(
          time: '06:15 AM',
          location: 'Dar es Salaam Terminal',
          status: 'Picked up',
          iconName: 'check_circle',
        ),
        TrackingEntry(
          time: '07:30 AM',
          location: 'Chalinze',
          status: 'In Transit',
          iconName: 'local_shipping',
        ),
        TrackingEntry(
          time: '10:00 AM',
          location: 'Iringa Road',
          status: 'In Transit',
          iconName: 'local_shipping',
        ),
      ],
    ),
    Luggage(
      id: 'LGG1732081234569',
      reference: 'LGG003',
      sender: 'Peter Omondi',
      senderPhone: '+255 789 345 678',
      receiver: 'Moses Kiplagat',
      receiverPhone: '+255 789 678 901',
      description: 'Package with electronics',
      weight: '5 kg',
      value: '150,000 TZS',
      route: 'Dar es Salaam → Arusha',
      departure: '07:00 AM',
      arrival: '02:00 PM',
      status: 'Pending',
      statusColorHex: 0xFFFF9800,
      createdDate: '2025-11-20',
      deliveredDate: null,
      history: [
        TrackingEntry(
          time: '07:15 AM',
          location: 'Dar es Salaam Terminal',
          status: 'Pending',
          iconName: 'schedule',
        ),
      ],
    ),
  ];

  @override
  Future<List<Luggage>> fetchAllLuggages() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockLuggages;
  }

  @override
  Future<List<Luggage>> searchLuggage(String query) async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    if (query.isEmpty) {
      return [];
    }

    final lowerQuery = query.toLowerCase();
    return _mockLuggages.where((luggage) {
      return luggage.reference.toLowerCase().contains(lowerQuery) ||
          luggage.id.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  @override
  Future<Luggage?> getLuggageById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    try {
      return _mockLuggages.firstWhere((luggage) => luggage.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<Luggage> createLuggage(Luggage luggage) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockLuggages.add(luggage);
    return luggage;
  }

  @override
  Future<void> updateLuggageStatus(String luggageId, String newStatus) async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    final index = _mockLuggages.indexWhere((l) => l.id == luggageId);
    if (index != -1) {
      // In real app, would update the luggage status
      // This is just a placeholder for the mock implementation
    }
  }
}
