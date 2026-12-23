# Decisions and assumptions

## Spring Boot package organization

Kaksekar keeps feature packages under `com.agrilink`. Features place controllers and DTOs in `api`, workflow logic in `service`, entities and enums in `domain`, and Spring Data interfaces in `repository`. Delivery classes live with orders. The TEST payment provider has its own package within payments. Shared infrastructure keeps dedicated packages.

## Supabase PostgreSQL profile

Kaksekar connects through the supplied Supabase session pooler with verified TLS and uses a dedicated `farmz` schema. The PostgreSQL password and existing Kaksekar JWT secret come from the environment. The latest configuration check ran with Flyway disabled.

## D-006 — Kaksekar rename and verification

Package IDs, auth storage keys, database defaults, Flyway migrations and API paths retain compatibility. Use `kaksekar_db` for a new local database. The original proposal and blueprint retain their names and contents. Installed Maven ran the backend checks with H2 after the wrapper failed at the JAR launcher. PostgreSQL setup and Flyway verification remain with the owner. The TEST simulator derives its trusted record from order-generated instructions.

## D-001 — Proposal scope authority

**Date:** 2026-12-09  
**Decision:** The Farm Marketplace Project Proposal is the scope authority. The blueprint is treated as an implementation recommendation and clarification source.  
**Reason:** The supplied master prompt explicitly requires this hierarchy.

## D-002 — KHQR is test-only

**Date:** 2026-12-09  
**Decision:** Implement only a labelled simulator/test adapter. Buyer reports remain `REPORTED`; verification requires a trusted test record matching order, final amount, currency and unique reference.  
**Reason:** Production payment integration is outside the proposal baseline.

## D-003 — Toolchain blockers

**Date:** 2026-12-09  
**Decision:** Record missing Maven/Gradle and Docker instead of claiming backend builds, migrations or PostgreSQL startup.  
**Reason:** Those tools were not available in the workspace inspection.

## D-004 — Schema baseline

**Date:** 2026-12-09  
**Decision:** Start from the blueprint's 15 core tables. Any normalization or audit-table additions must be documented here before implementation.

## D-005 — Pilot boundaries

**Date:** 2026-12-09  
**Decision:** Keep one farmer per order, one pilot community, one produce category and one buyer group in the baseline. Community, crop and participants remain to be confirmed by the project team.

## Flutter language selection

Khmer is the default for DEMO and LIVE to match the marketplace proposal. The language menu switches both modes between Khmer and English, and the selection is stored locally on supported platforms. Flutter translates app labels, known statuses, validation messages, and seeded DEMO content. LIVE user-entered content and free-form server messages are displayed as supplied. Simulated payments keep the TEST label in both languages.

## Flutter mobile interface refresh

Kaksekar uses a shared Cupertino tab bar and a green palette across Flutter platforms. The redesign groups account settings and gives listings separate space for product details, stock, price, and the order action. Both Khmer and English use the same layout and retain the existing language selector.

## Farmer dashboard scope

The Flutter farmer Home tab provides the operational overview in DEMO and LIVE. LIVE uses the existing farmer sales, own listings, and orders endpoints. Each endpoint can fail independently, and unavailable metrics use a dash. The dashboard links to the existing listings and orders screens for full workflows. DEMO treats products with stock as active. LIVE uses listing status and shows backend aggregate amounts without assigning a currency that the sales endpoint does not supply. Per-order amounts retain their currency codes. Payment metrics are labelled TEST.

## Admin dashboard scope

The Kaksekar Admin dashboard uses the existing admin endpoints in LIVE and the in-session store in DEMO. The overview links to the existing management screens for moderation, deliveries, reports, and the TEST verification audit. Each LIVE data source can fail independently, with unavailable counts shown as a dash. Verified TEST amounts are grouped by currency. The DEMO fixtures use USD and provide no delivery confirmation records. LIVE settings remain deployment-managed. The admin interface uses English.


## Magic Patterns mobile reference

