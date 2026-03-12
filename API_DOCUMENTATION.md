# Bus Ticket System - Complete API Documentation

## Overview
This document provides a comprehensive guide to all API endpoints, data models, and integration requirements for the complete Bus Ticket System Flutter application (basi_poa).

**Base URL:** `https://api.yourdomain.com` (Replace with your actual backend URL)

---

## Table of Contents
1. [Role-Based Access Control](#role-based-access-control)
2. [Authentication](#authentication)
3. [User Management](#user-management)
4. [Trips & Routes](#trips--routes)
5. [Buses](#buses)
6. [Bookings](#bookings)
7. [Float Balance & Top-ups](#float-balance--top-ups)
8. [Luggage Tracking](#luggage-tracking)
9. [Transactions & Reports](#transactions--reports)
10. [Company Management](#company-management)
11. [Error Handling](#error-handling)

---

## Role-Based Access Control

### User Roles & Permissions

The system supports **5 primary roles** at the company level with hierarchical permissions:

#### 1. **Super Admin** (Company Level)
- **Access Level:** Full system access across all companies
- **Responsible For:** System oversight, multi-company management, global settings
- **Can Perform:**
  - Create/edit/delete companies
  - Create/manage company admins
  - View all trips, buses, bookings, luggage across all companies
  - Generate system-wide reports
  - Manage system settings and configurations
  - Access audit logs
  - Reset user passwords globally

**Permissions Array:**
```json
{
  "users": ["view_all", "create", "edit", "delete"],
  "companies": ["create", "edit", "delete", "view_all"],
  "trips": ["create", "edit", "delete", "view_all"],
  "buses": ["create", "edit", "delete", "view_all"],
  "bookings": ["view_all", "edit_status", "cancel_any"],
  "reports": ["view_all", "generate", "export"],
  "settings": ["manage_all"],
  "audit": ["view_all"]
}
```

---

#### 2. **Company Admin** (Company Level)
- **Access Level:** Full access within assigned company only
- **Responsible For:** Company operations, staff management, financial oversight
- **Can Perform:**
  - Manage all agents within their company
  - Create/edit company buses and trips
  - View all bookings, luggage, transactions for their company
  - Manage company float balance and top-ups
  - Generate company reports
  - Configure company settings
  - Approve/reject agent withdrawals
  - View company audit logs

**Permissions Array:**
```json
{
  "users": ["view_company", "create", "edit", "delete"],
  "trips": ["create", "edit", "delete", "view_company"],
  "buses": ["create", "edit", "delete", "view_company"],
  "bookings": ["view_company", "edit_status", "cancel_own"],
  "reports": ["view_company", "generate"],
  "float": ["view_company", "manage_balance", "approve_withdrawals"],
  "luggage": ["view_company"],
  "audit": ["view_company"]
}
```

---

#### 3. **Agent** (Individual User Level)
- **Access Level:** Own transactions and assigned company resources
- **Responsible For:** Booking sales, customer service, float top-ups
- **Can Perform:**
  - Search and view trips
  - Create bookings for customers
  - View own bookings and transactions
  - Top-up personal float balance
  - Request float withdrawals
  - Track own luggage shipments
  - View own transaction history
  - Update own profile

**Permissions Array:**
```json
{
  "trips": ["search", "view_company"],
  "buses": ["search", "view_company"],
  "bookings": ["create", "view_own", "cancel_own"],
  "float": ["view_own", "topup", "request_withdrawal"],
  "transactions": ["view_own"],
  "profile": ["view_own", "edit_own"],
  "luggage": ["create", "view_own", "track"]
}
```

---

#### 4. **Support Staff** (Company Level)
- **Access Level:** View-only access for customer support
- **Responsible For:** Customer inquiries, booking verification, complaint handling
- **Can Perform:**
  - Search trips and buses
  - View booking details (not create)
  - View luggage tracking information
  - Access customer contact information
  - Generate support reports
  - Cannot modify any data

**Permissions Array:**
```json
{
  "trips": ["search", "view_company"],
  "buses": ["search", "view_company"],
  "bookings": ["view_company"],
  "luggage": ["view_company", "track"],
  "reports": ["view_support"]
}
```

---

#### 5. **Financial Officer** (Company Level)
- **Access Level:** Financial data and transactions only
- **Responsible For:** Revenue tracking, float management, financial reports
- **Can Perform:**
  - View all transactions and financial data
  - Generate financial reports
  - View float balance and withdrawal requests
  - Approve/reject agent withdrawals
  - Export financial data
  - Cannot modify bookings or operational data

**Permissions Array:**
```json
{
  "transactions": ["view_company"],
  "float": ["view_company", "approve_withdrawals"],
  "reports": ["generate_financial", "export"],
  "bookings": ["view_company"]
}
```

---

### Company Structure

```
┌─ Super Admin (System Level)
│
├─ Company A
│  ├─ Company Admin
│  ├─ Financial Officer
│  ├─ Support Staff
│  └─ Agents (Multiple)
│
├─ Company B
│  ├─ Company Admin
│  ├─ Financial Officer
│  ├─ Support Staff
│  └─ Agents (Multiple)
│
└─ Company C
   ├─ Company Admin
   ├─ Financial Officer
   ├─ Support Staff
   └─ Agents (Multiple)
```

---

### Permission Enforcement

All API endpoints validate user permissions based on:
1. **User Role** - What type of user is making the request
2. **Company ID** - Which company they belong to
3. **Resource Ownership** - Whether they own/created the resource
4. **Specific Permission** - Does their role have permission for this action

**Example Permission Check:**
```dart
// Booking cancellation permission logic
bool canCancelBooking(User user, Booking booking) {
  if (user.role == 'SUPER_ADMIN') return true;
  
  if (user.role == 'COMPANY_ADMIN') {
    return user.companyId == booking.companyId;
  }
  
  if (user.role == 'AGENT') {
    return user.id == booking.createdBy && booking.companyId == user.companyId;
  }
  
  return false;
}
```

---

### JWT Token Payload

The authentication token includes role and company information:

```json
{
  "sub": "AG001",
  "name": "Agent One",
  "email": "agent@company.com",
  "role": "AGENT",
  "companyId": "COMPANY_001",
  "agentId": "AGENT_001",
  "permissions": ["bookings:create", "float:topup", "transactions:view_own"],
  "iat": 1700641800,
  "exp": 1700728200
}
```

---

### Company Information Model

```dart
class Company {
  final String id;
  final String name;
  final String registrationNumber;
  final String email;
  final String phone;
  final String address;
  final String city;
  final String country;
  final String contactPerson;
  final double commissionRate;        // Commission % from bookings
  final double accountBalance;        // Company's total balance
  final String status;                // active, suspended, inactive
  final DateTime createdAt;
  final DateTime? updatedAt;
}
```

### User Role Model

```dart
class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;                  // SUPER_ADMIN, COMPANY_ADMIN, AGENT, SUPPORT, FINANCIAL
  final String companyId;
  final String? agentId;              // Only for AGENT role
  final List<String> permissions;     // Specific permissions
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastLogin;
}
```

---

### Role-Based Endpoint Access

| Endpoint | Super Admin | Company Admin | Agent | Support | Financial |
|----------|:-----------:|:------------:|:-----:|:-------:|:---------:|
| `GET /api/users/profile` | ✓ | ✓ | ✓ | ✓ | ✓ |
| `GET /api/users` | ✓ | ✓* | ✗ | ✗ | ✗ |
| `POST /api/companies` | ✓ | ✗ | ✗ | ✗ | ✗ |
| `GET /api/companies` | ✓ | ✓* | ✗ | ✗ | ✗ |
| `GET /api/trips` | ✓ | ✓* | ✓* | ✓* | ✗ |
| `POST /api/trips` | ✓ | ✓* | ✗ | ✗ | ✗ |
| `GET /api/buses` | ✓ | ✓* | ✓* | ✓* | ✗ |
| `POST /api/buses` | ✓ | ✓* | ✗ | ✗ | ✗ |
| `POST /api/bookings` | ✓ | ✓* | ✓* | ✗ | ✗ |
| `GET /api/bookings` | ✓ | ✓* | ✓* | ✓* | ✓* |
| `DELETE /api/bookings/{id}` | ✓ | ✓* | ✓* | ✗ | ✗ |
| `POST /api/topup/initiate-stk-push` | ✓ | ✓* | ✓* | ✗ | ✗ |
| `GET /api/float/transactions` | ✓ | ✓* | ✓* | ✗ | ✓* |
| `POST /api/float/withdraw` | ✓ | ✓* | ✓* | ✗ | ✗ |
| `GET /api/luggage` | ✓ | ✓* | ✓* | ✓* | ✗ |
| `POST /api/reports/generate` | ✓ | ✓* | ✗ | ✗ | ✓* |
| `GET /api/admin/audit-logs` | ✓ | ✓* | ✗ | ✗ | ✗ |

**Legend:** ✓ = Full Access | ✓* = Company-Scoped Access | ✗ = No Access

---

### 403 Forbidden Response Example

When a user attempts to access unauthorized resources:

```json
{
  "success": false,
  "error": "Access Denied",
  "errorCode": "FORBIDDEN",
  "message": "Your role (AGENT) does not have permission to access company reports",
  "requiredRole": "COMPANY_ADMIN",
  "timestamp": "2025-11-22T10:30:00Z"
}
```

---

## Authentication

### 1. User Login
**Endpoint:** `POST /api/auth/login`

**Request Body:**
```json
{
  "username": "string",
  "password": "string"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "id": "AG001",
    "name": "Agent One",
    "email": "agent@company.com",
    "floatBalance": 100000,
    "agentId": "AGENT_001",
    "companyId": "COMPANY_001",
    "companyName": "SafariLink Ltd",
    "role": "AGENT",
    "permissions": ["bookings:create", "float:topup", "transactions:view_own"],
    "token": "jwt_token_here",
    "refreshToken": "refresh_token_here",
    "expiresIn": 86400
  }
}
```

**Response (401 Unauthorized):**
```json
{
  "success": false,
  "message": "Invalid credentials"
}
```

**Notes:**
- Store the JWT token in secure storage using `flutter_secure_storage`
- Include token in Authorization header for all authenticated endpoints: `Authorization: Bearer {token}`
- Token expiry should be handled with refresh token mechanism

---

### 2. User Logout
**Endpoint:** `POST /api/auth/logout`

**Headers:**
```
Authorization: Bearer {token}
Content-Type: application/json
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Logged out successfully"
}
```

**Notes:**
- Clear local storage and auth state on successful logout

---

## User Management

### 1. Get User Profile
**Endpoint:** `GET /api/users/profile`

**Headers:**
```
Authorization: Bearer {token}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "id": "AG001",
    "name": "Agent One",
    "email": "agent@company.com",
    "phone": "+255754123456",
    "agentId": "AGENT_001",
    "companyId": "COMPANY_001",
    "floatBalance": 100000,
    "totalBookings": 45,
    "totalRevenue": 500000,
    "accountStatus": "active",
    "createdAt": "2024-01-15T10:30:00Z"
  }
}
```

---

### 2. Update User Profile
**Endpoint:** `PUT /api/users/profile`

**Headers:**
```
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "name": "string",
  "email": "string",
  "phone": "string"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Profile updated successfully",
  "data": {
    "id": "AG001",
    "name": "Updated Name",
    "email": "newemail@company.com",
    "phone": "+255754123456"
  }
}
```

---

### 3. Get User Balance
**Endpoint:** `GET /api/users/balance`

**Headers:**
```
Authorization: Bearer {token}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "userId": "AG001",
    "floatBalance": 100000,
    "currency": "TSh",
    "lastUpdated": "2025-11-22T10:30:00Z"
  }
}
```

---

## Trips & Routes

### 1. Get All Available Trips
**Endpoint:** `GET /api/trips`

**Query Parameters:**
```
from=string         (departure city)
to=string           (destination city)
date=YYYY-MM-DD     (optional, default: today)
limit=number        (default: 20)
offset=number       (default: 0)
```

**Example Request:**
```
GET /api/trips?from=Dar es Salaam&to=Morogoro&date=2025-11-25&limit=20
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "trips": [
      {
        "id": 1,
        "from": "Dar es Salaam",
        "to": "Morogoro",
        "departure": "08:00 AM",
        "arrival": "11:30 AM",
        "distance": "195 km",
        "duration": "3h 30m",
        "busCount": 5,
        "lowestPrice": 15000
      },
      {
        "id": 2,
        "from": "Dar es Salaam",
        "to": "Morogoro",
        "departure": "02:00 PM",
        "arrival": "05:30 PM",
        "distance": "195 km",
        "duration": "3h 30m",
        "busCount": 3,
        "lowestPrice": 15000
      }
    ],
    "total": 2,
    "limit": 20,
    "offset": 0
  }
}
```

**Trip Model:**
```dart
class Trip {
  final int id;
  final String from;
  final String to;
  final String departure;
  final String arrival;
  final String distance;
  final String duration;
  final int busCount;
  final double lowestPrice;
}
```

---

### 2. Get Popular Routes
**Endpoint:** `GET /api/trips/popular-routes`

**Response (200 OK):**
```json
{
  "success": true,
  "data": [
    {
      "from": "Dar es Salaam",
      "to": "Morogoro",
      "tripCount": 150,
      "avgPrice": 15000
    },
    {
      "from": "Dar es Salaam",
      "to": "Dodoma",
      "tripCount": 120,
      "avgPrice": 25000
    }
  ]
}
```

---

## Buses

### 1. Get Buses for a Trip
**Endpoint:** `GET /api/trips/{tripId}/buses`

**Path Parameters:**
```
tripId=number   (the trip ID)
```

**Query Parameters:**
```
sort=price|rating   (optional, default: price)
filter=type         (optional: AC Sleeper, Non-AC Seater, etc.)
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "buses": [
      {
        "id": 101,
        "name": "Express Luxury",
        "company": "SafariLink Ltd",
        "type": "AC Sleeper",
        "seats": 45,
        "available": 12,
        "price": 18000,
        "rating": 4.8,
        "reviews": 245,
        "trip": "Dar - Morogoro",
        "tripId": "1",
        "departure": "08:00 AM",
        "arrival": "11:30 AM"
      },
      {
        "id": 102,
        "name": "City Cruiser",
        "company": "InterCity Bus Co",
        "type": "Non-AC Seater",
        "seats": 52,
        "available": 8,
        "price": 15000,
        "rating": 4.5,
        "reviews": 189,
        "trip": "Dar - Morogoro",
        "tripId": "1",
        "departure": "08:00 AM",
        "arrival": "11:30 AM"
      }
    ],
    "total": 2
  }
}
```

**Bus Model:**
```dart
class Bus {
  final int id;
  final String name;
  final String company;
  final String type;           // AC Sleeper, Non-AC Seater, etc.
  final int seats;
  final int available;
  final double price;
  final double rating;
  final int reviews;
  final String trip;
  final String tripId;
  final String departure;
  final String arrival;
}
```

---

### 2. Get Bus Details
**Endpoint:** `GET /api/buses/{busId}`

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "id": 101,
    "name": "Express Luxury",
    "company": "SafariLink Ltd",
    "type": "AC Sleeper",
    "seats": 45,
    "available": 12,
    "price": 18000,
    "rating": 4.8,
    "reviews": 245,
    "seatLayout": [
      {"seatNo": "A1", "status": "available"},
      {"seatNo": "A2", "status": "booked"},
      {"seatNo": "A3", "status": "available"}
    ],
    "amenities": ["AC", "WiFi", "USB Charging", "Toilet"],
    "companyPhone": "+255654321000",
    "companyEmail": "info@safarilink.com"
  }
}
```

---

### 3. Admin: Add New Bus
**Endpoint:** `POST /api/admin/buses`

**Headers:**
```
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "name": "New Express",
  "company": "SafariLink Ltd",
  "type": "AC Sleeper",
  "seats": 45,
  "price": 18000,
  "amenities": ["AC", "WiFi", "USB Charging"]
}
```

**Response (201 Created):**
```json
{
  "success": true,
  "message": "Bus added successfully",
  "data": {
    "id": 105,
    "name": "New Express",
    "company": "SafariLink Ltd",
    "type": "AC Sleeper",
    "seats": 45,
    "available": 45,
    "price": 18000
  }
}
```

---

## Bookings

### 1. Create Booking
**Endpoint:** `POST /api/bookings`

**Headers:**
```
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "busId": 101,
  "tripId": 1,
  "seatNumbers": ["A1", "A2"],
  "passengerCount": 2,
  "passengerDetails": [
    {
      "name": "John Doe",
      "age": 30,
      "idNumber": "ID12345",
      "phone": "+255754123456"
    },
    {
      "name": "Jane Doe",
      "age": 28,
      "idNumber": "ID12346",
      "phone": "+255754123457"
    }
  ],
  "paymentMethod": "float",
  "notes": "optional booking notes"
}
```

**Response (201 Created):**
```json
{
  "success": true,
  "message": "Booking created successfully",
  "data": {
    "id": "BK001",
    "busName": "Express Luxury",
    "from": "Dar es Salaam",
    "to": "Morogoro",
    "departDate": "2025-11-25",
    "departTime": "08:00 AM",
    "seatNo": "A1, A2",
    "totalAmount": 36000,
    "status": "confirmed",
    "passengerCount": 2,
    "createdAt": "2025-11-22T10:30:00Z",
    "bookingReference": "REF-BK001"
  }
}
```

**Booking Model:**
```dart
class Booking {
  final String id;
  final String busName;
  final String from;
  final String to;
  final String departDate;
  final String departTime;
  final String seatNo;
  final double totalAmount;
  final String status;           // confirmed, pending, completed, cancelled
  final int passengerCount;
  final DateTime createdAt;
}
```

---

### 2. Get All Bookings
**Endpoint:** `GET /api/bookings`

**Headers:**
```
Authorization: Bearer {token}
```

**Query Parameters:**
```
status=string       (optional: confirmed, pending, completed, cancelled)
limit=number        (default: 20)
offset=number       (default: 0)
sort=date|status    (optional, default: date desc)
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "bookings": [
      {
        "id": "BK001",
        "busName": "Express Luxury",
        "from": "Dar es Salaam",
        "to": "Morogoro",
        "departDate": "2025-11-25",
        "departTime": "08:00 AM",
        "seatNo": "A1, A2",
        "totalAmount": 36000,
        "status": "confirmed",
        "passengerCount": 2,
        "createdAt": "2025-11-22T10:30:00Z"
      }
    ],
    "total": 1,
    "limit": 20,
    "offset": 0
  }
}
```

---

### 3. Get Booking Details
**Endpoint:** `GET /api/bookings/{bookingId}`

**Headers:**
```
Authorization: Bearer {token}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "id": "BK001",
    "busName": "Express Luxury",
    "from": "Dar es Salaam",
    "to": "Morogoro",
    "departDate": "2025-11-25",
    "departTime": "08:00 AM",
    "seatNo": "A1, A2",
    "totalAmount": 36000,
    "status": "confirmed",
    "passengerCount": 2,
    "createdAt": "2025-11-22T10:30:00Z",
    "passengers": [
      {
        "name": "John Doe",
        "age": 30,
        "idNumber": "ID12345",
        "phone": "+255754123456"
      }
    ],
    "busDetails": {
      "company": "SafariLink Ltd",
      "type": "AC Sleeper",
      "amenities": ["AC", "WiFi", "USB Charging"]
    },
    "paymentDetails": {
      "method": "float",
      "status": "paid",
      "paidAt": "2025-11-22T10:30:00Z"
    }
  }
}
```

---

### 4. Update Booking Status
**Endpoint:** `PUT /api/bookings/{bookingId}/status`

**Headers:**
```
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "status": "completed"
}
```

**Valid Statuses:** `confirmed`, `pending`, `completed`, `cancelled`

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Booking status updated successfully",
  "data": {
    "id": "BK001",
    "status": "completed"
  }
}
```

---

### 5. Cancel Booking
**Endpoint:** `DELETE /api/bookings/{bookingId}`

**Headers:**
```
Authorization: Bearer {token}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Booking cancelled successfully",
  "data": {
    "id": "BK001",
    "status": "cancelled",
    "refundAmount": 36000,
    "refundStatus": "processing"
  }
}
```

---

## Float Balance & Top-ups

### 1. Initiate STK Push (Mobile Money Top-up)
**Endpoint:** `POST /api/topup/initiate-stk-push`

**Headers:**
```
Content-Type: application/json
Accept: application/json
```

**Request Body:**
```json
{
  "phoneNumber": "+255754123456",
  "amount": 50000,
  "provider": "MPESA",
  "agentId": "AGENT_001",
  "companyId": "COMPANY_001",
  "timestamp": "2025-11-22T10:30:00.000Z"
}
```

**Valid Providers:** `MPESA`, `AIRTEL_MONEY`, `VODACOM_MPESA`

**Response (200/201 Success):**
```json
{
  "success": true,
  "message": "STK Push initiated successfully",
  "checkoutRequestID": "ws_CO_1234567890",
  "amount": 50000,
  "provider": "MPESA",
  "phoneNumber": "+255754123456",
  "timestamp": "2025-11-22T10:30:00Z"
}
```

**Response (400 Bad Request):**
```json
{
  "success": false,
  "error": "Invalid phone number. Use format: 255XXXXXXXXX or +255XXXXXXXXX"
}
```

**Response (402 Payment Required):**
```json
{
  "success": false,
  "error": "STK Push failed. User cancelled or invalid credentials."
}
```

**Phone Number Formats Accepted:**
- `+255754123456`
- `255754123456`
- `0754123456` (converted to +255754123456)

**Amount Limits:**
- Minimum: 100 TSh
- Maximum: 100,000,000 TSh

---

### 2. Check Payment Status
**Endpoint:** `GET /api/topup/check-payment-status`

**Headers:**
```
Content-Type: application/json
```

**Query Parameters:**
```
checkoutRequestID=string    (required)
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "checkoutRequestID": "ws_CO_1234567890",
    "status": "completed",
    "amount": 50000,
    "provider": "MPESA",
    "phoneNumber": "+255754123456",
    "resultCode": "0",
    "resultDescription": "The service request has been successfully received for processing.",
    "timestamp": "2025-11-22T10:30:00Z"
  }
}
```

**Valid Statuses:** `pending`, `completed`, `failed`, `cancelled`

---

### 3. Get Float Transactions
**Endpoint:** `GET /api/float/transactions`

**Headers:**
```
Authorization: Bearer {token}
```

**Query Parameters:**
```
type=string         (optional: topup, booking, refund, withdrawal)
status=string       (optional: pending, completed, failed, cancelled)
limit=number        (default: 20)
offset=number       (default: 0)
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "transactions": [
      {
        "id": "TXN001",
        "transactionId": "STK_12345",
        "type": "topup",
        "status": "completed",
        "amount": 50000,
        "timestamp": "2025-11-22T10:30:00Z",
        "description": "Float Top-up via M-Pesa",
        "referenceId": null
      },
      {
        "id": "TXN002",
        "transactionId": "BK_001",
        "type": "booking",
        "status": "completed",
        "amount": 36000,
        "timestamp": "2025-11-22T11:00:00Z",
        "description": "Bus Ticket Booking",
        "referenceId": "BK001"
      }
    ],
    "total": 2,
    "limit": 20,
    "offset": 0
  }
}
```

**FloatTransaction Model:**
```dart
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
  final String? referenceId;
}
```

---

### 4. Withdraw Float
**Endpoint:** `POST /api/float/withdraw`

**Headers:**
```
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "amount": 50000,
  "bankAccount": "123456789",
  "bankName": "CRDB Bank",
  "accountHolder": "Agent One"
}
```

**Response (201 Created):**
```json
{
  "success": true,
  "message": "Withdrawal request submitted successfully",
  "data": {
    "id": "WD001",
    "amount": 50000,
    "status": "pending",
    "estimatedTime": "3-5 business days",
    "requestDate": "2025-11-22T10:30:00Z"
  }
}
```

---

## Luggage Tracking

### 1. Book Luggage
**Endpoint:** `POST /api/luggage`

**Headers:**
```
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "sender": "John Doe",
  "senderPhone": "+255754123456",
  "receiver": "Jane Doe",
  "receiverPhone": "+255754123457",
  "description": "2 boxes of clothes",
  "weight": "15 kg",
  "value": "500000",
  "route": "Dar es Salaam to Morogoro",
  "departure": "2025-11-25 08:00 AM",
  "arrival": "2025-11-25 11:30 AM"
}
```

**Response (201 Created):**
```json
{
  "success": true,
  "message": "Luggage booked successfully",
  "data": {
    "id": "LUG001",
    "reference": "LUG-2025-001",
    "sender": "John Doe",
    "senderPhone": "+255754123456",
    "receiver": "Jane Doe",
    "receiverPhone": "+255754123457",
    "description": "2 boxes of clothes",
    "weight": "15 kg",
    "value": "500000",
    "route": "Dar es Salaam to Morogoro",
    "departure": "2025-11-25 08:00 AM",
    "arrival": "2025-11-25 11:30 AM",
    "status": "booked",
    "createdDate": "2025-11-22"
  }
}
```

---

### 2. Track Luggage
**Endpoint:** `GET /api/luggage/{luggageId}`

**Headers:**
```
Authorization: Bearer {token}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "id": "LUG001",
    "reference": "LUG-2025-001",
    "sender": "John Doe",
    "senderPhone": "+255754123456",
    "receiver": "Jane Doe",
    "receiverPhone": "+255754123457",
    "description": "2 boxes of clothes",
    "weight": "15 kg",
    "value": "500000",
    "route": "Dar es Salaam to Morogoro",
    "departure": "2025-11-25 08:00 AM",
    "arrival": "2025-11-25 11:30 AM",
    "status": "in_transit",
    "statusColorHex": 16711680,
    "createdDate": "2025-11-22",
    "deliveredDate": null,
    "history": [
      {
        "time": "08:00 AM",
        "location": "Dar es Salaam Terminal",
        "status": "Picked up",
        "iconName": "check_circle"
      },
      {
        "time": "09:30 AM",
        "location": "Chalinze",
        "status": "In Transit",
        "iconName": "local_shipping"
      }
    ]
  }
}
```

**Luggage Model:**
```dart
class Luggage {
  final String id;
  final String reference;
  final String sender;
  final String senderPhone;
  final String receiver;
  final String receiverPhone;
  final String description;
  final String weight;
  final String value;
  final String route;
  final String departure;
  final String arrival;
  final String status;
  final int statusColorHex;
  final String createdDate;
  final String? deliveredDate;
  final List<TrackingEntry> history;
}

class TrackingEntry {
  final String time;
  final String location;
  final String status;
  final String iconName;
}
```

**Valid Statuses:** `booked`, `picked_up`, `in_transit`, `at_destination`, `delivered`, `cancelled`

---

### 3. Get User's Luggage
**Endpoint:** `GET /api/luggage`

**Headers:**
```
Authorization: Bearer {token}
```

**Query Parameters:**
```
status=string   (optional: booked, picked_up, in_transit, delivered, cancelled)
limit=number    (default: 20)
offset=number   (default: 0)
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "luggage": [
      {
        "id": "LUG001",
        "reference": "LUG-2025-001",
        "sender": "John Doe",
        "senderPhone": "+255754123456",
        "receiver": "Jane Doe",
        "receiverPhone": "+255754123457",
        "description": "2 boxes of clothes",
        "weight": "15 kg",
        "value": "500000",
        "route": "Dar es Salaam to Morogoro",
        "departure": "2025-11-25 08:00 AM",
        "arrival": "2025-11-25 11:30 AM",
        "status": "in_transit",
        "statusColorHex": 16711680,
        "createdDate": "2025-11-22"
      }
    ],
    "total": 1,
    "limit": 20,
    "offset": 0
  }
}
```

---

## Transactions & Reports

### 1. Get Agent Statistics
**Endpoint:** `GET /api/agent/statistics`

**Headers:**
```
Authorization: Bearer {token}
```

**Query Parameters:**
```
period=today|week|month|year   (default: month)
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "totalBookings": 125,
    "totalRevenue": 3500000,
    "averageBookingValue": 28000,
    "totalTopups": 45,
    "topupRevenue": 2000000,
    "currentBalance": 1500000,
    "period": "month"
  }
}
```

---

### 2. Get Dashboard Data
**Endpoint:** `GET /api/dashboard`

**Headers:**
```
Authorization: Bearer {token}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "user": {
      "id": "AG001",
      "name": "Agent One",
      "floatBalance": 100000
    },
    "statistics": {
      "totalBookings": 45,
      "totalRevenue": 500000,
      "pendingBookings": 3,
      "upcomingTrips": 5
    },
    "recentBookings": [
      {
        "id": "BK001",
        "busName": "Express Luxury",
        "from": "Dar es Salaam",
        "to": "Morogoro",
        "totalAmount": 36000,
        "status": "confirmed"
      }
    ],
    "recentTransactions": [
      {
        "id": "TXN001",
        "type": "topup",
        "amount": 50000,
        "status": "completed",
        "timestamp": "2025-11-22T10:30:00Z"
      }
    ]
  }
}
```

---

### 3. Generate Report
**Endpoint:** `POST /api/reports/generate`

**Headers:**
```
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "reportType": "bookings|topups|revenue",
  "startDate": "2025-11-01",
  "endDate": "2025-11-30",
  "format": "pdf|csv|json"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Report generated successfully",
  "data": {
    "reportId": "RPT001",
    "downloadUrl": "https://api.yourdomain.com/reports/download/RPT001",
    "generatedAt": "2025-11-22T10:30:00Z"
  }
}
```

---

## Company Management

### 1. Get All Companies (Super Admin Only)
**Endpoint:** `GET /api/companies`

**Headers:**
```
Authorization: Bearer {token}
```

**Query Parameters:**
```
status=active|suspended|inactive   (optional)
limit=number                       (default: 20)
offset=number                      (default: 0)
```

**Required Role:** `SUPER_ADMIN`

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "companies": [
      {
        "id": "COMPANY_001",
        "name": "SafariLink Ltd",
        "registrationNumber": "REG123456",
        "email": "admin@safarilink.com",
        "phone": "+255654321000",
        "address": "123 Main Street",
        "city": "Dar es Salaam",
        "country": "Tanzania",
        "contactPerson": "John Admin",
        "commissionRate": 5.0,
        "accountBalance": 5000000,
        "status": "active",
        "createdAt": "2024-01-15T10:30:00Z",
        "updatedAt": "2025-11-22T10:30:00Z"
      }
    ],
    "total": 1,
    "limit": 20,
    "offset": 0
  }
}
```

---

### 2. Create Company (Super Admin Only)
**Endpoint:** `POST /api/companies`

**Headers:**
```
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "name": "New Bus Company",
  "registrationNumber": "REG789012",
  "email": "admin@newbus.com",
  "phone": "+255654321111",
  "address": "456 Market Street",
  "city": "Mbeya",
  "country": "Tanzania",
  "contactPerson": "Jane Admin",
  "commissionRate": 5.0
}
```

**Required Role:** `SUPER_ADMIN`

**Response (201 Created):**
```json
{
  "success": true,
  "message": "Company created successfully",
  "data": {
    "id": "COMPANY_002",
    "name": "New Bus Company",
    "registrationNumber": "REG789012",
    "email": "admin@newbus.com",
    "phone": "+255654321111",
    "address": "456 Market Street",
    "city": "Mbeya",
    "country": "Tanzania",
    "contactPerson": "Jane Admin",
    "commissionRate": 5.0,
    "accountBalance": 0,
    "status": "active",
    "createdAt": "2025-11-22T10:30:00Z"
  }
}
```

---

### 3. Get Company Details (Company Admin)
**Endpoint:** `GET /api/companies/{companyId}`

**Headers:**
```
Authorization: Bearer {token}
```

**Required Role:** `SUPER_ADMIN` or `COMPANY_ADMIN` (of that company)

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "id": "COMPANY_001",
    "name": "SafariLink Ltd",
    "registrationNumber": "REG123456",
    "email": "admin@safarilink.com",
    "phone": "+255654321000",
    "address": "123 Main Street",
    "city": "Dar es Salaam",
    "country": "Tanzania",
    "contactPerson": "John Admin",
    "commissionRate": 5.0,
    "accountBalance": 5000000,
    "status": "active",
    "statistics": {
      "totalAgents": 15,
      "totalTrips": 120,
      "totalBuses": 45,
      "totalBookings": 3500,
      "totalRevenue": 25000000,
      "totalTopups": 5000,
      "pendingWithdrawals": 2
    },
    "createdAt": "2024-01-15T10:30:00Z",
    "updatedAt": "2025-11-22T10:30:00Z"
  }
}
```

