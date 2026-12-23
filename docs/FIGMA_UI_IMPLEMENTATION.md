# Kaksekar mobile implementation audit

[Interactive prototype](https://www.figma.com/design/CKquASPs9Y4C2BycCD9sv7/Kaksekar?node-id=4-14) · 23 December 2026

Figma MCP returned the design context and screenshot for each of 123 frames and 476 distinct interaction IDs. The interaction counts below come from the individual frame queries. The detailed interaction inventory is in [the brief](Kaksekar_Figma_Implementation_Brief.md). Counts describe the source. No automated interaction replay or full parity sign-off has taken place.

## Implementation matrix

Shared means there is a corresponding app surface, with visual and behavioral parity still unverified. Partial includes simplified dialogs, combined screens, limited data and state-only representations.

| # | Node | Source | Actions | Flutter surface | Status |
|---:|---|---|---:|---|---|
| 1 | 4:416 | Splash | 2 | OnboardingPage | Partial |
| 2 | 4:447 | Welcome to Kaksekar | 2 | OnboardingPage | Partial |
| 3 | 4:479 | Choose your language | 4 | FarmLanguageButton / language sheet | Shared |
| 4 | 4:500 | Fresh from local farms | 2 | OnboardingPage steps | Partial |
| 5 | 4:536 | Meet your local growers | 2 | OnboardingPage steps | Partial |
| 6 | 4:572 | Know what you’ll pay | 1 | OnboardingPage steps | Partial |
| 7 | 4:605 | Welcome back | 5 | LiveLoginPage / registration form | Partial |
| 8 | 4:652 | Welcome back | 3 | LiveLoginPage / registration form | Partial |
| 9 | 4:693 | Create an account | 2 | LiveLoginPage / registration form | Partial |
| 10 | 4:738 | How will you use Kaksekar? | 2 | LiveLoginPage / registration form | Partial |
| 11 | 4:773 | Choose a demo account | 2 | DEMO role chooser | Shared |
| 12 | 4:808 | Farmer registration | 1 | LiveLoginPage / profile setup | Partial |
| 13 | 4:847 | Buyer registration | 1 | LiveLoginPage / profile setup | Partial |
| 14 | 4:886 | Set up your farm | 1 | LiveLoginPage / profile setup | Partial |
| 15 | 4:926 | Set up your profile | 1 | LiveLoginPage / profile setup | Partial |
| 16 | 4:966 | Change password | 2 | LiveProfilePage / password form | Shared |
| 17 | 4:1012 | Session expired | 2 | SessionExpiredPage | Shared |
| 18 | 4:1043 | Good morning, Sokha | 17 | MarketplacePage / LiveMarketplacePage | Partial |
| 19 | 4:1153 | Explore produce | 12 | MarketplacePage / LiveMarketplacePage | Partial |
| 20 | 4:1242 | Search results | 7 | MarketplacePage / LiveMarketplacePage | Partial |
| 21 | 4:1313 | Vegetables | 9 | MarketplacePage / LiveMarketplacePage | Partial |
| 22 | 4:1377 | Filter produce | 4 | ProduceFilterSheet | Shared |
| 23 | 4:1408 | Sort produce | 4 | ProduceFilterSheet | Partial |
| 24 | 4:1434 | Filtered results | 6 | Marketplace results | Partial |
| 25 | 4:1491 | Vine tomatoes | 5 | ListingCard detail | Partial, render compared |
| 26 | 4:1536 | Baby bok choy | 2 | ListingCard detail | Partial |
| 27 | 4:1571 | Golden mangoes | 2 | ListingCard detail | Partial |
| 28 | 4:1606 | Choose quantity | 3 | Quantity sheet | Shared |
| 29 | 4:1628 | Sreyleak Farm | 4 | ListingCard grower summary | Partial |
| 30 | 4:1670 | Request an order | 4 | ListingCard + quantity sheet | Partial |
| 31 | 4:1719 | Review your request | 3 | ProduceReview | Partial, render compared |
| 32 | 4:1763 | Order request sent | 2 | Submission feedback | Partial |
| 33 | 4:1794 | My orders | 14 | OrdersPage / LiveOrdersPage status filters | Partial |
| 34 | 4:1886 | Requested orders | 5 | OrdersPage / LiveOrdersPage status filters | Partial |
| 35 | 4:1935 | Accepted orders | 5 | OrdersPage / LiveOrdersPage status filters | Partial |
| 36 | 4:1984 | Delivered orders | 5 | OrdersPage / LiveOrdersPage status filters | Partial |
| 37 | 4:2033 | Completed orders | 5 | OrdersPage / LiveOrdersPage status filters | Partial |
| 38 | 4:2082 | Rejected orders | 5 | OrdersPage / LiveOrdersPage status filters | Partial |
| 39 | 4:2131 | Cancelled orders | 5 | OrdersPage / LiveOrdersPage status filters | Partial |
| 40 | 4:2180 | Order #FZ-1042 | 4 | LiveOrdersPage detail | Partial |
| 41 | 4:2233 | Order #FZ-1042 | 2 | LiveOrdersPage detail | Partial |
| 42 | 4:2277 | Confirm delivery | 3 | Delivery form | Partial |
| 43 | 4:2323 | KHQR TEST payment | 4 | LIVE TEST instructions | Partial |
| 44 | 4:2370 | Report TEST payment | 2 | collectTestReport | Partial |
| 45 | 4:2408 | Submit this payment report? | 3 | collectTestReport | Shared |
| 46 | 4:2426 | Payment pending | 3 | Order payment status | Partial |
| 47 | 4:2459 | Payment reported | 3 | Order payment status | Partial |
| 48 | 4:2497 | Payment verified | 3 | Order payment status | Partial |
| 49 | 4:2534 | Payment failed | 2 | Order payment status | Partial |
| 50 | 4:2567 | Payment expired | 2 | Order payment status | Partial |
| 51 | 4:2600 | Purchase history | 5 | LiveProfilePage purchase history | Partial |
| 52 | 4:2654 | TEST transaction receipt | 1 | showTestReceipt | Partial |
| 53 | 4:2701 | Good morning, Sreyleak | 12 | FarmerDashboardPage / LIVE dashboard | Partial |
| 54 | 4:2805 | My produce | 11 | DemoListingsPage / LiveListingsPage | Partial |
| 55 | 4:2892 | Active listings | 7 | DemoListingsPage / LiveListingsPage | Partial |
| 56 | 4:2955 | Out of stock | 6 | DemoListingsPage / LiveListingsPage | Partial |
| 57 | 4:3011 | Closed listings | 5 | DemoListingsPage / LiveListingsPage | Partial |
| 58 | 4:3065 | Vine tomatoes | 4 | DemoListingsPage / LiveListingsPage | Partial |
| 59 | 4:3111 | Add produce | 2 | ListingEditor | Partial |
| 60 | 4:3153 | Stock and price | 2 | ListingEditor | Partial |
| 61 | 4:3202 | Preview listing | 2 | ProduceReview | Partial |
| 62 | 4:3240 | Listing published | 3 | Listings reload | Partial |
| 63 | 4:3271 | Edit produce | 3 | ListingEditor | Partial |
| 64 | 4:3325 | Close this listing? | 3 | Close confirmation | Shared |
| 65 | 4:3343 | Delete this photo? | 3 | Photo removal | Missing |
| 66 | 4:3358 | Inventory | 2 | ListingEditor stock field | Partial |
| 67 | 4:3407 | Adjust stock | 2 | ListingEditor stock field | Partial |
| 68 | 4:3427 | Incoming orders | 9 | OrdersPage / LiveOrdersPage | Partial |
| 69 | 4:3495 | Order #FZ-1042 | 3 | OrdersPage / LiveOrdersPage | Partial |
| 70 | 4:3545 | Order accepted | 2 | Accepted order status | Partial |
| 71 | 4:3587 | Confirm actual delivery | 2 | Delivery form | Partial |
| 72 | 4:3632 | Delivery submitted | 3 | Order detail status | Partial |
| 73 | 4:3671 | Delivery confirmed | 3 | Order detail status | Partial |
| 74 | 4:3710 | Decline this request? | 3 | Decline confirmation | Shared |
| 75 | 4:3732 | Sales overview | 8 | SalesPage / LiveSalesPage | Partial |
| 76 | 4:3838 | Sales overview | 8 | SalesPage / LiveSalesPage | Partial |
| 77 | 4:3931 | Payment history | 7 | SalesPage / LiveSalesPage | Partial |
| 78 | 4:4001 | Outstanding payments | 6 | SalesPage / LiveSalesPage | Partial |
| 79 | 4:4072 | My profile | 8 | ProfilePage / LiveProfilePage | Partial |
| 80 | 4:4157 | My profile | 9 | ProfilePage / LiveProfilePage | Partial |
| 81 | 4:4248 | Account settings | 7 | ProfilePage / LiveProfilePage | Partial |
| 82 | 4:4307 | Edit profile | 3 | ProfilePage / LiveProfilePage | Partial |
| 83 | 4:4340 | Edit buyer profile | 3 | ProfilePage / LiveProfilePage | Partial |
| 84 | 4:4384 | Edit farmer profile | 2 | ProfilePage / LiveProfilePage | Partial |
| 85 | 4:4422 | Edit farm details | 2 | ProfilePage / LiveProfilePage | Partial |
| 86 | 4:4459 | Delivery addresses | 2 | Address book | Missing |
| 87 | 4:4486 | Edit address | 2 | Address book | Missing |
| 88 | 4:4523 | Help and information | 6 | MarketHelpTile | Partial |
| 89 | 4:4574 | Report an issue | 2 | LiveProfilePage issue form | Partial |
| 90 | 4:4611 | Issue reported | 2 | LiveProfilePage issue form | Partial |
| 91 | 4:4642 | Terms and conditions | 1 | MarketHelpTile information page | Shared |
| 92 | 4:4672 | Privacy policy | 1 | MarketHelpTile information page | Shared |
| 93 | 4:4702 | About Kaksekar | 0 | KaksekarAboutTile | Shared |
| 94 | 4:4730 | Log out of Kaksekar? | 3 | LIVE logout confirmation | Shared |
| 95 | 4:4745 | No matching produce | 3 | Marketplace empty state | Shared |
| 96 | 4:4776 | No orders yet | 5 | Orders empty state | Shared |
| 97 | 4:4830 | No active listings | 6 | Listings empty state | Shared |
| 98 | 4:4889 | Connection lost | 2 | LIVE inline retry | Partial |
| 99 | 4:4920 | Not enough stock | 2 | Quantity validation | Shared |
| 100 | 4:4951 | Quantity doesn’t match | 2 | Delivery confirmation state | Partial |
| 101 | 4:4990 | Cancel this order request? | 3 | Order action / status | Shared |
| 102 | 4:5008 | Request cancelled | 2 | Order action / status | Partial |
| 103 | 4:5039 | Request declined | 2 | Order action / status | Partial |
| 104 | 4:5070 | ចូលគណនី · Khmer | 2 | LiveLoginPage km | Partial |
| 105 | 4:5111 | បង្កើតគណនី · Khmer | 1 | LiveLoginPage km | Partial |
| 106 | 4:5153 | អរុណសួស្តី សុខា · Khmer | 8 | MarketplacePage km | Partial |
| 107 | 4:5230 | អរុណសួស្តី ស្រីល័ក្ខ · Khmer | 6 | FarmerDashboardPage km | Partial |
| 108 | 4:5309 | ប៉េងប៉ោះស្រស់ · Khmer | 2 | ListingCard km | Partial |
| 109 | 4:5344 | ការបញ្ជាទិញរបស់ខ្ញុំ · Khmer | 4 | OrdersPage km | Partial |
| 110 | 4:5397 | បញ្ជាក់ការដឹកជញ្ជូន · Khmer | 2 | Delivery form km | Partial |
| 111 | 4:5437 | ការទូទាត់សាកល្បង KHQR · Khmer | 2 | LIVE TEST instructions km | Partial |
| 112 | 4:5481 | ប្រវត្តិរូបរបស់ខ្ញុំ · Khmer | 7 | ProfilePage km | Partial |
| 113 | 4:5555 | Sales overview | 8 | LiveSalesPage | Partial |
| 114 | 4:5644 | Check your sign-in details | 1 | Sign-in validation | Partial |
| 115 | 4:5686 | Vine tomato gallery | 2 | Gallery PageView | Partial |
| 116 | 4:5695 | Delivery or pickup | 3 | Pickup requests | Missing |
| 117 | 4:5705 | Request farm pickup | 4 | Pickup requests | Missing |
| 118 | 4:5753 | Review farm pickup | 3 | Pickup requests | Missing |
| 119 | 4:5796 | TEST outcomes | 7 | Prototype scenario menu | Reference |
| 120 | 4:5824 | Quantity selector | 6 | Quantity sheet | Shared |
| 121 | 4:5843 | Phone input · Numeric keyboard | 5 | Native email input | Partial |
| 122 | 4:11126 | Kaksekar · Prototype guide | 0 | Guide | Reference |
| 123 | 4:12069 | Vine tomato gallery · Alternate view | 2 | Gallery PageView | Partial |

## Data and behavior

- Authentication uses AuthRepository with email, role-specific setup and the existing session-expiry handler. The prototype phone keyboard maps to native email input. DEMO switching stays local.
- MarketplaceRepository supplies listing fields and pagination. ProduceFilterSheet is shared with DEMO. ProductResponse provides farmerEmail, with no public farmer ID, photo URL or description and a null location. The grower sheet summarizes the selected listing. A full grower page needs a public profile identifier and approved public fields.
- OrderRepository sends productId and quantity. The estimate on the client is informational. The server determines the order total. Delivery address, method and notes cannot currently be submitted. Proposed extension for review is a fulfillment method with conditional address ID and optional note on CreateOrderRequest plus authorized address CRUD. No schema changes made.
- ProductRequest accepts title, price, currency and availableQty. The editor combines setup and stock. Preview precedes create or update. Photo management needs a supported upload and listing-image association contract. DEMO creation uses the sample grower, vegetables, kg and USD. DEMO edits preserve the requested unit price. Closing removes a listing from buyer results.
- PaymentRepository loads TEST instructions and submits a report after confirmation. Only the server controls LIVE verification. The LIVE receipt requires VERIFIED and finalTotal. OrderResponse omits reference, verification time and product details, so the receipt is limited. Failed and expired outcomes still need dedicated screens. DEMO has a separate simulation action.
- DashboardRepository supplies LIVE sales. Historical charts, payment drill-downs, inventory management and confirmation states still differ from the prototype. ProfileRepository and IssueRepository serve LIVE account and issue forms. The information screens describe marketplace behavior, with no representation that they are approved legal text.

## Visual assets and checks

Compared the 35 distinct image and SVG filenames in the returned contexts against local files by SHA-256. Nineteen matched existing files in farm-mobile/assets/figma. Added a8e4b121c5d127c9.png as tomatoes-alternate.png. Detail uses the matching 96ba4372db7b490a.png photography in onboarding-tomatoes.png. Grid uses tomatoes.png. Other icons, status-bar artwork and chart variants are not fully matched. The app uses its existing Inter and Noto Sans Khmer bundles. Figma variable definitions were unavailable at the page selection. Context styles supplied the background #F6FAF4, primary button #1E8A4C and heading #154734.

Rendered the English product and review fixtures at 390×844 and compared against nodes 4:1491 and 4:1719. Adjusted image selection, background, estimate alignment and button styling. Test renders lack Material icon glyphs. The grower portrait, review delivery block, some text metrics and vertical spacing differ. Widget tests also exercise 320 and 480 widths. To regenerate the two local captures from farm-mobile run `flutter test --update-goldens --dart-define=CAPTURE=true test/produce_flow_test.dart`. Files are build/detail.png and build/review.png. Remaining screens, Khmer captures and physical device keyboards have not been visually verified.

## Kaksekar mobile verification 2026-12-23

- [x] dart format lib test completed. flutter test passed 21 tests, including mocked LIVE requests and DEMO delivery and TEST payment transitions.
- [x] flutter build web produced build/web. The WebAssembly dry run flagged legacy imports. A separate flutter build web --no-wasm-dry-run exited 0.
- [ ] flutter analyze exited nonzero with 38 SDK deprecation notices for Flutter UI imports and localization. No warnings or errors.
- [ ] Android SDK missing in flutter doctor. No Android build, physical device, PostgreSQL, LIVE server, backend or admin checks in this mobile pass.
- [ ] Frame and interaction inventory verified at 123 and 476. Visual comparison limited to two English fixtures. See docs/FIGMA_UI_IMPLEMENTATION.md for partial features.
