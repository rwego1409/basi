# New Float Management Flow

## ✅ Discarded Previous Flow

The old STK push navigation screen has been replaced with a **bottom sheet** modal approach.

### Previous Flow (❌ Discarded)
```
Float Screen → [STK Push Button] → STKPushTopupScreen (Full Screen)
```

---

## ✨ New Flow (✅ Implemented)

### 1. Float Screen UI
**File:** `lib/features/float/presentation/float_screen.dart`

Displays:
- **Current Float Balance** - Large card showing TSh amount
- **Top-up Button** - Opens bottom sheet modal
- **Recent Top-ups** - Only shows top-up transactions (type = `FloatTransactionType.topup`)
- **Transaction Status** - Shows: Pending, Completed, Failed, Cancelled
- **Time Display** - Shows relative time (e.g., "2h ago", "Just now")

```
┌─────────────────────────────────────┐
│        Float Management             │
├─────────────────────────────────────┤
│  ╔═══════════════════════════════╗  │
│  ║   Current Float               ║  │
│  ║   TSh 13,200,000.00           ║  │
│  ║   Available to book tickets   ║  │
│  ╚═══════════════════════════════╝  │
│                                     │
│  ┌─────────────────────────────────┐│
│  │  + Top-up Float        [BUTTON] ││
│  └─────────────────────────────────┘│
│                                     │
│  Recent Top-ups                    │
│  ┌─────────────────────────────────┐│
│  │ M-Pesa Top-up    [Completed]   ││
│  │ Today at 2:30 PM     +500,000  ││
│  └─────────────────────────────────┘│
│  ┌─────────────────────────────────┐│
│  │ Airtel Top-up    [Pending]      ││
│  │ Yesterday 4:15 PM  +1,000,000   ││
│  └─────────────────────────────────┘│
└─────────────────────────────────────┘
```

### 2. Bottom Sheet Modal (New)
**File:** `lib/features/float/presentation/float_topup_bottom_sheet.dart`

When user clicks "Top-up Float" button:

```
showModalBottomSheet(
  isScrollControlled: true,
  builder: (_) => FloatTopupBottomSheet()
)
```

Bottom sheet contains:
- **Payment Method Selection** - Dropdown with MNO options
  - M-Pesa (Safaricom)
  - Airtel Money
  - Vodacom M-Pesa
- **Phone Number Input** - With format validation
- **Amount Input** - With min/max validation
- **Quick Amount Buttons** - 100K, 500K, 1M TSh
- **Top-up Button** - Initiates payment

```
╔════════════════════════════════════╗
║           Top-up Float             ║
╠════════════════════════════════════╣
║                                    ║
║ Select Payment Method              ║
║ ┌──────────────────────────────┐  ║
║ │ M-Pesa (Safaricom)       [∨] │  ║
║ └──────────────────────────────┘  ║
║                                    ║
║ Phone Number                       ║
║ ┌──────────────────────────────┐  ║
║ │ +255754123456                │  ║
║ └──────────────────────────────┘  ║
║                                    ║
║ Amount (TSh)                       ║
║ ┌──────────────────────────────┐  ║
║ │ 500000                       │  ║
║ └──────────────────────────────┘  ║
║                                    ║
║ Quick Amount                       ║
║ ┌──────┐ ┌──────┐ ┌──────┐       ║
║ │ 100K │ │ 500K │ │  1M  │       ║
║ └──────┘ └──────┘ └──────┘       ║
║                                    ║
║ ┌──────────────────────────────┐  ║
║ │   Top-up Now      [BUTTON]   │  ║
║ └──────────────────────────────┘  ║
║ ┌──────────────────────────────┐  ║
║ │   Cancel          [BUTTON]   │  ║
║ └──────────────────────────────┘  ║
╚════════════════════════════════════╝
```

### 3. User Data Integration
**File:** `lib/features/auth/data/user_model.dart`

User model now includes:
```dart
class UserModel {
  final String id;
  final String name;
  final double floatBalance;
  final String agentId;      // ← NEW
  final String companyId;    // ← NEW
}
```

When top-up initiated:
```dart
// Get logged-in user from authControllerProvider
final user = ref.read(authControllerProvider).value;

// Pass agent & company IDs to backend
await MNOTopupService.initiateSTKPush(
  phoneNumber: phoneNumber,
  amount: amount,
  provider: provider,
  agentId: user.agentId,        // ← Fetched from logged-in user
  companyId: user.companyId,    // ← Fetched from logged-in user
);
```

### 4. Transaction Tracking
**File:** `lib/features/float/logic/float_transactions_provider.dart`

Manages top-up transactions:
```dart
// Watch recent top-up transactions
final transactions = ref.watch(recentTopupTransactionsProvider);

// Add new transaction on successful top-up
ref.read(floatTransactionsProvider.notifier).addTransaction(
  FloatTransaction(
    type: FloatTransactionType.topup,
    status: FloatTransactionStatus.completed,
    amount: amount,
    description: 'M-Pesa Top-up',
  ),
);
```

Transaction model includes:
- `type` - TopUp, Booking, Refund, Withdrawal
- `status` - Pending, Completed, Failed, Cancelled
- `amount` - TSh amount
- `timestamp` - When transaction occurred
- `description` - Human-readable description
- `referenceId` - Checkout request ID or booking ID

---

## 📊 Data Flow

