import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/luggage_repository.dart';
import '../../domain/models/luggage_model.dart';

// Repository provider
final luggageRepositoryProvider = Provider<LuggageRepository>((ref) {
  return LuggageRepositoryImpl();
});

// Fetch all luggages
final fetchAllLuggagesProvider = FutureProvider<List<Luggage>>((ref) async {
  final repository = ref.watch(luggageRepositoryProvider);
  return repository.fetchAllLuggages();
});

// Get single luggage by ID
final getLuggageByIdProvider = FutureProvider.family<Luggage?, String>((ref, id) async {
  final repository = ref.watch(luggageRepositoryProvider);
  return repository.getLuggageById(id);
});

// Create new luggage
final createLuggageProvider = FutureProvider.family<Luggage, Luggage>((ref, luggage) async {
  final repository = ref.watch(luggageRepositoryProvider);
  return repository.createLuggage(luggage);
});

// Update luggage status
final updateLuggageStatusProvider = FutureProvider.family<void, (String, String)>((ref, params) async {
  final repository = ref.watch(luggageRepositoryProvider);
  final (luggageId, newStatus) = params;
  return repository.updateLuggageStatus(luggageId, newStatus);
});