The public [Kaksekar canvas preview](https://www.magicpatterns.com/os/eAy3B8ayYkgRMB7nwnTCUR?file=9Uz2qbP8SsK6mMrkKezPov) informed the shared marketplace banner and theme. The interactive canvas was unavailable through the browser host. The banner uses the existing Kaksekar mark. The official mascot described in the brief was absent from the mobile assets. LIVE pagination uses Spring page metadata. The quantity dialog validates against displayed stock and the backend remains authoritative when the order is submitted. TEST payment reports use the currency supplied by the backend.


## Mobile design reference review

The Magic Patterns canvas was inspected in Chrome. Its seven visible frames cover authentication, marketplace, order details, listing details, KHQR, the farmer dashboard and new listings. The Flutter redesign follows the photo-led headers, compact produce grid and dark green summary panels across the screens available in the app. Generated sample product photos are attached to DEMO fixtures. LIVE listing photos use images supplied by the API. The KHQR interface retains its TEST-only presentation.


## LIVE mobile and PostgreSQL — 2026-12-10

LIVE is the default mobile entry point. Explicit DEMO mode is retained for offline testing. The verification API used the existing Supabase configuration and ignored local secret files, with Flyway disabled for this launch. Read-only SQL confirmed the existing V1–V9 migration history.
## Local backend configuration

- The ignored `farm-backend/src/main/resources/application.properties` stores the local PostgreSQL connection settings, JWT lifetime, and browser origins. Maven excludes the file from build artifacts.
- Database passwords and the JWT signing secret come from the environment. Supabase retains its session pooler, verified TLS, and `farmz` schema.
- The local properties file defaults to the Supabase profile and scopes its JDBC settings to that profile. An explicitly selected profile takes precedence.
- `application.yml` omits `sslrootcert` from base configuration so non-Supabase profiles do not receive an empty `sslrootcert` property; the `supabase` profile caps HikariCP at 5 connections (`minimum-idle=1`) to stay within session-pooler client limits.


## Mobile screenshot reference

The screenshot guides the sign-in, marketplace, and LIVE order-detail layouts. Sign-in uses the existing email and password flow. The order detail uses API quantities and order states, with a final amount shown when the API returns it. The accepted-orders banner links buyers to their orders because the list API does not identify which party has confirmed delivery. Marketplace cards reuse existing DEMO photos and display LIVE photos when present in the listing payload.


## Mobile registration role selection — 2026-12-10

Registration requires an explicit Buyer or Farmer choice. The role cards describe each account type. Confirmation is checked in Flutter and stays out of the API payload. The existing backend requires a role and restricts public administrator registration.


## Farmer dashboard, listing editor and profile reference — 2026-12-10

The mobile redesign uses the existing LIVE endpoints. The listing editor exposes title, price, quantity and creation currency. The backend assigns category and unit defaults and retains currency during edits. The editor does not expose photo, harvest, location or draft controls because this create/edit request cannot persist them. The dashboard displays the aggregate supplied by the sales endpoint and keeps currency codes on individual transactions. Profile details use the farm and buyer fields supplied by the API.


## Mobile selection controls — 2026-12-10

Mobile language selection from the app bar and DEMO profile uses a bottom sheet. Listing actions use a bottom sheet and require dialog confirmation before closing a listing. Existing visible choices, such as registration roles and listing currency, remain directly selectable.


## Account personal details — 2026-12-10

New buyer and farmer registrations require a full name. Account owners can save their name from mobile or admin Profile and can omit or clear their date of birth and sex. Existing accounts can sign in and add a name themselves. V10 keeps the legacy name column nullable so migration does not invent personal names or block those accounts. Public profiles and admin user listings omit the optional personal fields. Admin user listings show the account name for identification.


## Mobile profile redesign — 2026-12-10

Farmer statistics use the authenticated orders and own-listings endpoints. Buyer activity uses the authenticated order list. Active orders are requested, accepted, delivered or awaiting payment. Purchase history shows completed orders with their API amounts and currencies. Farm descriptions appear if the API supplies one. Farm information changes use the existing farmer profile endpoint.

Profile support links to the existing issue-report endpoint and About Kaksekar. The repo has no owner-provided mascot asset, supported address-management screen or policy pages, so About uses the existing Kaksekar mark and the unsupported entries are omitted.

## Maven Wrapper launcher (2026-12-11)

Both launcher scripts call `MavenWrapperMain` on the classpath because the checked-in JAR has no `Main-Class` manifest entry. They resolve the wrapper files relative to the launcher and use `JAVA_HOME` when set. The startup smoke check used the existing H2 test profile with Flyway disabled.

## Mobile logout confirmation (2026-12-11)

The logout alert guards the existing LIVE toolbar and Profile sign-out controls for buyers and farmers. DEMO has no authenticated session or sign-out control.

## Flutter visual foundations (2026-12-11)

The supplied Figma link opens the Developer Handoff board. The shared mobile theme uses the same file's Visual Foundations frame for color, typography and button sizing. Individual screen layouts need their corresponding design frames. The handoff's reference order remains prototype data.

## Mobile Figma screen update (2026-12-11)

The screen references come from the buyer, farmer, and authentication pages in the linked Figma file. The Flutter app uses the 390 × 844 handoff viewport as a visual reference and retains native safe areas and Khmer and English text scaling. The buyer shell adds Home and Explore, and the farmer shell exposes Sales independently. Kaksekar icons and sample photographs are bundled locally. LIVE listing photos and account details come from app data.

The prototype shows phone-number sign-in, while the current API authenticates by email. The sign-in layout uses the existing email contract. The live filter sheet uses the supported price, stock, category and ordering parameters. A dedicated province query, demo onboarding, farm pickup, and the prototype-only chart and payment outcome previews remain open. The KHQR instruction screen uses a decorative, unscannable TEST image and displays the amount and reference returned by the API.

## Mobile splash, onboarding, and account forms (2026-12-11)

The Figma splash and welcome screen lead to a language picker and three onboarding slides. Kaksekar remembers onboarding completion on the device. The first DEMO visit offers buyer and farmer sample accounts. LIVE users can proceed to registration or sign in from Welcome. Flutter uses platform-provided status bars, safe areas, and keyboards.

Account creation retains email authentication, password confirmation, and optional personal details. The role step submits registration through the existing API, then the farmer setup can save farm name and location and the buyer setup can save display name. The authenticated role comes from the server. Phone authentication, business phone, a separate buyer province or delivery address, photo upload, and farm description entry require API support beyond this UI change. Setup uses the bundled Figma photos as illustrations.

## Buyer and farmer workspace refinement (2026-12-11)

Buyer Home has the search shortcut, harvest banner, category controls and fresh picks from the linked prototype. Explore remains the search and filter destination. The farmer workspace uses the matching farm banner, metric cards, workspace shortcuts and listing rows. Buyer and farmer order filters use the current order statuses. Live home greetings use the signed-in account name when available.

The Figma sales plot and mango photo are bundled assets. The plot is labelled sample TEST data and appears only in DEMO. The live dashboard shows currency-specific amounts when order amounts and currencies are available. Its API does not supply a dated sales series. Live order and catalog rows render the fields supplied by the API, including a readable order reference or placeholder image when product titles or photos are unavailable.

## Order flow bug fixes (2026-12-11)

DEMO order acceptance checks remaining stock. Each party must confirm the same delivery quantity, and unused reserved stock returns to availability once both agree. The DEMO order screen supports confirmation for both roles and explicit TEST payment reporting and verification with unique references. The live farmer order list reloads when reopened and ignores responses from superseded requests.
## Windows Chrome launch (2026-12-23)

When Windows blocks plugin symlinks after dependency resolution, use `flutter run -d chrome --no-pub` with an up-to-date package configuration. This skips dependency refresh and leaves system settings unchanged.

## Order inventory audit (2026-12-23)

OrderService saves each movement in the transaction that changes stock. Quantity records the signed change in reserved stock. Accepting adds the requested quantity. Cancellation and settlement remove the entire reservation, including when delivery is partial. The available balance reflects any undelivered amount returned to stock. This keeps full deliveries compatible with V11's nonzero quantity constraint.

## Windows Supabase startup (2026-12-23)

Keep credentials outside source control. The optional launcher falls back to masked input when the current Windows session cannot read the saved secrets. It leaves the existing encrypted files intact.

## Backend resource layout (2026-12-23)

Use profile sections in the root application.yml for dev, prod and supabase. Keep the startup banner under templates and exclude both local and example properties from the JAR.

## 2026-12-23 Kaksekar mobile prototype

- Keep secure preference keys for compatibility. Display Kaksekar. Use server email authentication and server-issued roles in LIVE.
- Combine the prototype quantity variants into one editable sheet. Send only product ID and quantity after review. Pickup, addresses, photos and order notes remain API gaps. Do not collect data that cannot be saved.
- Keep TEST report submission separate from verification. LIVE receipts require a verified server status and final total. DEMO stores the requested unit price and uses sample defaults for newly created listings.
- Figma includes a prototype privacy claim that private details are hidden. The current ProductResponse exposes farmerEmail. Explain that visibility in the UI pending a public farmer identity contract. Information pages require owner review before publication.

## 2026-12-23 Guest Mode and safe public APIs

- **No guest accounts in the database**: Guest Mode uses anonymous read-only HTTP access to explicitly public marketplace APIs and reuses the existing PostgreSQL schema with zero schema changes.
- **Explicit public allow-list in Spring Security**: Anonymous `GET` access is permitted only on `/listings`, `/listings/{id}`, `/listings/{id}/images`, `/catalog/categories`, `/catalog/units`, and `/profiles/farmer/{userId}`. `GET /listings/mine` is matched before `/listings/*` and requires `ROLE_FARMER`. All write operations, `/orders/**`, `/users/me/**`, `/profiles/buyer/**`, `/farmer/sales`, `/reports`, and `/admin/**` remain strictly protected and return `401 Unauthorized` when unauthenticated or `403 Forbidden` when role/ownership checks fail.
- **Safe public DTOs (no PII leaks)**: Public listing endpoints now return `PublicProductResponse` (`farmerId`, `farmerName`, `location`, price, stock, category, unit — no `farmerEmail`, date of birth, sex, or private fields). `GET /profiles/farmer/{userId}` returns `PublicFarmerProfileResponse` (`userId`, `farmName`, `location`, and active public listings — no `email` or private fields) and returns `404` for non-farmer accounts. Non-active listings and inactive catalog items are hidden from anonymous and non-admin callers. `GET /profiles/buyer/{userId}` enforces self-or-ADMIN ownership.
- **Mobile Guest Mode & intended destination**: LIVE mode opens directly into the public marketplace without forcing sign-in, adds **Explore Kaksekar** on Welcome, loads public listings/categories/farmer profiles from the backend, shows a reusable authentication bottom sheet (`showAuthPromptSheet`) when guests attempt protected actions, preserves intended actions/tabs across sign-in or registration (BUYER or FARMER) when the authenticated role permits it, and returns to the public marketplace on logout. DEMO mode remains strictly separated from LIVE.

## 2026-12-23 Application naming

Use Kaksekar for visible app names, Kaksekar Admin for the dashboard and kaksekar-api for spring.application.name. Preserve existing package identifiers, database names, storage keys and DEMO accounts.

## 2026-12-23 Repository-wide Kaksekar rename

The broader rename supersedes the earlier naming decision. Use Kaksekar (កសិករ), kaksekar-admin, admin@kaksekar.test for DEMO and KAKSEKAR_ALLOWED_ORIGINS. Read previous CORS and secure preference keys as fallbacks for existing installations. Keep the deployed PostgreSQL schema and its exact references unchanged. Historical screenshot filenames changed but their captured contents are unchanged.