```
┌──────────────────────────────────────────┐
│        Float Screen                      │
│  - Display current balance               │
│  - Show recent topups                    │
│  - Show Top-up Button                    │
└──────────────┬───────────────────────────┘
               │
               │ User clicks "Top-up Float"
               ↓
┌──────────────────────────────────────────┐
│   Bottom Sheet Modal Opens               │
│  - Get logged-in user (authController)   │
│  - User selects MNO, enters phone & amt  │
│  - Validates inputs                      │
└──────────────┬───────────────────────────┘
               │
               │ User clicks "Top-up Now"
               ↓
┌──────────────────────────────────────────┐
│   Call Backend API                       │
│   MNOTopupService.initiateSTKPush(       │
│     phoneNumber,                         │
│     amount,                              │
│     provider,                            │
│     agentId,      ← from user            │
│     companyId     ← from user            │
│   )                                      │
└──────────────┬───────────────────────────┘
               │
               ├─ Success ──────────────────────────┐
               │                                    │
               ↓                                    ↓
        ┌─────────────────────┐        ┌──────────────────────┐
        │ Update Float        │        │ Show Error Message   │
        │ Add Transaction     │        │ Keep Bottom Sheet    │
        │ Show Success        │        │ User can retry       │
        │ Auto-close Modal    │        └──────────────────────┘
        │ Return to Float Scr │
        └─────────────────────┘
               │
               ↓
        ┌─────────────────────┐
        │ Float Balance Syncs │
        │ Transactions Update │
        │ UI Refreshes        │
        └─────────────────────┘
```

---

## 🔧 Key Components

### 1. FloatScreen (Stateful)
- Shows balance card
- Shows recent top-up transactions only
- Has "Top-up Float" button
- Watches floatProvider and recentTopupTransactionsProvider
- Opens bottom sheet on button click

### 2. FloatTopupBottomSheet (ConsumerStateful)
- Takes phone, amount, MNO selection
- Gets user data via ref.read(authControllerProvider)
- Calls MNOTopupService with agentId and companyId
- Updates floatProvider on success
- Adds transaction to floatTransactionsProvider
- Auto-closes on success after 3 seconds

### 3. FloatTransactionModel
```dart
enum FloatTransactionType { topup, booking, refund, withdrawal }
enum FloatTransactionStatus { pending, completed, failed, cancelled }

class FloatTransaction {
  final String id;
  final String transactionId;
  final FloatTransactionType type;
  final FloatTransactionStatus status;
  final double amount;
  final DateTime timestamp;
  final String description;
  final String? referenceId;
}
```

### 4. FloatTransactionsProvider
- Manages list of transactions
- addTransaction() - Add new top-up
- updateTransactionStatus() - Update pending to completed
- getTopupTransactions() - Filter only top-ups
- recentTopupTransactionsProvider - Latest 5 top-ups

### 5. MNOTopupService (Updated)
Now requires:
```dart
static Future<Map<String, dynamic>> initiateSTKPush({
  required String phoneNumber,
  required double amount,
  required MNOProvider provider,
  required String agentId,      // ← NEW
  required String companyId,    // ← NEW
})
```

Backend payload now includes:
```json
{
  "phoneNumber": "+255754123456",
  "amount": 500000,
  "provider": "MPESA",
  "agentId": "AGENT_001",      // ← NEW
  "companyId": "COMPANY_001",  // ← NEW
  "timestamp": "2025-11-20T..."
}
```

---

## ✅ Implementation Complete

✅ Float Screen - Shows balance and recent top-ups only  
✅ Bottom Sheet - Modal for top-up with all inputs  
✅ User Data - AgentId and CompanyId in UserModel  
✅ Backend Integration - Pass user IDs with API request  
✅ Transaction Tracking - FloatTransactionModel & Provider  
✅ Status Display - Shows transaction status and time  
✅ Quick Amount Buttons - 100K, 500K, 1M TSh  
✅ Auto-close - Bottom sheet closes after successful top-up  
✅ Error Handling - Shows errors if validation fails  

---

## 📝 Files Created/Modified

**Created:**
- `lib/features/float/domain/float_transaction_model.dart` - Transaction model
- `lib/features/float/logic/float_transactions_provider.dart` - Transaction provider
- `lib/features/float/presentation/float_topup_bottom_sheet.dart` - Bottom sheet modal
- `lib/features/auth/data/user_model.dart` - Updated with agentId & companyId
- `lib/features/auth/data/auth_repository.dart` - Updated mock user data

**Modified:**
- `lib/features/float/presentation/float_screen.dart` - Complete rewrite
- `lib/features/float/data/mno_topup_service.dart` - Added agentId & companyId params
- `lib/features/float/presentation/stk_push_topup_screen.dart` - Updated to include defaults

---

## 🎯 User Journey

```
1. User on Float Screen
   ├─ See current balance: 13,200,000 TSh
   ├─ See recent top-ups (last 5)
   └─ See "Top-up Float" button

2. User clicks "Top-up Float"
   └─ Bottom sheet modal opens

3. In bottom sheet:
   ├─ Select MNO (M-Pesa, Airtel, Vodacom)
   ├─ Enter phone number (+255754123456 or 0754123456)
   ├─ Enter amount (or click quick button)
   └─ Click "Top-up Now"

4. System processes:
   ├─ Validates phone and amount
   ├─ Gets logged-in user (agentId, companyId)
   ├─ Calls backend API with all info
   └─ Backend initiates STK Push

5. Result:
   ├─ Success: Float updates, transaction added, modal closes
   └─ Error: Error shown, user can retry

6. Back to Float Screen:
   ├─ Balance updated automatically (Riverpod watch)
   ├─ New transaction appears in "Recent Top-ups"
   └─ Status shows as "Completed"
```
