# Kaksekar Order State Machine

## Overview
This document defines the authoritative order state machine implemented in the backend. The backend is the single source of truth for order status transitions. Frontend (Flutter/React) must not duplicate business logic.

---

## Order Status Enum (Backend)

```java
public enum OrderStatus {
    REQUESTED,      // Buyer submitted, awaiting farmer response
    ACCEPTED,       // Farmer accepted, inventory reserved
    DECLINED,       // Farmer declined
    DELIVERED,      // Both parties confirmed delivery quantity
    AWAITING_PAYMENT, // Delivery settled, final total calculated, awaiting payment
    COMPLETED,      // Payment verified, transaction complete
    CANCELLED       // Cancelled by buyer or farmer
}
```

---

## State Transition Diagram

```mermaid
stateDiagram-v2
    [*] --> REQUESTED: createOrder(buyer)
    
    REQUESTED --> ACCEPTED: accept(farmer)
    REQUESTED --> DECLINED: decline(farmer)
    REQUESTED --> CANCELLED: cancel(buyer)
    
    ACCEPTED --> DELIVERED: confirmDelivery(both parties)
    ACCEPTED --> CANCELLED: cancel(buyer/farmer)
    
    DELIVERED --> AWAITING_PAYMENT: finalizeDelivery(system)
    
    AWAITING_PAYMENT --> COMPLETED: verifyPayment(verifier)
    AWAITING_PAYMENT --> AWAITING_PAYMENT: payment FAILED/EXPIRED
    
    COMPLETED --> [*]
    DECLINED --> [*]
    CANCELLED --> [*]
    
    note right of REQUESTED: Inventory: available
    note right of ACCEPTED: Inventory: reserved
    note right of DELIVERED: Inventory: settling
    note right of AWAITING_PAYMENT: Inventory: settled
    note right of COMPLETED: Sales recorded
    note right of CANCELLED: Inventory: released (if was ACCEPTED)
```

---

## Transition Details

### 1. REQUESTED → ACCEPTED
**Trigger:** Farmer calls `POST /orders/{id}/accept`

**Preconditions:**
- Order status = REQUESTED
- Caller = order.farmer (FARMER role)
- Product status = ACTIVE
- Product available_qty ≥ order_item.requested_qty

**Actions (atomic transaction):**
1. `SELECT FOR UPDATE` on product
2. `product.reserve(requested_qty)` → available_qty -= qty, reserved_qty += qty
3. `order_item.accept()` → sets accepted_qty = requested_qty
4. `order.accept()` → status = ACCEPTED
5. Record in `order_status_history` (previous=REQUESTED, next=ACCEPTED, actor=farmer)

**Postconditions:**
- Order status = ACCEPTED
- Product reserved_qty increased
- Product available_qty decreased
- History recorded

**Errors:**
- 409 CONFLICT: "Insufficient stock" (product.available_qty < requested_qty)
- 409 CONFLICT: "Listing is not active"
- 403 FORBIDDEN: Not the farmer
- 404 NOT_FOUND: Order/product not found

---

### 2. REQUESTED → DECLINED
**Trigger:** Farmer calls `POST /orders/{id}/decline`

**Preconditions:**
- Order status = REQUESTED
- Caller = order.farmer (FARMER role)

**Actions (atomic transaction):**
1. `order.decline()` → status = DECLINED
2. Record in `order_status_history` (previous=REQUESTED, next=DECLINED, actor=farmer)

**Postconditions:**
- Order status = DECLINED
- Inventory unchanged
- History recorded

**Errors:**
- 403 FORBIDDEN: Not the farmer
- 404 NOT_FOUND: Order not found
- 409 CONFLICT: Invalid transition (not REQUESTED)

---

### 3. REQUESTED → CANCELLED (Buyer)
**Trigger:** Buyer calls `POST /orders/{id}/cancel`

**Preconditions:**
- Order status = REQUESTED
- Caller = order.buyer (BUYER role)

**Actions (atomic transaction):**
1. `order.cancel()` → status = CANCELLED, cancellation_reason set
2. Record in `order_status_history` (previous=REQUESTED, next=CANCELLED, actor=buyer, reason)

