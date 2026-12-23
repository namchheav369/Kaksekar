# Kaksekar User Flow Documentation

## Overview
This document describes the user journeys for the Kaksekar (កសិករ) Cambodian agricultural marketplace application.

---

## 1. Guest Journey

### Entry Point
- Mobile app launch (Splash → Welcome → Onboarding)
- Web admin at `/` (sign-in page)

### Navigation Flow
```
Splash → Welcome → Language Selection → Onboarding (3 slides)
  → Sign In / Create Account → Role Selection → Profile Setup
  → Role-specific Home
```

### User Intent
- Explore the marketplace without commitment
- Understand value proposition before registering

### Required Information
- Language preference (persisted locally)
- Onboarding completion status (persisted locally)

### Available Actions
- Browse onboarding slides
- Select language (Khmer/English)
- Choose "I already have an account" → Sign In
- Choose "Get started" → Create Account

### Success Outcome
- Onboarding completed, language saved
- User reaches authentication flow

### Alternative Outcomes
- User closes app during onboarding → Onboarding shows again next launch
- User skips onboarding → Goes directly to sign-in

### Loading States
- Splash: App initialization, secure storage read
- Language: Instant (local)

### Error States
- Secure storage unavailable → Onboarding available this session only

### Authorization
- No authentication required

---

## 2. First-Time Buyer Journey

### Entry Point
- Post-onboarding: Create Account → Role Selection (Buyer) → Registration

### Navigation Flow
```
Registration (Email, Full Name, Password, Confirm Password)
  → Role: Buyer
  → Personal Details (optional: DOB, Sex)
  → Buyer Profile Setup (Display Name, Buyer Type optional)
  → Home (Marketplace)
```

### User Intent
- Create account to purchase fresh produce
- Set up buyer identity for farmers to see

### Required Information
- Email (unique)
- Full name (required, 1-120 chars)
- Password (8-72 chars)
- Role: BUYER
- Display name (required for buyer profile)

### Available Actions
- Fill registration form with validation
- Select Buyer role
- Optionally add personal details
- Set display name and buyer type
- "Save and browse produce"

### Success Outcome
- Account created, JWT tokens issued
- Buyer profile saved
- Lands on Marketplace Home tab

### Alternative Outcomes
- Email already registered → Error, offer sign-in
- Passwords don't match → Inline validation error
- Network error → Retry option

### Loading States
- Registration: API call with spinner on button
- Profile save: API call with spinner

### Error States
- Validation errors (inline)
- API errors (snackbar with retry)

### Authorization
- Register: Public endpoint
- Profile save: Requires valid JWT (issued at registration)

---

## 3. Returning Buyer Journey

### Entry Point
- App launch → Splash (checks onboarding complete)
- Session valid → Direct to Marketplace Home
- Session expired → Session Expired page → Sign In

### Navigation Flow
```
App Launch → Splash → (Valid session) → Marketplace Home
  OR
App Launch → Splash → (Expired session) → Session Expired → Sign In → Marketplace Home
```

### User Intent
- Resume shopping
- Check order status
- Manage profile

### Required Information
- Valid access token (auto-refreshed via refresh token)

### Available Actions
- All buyer capabilities (browse, order, track, pay, profile)

### Success Outcome
- Seamless entry to Marketplace Home

### Alternative Outcomes
- Refresh token expired/invalid → Sign In required
- Network error on token refresh → Sign In required

### Loading States
- Splash: Token validation (fast)
- Session Expired: Explicit sign-in required

### Error States
- Session Expired page with clear messaging
- Sign-in errors handled normally

### Authorization
- All buyer endpoints require valid JWT with BUYER role

---

## 4. First-Time Farmer Journey

### Entry Point
- Post-onboarding: Create Account → Role Selection (Farmer) → Registration

### Navigation Flow
```
Registration (Email, Full Name, Password, Confirm Password)
  → Role: Farmer
  → Personal Details (optional: DOB, Sex)
  → Farmer Profile Setup (Farm Name required, Location optional)
  → Home (Farmer Dashboard)
```

### User Intent
- Create account to sell produce
- Set up farm identity for buyers to see

### Required Information
- Email (unique)
- Full name (required)
- Password (8-72 chars)
- Role: FARMER
- Farm name (required for farmer profile)
- Location (optional)

### Available Actions
- Fill registration form
- Select Farmer role
- Optionally add personal details
- Set farm name and location
- "Save and open dashboard"

