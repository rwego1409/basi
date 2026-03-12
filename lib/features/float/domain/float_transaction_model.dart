enum FloatTransactionType {
  topup,
  booking,
  refund,
  withdrawal,
}

enum FloatTransactionStatus {
  pending,
  completed,
  failed,
  cancelled,
}

class FloatTransaction {
  final String id;
  final String transactionId;
  final FloatTransactionType type;
  final FloatTransactionStatus status;
  final double amount;
  final DateTime timestamp;
  final String description;
  final String? referenceId; // Booking ID, topup ID, etc.

  FloatTransaction({
    required this.id,
    required this.transactionId,
    required this.type,
    required this.status,
    required this.amount,
    required this.timestamp,
    required this.description,
    this.referenceId,
  });

  String get statusLabel {
    switch (status) {
      case FloatTransactionStatus.pending:
        return 'Pending';
      case FloatTransactionStatus.completed:
        return 'Completed';
      case FloatTransactionStatus.failed:
        return 'Failed';
      case FloatTransactionStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get typeLabel {
    switch (type) {
      case FloatTransactionType.topup:
        return 'Float Top-up';
      case FloatTransactionType.booking:
        return 'Bus Ticket Booking';
      case FloatTransactionType.refund:
        return 'Refund';
      case FloatTransactionType.withdrawal:
        return 'Withdrawal';
    }
  }

  bool get isIncoming => type == FloatTransactionType.topup || type == FloatTransactionType.refund;
}