**Postconditions:**
- Order status = CANCELLED
- Inventory unchanged
- History recorded

**Errors:**
- 403 FORBIDDEN: Not the buyer
- 404 NOT_FOUND: Order not found
- 409 CONFLICT: Invalid transition

---

### 4. ACCEPTED → CANCELLED (Buyer or Farmer)
**Trigger:** Buyer or Farmer calls `POST /orders/{id}/cancel`

**Preconditions:**
- Order status = ACCEPTED
- Caller = order.buyer OR order.farmer

**Actions (atomic transaction):**
1. `SELECT FOR UPDATE` on product
2. `product.release(requested_qty)` → available_qty += qty, reserved_qty -= qty (min 0)
3. `order.cancel()` → status = CANCELLED, cancellation_reason set
4. Record in `order_status_history` (previous=ACCEPTED, next=CANCELLED, actor=caller, reason)

**Postconditions:**
- Order status = CANCELLED
- Inventory released (available_qty restored, reserved_qty reduced)
- History recorded

**Errors:**
- 403 FORBIDDEN: Not a party to the order
- 404 NOT_FOUND: Order not found
- 409 CONFLICT: Invalid transition (not REQUESTED/ACCEPTED)

---

### 5. ACCEPTED → DELIVERED (Mutual Confirmation)
**Trigger:** Either party calls `POST /orders/{id}/delivery/confirm` with `deliveredQty` and `confirm=true`

**Preconditions:**
- Order status = ACCEPTED
- Caller = order.buyer OR order.farmer
- `deliveredQty` provided (numeric > 0)

**Actions (atomic transaction):**
1. Get or create `Delivery` record for order
2. If `deliveredQty` differs from existing `order_item.delivered_qty` → `delivery.reset()` (clears both confirmations)
3. Set `order_item.delivered_qty = deliveredQty`
4. If caller = farmer → `delivery.confirmFarmer()`
5. If caller = buyer → `delivery.confirmBuyer()`
6. **If both confirmed:**
   - `SELECT FOR UPDATE` on product
   - `product.settleDelivery(accepted_qty, delivered_qty)`
     - `available_qty += (accepted - delivered)`
     - `reserved_qty -= accepted` (min 0)
   - `order.finalizeDelivery()` → calculates `final_total = delivered_qty × agreed_unit_price`, status = AWAITING_PAYMENT
   - Record in `order_status_history` (previous=ACCEPTED, next=AWAITING_PAYMENT, actor=caller, reason="Both parties confirmed delivery quantity")

**Postconditions:**
- If first confirmation: Delivery record updated, order stays ACCEPTED
- If both confirmed: Order status = AWAITING_PAYMENT, final_total set, inventory settled
- History recorded only on mutual confirmation

**Errors:**
- 409 CONFLICT: "Order is not awaiting delivery" (status != ACCEPTED)
- 403 FORBIDDEN: Not a party to the order
- 404 NOT_FOUND: Order not found

---

### 6. DELIVERED → AWAITING_PAYMENT (Automatic)
**Trigger:** Internal - happens atomically within `confirmDelivery` when both parties confirm

**Actions:**
- `order.finalizeDelivery()` sets status = AWAITING_PAYMENT
- `final_total` calculated and stored

**Note:** This is not a separate API call. It's part of the mutual confirmation transition.

---

### 7. AWAITING_PAYMENT → COMPLETED
**Trigger:** Verifier calls `POST /admin/payments/{paymentId}/verify` with `trustedReference`

**Preconditions:**
- Order status = AWAITING_PAYMENT
- Payment exists for order, status = REPORTED
- Caller = ADMIN (or authorized verifier)
- `trustedReference` matches a record in trusted TEST provider

**Actions (atomic transaction):**
1. `SELECT FOR UPDATE` on payment
2. Verify against trusted provider:
   - `payment.reference` = `trusted.reference`
   - `payment.amount` = `trusted.amount`
   - `payment.currency` = `trusted.currency`
   - `payment.order.final_total` = `trusted.amount`
   - `payment.order.currency` = `trusted.currency`