### Success Outcome
- Account created, JWT tokens issued
- Farmer profile saved
- Lands on Farmer Dashboard

### Alternative Outcomes
- Same as buyer journey

### Loading States
- Same as buyer journey

### Error States
- Same as buyer journey

### Authorization
- Register: Public endpoint
- Profile save: Requires valid JWT (issued at registration)

---

## 5. Returning Farmer Journey

### Entry Point
- Same as Returning Buyer

### Navigation Flow
```
App Launch → Splash → (Valid session) → Farmer Dashboard
  OR
App Launch → Splash → (Expired session) → Session Expired → Sign In → Farmer Dashboard
```

### User Intent
- Manage listings
- Process incoming orders
- Track deliveries and payments
- View sales

### Required Information
- Valid access token with FARMER role

### Available Actions
- All farmer capabilities

### Success Outcome
- Seamless entry to Farmer Dashboard

### Alternative Outcomes
- Same as Returning Buyer

### Loading States
- Same as Returning Buyer

### Error States
- Same as Returning Buyer

### Authorization
- All farmer endpoints require valid JWT with FARMER role

---

## 6. Administrator Journey

### Entry Point
- Web admin at `/` → Sign In (admin@kaksekar.test or configured admin)

### Navigation Flow
```
Sign In (Admin credentials) → Admin Dashboard
  → Navigate: Users | Farmers | Buyers | Produce Listings | Categories | Units
     | Orders | Deliveries | Payments | Payment Verifications | Sales Reports | Issues
```

### User Intent
- Monitor marketplace health
- Manage users and listings
- Verify payments
- Resolve issues

### Required Information
- Admin credentials
- Valid JWT with ADMIN role

### Available Actions
- View dashboard metrics
- Manage user accounts (activate/suspend)
- Moderate listings
- Manage categories and units
- Monitor orders, deliveries, payments
- Verify TEST payments (restricted)
- Review and resolve issue reports

### Success Outcome
- Full administrative oversight

### Alternative Outcomes
- Non-admin attempts admin routes → 403 Forbidden

### Loading States
- Dashboard: Parallel API calls for metrics
- List pages: Paginated loading

### Error States
- API errors with retry
- Unauthorized → Redirect to sign-in

### Authorization
- All `/admin/**` endpoints require ADMIN role
- Payment verification restricted to authorized verifiers

---

## Navigation Maps

### Buyer Navigation (Bottom Tab Bar)
```
Home (Marketplace) ←→ Explore (Search/Filter) ←→ Orders ←→ Profile
```

### Farmer Navigation (Bottom Tab Bar)
```
Home (Dashboard) ←→ Listings ←→ Orders ←→ Sales ←→ Profile
```

### Admin Navigation (Sidebar)
```
Dashboard → Users → Farmers → Buyers → Produce Listings → Categories → Units
  → Orders → Deliveries → Payments → Payment Verifications → Reports → Issues
  → Profile → Settings
```

---

## Authentication Flow Summary

```
┌─────────────┐
│   Splash    │
└──────┬──────┘
       │
       ▼
┌─────────────┐     No      ┌──────────────┐
│ Onboarding  │────────────▶│   Welcome    │
│  Complete?  │             │  Onboarding  │
└──────┬──────┘             └──────┬───────┘
       │ Yes                        │
       ▼                            ▼
┌─────────────┐             ┌──────────────┐
│ Valid JWT?  │────No──────▶│  Sign In /   │
└──────┬──────┘             │  Registration│
       │ Yes                └──────┬───────┘
       ▼                           │
┌─────────────┐                    │
│ Role Check  │                    │
└──────┬──────┘                    │
       │                           │
  ┌────┴────┐                      │
  ▼         ▼                      │
FARMER   BUYER                    │
  │         │                      │
  ▼         ▼                      │
Dashboard Marketplace             │
                                    │
                           ◀────────┘ (on success)
```

---

## Key UX Principles

1. **No redundant onboarding** - Returning users go straight to role dashboard
2. **Clear role separation** - Buyer and Farmer have distinct navigation and capabilities
3. **Explicit TEST labeling** - All payment UI clearly marked TEST ONLY
4. **Khmer-first** - Khmer labels primary, English secondary
5. **Accessible touch targets** - Minimum 44×44dp
6. **Loading/empty/error states** - Every async screen handles all three
7. **Session restoration** - Silent token refresh, explicit expiry handling
8. **No raw JSON** - All API responses transformed to typed UI models