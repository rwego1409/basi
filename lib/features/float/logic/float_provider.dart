import 'package:flutter_riverpod/flutter_riverpod.dart';

class FloatNotifier extends Notifier<double> {
  @override
  double build() {
    // Initial float balance in TZS (Tanzanian Shilling)
    // 5250.00 USD ≈ 13,200,000 TZS (approximate conversion)
    return 13200000.0;
  }

  void addFloat(double amount) {
    state = state + amount;
  }

  void setFloat(double amount) {
    state = amount;
  }

  void subtractFloat(double amount) {
    state = state - amount;
  }
}

final floatProvider = NotifierProvider<FloatNotifier, double>(
  () => FloatNotifier(),
);