---

### 4. Update Company (Super Admin Only)
**Endpoint:** `PUT /api/companies/{companyId}`

**Headers:**
```
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "name": "Updated Company Name",
  "email": "newemail@safarilink.com",
  "phone": "+255654321222",
  "contactPerson": "Updated Admin",
  "commissionRate": 6.0,
  "status": "active"
}
```

**Required Role:** `SUPER_ADMIN`

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Company updated successfully",
  "data": {
    "id": "COMPANY_001",
    "name": "Updated Company Name",
    "email": "newemail@safarilink.com",
    "phone": "+255654321222",
    "contactPerson": "Updated Admin",
    "commissionRate": 6.0,
    "status": "active",
    "updatedAt": "2025-11-22T11:00:00Z"
  }
}
```

---

### 5. List Company Users (Company Admin)
**Endpoint:** `GET /api/companies/{companyId}/users`

**Headers:**
```
Authorization: Bearer {token}
```

**Query Parameters:**
```
role=AGENT|COMPANY_ADMIN|SUPPORT|FINANCIAL   (optional)
status=active|inactive                        (optional)
limit=number                                  (default: 20)
offset=number                                 (default: 0)
```

**Required Role:** `SUPER_ADMIN` or `COMPANY_ADMIN` (of that company)

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "users": [
      {
        "id": "AG001",
        "name": "Agent One",
        "email": "agent1@safarilink.com",
        "phone": "+255754123456",
        "role": "AGENT",
        "companyId": "COMPANY_001",
        "agentId": "AGENT_001",
        "isActive": true,
        "totalBookings": 150,
        "totalRevenue": 500000,
        "createdAt": "2024-06-01T10:30:00Z",
        "lastLogin": "2025-11-22T09:30:00Z"
      },
      {
        "id": "CA001",
        "name": "Company Admin",
        "email": "admin@safarilink.com",
        "phone": "+255654321000",
        "role": "COMPANY_ADMIN",
        "companyId": "COMPANY_001",
        "isActive": true,
        "createdAt": "2024-01-15T10:30:00Z",
        "lastLogin": "2025-11-22T10:00:00Z"
      }
    ],
    "total": 15,
    "limit": 20,
    "offset": 0
  }
}
```