3. If all match:
   - `payment.verify()` → status = VERIFIED
   - `payment.order.complete()` → status = COMPLETED
   - Record `PaymentVerification` (outcome=MATCHED)
4. If any mismatch:
   - `payment.fail()` → status = FAILED
   - Record `PaymentVerification` (outcome=MISMATCH/AMOUNT_MISMATCH/etc.)

**Postconditions:**
- If verified: Order status = COMPLETED, Payment status = VERIFIED
- If failed: Order status = AWAITING_PAYMENT (unchanged), Payment status = FAILED
- Verification recorded in `payment_verifications`

**Errors:**
- 409 CONFLICT: "Order is not awaiting payment completion"
- 404 NOT_FOUND: Payment/order not found
- 403 FORBIDDEN: Not admin/verifier

---

### 8. AWAITING_PAYMENT → AWAITING_PAYMENT (Payment Failed/Expired)
**Trigger:** 
- Verification mismatch → Payment status = FAILED
- Payment expires (24h) → Payment status = EXPIRED

**Actions:**
- Payment status updated
- Order status remains AWAITING_PAYMENT
- Buyer can request new payment instructions (creates new payment record)

**Note:** Order stays in AWAITING_PAYMENT until VERIFIED payment.

---

## Display-Only States (Derived, Not Stored)

Some UI states are derived from combination of order + delivery + payment:

| UI Label | Derived From | Backend Status |
|---|---|---|
| "Awaiting farmer response" | Order.status = REQUESTED | REQUESTED |
| "Farmer accepted, preparing" | Order.status = ACCEPTED, no delivery | ACCEPTED |
| "Awaiting delivery confirmation" | Order.status = ACCEPTED, delivery exists, not both confirmed | ACCEPTED |
| "Delivery confirmed, calculating total" | Order.status = ACCEPTED, both confirmed (transient) | ACCEPTED → AWAITING_PAYMENT |
| "Awaiting payment" | Order.status = AWAITING_PAYMENT | AWAITING_PAYMENT |
| "Payment reported, awaiting verification" | Order.status = AWAITING_PAYMENT, Payment.status = REPORTED | AWAITING_PAYMENT |
| "Payment verified" | Order.status = COMPLETED | COMPLETED |

**Frontend must derive these from API response fields, not maintain own state machine.**

---

## Authorization Matrix

| Transition | Buyer | Farmer | Admin | Verifier |
|---|---|---|---|---|
| REQUESTED → ACCEPTED | ❌ | ✅ | ✅ | ❌ |
| REQUESTED → DECLINED | ❌ | ✅ | ✅ | ❌ |
| REQUESTED → CANCELLED | ✅ | ❌ | ✅ | ❌ |
| ACCEPTED → CANCELLED | ✅ | ✅ | ✅ | ❌ |
| ACCEPTED → DELIVERED (confirm) | ✅ | ✅ | ✅ | ❌ |
| DELIVERED → AWAITING_PAYMENT | (auto) | (auto) | (auto) | (auto) |
| AWAITING_PAYMENT → COMPLETED | ❌ | ❌ | ❌ | ✅ |
| View order | Own | Own | All | All |
| View history | Own | Own | All | All |

---

## Inventory Effects by Transition

| Transition | available_qty | reserved_qty |
|---|---|---|
| REQUESTED → ACCEPTED | -requested_qty | +requested_qty |
| ACCEPTED → CANCELLED | +requested_qty | -requested_qty (min 0) |
| ACCEPTED → DELIVERED (both confirm) | +(accepted - delivered) | -accepted (min 0) |
| REQUESTED → DECLINED | No change | No change |
| REQUESTED → CANCELLED (buyer) | No change | No change |

---

## Database Constraints Supporting State Machine

