# Kaksekar — Figma-to-Flutter implementation brief

## Instruction for Codex in VS Code (or Claude Code)

You are the senior Flutter engineer implementing my existing Kaksekar agricultural marketplace in D:\a\Farm. Do the work inside the existing repository; do not start a new app, and do not give me a plan without implementation.

**Figma source of truth:** https://www.figma.com/design/CKquASPs9Y4C2BycCD9sv7/Kaksekar?node-id=4-14
**Figma page:** 13 — Interactive Prototype (node 4:14). There are 123 top-level frames and 476 prototype interactions, including variants, overlays and a prototype guide. Most main phone screens are 390×844. Use the manifest and interaction map below as a coverage checklist, not as a reason to create 123 duplicate routes.

### 1. Audit before changing anything
- Inspect farm-mobile/lib, assets, localization, routes, state, API repositories, current DEMO and LIVE behavior, and backend API contracts. Inspect Git status and existing edits; preserve them. Work in the existing architecture.
- Access the authorized Figma file using the Figma connector/MCP. Retrieve metadata, design context and screenshots for each distinct screen family and the relevant prototype interactions. Inspect variants, text style, spacing, colors, radius, shadows, images, icons, components, and Khmer layouts. When available, retrieve design tokens and annotations. Do not use guessed styling just because a screen has a similar name.
- Keep Kaksekar as the visible brand; find legacy FarmZ and AgriLink labels/assets without renaming internal paths/packages or databases unnecessarily. Reconcile any contradictory design/backend behavior before implementation.
- Create docs/FIGMA_UI_IMPLEMENTATION.md with a frame-to-route/component/state mapping, asset provenance, API mapping, status, and verification evidence.

### 2. Visual fidelity
- Implement Flutter widgets (not generated React/Tailwind or an embedded web page). Match the Figma composition, spacing, typography, colors, icons, image crops, card layout, buttons, sheets, states, and navigation. Extract reusable theme tokens and UI components, using the project's established conventions.
- Download authorized design assets while URLs are valid, store them locally in Flutter assets, declare them in pubspec, and deduplicate. Never rely on expiring Figma asset URLs at runtime. Do not use full screen screenshots as UI.
- Match the Figma English Inter typography and inspect the actual Khmer font/styles; bundle licensed fonts appropriately. Support English and Khmer strings, wrapping, number/currency formatting, and long names. Start with the existing language preference; provide an actual language switch.
- Real device safe areas and system status bars, scroll behavior, keyboard handling, accessible tap targets, contrast, semantic labels, and responsive sizing. Validate at 390×844 and narrower/wider devices; do not hard-code physical phone dimensions. Treat keyboard mockups as actual native input behavior and modal frames as overlays.

### 3. Implement the entire mobile flow
- Splash, welcome, language choice, onboarding, sign-in, registration, role selection, farmer/buyer setup, password change and expired session. DEMO account selection is DEMO-only. In LIVE, role comes from the authenticated server. The Figma phone input must be reconciled with the actual auth contract; if phone login is unsupported, use the supported email field with matching visual styling. No fake OTP or unsupported identity flow.
- Buyer: home, explore, search/category/filter/sort, produce details/gallery/quantity, farmer public profile, order request/review/success, order list/detail/status/history, pickup/delivery when supported, confirm quantities, TEST payment instructions/report/status/receipt, purchase history, account/profile/settings/addresses/help/issues/logout.
- Farmer: dashboard, produce list and states, create listing with photo/stock/price/preview/publish, edit/close, inventory, incoming order review/accept/decline, mutually confirm delivered quantity, sales/payments/history/outstanding amounts, farmer profile and settings.
- Implement all actual variants and dialogs, including validation, loading, empty, error, expired session, unavailable stock, failed or expired TEST payment, confirmations, and logout; use state-driven widgets rather than duplicate routes for each sample product or status.
- Wire all taps and back navigation. No inert buttons, arbitrary prototype-only jumps, fake notifications, or placeholder screens claimed as complete. Maintain tab navigation and state appropriately.
- Distinguish demo from live; never fall back silently to demo data in LIVE. Do not hard-code prototype user names, product IDs, order numbers, amounts, or status values as live data. Use existing repositories and server DTOs, mapped explicitly to UI display states.
- Keep authorization, stock reservation, cancellations, and delivery confirmation rules backend-controlled. Preserve one-farmer-per-order and final amount based on mutually confirmed actual quantity × agreed unit price, with server-defined decimal and currency handling. Do not invent endpoints. If an essential capability is unsupported, show a clearly unavailable UI, document the gap, and propose a minimal compatible backend change for review. No production financial processing or simulated buyer proof presented as verified. Keep TEST KHQR warning visible and preserve trusted-provider verification.
- This is primarily a mobile UI implementation. Avoid unrelated admin/backend/database rewrites. I will set up PostgreSQL myself: do not create, connect to, reset, migrate, or seed my real database; no credentials or deployment. If additions are necessary, document schema/API implications and keep any proposed migration separate for my review.

### 4. Verify and finish
- Implement in logical increments. Run dart format lib test, flutter analyze, flutter test, flutter build web. Run Android build only if SDK is already correctly configured. Respect tool/environment restrictions.
- Add widget tests for critical role navigation, bilingual layout, form validation and status-dependent actions. Add repository/contract tests using mocks, test empty/error/loading responses and verify no LIVE-to-DEMO fallback. In DEMO or mocked LIVE exercise the buyer-to-farmer-to-delivery-to-TEST-payment journey, including rejection/cancellation/error paths.
- Compare actual rendered screenshots with each unique Figma screen at the reference size. Inspect Khmer, keyboard, bottom sheets, responsive overflow, scrolling, and state variants. Do not claim visual verification unless actually rendered/compared. Keep a screen coverage matrix with all 123 frames mapped to route, overlay, shared widget, state, or reference-only guide; record any deviations, why, and what remains.
- Run build/tests and report exact actual results, changed files, functional coverage, remaining backend/API blockers, and what I must do manually. Do not claim PostgreSQL/live integration tested unless it has really occurred. No Git push without permission; preserve uncommitted edits.

Proceed with implementation now, starting with repository and Figma audit, then shared design system and authentication, buyer flow, farmer flow, shared profile/settings, and final coverage/verification.

## Frame inventory (retrieved from the actual Figma page)

| # | Node ID | Figma frame | Dimensions |
| --- | --- | --- | --- |
| 1 | 4:416 | Splash | 390x844 |
| 2 | 4:447 | Welcome to Kaksekar | 390x844 |
| 3 | 4:479 | Choose your language | 390x371 |
| 4 | 4:500 | Fresh from local farms | 390x844 |
| 5 | 4:536 | Meet your local growers | 390x844 |
| 6 | 4:572 | Know what you’ll pay | 390x844 |
| 7 | 4:605 | Welcome back | 390x844 |
| 8 | 4:652 | Welcome back | 390x844 |
| 9 | 4:693 | Create an account | 390x844 |
| 10 | 4:738 | How will you use Kaksekar? | 390x844 |
| 11 | 4:773 | Choose a demo account | 390x844 |
| 12 | 4:808 | Farmer registration | 390x844 |
| 13 | 4:847 | Buyer registration | 390x844 |
| 14 | 4:886 | Set up your farm | 390x844 |
| 15 | 4:926 | Set up your profile | 390x844 |
| 16 | 4:966 | Change password | 390x844 |
| 17 | 4:1012 | Session expired | 390x844 |
| 18 | 4:1043 | Good morning, Sokha | 390x844 |
| 19 | 4:1153 | Explore produce | 390x844 |
| 20 | 4:1242 | Search results | 390x844 |
| 21 | 4:1313 | Vegetables | 390x844 |
| 22 | 4:1377 | Filter produce | 390x630 |
| 23 | 4:1408 | Sort produce | 390x346 |
| 24 | 4:1434 | Filtered results | 390x844 |
| 25 | 4:1491 | Vine tomatoes | 390x844 |
| 26 | 4:1536 | Baby bok choy | 390x844 |
| 27 | 4:1571 | Golden mangoes | 390x844 |
| 28 | 4:1606 | Choose quantity | 390x413 |
| 29 | 4:1628 | Sreyleak Farm | 390x844 |
| 30 | 4:1670 | Request an order | 390x844 |
| 31 | 4:1719 | Review your request | 390x844 |
| 32 | 4:1763 | Order request sent | 390x844 |
| 33 | 4:1794 | My orders | 390x844 |
| 34 | 4:1886 | Requested orders | 390x844 |
| 35 | 4:1935 | Accepted orders | 390x844 |
| 36 | 4:1984 | Delivered orders | 390x844 |
| 37 | 4:2033 | Completed orders | 390x844 |
| 38 | 4:2082 | Rejected orders | 390x844 |
| 39 | 4:2131 | Cancelled orders | 390x844 |
| 40 | 4:2180 | Order #FZ-1042 | 390x844 |
| 41 | 4:2233 | Order #FZ-1042 | 390x844 |
| 42 | 4:2277 | Confirm delivery | 390x844 |
| 43 | 4:2323 | KHQR TEST payment | 390x844 |
| 44 | 4:2370 | Report TEST payment | 390x844 |
| 45 | 4:2408 | Submit this payment report? | 390x390 |
| 46 | 4:2426 | Payment pending | 390x844 |
| 47 | 4:2459 | Payment reported | 390x844 |
| 48 | 4:2497 | Payment verified | 390x844 |
| 49 | 4:2534 | Payment failed | 390x844 |
| 50 | 4:2567 | Payment expired | 390x844 |
| 51 | 4:2600 | Purchase history | 390x844 |
| 52 | 4:2654 | TEST transaction receipt | 390x844 |
| 53 | 4:2701 | Good morning, Sreyleak | 390x844 |
| 54 | 4:2805 | My produce | 390x844 |
| 55 | 4:2892 | Active listings | 390x844 |
| 56 | 4:2955 | Out of stock | 390x844 |
| 57 | 4:3011 | Closed listings | 390x844 |
| 58 | 4:3065 | Vine tomatoes | 390x844 |
| 59 | 4:3111 | Add produce | 390x844 |
| 60 | 4:3153 | Stock and price | 390x844 |
| 61 | 4:3202 | Preview listing | 390x844 |
| 62 | 4:3240 | Listing published | 390x844 |
| 63 | 4:3271 | Edit produce | 390x844 |
| 64 | 4:3325 | Close this listing? | 390x390 |
| 65 | 4:3343 | Delete this photo? | 390x300 |
| 66 | 4:3358 | Inventory | 390x844 |
| 67 | 4:3407 | Adjust stock | 390x390 |
| 68 | 4:3427 | Incoming orders | 390x844 |
| 69 | 4:3495 | Order #FZ-1042 | 390x844 |
| 70 | 4:3545 | Order accepted | 390x844 |
| 71 | 4:3587 | Confirm actual delivery | 390x844 |
| 72 | 4:3632 | Delivery submitted | 390x844 |
| 73 | 4:3671 | Delivery confirmed | 390x844 |
| 74 | 4:3710 | Decline this request? | 390x478 |
| 75 | 4:3732 | Sales overview | 390x844 |
| 76 | 4:3838 | Sales overview | 390x844 |
| 77 | 4:3931 | Payment history | 390x844 |
| 78 | 4:4001 | Outstanding payments | 390x844 |
| 79 | 4:4072 | My profile | 390x844 |
| 80 | 4:4157 | My profile | 390x844 |
| 81 | 4:4248 | Account settings | 390x844 |
| 82 | 4:4307 | Edit profile | 390x844 |
| 83 | 4:4340 | Edit buyer profile | 390x844 |
| 84 | 4:4384 | Edit farmer profile | 390x844 |
| 85 | 4:4422 | Edit farm details | 390x844 |
| 86 | 4:4459 | Delivery addresses | 390x844 |
| 87 | 4:4486 | Edit address | 390x844 |
| 88 | 4:4523 | Help and information | 390x844 |
| 89 | 4:4574 | Report an issue | 390x844 |
| 90 | 4:4611 | Issue reported | 390x844 |
| 91 | 4:4642 | Terms and conditions | 390x844 |
| 92 | 4:4672 | Privacy policy | 390x844 |
| 93 | 4:4702 | About Kaksekar | 390x844 |
| 94 | 4:4730 | Log out of Kaksekar? | 390x278 |
| 95 | 4:4745 | No matching produce | 390x844 |
| 96 | 4:4776 | No orders yet | 390x844 |
| 97 | 4:4830 | No active listings | 390x844 |
| 98 | 4:4889 | Connection lost | 390x844 |
| 99 | 4:4920 | Not enough stock | 390x844 |
| 100 | 4:4951 | Quantity doesn’t match | 390x844 |
| 101 | 4:4990 | Cancel this order request? | 390x390 |
| 102 | 4:5008 | Request cancelled | 390x844 |
| 103 | 4:5039 | Request declined | 390x844 |
| 104 | 4:5070 | ចូលគណនី · Khmer | 390x844 |
| 105 | 4:5111 | បង្កើតគណនី · Khmer | 390x844 |
| 106 | 4:5153 | អរុណសួស្តី សុខា · Khmer | 390x844 |
| 107 | 4:5230 | អរុណសួស្តី ស្រីល័ក្ខ · Khmer | 390x844 |
| 108 | 4:5309 | ប៉េងប៉ោះស្រស់ · Khmer | 390x844 |
| 109 | 4:5344 | ការបញ្ជាទិញរបស់ខ្ញុំ · Khmer | 390x844 |
| 110 | 4:5397 | បញ្ជាក់ការដឹកជញ្ជូន · Khmer | 390x844 |
| 111 | 4:5437 | ការទូទាត់សាកល្បង KHQR · Khmer | 390x844 |
| 112 | 4:5481 | ប្រវត្តិរូបរបស់ខ្ញុំ · Khmer | 390x844 |
| 113 | 4:5555 | Sales overview | 390x844 |
| 114 | 4:5644 | Check your sign-in details | 390x844 |
| 115 | 4:5686 | Vine tomato gallery | 390x844 |
| 116 | 4:5695 | Delivery or pickup | 390x316 |
| 117 | 4:5705 | Request farm pickup | 390x844 |
| 118 | 4:5753 | Review farm pickup | 390x844 |
| 119 | 4:5796 | TEST outcomes | 390x596 |
| 120 | 4:5824 | Quantity selector | 390x457 |
| 121 | 4:5843 | Phone input · Numeric keyboard | 390x844 |
| 122 | 4:11126 | Kaksekar · Prototype guide | 850x188 |
| 123 | 4:12069 | Vine tomato gallery · Alternate view | 390x844 |

