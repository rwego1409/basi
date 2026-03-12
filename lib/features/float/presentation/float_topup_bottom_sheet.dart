import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/logic/auth_controller.dart';
import '../data/mno_topup_service.dart';
import '../logic/float_provider.dart';
import '../logic/float_transactions_provider.dart';
import '../domain/float_transaction_model.dart';

class FloatTopupBottomSheet extends ConsumerStatefulWidget {
  const FloatTopupBottomSheet({super.key});

  @override
  ConsumerState<FloatTopupBottomSheet> createState() => _FloatTopupBottomSheetState();
}

class _FloatTopupBottomSheetState extends ConsumerState<FloatTopupBottomSheet> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  MNOProvider _selectedProvider = MNOProvider.mpesa;
  bool _isProcessing = false;
  String? _statusMessage;
  bool _isSuccess = false;

  @override
  void dispose() {
    _amountController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _performTopup() async {
    final phoneNumber = _phoneController.text.trim();
    final amountText = _amountController.text.trim();

    // Get logged-in user data
    final authState = ref.read(authControllerProvider);
    final user = authState.value;

    if (user == null) {
      setState(() {
        _statusMessage = 'Please log in first';
        _isSuccess = false;
      });
      return;
    }

    // Validation
    if (phoneNumber.isEmpty) {
      setState(() {
        _statusMessage = 'Please enter phone number';
        _isSuccess = false;
      });
      return;
    }

    if (amountText.isEmpty) {
      setState(() {
        _statusMessage = 'Please enter amount';
        _isSuccess = false;
      });
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      setState(() {
        _statusMessage = 'Please enter valid amount';
        _isSuccess = false;
      });
      return;
    }

    setState(() {
      _isProcessing = true;
      _statusMessage = null;
    });

    try {
      // Call backend API with agent_id and company_id
      // Backend will initiate STK Push with payment provider
      final result = await MNOTopupService.initiateSTKPush(
        phoneNumber: phoneNumber,
        amount: amount,
        provider: _selectedProvider,
        agentId: user.agentId,
        companyId: user.companyId,
      );

      if (result['success']) {
        // Show pending status - waiting for payment provider
        setState(() {
          _isSuccess = true;
          _statusMessage = 'STK prompt sent to your phone!\n\nPlease enter your PIN to confirm.';
          _isProcessing = false;
        });

        // Wait for payment callback from backend (simulated delay)
        // In production, you might poll the backend or use WebSocket
        await Future.delayed(const Duration(seconds: 5));

        if (mounted) {
          // Update float balance
          ref.read(floatProvider.notifier).addFloat(amount);

          // Add transaction record
          final transaction = FloatTransaction(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            transactionId: result['checkoutRequestID'] ?? 'TXN_${DateTime.now().millisecondsSinceEpoch}',
            type: FloatTransactionType.topup,
            status: FloatTransactionStatus.completed,
            amount: amount,
            timestamp: DateTime.now(),
            description: '${_getProviderName(_selectedProvider)} Top-up',
            referenceId: result['checkoutRequestID'],
          );
          ref.read(floatTransactionsProvider.notifier).addTransaction(transaction);

          setState(() {
            _statusMessage = 'Payment successful! TSh ${amount.toStringAsFixed(0)} added to your float.';
          });

          // Clear fields
          _amountController.clear();
          _phoneController.clear();

          // Auto-close after 2 seconds
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              Navigator.pop(context);
            }
          });
        }
      } else {
        setState(() {
          _isSuccess = false;
          _statusMessage = result['error'] ?? 'Top-up failed. Please try again.';
          _isProcessing = false;
        });
      }
    } catch (e) {
      setState(() {
        _isSuccess = false;
        _statusMessage = 'Error: ${e.toString()}';
        _isProcessing = false;
      });
    }
  }

  String _getProviderName(MNOProvider provider) {
    switch (provider) {
      case MNOProvider.mpesa:
        return 'M-Pesa';
      case MNOProvider.airtelMoney:
        return 'Airtel Money';
      case MNOProvider.vodacomMPesa:
        return 'Vodacom M-Pesa';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Title
              Text(
                'Top-up Float',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Add funds to your float account',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF6B7280),
                ),
              ),
              const SizedBox(height: 24),

              // MNO Provider Selection
              Text(
                'Select Payment Method',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButton<MNOProvider>(
                  value: _selectedProvider,
                  isExpanded: true,
                  underline: const SizedBox(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  items: [
                    DropdownMenuItem(
                      value: MNOProvider.mpesa,
                      child: Row(
                        children: [
                          const Icon(Icons.phone_android, color: Color(0xFF10B981)),
                          const SizedBox(width: 12),
                          Text(
                            'M-Pesa (Safaricom)',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    DropdownMenuItem(
                      value: MNOProvider.airtelMoney,
                      child: Row(
                        children: [
                          const Icon(Icons.phone_android, color: Color(0xFFDC2626)),
                          const SizedBox(width: 12),
                          Text(
                            'Airtel Money',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    DropdownMenuItem(
                      value: MNOProvider.vodacomMPesa,
                      child: Row(
                        children: [
                          const Icon(Icons.phone_android, color: Color(0xFF0284C7)),
                          const SizedBox(width: 12),
                          Text(
                            'Vodacom M-Pesa',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                  onChanged: _isProcessing
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => _selectedProvider = value);
                          }
                        },
                ),
              ),
              const SizedBox(height: 24),

              // Phone Number Input
              Text(
                'Phone Number',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _phoneController,
                enabled: !_isProcessing,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: '+255754123456',
                  prefixIcon: const Icon(Icons.phone),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Amount Input
              Text(
                'Amount (TSh)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _amountController,
                enabled: !_isProcessing,
                keyboardType: const TextInputType.numberWithOptions(decimal: false),
                decoration: InputDecoration(
                  hintText: 'Enter amount',
                  prefixIcon: const Icon(Icons.attach_money),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Quick Amount Buttons
              Text(
                'Quick Amount',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF6B7280),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildQuickAmountButton('100K', 100000),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildQuickAmountButton('500K', 500000),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildQuickAmountButton('1M', 1000000),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Status Message
              if (_statusMessage != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _isSuccess
                        ? Colors.green.withOpacity(0.1)
                        : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _isSuccess ? Colors.green : Colors.red,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _isSuccess ? Icons.check_circle : Icons.error_outline,
                        color: _isSuccess ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _statusMessage!,
                          style: TextStyle(
                            color: _isSuccess ? Colors.green : Colors.red,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (_statusMessage != null) const SizedBox(height: 24),

              // Top-up Button
              ElevatedButton(
                onPressed: _isProcessing ? null : _performTopup,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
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
                    : Text(
                        'Top-up Now',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
              const SizedBox(height: 16),

              // Close Button
              if (!_isProcessing)
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAmountButton(String label, double amount) {
    return GestureDetector(
      onTap: _isProcessing
          ? null
          : () {
              setState(() {
                _amountController.text = amount.toStringAsFixed(0);
              });
            },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
          color: Colors.grey[50],
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
          ),
        ),
      ),
    );
  }
}