---

### 6. Create User (Company Admin or Super Admin)
**Endpoint:** `POST /api/companies/{companyId}/users`

**Headers:**
```
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "name": "New Agent",
  "email": "newagent@safarilink.com",
  "phone": "+255754999999",
  "role": "AGENT",
  "password": "SecurePassword123!"
}
```

**Required Role:** `SUPER_ADMIN` or `COMPANY_ADMIN` (of that company)

**Valid Roles:** `AGENT`, `SUPPORT`, `FINANCIAL`
(Only SUPER_ADMIN can create COMPANY_ADMIN)

**Response (201 Created):**
```json
{
  "success": true,
  "message": "User created successfully",
  "data": {
    "id": "AG016",
    "name": "New Agent",
    "email": "newagent@safarilink.com",
    "phone": "+275754999999",
    "role": "AGENT",
    "companyId": "COMPANY_001",
    "agentId": "AGENT_016",
    "isActive": true,
    "createdAt": "2025-11-22T10:30:00Z"
  }
}
```

---

### 7. Deactivate/Activate User (Company Admin)
**Endpoint:** `PUT /api/companies/{companyId}/users/{userId}/status`

**Headers:**
```
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "isActive": false,
  "reason": "optional deactivation reason"
}
```

**Required Role:** `SUPER_ADMIN` or `COMPANY_ADMIN`