```sql
-- Order status check constraint (V3)
ALTER TABLE orders ADD CONSTRAINT orders_status_check 
CHECK (status IN ('REQUESTED','ACCEPTED','DECLINED','DELIVERED',
                  'AWAITING_PAYMENT','COMPLETED','CANCELLED'));

-- Order items: one per order (V1 + V5)
ALTER TABLE order_items ADD CONSTRAINT uq_order_item_order UNIQUE (order_id);

-- Payment status check (V3)
ALTER TABLE payments ADD CONSTRAINT payments_status_check 
CHECK (status IN ('PENDING','REPORTED','VERIFIED','FAILED','EXPIRED'));

-- Payment reference unique (V1)
ALTER TABLE payments ADD CONSTRAINT uq_payment_reference UNIQUE (reference);

-- Delivery one per order (V1)
ALTER TABLE deliveries ADD CONSTRAINT uq_delivery_order UNIQUE (order_id);

-- Order status history FK (V1)
ALTER TABLE order_status_history 
ADD CONSTRAINT fk_order_status_history_order 
FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE;
```

---

## Service-Layer Validation (OrderService.java)

```java
// In Order entity - validates transitions
public void accept() {
    require(OrderStatus.REQUESTED);
    status = OrderStatus.ACCEPTED;
}

public void decline() {
    require(OrderStatus.REQUESTED);
    status = OrderStatus.DECLINED;
}

public void finalizeDelivery() {
    require(OrderStatus.ACCEPTED);
    if (item.getDeliveredQty() == null)
        throw new IllegalStateException("Delivered quantity is required");
    finalTotal = item.getDeliveredQty().multiply(item.getAgreedUnitPrice());
    status = OrderStatus.AWAITING_PAYMENT;
}

public void cancel() {
    if (status != OrderStatus.REQUESTED && status != OrderStatus.ACCEPTED)
        throw new IllegalStateException("Order cannot be cancelled in status " + status);
    status = OrderStatus.CANCELLED;
}

public void complete() {
    require(OrderStatus.AWAITING_PAYMENT);
    status = OrderStatus.COMPLETED;
}

private void require(OrderStatus expected) {
    if (status != expected)
        throw new IllegalStateException("Invalid order transition from " + status);
}
```

---

## Frontend Integration Guidelines

### Do:
- Call backend APIs for all transitions
- Display status from `OrderResponse.status` + `PaymentResponse.status`
- Derive UI labels from status combination
- Show allowed actions based on role + current status
- Handle 409 CONFLICT as "invalid transition" with user-friendly message

### Don't:
- Maintain local state machine
- Allow "cancel" button for COMPLETED orders
- Show "accept" for non-farmers
- Calculate final_total locally
- Assume payment reported = payment verified

### Action Visibility by Status + Role

| Status | Buyer Actions | Farmer Actions |
|---|---|---|
| REQUESTED | Cancel | Accept, Decline |
| ACCEPTED | Cancel | Confirm Delivery |
| DELIVERED* | Confirm Delivery | Confirm Delivery |
| AWAITING_PAYMENT | View Payment Instructions, Report Payment | View |
| COMPLETED | View History | View History |
| DECLINED | View History | View History |
| CANCELLED | View History | View History |

*DELIVERED is transient - both confirming moves to AWAITING_PAYMENT immediately.

---

## Testing Checklist

- [ ] REQUESTED → ACCEPTED reserves inventory
- [ ] REQUESTED → DECLINED leaves inventory
- [ ] REQUESTED → CANCELLED (buyer) leaves inventory
- [ ] ACCEPTED → CANCELLED (buyer) releases inventory
- [ ] ACCEPTED → CANCELLED (farmer) releases inventory
- [ ] ACCEPTED → DELIVERED (mutual) settles inventory, sets final_total
- [ ] DELIVERED → AWAITING_PAYMENT automatic
- [ ] AWAITING_PAYMENT → COMPLETED on verified payment
- [ ] AWAITING_PAYMENT stays on failed/expired payment
- [ ] Invalid transitions return 409 with clear message
- [ ] Unauthorized transitions return 403
- [ ] Concurrent accept attempts: only one succeeds
- [ ] Delivery qty mismatch resets confirmations
- [ ] Payment verification checks all 5 match criteria
- [ ] Duplicate payment reference rejected
- [ ] Order history records every transition with actor/reason