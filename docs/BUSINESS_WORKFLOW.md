# Kaksekar Business Workflow Documentation

## Overview
This document describes the complete business workflows for the Kaksekar agricultural marketplace, covering all transaction types, state transitions, and business rules.

---

## 1. Core Business Workflow: End-to-End Transaction

### 1.1 Happy Path (Complete Transaction)

```mermaid
sequenceDiagram
    participant B as Buyer
    participant F as Farmer
    participant S as System
    participant P as Payment Provider (TEST)

    B->>S: Browse marketplace, filter, search
    B->>S: View product details
    B->>S: Submit order request (productId, quantity)
    S->>S: Create order (status=REQUESTED)
    S->>F: Notify new order request
    F->>S: View order details
    F->>S: Accept order
    S->>S: Reserve inventory (available_qty -= qty, reserved_qty += qty)
    S->>S: Update order status=ACCEPTED
    F->>S: Prepare produce
    F->>S: Deliver produce
    F->>S: Confirm delivered quantity
    S->>S: Create/update delivery record (farmer_confirmed_at)
    S->>B: Notify delivery confirmation needed
    B->>S: Confirm same delivered quantity
    S->>S: Update delivery (buyer_confirmed_at)
    S->>S: Both confirmed → settle delivery
    S->>S: available_qty += (accepted - delivered), reserved_qty -= accepted
    S->>S: Calculate final_total = delivered_qty × agreed_unit_price
    S->>S: Update order status=AWAITING_PAYMENT
    S->>B: Provide KHQR TEST payment instructions (amount, currency, reference)
    B->>P: Make TEST payment (simulated)
    B->>S: Report payment reference
    S->>S: Create payment (status=REPORTED)
    Admin/Verifier->>S: Verify payment against trusted record
    S->>S: Verify: reference, amount, currency, order all match
    S->>S: Update payment status=VERIFIED
    S->>S: Update order status=COMPLETED
    S->>F: Notify payment verified
    S->>B: Notify order completed
```

### 1.2 Alternative Flows

#### Order Declined by Farmer
```
REQUESTED → (Farmer declines) → DECLINED
  → Inventory unchanged
  → Buyer notified
```

#### Order Cancelled by Buyer (Before Acceptance)
```
REQUESTED → (Buyer cancels) → CANCELLED
  → Inventory unchanged
  → Farmer notified
```

#### Order Cancelled by Buyer (After Acceptance)
```
ACCEPTED → (Buyer cancels) → CANCELLED
  → Inventory released (available_qty += reserved, reserved_qty = 0)
  → Farmer notified
```

#### Order Cancelled by Farmer (After Acceptance)
```
ACCEPTED → (Farmer cancels) → CANCELLED
  → Inventory released
  → Buyer notified
```

#### Delivery Quantity Disagreement
```
ACCEPTED → Farmer confirms qty X
         → Buyer confirms qty Y (Y ≠ X)
         → Delivery reset, both must re-confirm
         → No payment instructions until mutual agreement
```

#### Payment Reporting Issues
```
AWAITING_PAYMENT → Buyer reports reference
                → Payment status=REPORTED
                → Verification: MISMATCH (amount/currency/order/ref)
                → Payment status=FAILED
                → Buyer can re-report with corrected details
```

#### Payment Expiry
```
AWAITING_PAYMENT → Payment expires (24h default)
                → Payment status=EXPIRED
                → Order remains AWAITING_PAYMENT
                → Buyer can request new payment instructions
```

---

## 2. Inventory Workflow

### 2.1 Stock States
```
Initial Stock (available_qty set at creation)
    │
    ├─▶ Reserved (reserved_qty) - when farmer ACCEPTS order
    │       │
    │       ├─▶ Delivered (delivered_qty confirmed by both)
    │       │       │
    │       │       ├─▶ Settled: available_qty += (accepted - delivered)
    │       │       │                 reserved_qty -= accepted
    │       │       │
    │       │       └─▶ Disagreement: delivery reset, reserved unchanged
    │       │
    │       └─▶ Cancelled: available_qty += reserved, reserved_qty = 0
    │
    └─▶ Manual Adjustment (farmer updates available_qty directly)
            │
            └─▶ Must not go below reserved_qty
```

### 2.2 Inventory Movement Types (Audit Trail)
| Movement Type | Trigger | available_qty | reserved_qty |
|---|---|---|---|
| INITIAL | Product creation | +qty | 0 |
| RESERVE | Farmer accepts order | -qty | +qty |
| RELEASE | Order cancelled (after accept) | +qty | -qty |
| SETTLE_DELIVERY | Both confirm delivery | +(accepted-delivered) | -accepted |
| ADJUST_INCREASE | Farmer edits stock | +delta | 0 |
| ADJUST_DECREASE | Farmer edits stock | -delta | 0 (if available ≥ delta) |
| SPOILAGE | Farmer marks damaged | -qty | 0 (if available ≥ qty) |

