import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/float_transaction_model.dart';

class FloatTransactionsNotifier extends Notifier<List<FloatTransaction>> {
  @override
  List<FloatTransaction> build() {
    // Mock recent transactions - in production, fetch from backend
    return [
      FloatTransaction(
        id: '1',
        transactionId: 'TXN_20251120_001',
        type: FloatTransactionType.topup,
        status: FloatTransactionStatus.completed,
        amount: 500000,
        timestamp: DateTime.now(),
        description: 'M-Pesa Top-up',
        referenceId: 'STK_001',
      ),
      FloatTransaction(
        id: '2',
        transactionId: 'TXN_20251119_001',
        type: FloatTransactionType.booking,
        status: FloatTransactionStatus.completed,
        amount: 120500,
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        description: 'Bus Ticket - DAR to DSM',
        referenceId: 'BK_001',
      ),
      FloatTransaction(
        id: '3',
        transactionId: 'TXN_20251118_001',
        type: FloatTransactionType.topup,
        status: FloatTransactionStatus.completed,
        amount: 1000000,
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
        description: 'Airtel Money Top-up',
        referenceId: 'STK_002',
      ),
      FloatTransaction(
        id: '4',
        transactionId: 'TXN_20251118_002',
        type: FloatTransactionType.booking,
        status: FloatTransactionStatus.completed,
        amount: 95000,
        timestamp: DateTime.now().subtract(const Duration(days: 2, hours: 5)),
        description: 'Bus Ticket - DSM to ARU',
        referenceId: 'BK_002',
      ),
    ];
  }

  void addTransaction(FloatTransaction transaction) {
    state = [...state, transaction];
  }

  void updateTransactionStatus(String transactionId, FloatTransactionStatus status) {
    state = state.map((txn) {
      if (txn.transactionId == transactionId) {
        return FloatTransaction(
          id: txn.id,
          transactionId: txn.transactionId,
          type: txn.type,
          status: status,
          amount: txn.amount,
          timestamp: txn.timestamp,
          description: txn.description,
          referenceId: txn.referenceId,
        );
      }
      return txn;
    }).toList();
  }

  List<FloatTransaction> getTopupTransactions() {
    return state
        .where((txn) =>
            txn.type == FloatTransactionType.topup ||
            txn.type == FloatTransactionType.refund)
        .toList();
  }

  List<FloatTransaction> getRecentTopupTransactions({int limit = 10}) {
    return getTopupTransactions()
        .take(limit)
        .toList();
  }
}

final floatTransactionsProvider =
    NotifierProvider<FloatTransactionsNotifier, List<FloatTransaction>>(() {
  return FloatTransactionsNotifier();
});

final recentTopupTransactionsProvider =
    Provider<List<FloatTransaction>>((ref) {
  final transactions = ref.watch(floatTransactionsProvider);
  return transactions
      .where((txn) => txn.type == FloatTransactionType.topup)
      .take(5)
      .toList();
});
