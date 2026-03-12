import 'package:http/http.dart' as http;
import 'dart:convert';

enum MNOProvider { mpesa, airtelMoney, vodacomMPesa }

class MNOTopupService {
  static const String _baseUrl = 'YOUR_BACKEND_API_URL'; // Replace with your backend URL
  static const String _initiateSTKPushEndpoint = '/api/topup/initiate-stk-push';
  static const String _checkPaymentStatusEndpoint = '/api/topup/check-payment-status';

  /// Initiates STK Push via backend API
  static Future<Map<String, dynamic>> initiateSTKPush({
    required String phoneNumber,
    required double amount,
    required MNOProvider provider,
    required String agentId,
    required String companyId,
  }) async {
    try {
      // Validate phone number format
      if (!_isValidTanzanianPhone(phoneNumber)) {
        throw Exception('Invalid phone number. Use format: 255XXXXXXXXX or +255XXXXXXXXX');
      }

      // Validate amount
      if (amount < 100) {
        throw Exception('Minimum top-up amount is TSh 100');
      }

      if (amount > 100000000) {
        throw Exception('Maximum top-up amount is TSh 100,000,000');
      }

      // Normalize phone number to international format
      final normalizedPhone = normalizePhoneNumber(phoneNumber);

      // Call backend API to initiate STK Push
      final response = await http.post(
        Uri.parse('$_baseUrl$_initiateSTKPushEndpoint'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'phoneNumber': normalizedPhone,
          'amount': amount,
          'provider': _getMNOProviderString(provider),
          'agentId': agentId,
          'companyId': companyId,
          'timestamp': DateTime.now().toIso8601String(),
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': data['message'] ?? 'STK Push initiated successfully',
          'checkoutRequestID': data['checkoutRequestID'],
          'provider': provider.toString(),
          'phoneNumber': normalizedPhone,
          'amount': amount,
        };
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(
          errorData['error'] ?? 'Failed to initiate STK Push. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  /// Check payment status from backend
  static Future<Map<String, dynamic>> checkPaymentStatus({
    required String checkoutRequestID,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl$_checkPaymentStatusEndpoint'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'checkoutRequestID': checkoutRequestID,
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'status': data['status'], // 'completed', 'pending', 'failed'
          'message': data['message'],
          'amount': data['amount'],
        };
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['error'] ?? 'Failed to check payment status');
      }
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }


  /// Get MNO provider string for API
  static String _getMNOProviderString(MNOProvider provider) {
    switch (provider) {
      case MNOProvider.mpesa:
        return 'MPESA';
      case MNOProvider.airtelMoney:
        return 'AIRTEL';
      case MNOProvider.vodacomMPesa:
        return 'VODACOM';
    }
  }

  /// Validates Tanzania phone number formats
  static bool _isValidTanzanianPhone(String phone) {
    // Remove spaces and dashes
    phone = phone.replaceAll(RegExp(r'[\s\-]'), '');

    // Check if it's 255XXXXXXXXX format (international)
    if (phone.startsWith('255') && phone.length == 12) {
      return RegExp(r'^255\d{9}$').hasMatch(phone);
    }

    // Check if it's +255XXXXXXXXX format
    if (phone.startsWith('+255') && phone.length == 13) {
      return RegExp(r'^\+255\d{9}$').hasMatch(phone);
    }

    // Check if it's 0XXXXXXXXX format (local)
    if (phone.startsWith('0') && phone.length == 10) {
      return RegExp(r'^0\d{9}$').hasMatch(phone);
    }

    return false;
  }

  /// Converts local format to international format
  static String normalizePhoneNumber(String phone) {
    phone = phone.replaceAll(RegExp(r'[\s\-()]'), '');

    if (phone.startsWith('+255')) {
      return phone;
    }

    if (phone.startsWith('255')) {
      return '+$phone';
    }

    if (phone.startsWith('0')) {
      return '+255${phone.substring(1)}';
    }

    return '+255$phone';
  }
}