### 2.3 Business Rules
- **Never negative available_qty** - DB constraint + application validation
- **Reserved qty cannot exceed available** - Checked at reserve time
- **Cannot release more than reserved** - Release uses `max(BigDecimal.ZERO)`
- **Farmer can only adjust available_qty** - reserved_qty managed by system
- **Stock adjustments blocked if would violate reserved** - Validation in service

---

## 3. Order Workflow

### 3.1 Order Status Definitions

| Status | Description | Who Can Transition | Next Valid States |
|---|---|---|---|
| REQUESTED | Buyer submitted, awaiting farmer | Buyer: cancel | ACCEPTED, DECLINED, CANCELLED |
| ACCEPTED | Farmer accepted, inventory reserved | Farmer: confirm delivery<br>Buyer: cancel | DELIVERED (via delivery confirm), CANCELLED |
| DECLINED | Farmer declined | (terminal) | — |
| DELIVERED | Both parties confirmed delivery qty | System (auto) | AWAITING_PAYMENT |
| AWAITING_PAYMENT | Final amount calculated, awaiting payment | Buyer: report payment | COMPLETED (via verified payment) |
| COMPLETED | Payment verified, transaction done | (terminal) | — |
| CANCELLED | Cancelled by buyer or farmer | Buyer (if REQUESTED/ACCEPTED)<br>Farmer (if REQUESTED/ACCEPTED) | — |

### 3.2 Valid Transitions Matrix

```mermaid
stateDiagram-v2
    [*] --> REQUESTED: Buyer creates order
    REQUESTED --> ACCEPTED: Farmer accepts (reserves stock)
    REQUESTED --> DECLINED: Farmer declines
    REQUESTED --> CANCELLED: Buyer cancels
    ACCEPTED --> DELIVERED: Both confirm delivery qty
    ACCEPTED --> CANCELLED: Buyer/Farmer cancels (releases stock)
    DELIVERED --> AWAITING_PAYMENT: System calculates final total
    AWAITING_PAYMENT --> COMPLETED: Payment VERIFIED
    AWAITING_PAYMENT --> AWAITING_PAYMENT: Payment FAILED/EXPIRED (retry)
    
    note right of ACCEPTED: Inventory reserved
    note right of DELIVERED: Inventory settled
    note right of COMPLETED: Sales recorded
```

### 3.3 Order Item (Single-Item MVP Constraint)
- One product per order (enforced by `order_items.order_id UNIQUE`)
- `agreed_unit_price` = product price at acceptance (snapshot)
- `requested_qty` = buyer requested
- `accepted_qty` = farmer accepted (≤ requested, future enhancement)
- `delivered_qty` = mutually confirmed
- `unit_snapshot` = unit code at time of order

---

## 4. Delivery Workflow

### 4.1 Delivery States

| State | farmer_confirmed_at | buyer_confirmed_at | Meaning |
|---|---|---|---|
| Pending | NULL | NULL | Awaiting both confirmations |
| Farmer Confirmed | timestamp | NULL | Farmer confirmed qty |
| Buyer Confirmed | NULL | timestamp | Buyer confirmed qty (rare, farmer usually first) |
| Both Confirmed | timestamp | timestamp | Mutual agreement reached |

### 4.2 Delivery Confirmation Rules
1. **Either party can confirm first** - No enforced order
2. **Quantity must match** - If second party enters different qty → delivery reset
3. **Reset on mismatch** - Both confirmations cleared, must re-confirm
4. **Only ACCEPTED orders** - Delivery confirmation only valid for ACCEPTED orders
5. **Auto-transition** - When both confirmed → order becomes DELIVERED → AWAITING_PAYMENT

### 4.3 Quantity Disagreement Handling
```
Farmer confirms 10kg → Buyer confirms 9kg
  → Delivery reset (both timestamps NULL)
  → Order stays ACCEPTED
  → Both must re-confirm with same qty
  → Farmer notified of discrepancy
  → Buyer notified of discrepancy
```

### 4.4 Final Amount Calculation
```
final_total = delivered_qty × agreed_unit_price
currency = order.currency (inherited from product at creation)
```
- Calculated atomically in `Order.finalizeDelivery()`
- Stored in `orders.final_total` (NUMERIC(19,4))
- Immutable once set (only set when both confirm)

---

## 5. Payment Workflow

### 5.1 Payment States

| Status | Description | Trigger |
|---|---|---|
| PENDING | Payment record created, not yet reported | System (auto when order reaches AWAITING_PAYMENT) |
| REPORTED | Buyer submitted reference | Buyer reports payment |
| VERIFIED | Trusted provider matched all fields | Admin/verifier verifies |
| FAILED | Verification mismatch | Verification failed (amount/currency/order/ref) |
| EXPIRED | 24h passed without verification | Scheduler / verification check |

### 5.2 Payment Verification Rules
**All must match for VERIFIED:**
- `payment.reference` = `trusted.reference`
- `payment.amount` = `trusted.amount`
- `payment.currency` = `trusted.currency`
- `payment.order.final_total` = `trusted.amount`
- `payment.order.currency` = `trusted.currency`

### 5.3 Duplicate Prevention
- `payments.reference` UNIQUE constraint
- `payments.order_id` - one payment per order (enforced at report time)
- Verification checks `DUPLICATE` outcome if reference already used