**Response (200 OK):**
```json
{
  "success": true,
  "message": "User status updated successfully",
  "data": {
    "id": "AG001",
    "name": "Agent One",
    "isActive": false,
    "deactivatedAt": "2025-11-22T10:30:00Z",
    "reason": "optional deactivation reason"
  }
}
```

---

### 8. Get Company Financial Summary (Financial Officer)
**Endpoint:** `GET /api/companies/{companyId}/financial-summary`

**Headers:**
```
Authorization: Bearer {token}
```

**Query Parameters:**
```
startDate=YYYY-MM-DD   (optional)
endDate=YYYY-MM-DD     (optional)
```

**Required Role:** `SUPER_ADMIN`, `COMPANY_ADMIN`, or `FINANCIAL`

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "period": {
      "startDate": "2025-11-01",
      "endDate": "2025-11-22"
    },
    "revenue": {
      "bookingRevenue": 12500000,
      "topupRevenue": 5000000,
      "otherRevenue": 500000,
      "totalRevenue": 18000000
    },
    "expenses": {
      "commissionPaid": 900000,
      "refundsIssued": 200000,
      "withdrawalsApproved": 1000000,
      "totalExpenses": 2100000
    },
    "balance": {
      "previousBalance": 3000000,
      "currentBalance": 18900000,
      "netChange": 15900000
    },
    "transactions": {
      "totalBookings": 250,
      "totalTopups": 85,
      "totalRefunds": 5,
      "totalWithdrawals": 12
    }
  }
}
```

---

### 9. Approve Withdrawal Request (Company Admin/Financial Officer)
**Endpoint:** `POST /api/companies/{companyId}/withdrawals/{withdrawalId}/approve`

**Headers:**
```
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "approvalNotes": "Withdrawal approved",
  "processingMethod": "bank_transfer"
}
```

**Required Role:** `SUPER_ADMIN`, `COMPANY_ADMIN`, or `FINANCIAL`

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Withdrawal approved successfully",
  "data": {
    "id": "WD001",
    "userId": "AG001",
    "userName": "Agent One",
    "amount": 50000,
    "status": "approved",
    "approvedAt": "2025-11-22T10:30:00Z",
    "approvedBy": "CA001",
    "estimatedProcessingTime": "3-5 business days"
  }
}
```

