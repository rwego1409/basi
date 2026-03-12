import 'package:flutter/material.dart';

/// Handles all float-related error messages and validation
class FloatErrorHandler {
  /// Checks if user has sufficient balance for booking
  static FloatErrorResult validateSufficientBalance(
    double currentBalance,
    double requiredAmount,
  ) {
    if (currentBalance <= 0) {
      return FloatErrorResult(
        hasError: true,
        errorType: FloatErrorType.noBalance,
        message: 'No Float Balance',
        description: 'You have no float balance. Please top-up to book a ticket.',
        icon: Icons.account_balance_wallet,
      );
    }

    if (currentBalance < requiredAmount) {
      final shortfall = requiredAmount - currentBalance;
      return FloatErrorResult(
        hasError: true,
        errorType: FloatErrorType.insufficientBalance,
        message: 'Insufficient Balance',
        description:
            'Your current balance is TSh ${currentBalance.toStringAsFixed(2)}.\n'
            'You need an additional TSh ${shortfall.toStringAsFixed(2)}.\n'
            'Top-up to complete this booking.',
        icon: Icons.trending_down,
        currentBalance: currentBalance,
        requiredAmount: requiredAmount,
        shortfall: shortfall,
      );
    }

    return FloatErrorResult(hasError: false);
  }

  /// Gets formatted error message for UI display
  static String getErrorMessage(FloatErrorType errorType) {
    switch (errorType) {
      case FloatErrorType.noBalance:
        return 'No float balance available';
      case FloatErrorType.insufficientBalance:
        return 'Insufficient balance for this transaction';
      case FloatErrorType.topupFailed:
        return 'Top-up failed. Please try again.';
      case FloatErrorType.networkError:
        return 'Network error. Please check your connection.';
    }
  }

  /// Shows insufficient balance dialog
  static Future<void> showInsufficientBalanceDialog(
    BuildContext context,
    FloatErrorResult errorResult,
    VoidCallback onTopupPressed,
  ) {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                errorResult.icon,
                color: const Color(0xFFDC2626),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                errorResult.message,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          errorResult.description,
          style: const TextStyle(
            color: Color(0xFF6B7280),
            height: 1.6,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
            ),
            onPressed: () {
              Navigator.pop(context);
              onTopupPressed();
            },
            child: const Text(
              'Top-up Now',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  /// Shows insufficient balance snackbar
  static void showInsufficientBalanceSnackbar(
    BuildContext context,
    FloatErrorResult errorResult,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              errorResult.message,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              errorResult.description.split('\n').first,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFDC2626),
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

enum FloatErrorType {
  noBalance,
  insufficientBalance,
  topupFailed,
  networkError,
}

class FloatErrorResult {
  final bool hasError;
  final FloatErrorType? errorType;
  final String message;
  final String description;
  final IconData icon;
  final double? currentBalance;
  final double? requiredAmount;
  final double? shortfall;

  FloatErrorResult({
    this.hasError = false,
    this.errorType,
    this.message = '',
    this.description = '',
    this.icon = Icons.error_outline,
    this.currentBalance,
    this.requiredAmount,
    this.shortfall,
  });
}
