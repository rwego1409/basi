# MNO Top-up Service API Configuration

## Overview
The `MNOTopupService` integrates with your backend API to handle M-Pesa STK Push payments. This document explains how to configure and use the API endpoints.

## Configuration

### 1. Set Your Backend URL
Update the `_baseUrl` in `mno_topup_service.dart`:

```dart
static const String _baseUrl = 'YOUR_BACKEND_API_URL'; // e.g., 'https://api.yourdomain.com'
```

### 2. Required Endpoints

#### A. Initiate STK Push
**Endpoint:** `/api/topup/initiate-stk-push`  
**Method:** POST  
**Content-Type:** application/json

**Request Body:**
```json
{
  "phoneNumber": "+255754123456",
  "amount": 50000,
  "provider": "MPESA",
  "timestamp": "2025-11-20T10:30:00.000Z"
}
```

**Response (Success - 200/201):**
```json
{
  "success": true,
  "message": "STK Push initiated successfully",
  "checkoutRequestID": "ws_CO_1234567890",
  "amount": 50000,
  "provider": "MPESA",
  "phoneNumber": "+255754123456"
}
```

**Response (Error - 4xx/5xx):**
```json
{
  "error": "Insufficient balance in merchant account"
}
```

#### B. Check Payment Status
**Endpoint:** `/api/topup/check-payment-status`  
**Method:** POST  
**Content-Type:** application/json

**Request Body:**
```json
{
  "checkoutRequestID": "ws_CO_1234567890"
}
```

**Response (Success - 200):**
```json
{
  "success": true,
  "status": "completed",
  "message": "Payment completed successfully",
  "amount": 50000
}
```

**Status Values:**
- `completed` - Payment successful, float should be updated
- `pending` - Payment is still processing
- `failed` - Payment failed, user should try again or choose different MNO

## MNO Provider Codes
The service sends these codes to your backend:

| Provider | Code |
|----------|------|
| M-Pesa | `MPESA` |
| Airtel Money | `AIRTEL` |
| Vodacom M-Pesa | `VODACOM` |

## Phone Number Validation
The service validates and normalizes phone numbers before sending to API:

**Accepted Formats:**
- `255754123456` (international format)
- `+255754123456` (international with +)
- `0754123456` (local format - starts with 0)

**Normalized Format:** All are converted to `+255754123456` before sending to API

## Amount Validation
- **Minimum:** 100 TSh
- **Maximum:** 100,000,000 TSh

## Error Handling

### Client-Side Validation
- Invalid phone number format
- Amount below minimum (100 TSh)
- Amount above maximum (100,000,000 TSh)
- Network timeout (30 seconds)

### Backend Errors
The service catches and returns backend error messages:
```dart
// Returned to UI
{
  'success': false,
  'error': 'Error message from backend'
}
```

## Integration with Frontend

### Initiate STK Push
```dart
final result = await MNOTopupService.initiateSTKPush(
  phoneNumber: '0754123456',
  amount: 50000,
  provider: MNOProvider.mpesa,
);

if (result['success']) {
  // Payment initiated, monitor with checkPaymentStatus
  String checkoutRequestID = result['checkoutRequestID'];
} else {
  // Show error
  print(result['error']);
}
```

### Check Payment Status (Optional - for polling)
```dart
final statusResult = await MNOTopupService.checkPaymentStatus(
  checkoutRequestID: checkoutRequestID,
);

if (statusResult['status'] == 'completed') {
  // Update user's float
} else if (statusResult['status'] == 'failed') {
  // Show error message
}
```

## Backend Implementation Notes

### Security Considerations
1. Validate API requests using authentication tokens/API keys
2. Verify phone numbers match account ownership
3. Log all STK push requests and responses
4. Implement rate limiting to prevent abuse
5. Use HTTPS only
6. Validate amount against merchant limits

### Database/State Updates
When payment status is `completed`:
1. Add the amount to user's float balance
2. Create transaction record
3. Send confirmation notification to user
4. Log the successful top-up

### M-Pesa Integration (if using Safaricom API)
Typical flow:
1. Receive STK push initiation request from app
2. Call M-Pesa C2B STK Push API with customer phone
3. M-Pesa sends STK prompt to customer's phone
4. Customer enters M-Pesa PIN
5. M-Pesa sends callback to your backend
6. Update payment status in database
7. App polls or uses webhook to check status

## Testing

### Test with Mock Responses
For development, you can modify the service to use mock responses:

```dart
// In MNOTopupService.initiateSTKPush()
if (_baseUrl.contains('localhost') || _baseUrl.contains('mock')) {
  await Future.delayed(const Duration(seconds: 2));
  return {
    'success': true,
    'message': 'STK Push initiated (mock)',
    'checkoutRequestID': 'mock_CO_${DateTime.now().millisecondsSinceEpoch}',
    'provider': provider.toString(),
    'phoneNumber': normalizedPhone,
    'amount': amount,
  };
}
```

### Phone Numbers for Testing
Use these formats to test validation:
- `255754123456` - Valid international
- `+255754123456` - Valid international with +
- `0754123456` - Valid local format
- `254754123456` - Invalid (Kenya, not TZ)
- `0123456` - Invalid (too short)