---

### 10. Get Audit Logs (Company Admin)
**Endpoint:** `GET /api/companies/{companyId}/audit-logs`

**Headers:**
```
Authorization: Bearer {token}
```

**Query Parameters:**
```
action=login|create|update|delete   (optional)
userId=string                       (optional)
startDate=YYYY-MM-DD               (optional)
endDate=YYYY-MM-DD                 (optional)
limit=number                        (default: 50)
offset=number                       (default: 0)
```

**Required Role:** `SUPER_ADMIN` or `COMPANY_ADMIN`

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "logs": [
      {
        "id": "LOG001",
        "userId": "AG001",
        "userName": "Agent One",
        "action": "create",
        "resource": "booking",
        "resourceId": "BK001",
        "details": "Created booking for 2 passengers",
        "ipAddress": "192.168.1.100",
        "timestamp": "2025-11-22T10:30:00Z"
      },
      {
        "id": "LOG002",
        "userId": "CA001",
        "userName": "Company Admin",
        "action": "update",
        "resource": "user",
        "resourceId": "AG001",
        "details": "Updated user permissions",
        "ipAddress": "192.168.1.101",
        "timestamp": "2025-11-22T10:45:00Z"
      }
    ],
    "total": 2,
    "limit": 50,
    "offset": 0
  }
}
```

---

## Error Handling

### Standard Error Response Format
All error responses follow this structure:

```json
{
  "success": false,
  "error": "Error message",
  "errorCode": "ERROR_CODE",
  "details": {
    "field": "error details"
  },
  "timestamp": "2025-11-22T10:30:00Z"
}
```

### HTTP Status Codes

| Code | Meaning | Example |
|------|---------|---------|
| 200 | OK | Successful GET/PUT request |
| 201 | Created | Successful POST request |
| 400 | Bad Request | Invalid input parameters |
| 401 | Unauthorized | Missing or invalid token |
| 403 | Forbidden | Insufficient permissions |
| 404 | Not Found | Resource not found |
| 409 | Conflict | Duplicate entry or conflicting data |
| 422 | Unprocessable Entity | Validation error |
| 500 | Internal Server Error | Server error |
| 503 | Service Unavailable | Server temporarily unavailable |

### Common Error Codes

```
AUTH_FAILED                    - Authentication failed
INVALID_TOKEN                  - Token is invalid or expired
TOKEN_EXPIRED                  - Token has expired
REFRESH_TOKEN_INVALID          - Refresh token is invalid
USER_NOT_FOUND                 - User does not exist
COMPANY_NOT_FOUND              - Company does not exist
INSUFFICIENT_BALANCE           - Not enough float balance
BOOKING_FAILED                 - Booking creation failed
INVALID_PHONE                  - Phone number format is invalid
STK_PUSH_FAILED                - STK Push initiation failed
DUPLICATE_BOOKING              - User already booked this trip
TRIP_NOT_FOUND                 - Trip does not exist
BUS_NOT_FOUND                  - Bus does not exist
SEAT_UNAVAILABLE               - Selected seat is not available
FORBIDDEN                      - Access denied, insufficient permissions
INSUFFICIENT_PERMISSIONS       - User role lacks required permission
COMPANY_MISMATCH               - User does not belong to this company
RESOURCE_NOT_ACCESSIBLE        - User cannot access this resource
ADMIN_ONLY                     - This action requires admin privileges
INVALID_ROLE                   - Invalid role specified
USER_INACTIVE                  - User account is inactive
COMPANY_INACTIVE               - Company account is suspended or inactive
WITHDRAWAL_PENDING_APPROVAL    - Cannot perform action, withdrawal pending
EXCEEDS_DAILY_LIMIT            - Transaction exceeds daily limit
RATE_LIMIT_EXCEEDED            - Too many requests, try again later
```

---

### Role-Based Error Examples

**Example 1: Agent trying to view all companies (requires SUPER_ADMIN)**
```json
{
  "success": false,
  "error": "Forbidden",
  "errorCode": "INSUFFICIENT_PERMISSIONS",
  "message": "Your role (AGENT) cannot access this resource. Required role: SUPER_ADMIN",
  "requiredRole": "SUPER_ADMIN",
  "userRole": "AGENT",
  "timestamp": "2025-11-22T10:30:00Z"
}
```

**Example 2: Support staff trying to create a booking (read-only access)**
```json
{
  "success": false,
  "error": "Forbidden",
  "errorCode": "INSUFFICIENT_PERMISSIONS",
  "message": "Your role (SUPPORT) does not have permission to create bookings",
  "requiredPermission": "bookings:create",
  "timestamp": "2025-11-22T10:30:00Z"
}
```

**Example 3: Agent from Company A trying to access Company B resources (company mismatch)**
```json
{
  "success": false,
  "error": "Forbidden",
  "errorCode": "COMPANY_MISMATCH",
  "message": "You do not belong to this company",
  "userCompanyId": "COMPANY_001",
  "requestedCompanyId": "COMPANY_002",
  "timestamp": "2025-11-22T10:30:00Z"
}
```

---

## Data Models Summary

### UserModel
```dart
class UserModel {
  final String id;
  final String name;
  final double floatBalance;
  final String agentId;
  final String companyId;
}
```

### Trip
```dart
class Trip {
  final int id;
  final String from;
  final String to;
  final String departure;
  final String arrival;
  final String distance;
  final String duration;
  final int busCount;
  final double lowestPrice;
}
```

### Bus
```dart
class Bus {
  final int id;
  final String name;
  final String company;
  final String type;
  final int seats;
  final int available;
  final double price;
  final double rating;
  final int reviews;
  final String trip;
  final String tripId;
  final String departure;
  final String arrival;
}
```

### Booking
```dart
class Booking {
  final String id;
  final String busName;
  final String from;
  final String to;
  final String departDate;
  final String departTime;
  final String seatNo;
  final double totalAmount;
  final String status;
  final int passengerCount;
  final DateTime createdAt;
}
```

### Luggage
```dart
class Luggage {
  final String id;
  final String reference;
  final String sender;
  final String senderPhone;
  final String receiver;
  final String receiverPhone;
  final String description;
  final String weight;
  final String value;
  final String route;
  final String departure;
  final String arrival;
  final String status;
  final int statusColorHex;
  final String createdDate;
  final String? deliveredDate;
  final List<TrackingEntry> history;
}
```

### FloatTransaction
```dart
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