### 5.4 TEST-Only Guarantees
- `MockKhqrPaymentProvider` only active in test/dev profiles
- Payment instructions include `testOnly: true`
- QR code labeled "SIMULATED QR · DO NOT SCAN"
- Amount chip labeled "TEST ONLY · NON-PAYABLE"
- No real payment gateway integration

---

## 6. Farmer Sales Workflow

### 6.1 Sales Metrics (Dashboard)
- **Verified Sales (by currency)**: SUM of VERIFIED payments where farmer is order.farmer
- **Outstanding Payments**: SUM of final_total for orders in AWAITING_PAYMENT
- **Completed Orders**: COUNT of COMPLETED orders
- **Recent Transactions**: Last 20 orders with status, amount, currency

### 6.2 Payment History
- All payments for farmer's orders
- Filterable by status (VERIFIED, REPORTED, FAILED, EXPIRED)
- Shows reference, amount, currency, verified_at

---

## 7. Buyer Purchase Workflow

### 7.1 Purchase History
- All orders where buyer is order.buyer
- Filterable by status
- Shows product, quantity, final amount, payment status

### 7.2 Active Orders Tracking
- REQUESTED: Awaiting farmer response
- ACCEPTED: Farmer accepted, preparing/delivering
- DELIVERED/AWAITING_PAYMENT: Confirm delivery, then pay
- COMPLETED: Done

---

## 8. Admin Workflows

### 8.1 User Management
- List all users with pagination/search
- Filter by role (FARMER, BUYER, ADMIN)
- Filter by status (ACTIVE, INACTIVE)
- Activate/suspend accounts
- View user details (orders, listings, reports)

### 8.2 Listing Moderation
- List all produce listings
- Filter by status (ACTIVE, CLOSED, OUT_OF_STOCK)
- Filter by category
- Admin can close any listing

### 8.3 Category & Unit Management
- CRUD for categories (name_km, name_en, active)
- CRUD for units (code, name_km, active)
- Soft delete via `active` flag

### 8.4 Order Monitoring
- View all orders with filters
- View order details with full history
- View delivery confirmations

### 8.5 Payment Verification (Restricted)
- List REPORTED payments
- View payment details with trusted reference
- Verify payment (marks VERIFIED, completes order)
- Audit trail of all verifications

### 8.6 Issue Management
- List reported issues (OPEN, RESOLVED)
- Filter by target (listing, order)
- Resolve with resolution note
- Track resolver and resolution timestamp

---

## 9. Error & Edge Case Handling

### 9.1 Concurrent Order Attempts
- Two buyers request same product simultaneously
- First to be accepted gets inventory reserved
- Second gets "Insufficient stock" when farmer tries to accept

### 9.2 Network Failure During Payment Report
- Idempotency: payment.reference UNIQUE prevents duplicate reports
- Buyer can retry with same reference → "Payment already reported"

### 9.3 Farmer Edits Product During Active Order
- Product price/title changes don't affect existing orders
- Order uses `agreed_unit_price` and `unit_snapshot`
- Available qty changes affect future orders only

### 9.4 Session Expiry During Active Flow
- Mobile: Silent token refresh on 401
- If refresh fails → Session Expired page → Re-sign-in
- Order state preserved server-side

### 9.5 Database Constraint Violations
- All caught and mapped to user-friendly API errors
- Unique constraints → "Already exists"
- Check constraints → "Invalid value"
- FK constraints → "Referenced record not found"

---

## 10. Data Consistency Guarantees

| Guarantee | Mechanism |
|---|---|
| Atomic inventory reserve | `@Transactional` + `SELECT FOR UPDATE` on product |
| Atomic delivery settle | `@Transactional` + `SELECT FOR UPDATE` on product + order |
| Payment-order consistency | Payment created only for AWAITING_PAYMENT order |
| Verification atomicity | `@Transactional` - payment + order status updated together |
| Audit trail | `order_status_history` records every transition with actor, reason |
| No orphaned records | FK with CASCADE/SET NULL, service-level cleanup |

---

## 11. Multi-Currency Handling

- **USD and KHR kept separate** - No conversion in system
- Product listed in one currency (USD or KHR)
- Order inherits product currency
- Payment must match order currency
- Admin dashboard shows totals grouped by currency
- Farmer sales dashboard shows verified/outstanding by currency

---

## 12. Summary: Key Business Rules

1. **Inventory reserved only on farmer ACCEPT** - Not on buyer request
2. **Delivery requires mutual confirmation** - Both parties must agree on qty
3. **Payment only after delivery confirmed** - AWAITING_PAYMENT status gate
4. **Verified payment completes order** - No manual completion
5. **TEST payments only** - Explicit labeling at every step
6. **Single item per order** - MVP constraint enforced by schema
7. **Role-based authorization** - Backend enforces, not just UI
8. **Audit trail for all state changes** - order_status_history, payment_verifications
9. **No negative stock** - DB constraints + service validation
10. **Idempotent payment reporting** - UNIQUE reference prevents duplicates