## Prototype interactions (retrieved from the actual Figma page)

Use this reference to implement meaningful navigation and real business conditions. Conditional prototype actions should be inspected in detail through Figma MCP; design-only sample-data jumps are not substitutes for backend or real form validation.

```text
Scope 4:14 "13 — Interactive Prototype"

Interactions (476/476):
- interaction 4:11993 @ node 4:416 "Splash" | top-level 4:416 | AFTER_DELAY -> NAVIGATE_TO 4:447
- interaction 4:11528 @ node 4:442 "Continue" | top-level 4:416 | ON_CLICK -> NAVIGATE_TO 4:447
- interaction 4:11529 @ node 4:471 "Get started" | top-level 4:447 | ON_CLICK -> OPEN_OVERLAY 4:479
- interaction 4:11530 @ node 4:474 "I already have an account" | top-level 4:447 | ON_CLICK -> NAVIGATE_TO 4:605
- interaction 4:11531 @ node 4:482 "Dismiss" | top-level 4:479 | ON_CLICK -> CLOSE_OVERLAY
- interaction 4:11532 @ node 4:488 "English" | top-level 4:479 | ON_CLICK -> NAVIGATE_TO 4:500
- interaction 4:11533 @ node 4:494 "ភាសាខ្មែរ" | top-level 4:479 | ON_CLICK -> NAVIGATE_TO 4:5070
- interaction 4:12057 @ node 4:12054 "Khmer · Farmer preview" | top-level 4:479 | ON_CLICK -> NAVIGATE_TO 4:5230
- interaction 4:11534 @ node 4:528 "Next" | top-level 4:500 | ON_CLICK -> NAVIGATE_TO 4:536
- interaction 4:11535 @ node 4:531 "Skip" | top-level 4:500 | ON_CLICK -> NAVIGATE_TO 4:605
- interaction 4:11536 @ node 4:564 "Next" | top-level 4:536 | ON_CLICK -> NAVIGATE_TO 4:572
- interaction 4:11537 @ node 4:567 "Skip" | top-level 4:536 | ON_CLICK -> NAVIGATE_TO 4:605
- interaction 4:11538 @ node 4:600 "Get started" | top-level 4:572 | ON_CLICK -> NAVIGATE_TO 4:605
- interaction 4:11539 @ node 4:626 "Phone number" | top-level 4:605 | ON_CLICK -> NAVIGATE_TO 4:5843
- interaction 4:11540 @ node 4:630 "Password" | top-level 4:605 | ON_CLICK -> NAVIGATE_TO 4:652
- interaction 4:11541 @ node 4:637 "Language" | top-level 4:605 | ON_CLICK -> OPEN_OVERLAY 4:479
- interaction 4:11542 @ node 4:644 "Sign in" | top-level 4:605 | ON_CLICK -> NAVIGATE_TO 4:773
- interaction 4:11543 @ node 4:647 "Create an account" | top-level 4:605 | ON_CLICK -> NAVIGATE_TO 4:693
- interaction 4:11544 @ node 4:677 "Password" | top-level 4:652 | ON_CLICK -> NAVIGATE_TO 4:605
- interaction 4:11545 @ node 4:685 "Sign in" | top-level 4:652 | ON_CLICK -> NAVIGATE_TO 4:773
- interaction 4:11546 @ node 4:688 "Create an account" | top-level 4:652 | ON_CLICK -> NAVIGATE_TO 4:693
- interaction 4:11547 @ node 4:730 "Continue" | top-level 4:693 | ON_CLICK -> NAVIGATE_TO 4:738
- interaction 4:11548 @ node 4:733 "Back to sign in" | top-level 4:693 | ON_CLICK -> NAVIGATE_TO 4:605
- interaction 4:11549 @ node 4:759 "I’m a buyer" | top-level 4:738 | ON_CLICK -> NAVIGATE_TO 4:847
- interaction 4:11550 @ node 4:765 "I’m a farmer" | top-level 4:738 | ON_CLICK -> NAVIGATE_TO 4:808
- interaction 4:11551 @ node 4:794 "Buyer · Sokha Chea" | top-level 4:773 | ON_CLICK -> NAVIGATE_TO 4:1043
- interaction 4:11552 @ node 4:800 "Farmer · Sreyleak Chan" | top-level 4:773 | ON_CLICK -> NAVIGATE_TO 4:2701
- interaction 4:11553 @ node 4:842 "Set up farm profile" | top-level 4:808 | ON_CLICK -> NAVIGATE_TO 4:886
- interaction 4:11554 @ node 4:881 "Set up buyer profile" | top-level 4:847 | ON_CLICK -> NAVIGATE_TO 4:926
- interaction 4:11555 @ node 4:921 "Save and open dashboard" | top-level 4:886 | ON_CLICK -> NAVIGATE_TO 4:2701
- interaction 4:11556 @ node 4:961 "Save and browse produce" | top-level 4:926 | ON_CLICK -> NAVIGATE_TO 4:1043
- interaction 4:11557 @ node 4:976 "Back" | top-level 4:966 | ON_CLICK -> GO_BACK
- interaction 4:11558 @ node 4:1007 "Update password" | top-level 4:966 | ON_CLICK -> NAVIGATE_TO 4:4248
- interaction 4:11559 @ node 4:1022 "Back" | top-level 4:1012 | ON_CLICK -> GO_BACK
- interaction 4:11560 @ node 4:1038 "Sign in again" | top-level 4:1012 | ON_CLICK -> NAVIGATE_TO 4:605
- interaction 4:11561 @ node 4:1058 "Open profile" | top-level 4:1043 | ON_CLICK -> NAVIGATE_TO 4:4072
- interaction 4:11562 @ node 4:1066 "Search fresh produce" | top-level 4:1043 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11563 @ node 4:1074 "Editorial feature" | top-level 4:1043 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11564 @ node 4:1082 "View all" | top-level 4:1043 | ON_CLICK -> NAVIGATE_TO 4:1313
- interaction 4:11565 @ node 4:1085 "Vegetables" | top-level 4:1043 | ON_CLICK -> NAVIGATE_TO 4:1313
- interaction 4:11566 @ node 4:1087 "Fruit" | top-level 4:1043 | ON_CLICK -> NAVIGATE_TO 4:1313
- interaction 4:11567 @ node 4:1089 "Herbs" | top-level 4:1043 | ON_CLICK -> NAVIGATE_TO 4:1313
- interaction 4:11568 @ node 4:1093 "View all" | top-level 4:1043 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11569 @ node 4:1096 "Vine tomatoes" | top-level 4:1043 | ON_CLICK -> NAVIGATE_TO 4:1491
- interaction 4:11570 @ node 4:1102 "Baby bok choy" | top-level 4:1043 | ON_CLICK -> NAVIGATE_TO 4:1536
- interaction 4:11571 @ node 4:1110 "Browse" | top-level 4:1043 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11572 @ node 4:1113 "Golden mangoes" | top-level 4:1043 | ON_CLICK -> NAVIGATE_TO 4:1571
- interaction 4:11573 @ node 4:1121 "View farm" | top-level 4:1043 | ON_CLICK -> NAVIGATE_TO 4:1628
- interaction 4:11574 @ node 4:1123 "Sreyleak Farm" | top-level 4:1043 | ON_CLICK -> NAVIGATE_TO 4:1628
- interaction 4:11575 @ node 4:1136 "Explore tab" | top-level 4:1043 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11576 @ node 4:1141 "Orders tab" | top-level 4:1043 | ON_CLICK -> CONDITIONAL
- interaction 4:11577 @ node 4:1146 "Profile tab" | top-level 4:1043 | ON_CLICK -> NAVIGATE_TO 4:4072
- interaction 4:11578 @ node 4:1174 "Search fresh produce" | top-level 4:1153 | ON_CLICK -> NAVIGATE_TO 4:1242
- interaction 4:11579 @ node 4:1183 "All produce" | top-level 4:1153 | ON_CLICK -> NAVIGATE_TO 4:1313
- interaction 4:11580 @ node 4:1185 "Vegetables" | top-level 4:1153 | ON_CLICK -> NAVIGATE_TO 4:1313
- interaction 4:11581 @ node 4:1187 "Fruit" | top-level 4:1153 | ON_CLICK -> NAVIGATE_TO 4:1313
- interaction 4:11582 @ node 4:1189 "Filters" | top-level 4:1153 | ON_CLICK -> OPEN_OVERLAY 4:1377
- interaction 4:11583 @ node 4:1197 "Sort" | top-level 4:1153 | ON_CLICK -> OPEN_OVERLAY 4:1408
- interaction 4:11584 @ node 4:1200 "Vine tomatoes" | top-level 4:1153 | ON_CLICK -> NAVIGATE_TO 4:1491
- interaction 4:11585 @ node 4:1206 "Baby bok choy" | top-level 4:1153 | ON_CLICK -> NAVIGATE_TO 4:1536
- interaction 4:11586 @ node 4:1213 "Golden mangoes" | top-level 4:1153 | ON_CLICK -> NAVIGATE_TO 4:1571
- interaction 4:11587 @ node 4:1220 "Home tab" | top-level 4:1153 | ON_CLICK -> NAVIGATE_TO 4:1043
- interaction 4:11588 @ node 4:1230 "Orders tab" | top-level 4:1153 | ON_CLICK -> CONDITIONAL
- interaction 4:11589 @ node 4:1235 "Profile tab" | top-level 4:1153 | ON_CLICK -> NAVIGATE_TO 4:4072
- interaction 4:11590 @ node 4:1263 "Search" | top-level 4:1242 | ON_CLICK -> NAVIGATE_TO 4:4745
- interaction 4:11591 @ node 4:1271 "Filters" | top-level 4:1242 | ON_CLICK -> OPEN_OVERLAY 4:1377
- interaction 4:11592 @ node 4:1278 "Vine tomatoes" | top-level 4:1242 | ON_CLICK -> NAVIGATE_TO 4:1491
- interaction 4:11593 @ node 4:1291 "Home tab" | top-level 4:1242 | ON_CLICK -> NAVIGATE_TO 4:1043
- interaction 4:11594 @ node 4:1296 "Explore tab" | top-level 4:1242 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11595 @ node 4:1301 "Orders tab" | top-level 4:1242 | ON_CLICK -> CONDITIONAL
- interaction 4:11596 @ node 4:1306 "Profile tab" | top-level 4:1242 | ON_CLICK -> NAVIGATE_TO 4:4072
- interaction 4:11597 @ node 4:1335 "Vegetables" | top-level 4:1313 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11598 @ node 4:1337 "Fruit" | top-level 4:1313 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11599 @ node 4:1339 "Herbs" | top-level 4:1313 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11600 @ node 4:1342 "Vine tomatoes" | top-level 4:1313 | ON_CLICK -> NAVIGATE_TO 4:1491
- interaction 4:11601 @ node 4:1348 "Baby bok choy" | top-level 4:1313 | ON_CLICK -> NAVIGATE_TO 4:1536
- interaction 4:11602 @ node 4:1355 "Home tab" | top-level 4:1313 | ON_CLICK -> NAVIGATE_TO 4:1043
- interaction 4:11603 @ node 4:1360 "Explore tab" | top-level 4:1313 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11604 @ node 4:1365 "Orders tab" | top-level 4:1313 | ON_CLICK -> CONDITIONAL
- interaction 4:11605 @ node 4:1370 "Profile tab" | top-level 4:1313 | ON_CLICK -> NAVIGATE_TO 4:4072
- interaction 4:11606 @ node 4:1380 "Dismiss" | top-level 4:1377 | ON_CLICK -> CLOSE_OVERLAY
- interaction 4:11607 @ node 4:1398 "Sort by" | top-level 4:1377 | ON_CLICK -> SWAP_OVERLAY 4:1408
- interaction 4:11608 @ node 4:1402 "Apply filters" | top-level 4:1377 | ON_CLICK -> NAVIGATE_TO 4:1434
- interaction 4:11609 @ node 4:1405 "Reset filters" | top-level 4:1377 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11610 @ node 4:1411 "Dismiss" | top-level 4:1408 | ON_CLICK -> CLOSE_OVERLAY
- interaction 4:11611 @ node 4:1416 "Most recent" | top-level 4:1408 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11612 @ node 4:1422 "Price: low to high" | top-level 4:1408 | ON_CLICK -> NAVIGATE_TO 4:1434
- interaction 4:11613 @ node 4:1428 "Availability" | top-level 4:1408 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11614 @ node 4:1455 "Edit filters" | top-level 4:1434 | ON_CLICK -> OPEN_OVERLAY 4:1377
- interaction 4:11615 @ node 4:1462 "Vine tomatoes" | top-level 4:1434 | ON_CLICK -> NAVIGATE_TO 4:1491
- interaction 4:11616 @ node 4:1469 "Home tab" | top-level 4:1434 | ON_CLICK -> NAVIGATE_TO 4:1043
- interaction 4:11617 @ node 4:1474 "Explore tab" | top-level 4:1434 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11618 @ node 4:1479 "Orders tab" | top-level 4:1434 | ON_CLICK -> CONDITIONAL
- interaction 4:11619 @ node 4:1484 "Profile tab" | top-level 4:1434 | ON_CLICK -> NAVIGATE_TO 4:4072
- interaction 4:11620 @ node 4:1501 "Back" | top-level 4:1491 | ON_CLICK -> GO_BACK
- interaction 4:11621 @ node 4:5693 "View harvest photo" | top-level 4:1491 | ON_CLICK -> NAVIGATE_TO 4:5686
- interaction 4:11622 @ node 4:1514 "Sreyleak Farm" | top-level 4:1491 | ON_CLICK -> NAVIGATE_TO 4:1628
- interaction 4:11623 @ node 4:1524 "Quantity · 10 kg" | top-level 4:1491 | ON_CLICK -> OPEN_OVERLAY 4:5824
- interaction 4:11624 @ node 4:1531 "Request order" | top-level 4:1491 | ON_CLICK -> NAVIGATE_TO 4:1670
- interaction 4:11625 @ node 4:1546 "Back" | top-level 4:1536 | ON_CLICK -> GO_BACK
- interaction 4:11626 @ node 4:1566 "Browse other produce" | top-level 4:1536 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11627 @ node 4:1581 "Back" | top-level 4:1571 | ON_CLICK -> GO_BACK
- interaction 4:11628 @ node 4:1601 "Browse other produce" | top-level 4:1571 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11629 @ node 4:1609 "Dismiss" | top-level 4:1606 | ON_CLICK -> CLOSE_OVERLAY
- interaction 4:11630 @ node 4:1622 "Use 10 kg" | top-level 4:1606 | ON_CLICK -> NAVIGATE_TO 4:1670
- interaction 4:11631 @ node 4:1625 "Request 30 kg" | top-level 4:1606 | ON_CLICK -> NAVIGATE_TO 4:4920
- interaction 4:11632 @ node 4:1638 "Back" | top-level 4:1628 | ON_CLICK -> GO_BACK
- interaction 4:11633 @ node 4:1653 "Explore" | top-level 4:1628 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11634 @ node 4:1656 "Vine tomatoes" | top-level 4:1628 | ON_CLICK -> NAVIGATE_TO 4:1491
- interaction 4:11635 @ node 4:1662 "Baby bok choy" | top-level 4:1628 | ON_CLICK -> NAVIGATE_TO 4:1536
- interaction 4:11636 @ node 4:1680 "Back" | top-level 4:1670 | ON_CLICK -> GO_BACK
- interaction 4:11637 @ node 4:1689 "Vine tomatoes" | top-level 4:1670 | ON_CLICK -> NAVIGATE_TO 4:1491
- interaction 4:11638 @ node 4:1705 "Fulfillment method" | top-level 4:1670 | ON_CLICK -> OPEN_OVERLAY 4:5695
- interaction 4:11639 @ node 4:1714 "Review request" | top-level 4:1670 | ON_CLICK -> NAVIGATE_TO 4:1719
- interaction 4:11640 @ node 4:1729 "Back" | top-level 4:1719 | ON_CLICK -> GO_BACK
- interaction 4:11641 @ node 4:1738 "Vine tomatoes" | top-level 4:1719 | ON_CLICK -> NAVIGATE_TO 4:1491
- interaction 4:11642 @ node 4:1758 "Submit request" | top-level 4:1719 | ON_CLICK -> SET_VARIABLE; NAVIGATE_TO 4:1763
- interaction 4:11643 @ node 4:1773 "Back" | top-level 4:1763 | ON_CLICK -> GO_BACK
- interaction 4:11644 @ node 4:1789 "View order" | top-level 4:1763 | ON_CLICK -> NAVIGATE_TO 4:2180
- interaction 4:11645 @ node 4:1818 "Requested" | top-level 4:1794 | ON_CLICK -> NAVIGATE_TO 4:1886
- interaction 4:11646 @ node 4:1820 "Accepted" | top-level 4:1794 | ON_CLICK -> NAVIGATE_TO 4:1935
- interaction 4:11647 @ node 4:1823 "Delivered" | top-level 4:1794 | ON_CLICK -> NAVIGATE_TO 4:1984
- interaction 4:11648 @ node 4:1825 "Completed" | top-level 4:1794 | ON_CLICK -> NAVIGATE_TO 4:2033
- interaction 4:11649 @ node 4:1827 "Rejected" | top-level 4:1794 | ON_CLICK -> NAVIGATE_TO 4:2082
- interaction 4:11650 @ node 4:1829 "Cancelled orders" | top-level 4:1794 | ON_CLICK -> NAVIGATE_TO 4:2131
- interaction 4:11651 @ node 4:1835 "Vine tomatoes" | top-level 4:1794 | ON_CLICK -> NAVIGATE_TO 4:2180
- interaction 4:11652 @ node 4:1840 "Golden mangoes" | top-level 4:1794 | ON_CLICK -> NAVIGATE_TO 4:2600
- interaction 4:11653 @ node 4:1845 "Accepted orders" | top-level 4:1794 | ON_CLICK -> NAVIGATE_TO 4:1935
- interaction 4:11654 @ node 4:1851 "Rejected orders" | top-level 4:1794 | ON_CLICK -> NAVIGATE_TO 4:2082
- interaction 4:11655 @ node 4:1857 "Completed orders" | top-level 4:1794 | ON_CLICK -> NAVIGATE_TO 4:2033
- interaction 4:11656 @ node 4:1864 "Home tab" | top-level 4:1794 | ON_CLICK -> NAVIGATE_TO 4:1043
- interaction 4:11657 @ node 4:1869 "Explore tab" | top-level 4:1794 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11658 @ node 4:1879 "Profile tab" | top-level 4:1794 | ON_CLICK -> NAVIGATE_TO 4:4072
- interaction 4:11659 @ node 4:1907 "Vine tomatoes" | top-level 4:1886 | ON_CLICK -> NAVIGATE_TO 4:2180
- interaction 4:11660 @ node 4:1913 "Home tab" | top-level 4:1886 | ON_CLICK -> NAVIGATE_TO 4:1043
- interaction 4:11661 @ node 4:1918 "Explore tab" | top-level 4:1886 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11662 @ node 4:1923 "Orders tab" | top-level 4:1886 | ON_CLICK -> CONDITIONAL
- interaction 4:11663 @ node 4:1928 "Profile tab" | top-level 4:1886 | ON_CLICK -> NAVIGATE_TO 4:4072
- interaction 4:11664 @ node 4:1956 "Vine tomatoes" | top-level 4:1935 | ON_CLICK -> NAVIGATE_TO 4:2233
- interaction 4:11665 @ node 4:1962 "Home tab" | top-level 4:1935 | ON_CLICK -> NAVIGATE_TO 4:1043
- interaction 4:11666 @ node 4:1967 "Explore tab" | top-level 4:1935 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11667 @ node 4:1972 "Orders tab" | top-level 4:1935 | ON_CLICK -> CONDITIONAL
- interaction 4:11668 @ node 4:1977 "Profile tab" | top-level 4:1935 | ON_CLICK -> NAVIGATE_TO 4:4072
- interaction 4:11669 @ node 4:2005 "Vine tomatoes" | top-level 4:1984 | ON_CLICK -> NAVIGATE_TO 4:2277
- interaction 4:11670 @ node 4:2011 "Home tab" | top-level 4:1984 | ON_CLICK -> NAVIGATE_TO 4:1043
- interaction 4:11671 @ node 4:2016 "Explore tab" | top-level 4:1984 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11672 @ node 4:2021 "Orders tab" | top-level 4:1984 | ON_CLICK -> CONDITIONAL
- interaction 4:11673 @ node 4:2026 "Profile tab" | top-level 4:1984 | ON_CLICK -> NAVIGATE_TO 4:4072
- interaction 4:11674 @ node 4:2054 "Vine tomatoes" | top-level 4:2033 | ON_CLICK -> NAVIGATE_TO 4:2497
- interaction 4:11675 @ node 4:2060 "Home tab" | top-level 4:2033 | ON_CLICK -> NAVIGATE_TO 4:1043
- interaction 4:11676 @ node 4:2065 "Explore tab" | top-level 4:2033 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11677 @ node 4:2070 "Orders tab" | top-level 4:2033 | ON_CLICK -> CONDITIONAL
- interaction 4:11678 @ node 4:2075 "Profile tab" | top-level 4:2033 | ON_CLICK -> NAVIGATE_TO 4:4072
- interaction 4:11679 @ node 4:2103 "Vine tomatoes" | top-level 4:2082 | ON_CLICK -> NAVIGATE_TO 4:5039
- interaction 4:11680 @ node 4:2109 "Home tab" | top-level 4:2082 | ON_CLICK -> NAVIGATE_TO 4:1043
- interaction 4:11681 @ node 4:2114 "Explore tab" | top-level 4:2082 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11682 @ node 4:2119 "Orders tab" | top-level 4:2082 | ON_CLICK -> CONDITIONAL
- interaction 4:11683 @ node 4:2124 "Profile tab" | top-level 4:2082 | ON_CLICK -> NAVIGATE_TO 4:4072
- interaction 4:11684 @ node 4:2152 "Vine tomatoes" | top-level 4:2131 | ON_CLICK -> NAVIGATE_TO 4:5008
- interaction 4:11685 @ node 4:2158 "Home tab" | top-level 4:2131 | ON_CLICK -> NAVIGATE_TO 4:1043
- interaction 4:11686 @ node 4:2163 "Explore tab" | top-level 4:2131 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11687 @ node 4:2168 "Orders tab" | top-level 4:2131 | ON_CLICK -> CONDITIONAL
- interaction 4:11688 @ node 4:2173 "Profile tab" | top-level 4:2131 | ON_CLICK -> NAVIGATE_TO 4:4072
- interaction 4:11689 @ node 4:2190 "Back" | top-level 4:2180 | ON_CLICK -> GO_BACK
- interaction 4:11690 @ node 4:5814 "DEMO: FARMER" | top-level 4:2180 | ON_CLICK -> NAVIGATE_TO 4:3427
- interaction 4:11691 @ node 4:2221 "Report an issue" | top-level 4:2180 | ON_CLICK -> NAVIGATE_TO 4:4574
- interaction 4:11692 @ node 4:2228 "Cancel request" | top-level 4:2180 | ON_CLICK -> OPEN_OVERLAY 4:4990
- interaction 4:11693 @ node 4:2243 "Back" | top-level 4:2233 | ON_CLICK -> GO_BACK
- interaction 4:11694 @ node 4:2269 "Report an issue" | top-level 4:2233 | ON_CLICK -> NAVIGATE_TO 4:4574
- interaction 4:11695 @ node 4:2287 "Back" | top-level 4:2277 | ON_CLICK -> GO_BACK
- interaction 4:11696 @ node 4:2315 "Confirm 9 kg received" | top-level 4:2277 | ON_CLICK -> SET_VARIABLE; NAVIGATE_TO 4:2323
- interaction 4:11697 @ node 4:2318 "Quantity is different" | top-level 4:2277 | ON_CLICK -> SET_VARIABLE; NAVIGATE_TO 4:4951
- interaction 4:11698 @ node 4:2333 "Back" | top-level 4:2323 | ON_CLICK -> GO_BACK
- interaction 4:11523 @ node 4:5810 "TEST OUTCOMES" | top-level 4:2323 | ON_CLICK -> OPEN_OVERLAY 4:5796
- interaction 4:11699 @ node 4:2362 "Report TEST payment" | top-level 4:2323 | ON_CLICK -> NAVIGATE_TO 4:2370
- interaction 4:11700 @ node 4:2365 "View payment status" | top-level 4:2323 | ON_CLICK -> NAVIGATE_TO 4:2426
- interaction 4:11701 @ node 4:2380 "Back" | top-level 4:2370 | ON_CLICK -> GO_BACK
- interaction 4:11702 @ node 4:2403 "Submit payment report" | top-level 4:2370 | ON_CLICK -> OPEN_OVERLAY 4:2408
- interaction 4:11703 @ node 4:2411 "Dismiss" | top-level 4:2408 | ON_CLICK -> CLOSE_OVERLAY
- interaction 4:11704 @ node 4:2420 "Confirm report" | top-level 4:2408 | ON_CLICK -> SET_VARIABLE; NAVIGATE_TO 4:2459
- interaction 4:11705 @ node 4:2423 "Edit report" | top-level 4:2408 | ON_CLICK -> NAVIGATE_TO 4:2370
- interaction 4:11706 @ node 4:2436 "Back" | top-level 4:2426 | ON_CLICK -> GO_BACK
- interaction 4:11707 @ node 4:5812 "TEST OUTCOMES" | top-level 4:2426 | ON_CLICK -> OPEN_OVERLAY 4:5796
- interaction 4:11708 @ node 4:2454 "Open TEST payment" | top-level 4:2426 | ON_CLICK -> NAVIGATE_TO 4:2323
- interaction 4:11994 @ node 4:2459 "Payment reported" | top-level 4:2459 | AFTER_DELAY -> SET_VARIABLE; NAVIGATE_TO 4:2497
- interaction 4:11709 @ node 4:2469 "Back" | top-level 4:2459 | ON_CLICK -> GO_BACK
- interaction 4:11710 @ node 4:2489 "Report an issue" | top-level 4:2459 | ON_CLICK -> NAVIGATE_TO 4:4574
- interaction 4:11711 @ node 4:2507 "Back" | top-level 4:2497 | ON_CLICK -> GO_BACK
- interaction 4:11712 @ node 4:5818 "DEMO: FARMER" | top-level 4:2497 | ON_CLICK -> NAVIGATE_TO 4:3931
- interaction 4:11713 @ node 4:2529 "View purchase history" | top-level 4:2497 | ON_CLICK -> NAVIGATE_TO 4:2600
- interaction 4:11714 @ node 4:2544 "Back" | top-level 4:2534 | ON_CLICK -> GO_BACK
- interaction 4:11715 @ node 4:2562 "Review payment report" | top-level 4:2534 | ON_CLICK -> NAVIGATE_TO 4:2370
- interaction 4:11716 @ node 4:2577 "Back" | top-level 4:2567 | ON_CLICK -> GO_BACK
- interaction 4:11717 @ node 4:2595 "Open new instructions" | top-level 4:2567 | ON_CLICK -> NAVIGATE_TO 4:2323
- interaction 4:11718 @ node 4:2621 "Vine tomatoes" | top-level 4:2600 | ON_CLICK -> NAVIGATE_TO 4:2654
- interaction 4:11719 @ node 4:2632 "Home tab" | top-level 4:2600 | ON_CLICK -> NAVIGATE_TO 4:1043
- interaction 4:11720 @ node 4:2637 "Explore tab" | top-level 4:2600 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11721 @ node 4:2642 "Orders tab" | top-level 4:2600 | ON_CLICK -> CONDITIONAL
- interaction 4:11722 @ node 4:2647 "Profile tab" | top-level 4:2600 | ON_CLICK -> NAVIGATE_TO 4:4072
- interaction 4:11723 @ node 4:2664 "Back" | top-level 4:2654 | ON_CLICK -> GO_BACK
- interaction 4:11724 @ node 4:2716 "Open profile" | top-level 4:2701 | ON_CLICK -> NAVIGATE_TO 4:4157
- interaction 4:11725 @ node 4:2724 "Editorial feature" | top-level 4:2701 | ON_CLICK -> NAVIGATE_TO 4:3427
- interaction 4:11726 @ node 4:2749 "Add produce" | top-level 4:2701 | ON_CLICK -> NAVIGATE_TO 4:3111
- interaction 4:11727 @ node 4:2751 "Manage listings" | top-level 4:2701 | ON_CLICK -> NAVIGATE_TO 4:2805
- interaction 4:11728 @ node 4:2753 "View orders" | top-level 4:2701 | ON_CLICK -> NAVIGATE_TO 4:3427
- interaction 4:11729 @ node 4:2757 "View sales" | top-level 4:2701 | ON_CLICK -> NAVIGATE_TO 4:3732
- interaction 4:11730 @ node 4:2770 "View all" | top-level 4:2701 | ON_CLICK -> NAVIGATE_TO 4:3427
- interaction 4:11731 @ node 4:2772 "Vine tomatoes · Sokha Chea" | top-level 4:2701 | ON_CLICK -> NAVIGATE_TO 4:3495
- interaction 4:11732 @ node 4:2783 "Listings tab" | top-level 4:2701 | ON_CLICK -> NAVIGATE_TO 4:2805
- interaction 4:11733 @ node 4:2788 "Orders tab" | top-level 4:2701 | ON_CLICK -> CONDITIONAL
- interaction 4:11734 @ node 4:2793 "Sales tab" | top-level 4:2701 | ON_CLICK -> NAVIGATE_TO 4:3732
- interaction 4:11735 @ node 4:2798 "Profile tab" | top-level 4:2701 | ON_CLICK -> NAVIGATE_TO 4:4157
- interaction 4:11736 @ node 4:2829 "Active" | top-level 4:2805 | ON_CLICK -> NAVIGATE_TO 4:2892
- interaction 4:11737 @ node 4:2831 "Out of stock" | top-level 4:2805 | ON_CLICK -> NAVIGATE_TO 4:2955
- interaction 4:11738 @ node 4:2833 "Closed listings" | top-level 4:2805 | ON_CLICK -> NAVIGATE_TO 4:3011
- interaction 4:11739 @ node 4:2839 "Vine tomatoes · Active" | top-level 4:2805 | ON_CLICK -> NAVIGATE_TO 4:3065
- interaction 4:11740 @ node 4:2846 "Baby bok choy · Active" | top-level 4:2805 | ON_CLICK -> NAVIGATE_TO 4:3065
- interaction 4:11741 @ node 4:2853 "Golden mangoes · Out of stock" | top-level 4:2805 | ON_CLICK -> NAVIGATE_TO 4:2955
- interaction 4:11742 @ node 4:2861 "Add produce" | top-level 4:2805 | ON_CLICK -> NAVIGATE_TO 4:3111
- interaction 4:11743 @ node 4:2865 "Home tab" | top-level 4:2805 | ON_CLICK -> NAVIGATE_TO 4:2701
- interaction 4:11744 @ node 4:2875 "Orders tab" | top-level 4:2805 | ON_CLICK -> CONDITIONAL
- interaction 4:11745 @ node 4:2880 "Sales tab" | top-level 4:2805 | ON_CLICK -> NAVIGATE_TO 4:3732
- interaction 4:11746 @ node 4:2885 "Profile tab" | top-level 4:2805 | ON_CLICK -> NAVIGATE_TO 4:4157
- interaction 4:11747 @ node 4:2913 "Vine tomatoes · Active" | top-level 4:2892 | ON_CLICK -> NAVIGATE_TO 4:3065
- interaction 4:11748 @ node 4:2920 "Baby bok choy · Active" | top-level 4:2892 | ON_CLICK -> NAVIGATE_TO 4:3065
- interaction 4:11749 @ node 4:2928 "Home tab" | top-level 4:2892 | ON_CLICK -> NAVIGATE_TO 4:2701
- interaction 4:11750 @ node 4:2933 "Listings tab" | top-level 4:2892 | ON_CLICK -> NAVIGATE_TO 4:2805
- interaction 4:11751 @ node 4:2938 "Orders tab" | top-level 4:2892 | ON_CLICK -> CONDITIONAL
- interaction 4:11752 @ node 4:2943 "Sales tab" | top-level 4:2892 | ON_CLICK -> NAVIGATE_TO 4:3732
- interaction 4:11753 @ node 4:2948 "Profile tab" | top-level 4:2892 | ON_CLICK -> NAVIGATE_TO 4:4157
- interaction 4:11754 @ node 4:2976 "Golden mangoes" | top-level 4:2955 | ON_CLICK -> NAVIGATE_TO 4:3358
- interaction 4:11755 @ node 4:2984 "Home tab" | top-level 4:2955 | ON_CLICK -> NAVIGATE_TO 4:2701
- interaction 4:11756 @ node 4:2989 "Listings tab" | top-level 4:2955 | ON_CLICK -> NAVIGATE_TO 4:2805
- interaction 4:11757 @ node 4:2994 "Orders tab" | top-level 4:2955 | ON_CLICK -> CONDITIONAL
- interaction 4:11758 @ node 4:2999 "Sales tab" | top-level 4:2955 | ON_CLICK -> NAVIGATE_TO 4:3732
- interaction 4:11759 @ node 4:3004 "Profile tab" | top-level 4:2955 | ON_CLICK -> NAVIGATE_TO 4:4157
- interaction 4:11760 @ node 4:3038 "Home tab" | top-level 4:3011 | ON_CLICK -> NAVIGATE_TO 4:2701
- interaction 4:11761 @ node 4:3043 "Listings tab" | top-level 4:3011 | ON_CLICK -> NAVIGATE_TO 4:2805
- interaction 4:11762 @ node 4:3048 "Orders tab" | top-level 4:3011 | ON_CLICK -> CONDITIONAL
- interaction 4:11763 @ node 4:3053 "Sales tab" | top-level 4:3011 | ON_CLICK -> NAVIGATE_TO 4:3732
- interaction 4:11764 @ node 4:3058 "Profile tab" | top-level 4:3011 | ON_CLICK -> NAVIGATE_TO 4:4157
- interaction 4:11765 @ node 4:3075 "Back" | top-level 4:3065 | ON_CLICK -> GO_BACK
- interaction 4:11766 @ node 4:3096 "Inventory management" | top-level 4:3065 | ON_CLICK -> NAVIGATE_TO 4:3358
- interaction 4:11767 @ node 4:3103 "Edit listing" | top-level 4:3065 | ON_CLICK -> NAVIGATE_TO 4:3271
- interaction 4:11768 @ node 4:3106 "Close listing" | top-level 4:3065 | ON_CLICK -> OPEN_OVERLAY 4:3325
- interaction 4:11769 @ node 4:3121 "Back" | top-level 4:3111 | ON_CLICK -> GO_BACK
- interaction 4:11770 @ node 4:3148 "Continue to stock and price" | top-level 4:3111 | ON_CLICK -> NAVIGATE_TO 4:3153
- interaction 4:11771 @ node 4:3163 "Back" | top-level 4:3153 | ON_CLICK -> GO_BACK
- interaction 4:11772 @ node 4:3197 "Preview listing" | top-level 4:3153 | ON_CLICK -> NAVIGATE_TO 4:3202
- interaction 4:11773 @ node 4:3212 "Back" | top-level 4:3202 | ON_CLICK -> GO_BACK
- interaction 4:11774 @ node 4:3235 "Publish listing" | top-level 4:3202 | ON_CLICK -> NAVIGATE_TO 4:3240
- interaction 4:11775 @ node 4:3250 "Back" | top-level 4:3240 | ON_CLICK -> GO_BACK
- interaction 4:11776 @ node 4:5820 "DEMO: BUYER" | top-level 4:3240 | ON_CLICK -> NAVIGATE_TO 4:1043
- interaction 4:11777 @ node 4:3266 "Manage listings" | top-level 4:3240 | ON_CLICK -> NAVIGATE_TO 4:2805
- interaction 4:11778 @ node 4:3281 "Back" | top-level 4:3271 | ON_CLICK -> GO_BACK
- interaction 4:11779 @ node 4:3290 "Manage produce photos" | top-level 4:3271 | ON_CLICK -> OPEN_OVERLAY 4:3343
- interaction 4:11780 @ node 4:3320 "Save changes" | top-level 4:3271 | ON_CLICK -> NAVIGATE_TO 4:3065
- interaction 4:11781 @ node 4:3328 "Dismiss" | top-level 4:3325 | ON_CLICK -> CLOSE_OVERLAY
- interaction 4:11782 @ node 4:3337 "Close listing" | top-level 4:3325 | ON_CLICK -> NAVIGATE_TO 4:3011
- interaction 4:11783 @ node 4:3340 "Keep listing active" | top-level 4:3325 | ON_CLICK -> NAVIGATE_TO 4:3065
- interaction 4:11784 @ node 4:3346 "Dismiss" | top-level 4:3343 | ON_CLICK -> CLOSE_OVERLAY
- interaction 4:11785 @ node 4:3352 "Delete photo" | top-level 4:3343 | ON_CLICK -> NAVIGATE_TO 4:3271
- interaction 4:11786 @ node 4:3355 "Keep photo" | top-level 4:3343 | ON_CLICK -> NAVIGATE_TO 4:3271
- interaction 4:11787 @ node 4:3368 "Back" | top-level 4:3358 | ON_CLICK -> GO_BACK
- interaction 4:11788 @ node 4:3391 "Adjust stock" | top-level 4:3358 | ON_CLICK -> OPEN_OVERLAY 4:3407
- interaction 4:11789 @ node 4:3410 "Dismiss" | top-level 4:3407 | ON_CLICK -> CLOSE_OVERLAY
- interaction 4:11790 @ node 4:3424 "Save adjustment" | top-level 4:3407 | ON_CLICK -> NAVIGATE_TO 4:3358
- interaction 4:11791 @ node 4:3451 "Accepted" | top-level 4:3427 | ON_CLICK -> SET_VARIABLE; NAVIGATE_TO 4:3545
- interaction 4:11792 @ node 4:3453 "Delivered" | top-level 4:3427 | ON_CLICK -> SET_VARIABLE; NAVIGATE_TO 4:3632
- interaction 4:11793 @ node 4:3455 "Vine tomatoes · Sokha Chea" | top-level 4:3427 | ON_CLICK -> NAVIGATE_TO 4:3495
- interaction 4:11794 @ node 4:3460 "Accept request" | top-level 4:3427 | ON_CLICK -> SET_VARIABLE; NAVIGATE_TO 4:3545
- interaction 4:11795 @ node 4:3464 "Decline request" | top-level 4:3427 | ON_CLICK -> OPEN_OVERLAY 4:3710
- interaction 4:11796 @ node 4:3468 "Home tab" | top-level 4:3427 | ON_CLICK -> NAVIGATE_TO 4:2701
- interaction 4:11797 @ node 4:3473 "Listings tab" | top-level 4:3427 | ON_CLICK -> NAVIGATE_TO 4:2805
- interaction 4:11798 @ node 4:3483 "Sales tab" | top-level 4:3427 | ON_CLICK -> NAVIGATE_TO 4:3732
- interaction 4:11799 @ node 4:3488 "Profile tab" | top-level 4:3427 | ON_CLICK -> NAVIGATE_TO 4:4157
- interaction 4:11800 @ node 4:3505 "Back" | top-level 4:3495 | ON_CLICK -> GO_BACK
- interaction 4:11801 @ node 4:3537 "Accept and reserve 10 kg" | top-level 4:3495 | ON_CLICK -> SET_VARIABLE; NAVIGATE_TO 4:3545
- interaction 4:11802 @ node 4:3540 "Decline request" | top-level 4:3495 | ON_CLICK -> OPEN_OVERLAY 4:3710
- interaction 4:11803 @ node 4:3555 "Back" | top-level 4:3545 | ON_CLICK -> GO_BACK
- interaction 4:11804 @ node 4:3582 "Record actual delivery" | top-level 4:3545 | ON_CLICK -> NAVIGATE_TO 4:3587
- interaction 4:11805 @ node 4:3597 "Back" | top-level 4:3587 | ON_CLICK -> GO_BACK
- interaction 4:11806 @ node 4:3627 "Submit delivery confirmation" | top-level 4:3587 | ON_CLICK -> SET_VARIABLE; NAVIGATE_TO 4:3632
- interaction 4:11807 @ node 4:3642 "Back" | top-level 4:3632 | ON_CLICK -> GO_BACK
- interaction 4:11808 @ node 4:5816 "DEMO: BUYER" | top-level 4:3632 | ON_CLICK -> NAVIGATE_TO 4:2277
- interaction 4:11809 @ node 4:3666 "Back to orders" | top-level 4:3632 | ON_CLICK -> NAVIGATE_TO 4:3427
- interaction 4:11810 @ node 4:3681 "Back" | top-level 4:3671 | ON_CLICK -> GO_BACK
- interaction 4:11811 @ node 4:5822 "DEMO: BUYER" | top-level 4:3671 | ON_CLICK -> NAVIGATE_TO 4:2323
- interaction 4:11812 @ node 4:3705 "View outstanding payments" | top-level 4:3671 | ON_CLICK -> NAVIGATE_TO 4:4001
- interaction 4:11813 @ node 4:3713 "Dismiss" | top-level 4:3710 | ON_CLICK -> CLOSE_OVERLAY
- interaction 4:11814 @ node 4:3726 "Decline order" | top-level 4:3710 | ON_CLICK -> SET_VARIABLE; NAVIGATE_TO 4:5039
- interaction 4:11815 @ node 4:3729 "Keep request" | top-level 4:3710 | ON_CLICK -> NAVIGATE_TO 4:3495
- interaction 4:11816 @ node 4:3754 "Daily" | top-level 4:3732 | ON_CLICK -> NAVIGATE_TO 4:5555
- interaction 4:11817 @ node 4:3758 "Monthly" | top-level 4:3732 | ON_CLICK -> NAVIGATE_TO 4:3838
- interaction 4:11818 @ node 4:3798 "Recent transactions" | top-level 4:3732 | ON_CLICK -> NAVIGATE_TO 4:3931
- interaction 4:11819 @ node 4:3804 "Outstanding payments" | top-level 4:3732 | ON_CLICK -> NAVIGATE_TO 4:4001
- interaction 4:11820 @ node 4:3811 "Home tab" | top-level 4:3732 | ON_CLICK -> NAVIGATE_TO 4:2701
- interaction 4:11821 @ node 4:3816 "Listings tab" | top-level 4:3732 | ON_CLICK -> NAVIGATE_TO 4:2805
- interaction 4:11822 @ node 4:3821 "Orders tab" | top-level 4:3732 | ON_CLICK -> CONDITIONAL
- interaction 4:11823 @ node 4:3831 "Profile tab" | top-level 4:3732 | ON_CLICK -> NAVIGATE_TO 4:4157
- interaction 4:11824 @ node 4:3860 "Daily" | top-level 4:3838 | ON_CLICK -> NAVIGATE_TO 4:5555
- interaction 4:11825 @ node 4:3862 "Weekly" | top-level 4:3838 | ON_CLICK -> NAVIGATE_TO 4:3732
- interaction 4:11826 @ node 4:3897 "Payment history" | top-level 4:3838 | ON_CLICK -> NAVIGATE_TO 4:3931
- interaction 4:11827 @ node 4:3904 "Home tab" | top-level 4:3838 | ON_CLICK -> NAVIGATE_TO 4:2701
- interaction 4:11828 @ node 4:3909 "Listings tab" | top-level 4:3838 | ON_CLICK -> NAVIGATE_TO 4:2805
- interaction 4:11829 @ node 4:3914 "Orders tab" | top-level 4:3838 | ON_CLICK -> CONDITIONAL
- interaction 4:11830 @ node 4:3919 "Sales tab" | top-level 4:3838 | ON_CLICK -> NAVIGATE_TO 4:3732
- interaction 4:11831 @ node 4:3924 "Profile tab" | top-level 4:3838 | ON_CLICK -> NAVIGATE_TO 4:4157
- interaction 4:11832 @ node 4:3952 "Sokha Chea · #FZ-1042" | top-level 4:3931 | ON_CLICK -> NAVIGATE_TO 4:2654
- interaction 4:11833 @ node 4:3967 "Outstanding payments" | top-level 4:3931 | ON_CLICK -> NAVIGATE_TO 4:4001
- interaction 4:11834 @ node 4:3974 "Home tab" | top-level 4:3931 | ON_CLICK -> NAVIGATE_TO 4:2701
- interaction 4:11835 @ node 4:3979 "Listings tab" | top-level 4:3931 | ON_CLICK -> NAVIGATE_TO 4:2805
- interaction 4:11836 @ node 4:3984 "Orders tab" | top-level 4:3931 | ON_CLICK -> CONDITIONAL
- interaction 4:11837 @ node 4:3989 "Sales tab" | top-level 4:3931 | ON_CLICK -> NAVIGATE_TO 4:3732
- interaction 4:11838 @ node 4:3994 "Profile tab" | top-level 4:3931 | ON_CLICK -> NAVIGATE_TO 4:4157
- interaction 4:11839 @ node 4:4031 "Sokha Chea · #FZ-1042" | top-level 4:4001 | ON_CLICK -> NAVIGATE_TO 4:3671
- interaction 4:11840 @ node 4:4045 "Home tab" | top-level 4:4001 | ON_CLICK -> NAVIGATE_TO 4:2701
- interaction 4:11841 @ node 4:4050 "Listings tab" | top-level 4:4001 | ON_CLICK -> NAVIGATE_TO 4:2805
- interaction 4:11842 @ node 4:4055 "Orders tab" | top-level 4:4001 | ON_CLICK -> CONDITIONAL
- interaction 4:11843 @ node 4:4060 "Sales tab" | top-level 4:4001 | ON_CLICK -> NAVIGATE_TO 4:3732
- interaction 4:11844 @ node 4:4065 "Profile tab" | top-level 4:4001 | ON_CLICK -> NAVIGATE_TO 4:4157
- interaction 4:11845 @ node 4:4093 "Profile identity" | top-level 4:4072 | ON_CLICK -> NAVIGATE_TO 4:4340
- interaction 4:11846 @ node 4:4112 "Purchase history" | top-level 4:4072 | ON_CLICK -> NAVIGATE_TO 4:2600
- interaction 4:11847 @ node 4:4118 "Account settings" | top-level 4:4072 | ON_CLICK -> NAVIGATE_TO 4:4248
- interaction 4:11848 @ node 4:4124 "Help and information" | top-level 4:4072 | ON_CLICK -> NAVIGATE_TO 4:4523
- interaction 4:11849 @ node 4:4131 "Log out" | top-level 4:4072 | ON_CLICK -> OPEN_OVERLAY 4:4730
- interaction 4:11850 @ node 4:4135 "Home tab" | top-level 4:4072 | ON_CLICK -> NAVIGATE_TO 4:1043
- interaction 4:11851 @ node 4:4140 "Explore tab" | top-level 4:4072 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11852 @ node 4:4145 "Orders tab" | top-level 4:4072 | ON_CLICK -> CONDITIONAL
- interaction 4:11853 @ node 4:4178 "Profile identity" | top-level 4:4157 | ON_CLICK -> NAVIGATE_TO 4:4384
- interaction 4:11854 @ node 4:4199 "Edit" | top-level 4:4157 | ON_CLICK -> NAVIGATE_TO 4:4422
- interaction 4:11855 @ node 4:4204 "Account settings" | top-level 4:4157 | ON_CLICK -> NAVIGATE_TO 4:4248
- interaction 4:11856 @ node 4:4210 "Help and information" | top-level 4:4157 | ON_CLICK -> NAVIGATE_TO 4:4523
- interaction 4:11857 @ node 4:4217 "Log out" | top-level 4:4157 | ON_CLICK -> OPEN_OVERLAY 4:4730
- interaction 4:11858 @ node 4:4221 "Home tab" | top-level 4:4157 | ON_CLICK -> NAVIGATE_TO 4:2701
- interaction 4:11859 @ node 4:4226 "Listings tab" | top-level 4:4157 | ON_CLICK -> NAVIGATE_TO 4:2805
- interaction 4:11860 @ node 4:4231 "Orders tab" | top-level 4:4157 | ON_CLICK -> CONDITIONAL
- interaction 4:11861 @ node 4:4236 "Sales tab" | top-level 4:4157 | ON_CLICK -> NAVIGATE_TO 4:3732
- interaction 4:11862 @ node 4:4258 "Back" | top-level 4:4248 | ON_CLICK -> GO_BACK
- interaction 4:11863 @ node 4:4269 "Edit profile" | top-level 4:4248 | ON_CLICK -> NAVIGATE_TO 4:4307
- interaction 4:11864 @ node 4:4275 "Change password" | top-level 4:4248 | ON_CLICK -> NAVIGATE_TO 4:966
- interaction 4:11865 @ node 4:4283 "Language" | top-level 4:4248 | ON_CLICK -> OPEN_OVERLAY 4:479
- interaction 4:11866 @ node 4:4289 "Delivery addresses" | top-level 4:4248 | ON_CLICK -> NAVIGATE_TO 4:4459
- interaction 4:11867 @ node 4:4295 "Help and support" | top-level 4:4248 | ON_CLICK -> NAVIGATE_TO 4:4523
- interaction 4:11868 @ node 4:4302 "Log out" | top-level 4:4248 | ON_CLICK -> OPEN_OVERLAY 4:4730
- interaction 4:11869 @ node 4:4317 "Back" | top-level 4:4307 | ON_CLICK -> GO_BACK
- interaction 4:11870 @ node 4:4326 "Buyer profile" | top-level 4:4307 | ON_CLICK -> NAVIGATE_TO 4:4340
- interaction 4:11871 @ node 4:4332 "Farmer profile" | top-level 4:4307 | ON_CLICK -> NAVIGATE_TO 4:4384
- interaction 4:11872 @ node 4:4350 "Back" | top-level 4:4340 | ON_CLICK -> GO_BACK
- interaction 4:11873 @ node 4:4372 "Delivery addresses" | top-level 4:4340 | ON_CLICK -> NAVIGATE_TO 4:4459
- interaction 4:11874 @ node 4:4379 "Save changes" | top-level 4:4340 | ON_CLICK -> NAVIGATE_TO 4:4072
- interaction 4:11875 @ node 4:4394 "Back" | top-level 4:4384 | ON_CLICK -> GO_BACK
- interaction 4:11876 @ node 4:4417 "Save changes" | top-level 4:4384 | ON_CLICK -> NAVIGATE_TO 4:4157
- interaction 4:11877 @ node 4:4432 "Back" | top-level 4:4422 | ON_CLICK -> GO_BACK
- interaction 4:11878 @ node 4:4454 "Save farm details" | top-level 4:4422 | ON_CLICK -> NAVIGATE_TO 4:4157
- interaction 4:11879 @ node 4:4469 "Back" | top-level 4:4459 | ON_CLICK -> GO_BACK
- interaction 4:11880 @ node 4:4478 "Home · Primary" | top-level 4:4459 | ON_CLICK -> NAVIGATE_TO 4:4486
- interaction 4:11881 @ node 4:4496 "Back" | top-level 4:4486 | ON_CLICK -> GO_BACK
- interaction 4:11882 @ node 4:4518 "Save address" | top-level 4:4486 | ON_CLICK -> NAVIGATE_TO 4:4459
- interaction 4:11883 @ node 4:4533 "Back" | top-level 4:4523 | ON_CLICK -> GO_BACK
- interaction 4:11884 @ node 4:4542 "Help and support" | top-level 4:4523 | ON_CLICK -> NAVIGATE_TO 4:4574
- interaction 4:11885 @ node 4:4548 "Report an issue" | top-level 4:4523 | ON_CLICK -> NAVIGATE_TO 4:4574
- interaction 4:11886 @ node 4:4554 "Terms and conditions" | top-level 4:4523 | ON_CLICK -> NAVIGATE_TO 4:4642
- interaction 4:11887 @ node 4:4560 "Privacy policy" | top-level 4:4523 | ON_CLICK -> NAVIGATE_TO 4:4672
- interaction 4:11888 @ node 4:4566 "About Kaksekar" | top-level 4:4523 | ON_CLICK -> NAVIGATE_TO 4:4702
- interaction 4:11889 @ node 4:4584 "Back" | top-level 4:4574 | ON_CLICK -> GO_BACK
- interaction 4:11890 @ node 4:4606 "Send report" | top-level 4:4574 | ON_CLICK -> NAVIGATE_TO 4:4611
- interaction 4:11891 @ node 4:4621 "Back" | top-level 4:4611 | ON_CLICK -> GO_BACK
- interaction 4:11892 @ node 4:4637 "Back to help" | top-level 4:4611 | ON_CLICK -> NAVIGATE_TO 4:4523
- interaction 4:11893 @ node 4:4652 "Back" | top-level 4:4642 | ON_CLICK -> GO_BACK
- interaction 4:11894 @ node 4:4682 "Back" | top-level 4:4672 | ON_CLICK -> GO_BACK
- interaction 4:11895 @ node 4:4733 "Dismiss" | top-level 4:4730 | ON_CLICK -> CLOSE_OVERLAY
- interaction 4:11896 @ node 4:4739 "Log out" | top-level 4:4730 | ON_CLICK -> SET_VARIABLE; SET_VARIABLE; SET_VARIABLE; NAVIGATE_TO 4:605
- interaction 4:11897 @ node 4:4742 "Stay signed in" | top-level 4:4730 | ON_CLICK -> CLOSE_OVERLAY
- interaction 4:11898 @ node 4:4755 "Back" | top-level 4:4745 | ON_CLICK -> GO_BACK
- interaction 4:11899 @ node 4:5916 "Connection troubleshooting" | top-level 4:4745 | ON_CLICK -> NAVIGATE_TO 4:4889
- interaction 4:11900 @ node 4:4771 "Browse all produce" | top-level 4:4745 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11901 @ node 4:4804 "Explore produce" | top-level 4:4776 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11902 @ node 4:4808 "Home tab" | top-level 4:4776 | ON_CLICK -> NAVIGATE_TO 4:1043
- interaction 4:11903 @ node 4:4813 "Explore tab" | top-level 4:4776 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11904 @ node 4:4818 "Orders tab" | top-level 4:4776 | ON_CLICK -> CONDITIONAL
- interaction 4:11905 @ node 4:4823 "Profile tab" | top-level 4:4776 | ON_CLICK -> NAVIGATE_TO 4:4072
- interaction 4:11906 @ node 4:4858 "Add produce" | top-level 4:4830 | ON_CLICK -> NAVIGATE_TO 4:3111
- interaction 4:11907 @ node 4:4862 "Home tab" | top-level 4:4830 | ON_CLICK -> NAVIGATE_TO 4:2701
- interaction 4:11908 @ node 4:4867 "Listings tab" | top-level 4:4830 | ON_CLICK -> NAVIGATE_TO 4:2805
- interaction 4:11909 @ node 4:4872 "Orders tab" | top-level 4:4830 | ON_CLICK -> CONDITIONAL
- interaction 4:11910 @ node 4:4877 "Sales tab" | top-level 4:4830 | ON_CLICK -> NAVIGATE_TO 4:3732
- interaction 4:11911 @ node 4:4882 "Profile tab" | top-level 4:4830 | ON_CLICK -> NAVIGATE_TO 4:4157
- interaction 4:11912 @ node 4:4899 "Back" | top-level 4:4889 | ON_CLICK -> GO_BACK
- interaction 4:11913 @ node 4:4915 "Try again" | top-level 4:4889 | ON_CLICK -> NAVIGATE_TO 4:1153
- interaction 4:11914 @ node 4:4930 "Back" | top-level 4:4920 | ON_CLICK -> GO_BACK
- interaction 4:11915 @ node 4:4946 "Change quantity" | top-level 4:4920 | ON_CLICK -> OPEN_OVERLAY 4:5824
- interaction 4:11916 @ node 4:4961 "Back" | top-level 4:4951 | ON_CLICK -> GO_BACK
- interaction 4:11917 @ node 4:4985 "Report quantity issue" | top-level 4:4951 | ON_CLICK -> NAVIGATE_TO 4:4611
- interaction 4:11918 @ node 4:4993 "Dismiss" | top-level 4:4990 | ON_CLICK -> CLOSE_OVERLAY
- interaction 4:11919 @ node 4:5002 "Cancel request" | top-level 4:4990 | ON_CLICK -> SET_VARIABLE; NAVIGATE_TO 4:5008
- interaction 4:11920 @ node 4:5005 "Keep request" | top-level 4:4990 | ON_CLICK -> CLOSE_OVERLAY
- interaction 4:11921 @ node 4:5018 "Back" | top-level 4:5008 | ON_CLICK -> GO_BACK
- interaction 4:11922 @ node 4:5034 "View cancelled orders" | top-level 4:5008 | ON_CLICK -> NAVIGATE_TO 4:2131
- interaction 4:11923 @ node 4:5049 "Back" | top-level 4:5039 | ON_CLICK -> GO_BACK
- interaction 4:11924 @ node 4:5065 "View farmer orders" | top-level 4:5039 | ON_CLICK -> NAVIGATE_TO 4:3427
- interaction 4:11925 @ node 4:5103 "ចូលគណនី" | top-level 4:5070 | ON_CLICK -> NAVIGATE_TO 4:5153
- interaction 4:11926 @ node 4:5106 "បង្កើតគណនី" | top-level 4:5070 | ON_CLICK -> NAVIGATE_TO 4:5111
- interaction 4:11927 @ node 4:5148 "បន្ត" | top-level 4:5111 | ON_CLICK -> NAVIGATE_TO 4:5153
- interaction 4:11928 @ node 4:5168 "Open profile" | top-level 4:5153 | ON_CLICK -> NAVIGATE_TO 4:5481
- interaction 4:11929 @ node 4:5176 "ស្វែងរកកសិផល" | top-level 4:5153 | ON_CLICK -> NAVIGATE_TO 4:5309
- interaction 4:11930 @ node 4:5184 "Editorial feature" | top-level 4:5153 | ON_CLICK -> NAVIGATE_TO 4:5309
- interaction 4:11931 @ node 4:5192 "មើលទាំងអស់" | top-level 4:5153 | ON_CLICK -> NAVIGATE_TO 4:5309
- interaction 4:11932 @ node 4:5195 "ប៉េងប៉ោះស្រស់" | top-level 4:5153 | ON_CLICK -> NAVIGATE_TO 4:5309
- interaction 4:11933 @ node 4:5213 "Explore tab" | top-level 4:5153 | ON_CLICK -> NAVIGATE_TO 4:5309
- interaction 4:11934 @ node 4:5218 "Orders tab" | top-level 4:5153 | ON_CLICK -> NAVIGATE_TO 4:5344
- interaction 4:11935 @ node 4:5223 "Profile tab" | top-level 4:5153 | ON_CLICK -> NAVIGATE_TO 4:5481
- interaction 4:11936 @ node 4:5245 "Open profile" | top-level 4:5230 | ON_CLICK -> NAVIGATE_TO 4:4157
- interaction 4:11937 @ node 4:5253 "Editorial feature" | top-level 4:5230 | ON_CLICK -> NAVIGATE_TO 4:5344
- interaction 4:11938 @ node 4:5287 "Listings tab" | top-level 4:5230 | ON_CLICK -> NAVIGATE_TO 4:2805
- interaction 4:11939 @ node 4:5292 "Orders tab" | top-level 4:5230 | ON_CLICK -> CONDITIONAL
- interaction 4:11940 @ node 4:5297 "Sales tab" | top-level 4:5230 | ON_CLICK -> NAVIGATE_TO 4:3732
- interaction 4:11941 @ node 4:5302 "Profile tab" | top-level 4:5230 | ON_CLICK -> NAVIGATE_TO 4:4157
- interaction 4:11942 @ node 4:5319 "Back" | top-level 4:5309 | ON_CLICK -> GO_BACK
- interaction 4:11943 @ node 4:5339 "ស្នើសុំបញ្ជាទិញ" | top-level 4:5309 | ON_CLICK -> NAVIGATE_TO 4:1670
- interaction 4:11944 @ node 4:5367 "ប៉េងប៉ោះស្រស់" | top-level 4:5344 | ON_CLICK -> NAVIGATE_TO 4:5397
- interaction 4:11945 @ node 4:5375 "Home tab" | top-level 4:5344 | ON_CLICK -> NAVIGATE_TO 4:5153
- interaction 4:11946 @ node 4:5380 "Explore tab" | top-level 4:5344 | ON_CLICK -> NAVIGATE_TO 4:5309
- interaction 4:11947 @ node 4:5390 "Profile tab" | top-level 4:5344 | ON_CLICK -> NAVIGATE_TO 4:5481
- interaction 4:11948 @ node 4:5407 "Back" | top-level 4:5397 | ON_CLICK -> GO_BACK
- interaction 4:11949 @ node 4:5432 "បញ្ជាក់ថាបានទទួល ៩ គីឡូក្រាម" | top-level 4:5397 | ON_CLICK -> NAVIGATE_TO 4:5437
- interaction 4:11950 @ node 4:5447 "Back" | top-level 4:5437 | ON_CLICK -> GO_BACK
- interaction 4:11951 @ node 4:5476 "រាយការណ៍ការទូទាត់សាកល្បង" | top-level 4:5437 | ON_CLICK -> NAVIGATE_TO 4:2370
- interaction 4:11952 @ node 4:5502 "Profile identity" | top-level 4:5481 | ON_CLICK -> NAVIGATE_TO 4:4340
- interaction 4:11953 @ node 4:5516 "ប្រវត្តិនៃការទិញ" | top-level 4:5481 | ON_CLICK -> NAVIGATE_TO 4:2600
- interaction 4:11954 @ node 4:5522 "ការកំណត់គណនី" | top-level 4:5481 | ON_CLICK -> NAVIGATE_TO 4:4248
- interaction 4:11955 @ node 4:5529 "ចាកចេញ" | top-level 4:5481 | ON_CLICK -> OPEN_OVERLAY 4:4730
- interaction 4:11956 @ node 4:5533 "Home tab" | top-level 4:5481 | ON_CLICK -> NAVIGATE_TO 4:5153
- interaction 4:11957 @ node 4:5538 "Explore tab" | top-level 4:5481 | ON_CLICK -> NAVIGATE_TO 4:5309
- interaction 4:11958 @ node 4:5543 "Orders tab" | top-level 4:5481 | ON_CLICK -> NAVIGATE_TO 4:5344
- interaction 4:11959 @ node 4:5579 "Weekly" | top-level 4:5555 | ON_CLICK -> NAVIGATE_TO 4:3732
- interaction 4:11960 @ node 4:5581 "Monthly" | top-level 4:5555 | ON_CLICK -> NAVIGATE_TO 4:3838
- interaction 4:11961 @ node 4:5610 "Payment history" | top-level 4:5555 | ON_CLICK -> NAVIGATE_TO 4:3931
- interaction 4:11962 @ node 4:5617 "Home tab" | top-level 4:5555 | ON_CLICK -> NAVIGATE_TO 4:2701
- interaction 4:11963 @ node 4:5622 "Listings tab" | top-level 4:5555 | ON_CLICK -> NAVIGATE_TO 4:2805
- interaction 4:11964 @ node 4:5627 "Orders tab" | top-level 4:5555 | ON_CLICK -> CONDITIONAL
- interaction 4:11965 @ node 4:5632 "Sales tab" | top-level 4:5555 | ON_CLICK -> NAVIGATE_TO 4:3732
- interaction 4:11966 @ node 4:5637 "Profile tab" | top-level 4:5555 | ON_CLICK -> NAVIGATE_TO 4:4157
- interaction 4:11967 @ node 4:5681 "Try again" | top-level 4:5644 | ON_CLICK -> NAVIGATE_TO 4:605
- interaction 4:12079 @ node 4:12077 "Next photo · 02 / 02" | top-level 4:5686 | ON_CLICK -> NAVIGATE_TO 4:12069
- interaction 4:11968 @ node 4:5691 "Back to product" | top-level 4:5686 | ON_CLICK -> GO_BACK
- interaction 4:11969 @ node 4:5697 "Delivery in Phnom Penh" | top-level 4:5695 | ON_CLICK -> NAVIGATE_TO 4:1670
- interaction 4:11970 @ node 4:5700 "Pick up at the farm" | top-level 4:5695 | ON_CLICK -> NAVIGATE_TO 4:5705
- interaction 4:11971 @ node 4:5703 "Dismiss" | top-level 4:5695 | ON_CLICK -> CLOSE_OVERLAY
- interaction 4:11972 @ node 4:5715 "Back" | top-level 4:5705 | ON_CLICK -> GO_BACK
- interaction 4:11973 @ node 4:5724 "Vine tomatoes" | top-level 4:5705 | ON_CLICK -> NAVIGATE_TO 4:1491
- interaction 4:11974 @ node 4:5740 "Fulfillment method" | top-level 4:5705 | ON_CLICK -> OPEN_OVERLAY 4:5695
- interaction 4:11975 @ node 4:5745 "Review pickup request" | top-level 4:5705 | ON_CLICK -> NAVIGATE_TO 4:5753
- interaction 4:11976 @ node 4:5763 "Back" | top-level 4:5753 | ON_CLICK -> GO_BACK
- interaction 4:11977 @ node 4:5772 "Vine tomatoes" | top-level 4:5753 | ON_CLICK -> NAVIGATE_TO 4:1491
- interaction 4:11978 @ node 4:5792 "Submit request" | top-level 4:5753 | ON_CLICK -> SET_VARIABLE; NAVIGATE_TO 4:1763
- interaction 4:11979 @ node 4:5799 "Failed verification" | top-level 4:5796 | ON_CLICK -> NAVIGATE_TO 4:2534
- interaction 4:11980 @ node 4:5802 "Expired session" | top-level 4:5796 | ON_CLICK -> NAVIGATE_TO 4:2567
- interaction 4:11981 @ node 4:5805 "Network failure" | top-level 4:5796 | ON_CLICK -> NAVIGATE_TO 4:4889
- interaction 4:12045 @ node 4:12042 "Session expired" | top-level 4:5796 | ON_CLICK -> NAVIGATE_TO 4:1012
- interaction 4:12049 @ node 4:12046 "Empty buyer orders" | top-level 4:5796 | ON_CLICK -> NAVIGATE_TO 4:4776
- interaction 4:12053 @ node 4:12050 "Empty farmer listings" | top-level 4:5796 | ON_CLICK -> NAVIGATE_TO 4:4830
- interaction 4:11982 @ node 4:5808 "Close outcomes" | top-level 4:5796 | ON_CLICK -> CLOSE_OVERLAY
- interaction 4:11983 @ node 4:5828 "− Reduce" | top-level 4:5824 | ON_CLICK -> CONDITIONAL
- interaction 4:11984 @ node 4:5833 "+ Add" | top-level 4:5824 | ON_CLICK -> CONDITIONAL
- interaction 4:11985 @ node 4:5835 "Continue with sample: 10 kg" | top-level 4:5824 | ON_CLICK -> NAVIGATE_TO 4:1670
- interaction 4:11986 @ node 4:5838 "Try requesting 30 kg" | top-level 4:5824 | ON_CLICK -> NAVIGATE_TO 4:4920
- interaction 4:12061 @ node 4:12058 "Try manual quantity entry" | top-level 4:5824 | ON_CLICK -> SWAP_OVERLAY 4:1606
- interaction 4:11987 @ node 4:5841 "Close" | top-level 4:5824 | ON_CLICK -> CLOSE_OVERLAY
- interaction 4:11988 @ node 4:5866 "Password" | top-level 4:5843 | ON_CLICK -> NAVIGATE_TO 4:652
- interaction 4:11989 @ node 4:5871 "Language" | top-level 4:5843 | ON_CLICK -> OPEN_OVERLAY 4:479
- interaction 4:11990 @ node 4:5913 "Use an invalid demo sign-in" | top-level 4:5843 | ON_CLICK -> NAVIGATE_TO 4:5644
- interaction 4:11991 @ node 4:5878 "Sign in" | top-level 4:5843 | ON_CLICK -> NAVIGATE_TO 4:773
- interaction 4:11992 @ node 4:5880 "Create an account" | top-level 4:5843 | ON_CLICK -> NAVIGATE_TO 4:693
- interaction 4:12082 @ node 4:12080 "Previous photo · 01 / 02" | top-level 4:12069 | ON_CLICK -> NAVIGATE_TO 4:5686
- interaction 4:12076 @ node 4:12074 "Back to product" | top-level 4:12069 | ON_CLICK -> NAVIGATE_TO 4:1491
```