---

## Authentication Flow Diagram

```
1. User Login
   ├─ POST /api/auth/login
   └─ Receive JWT token

2. Store Token
   ├─ Save to flutter_secure_storage
   └─ Set as default header

3. Authenticated Requests
   ├─ Include "Authorization: Bearer {token}"
   └─ Proceed with API calls

4. Token Expiry
   ├─ Catch 401 response
   ├─ Refresh token or re-login
   └─ Retry request

5. Logout
   ├─ POST /api/auth/logout
   ├─ Clear stored token
   └─ Redirect to login
```

---

## Implementation Checklist

- [ ] Set up backend base URL in `mno_topup_service.dart`
- [ ] Implement authentication with JWT tokens
- [ ] Create API service class for centralized HTTP requests
- [ ] Implement all trip endpoints
- [ ] Implement all bus endpoints
- [ ] Implement booking endpoints with proper state management
- [ ] Integrate float balance top-up with mobile money providers
- [ ] Implement luggage tracking with real-time updates
- [ ] Add proper error handling and user feedback
- [ ] Implement secure token storage
- [ ] Add network connectivity checks
- [ ] Test all endpoints with mock data
- [ ] Implement pagination for list endpoints
- [ ] Add request/response logging for debugging
- [ ] Implement offline mode with local caching

---

## Testing Recommendations

1. **Unit Tests**: Test repository methods with mock HTTP responses
2. **Integration Tests**: Test complete user flows (login → booking → payment)
3. **Widget Tests**: Test UI components with mock data providers
4. **API Testing**: Use Postman/Insomnia for endpoint validation
5. **Performance Testing**: Load test with high volume of requests
6. **Security Testing**: Validate token handling and data encryption

---

## Security Considerations

1. **HTTPS Only**: All endpoints must use HTTPS
2. **Token Management**: Store JWT tokens in secure storage
3. **Input Validation**: Validate all user inputs before sending
4. **Rate Limiting**: Implement rate limiting to prevent abuse
5. **Data Encryption**: Encrypt sensitive data at rest
6. **Phone Number Validation**: Validate before sending to backend
7. **PCI Compliance**: If storing card data, ensure PCI DSS compliance

---

## Deployment Notes

- Update `_baseUrl` in `mno_topup_service.dart` with production API URL
- Configure environment variables for different environments (dev, staging, prod)
- Set up proper logging and monitoring
- Implement analytics tracking
- Configure push notifications for booking and delivery updates
- Set up database backups and recovery procedures

---

**Last Updated:** November 22, 2025
**Version:** 1.0
**Maintained By:** Bus Ticket System Development Team
