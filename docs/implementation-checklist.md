# Kaksekar implementation checklist

- [x] Kaksekar branding, original vector mark and web and native icon assets
- [x] Flutter dependencies, formatting, analysis, 2 tests and web build
- [x] React lint and production build
- [x] Chrome visual smoke checks of both clients
- [x] Chrome admin DEMO route guard, sign-in, navigation and logout
- [x] Chrome admin LIVE endpoint routing with mocked API responses
- [x] Chrome mobile LIVE buyer sign-in/logout and farmer registration with mocked API responses
- [x] Backend compilation with installed Maven and 2 Spring/H2 integration tests
- [x] Trusted TEST payment workflow with H2
- [x] Supabase session-pooler profile and TCP reachability check
- [x] Verified TLS, authenticated to Supabase PostgreSQL, applied Flyway V1–V9 to `farmz`, and started Spring Boot with Hibernate validation
- [x] Reorganized Spring Boot feature packages and verified a clean build, both H2 tests, and OpenAPI routes after restarting against Supabase
- [x] Windows Maven Wrapper JAR launcher
- [ ] PostgreSQL connectivity, Flyway migrations and real LIVE browser workflows
- [ ] Native Android/iOS builds
- [ ] Full Khmer and English translation of every feature screen
- [ ] LIVE uploaded product image delivery
- [ ] Administrative settings backed by an API

## Maven Wrapper verification (2026-12-11)

- [x] PowerShell and Git Bash launchers reported Maven 3.9.11 with Java 21.
- [x] `mvnw.cmd verify` passed all three Spring/H2 integration tests.
- [x] `mvnw.cmd spring-boot:run` started Tomcat using the H2 test profile with Flyway disabled.
- [x] Flutter analysis and all 13 tests passed. Admin lint and production build passed.
- [x] Reproduced the local startup failure with Flyway disabled and traced it to a missing `JWT_SECRET`. Documented the PowerShell prompts for both required secrets.
- [ ] Verify Supabase startup with `JWT_SECRET` and `POSTGRES_PASSWORD` supplied to the launch session.
- [x] Live login CORS rejected the Flutter debug origin on port 60732 and accepted port 8081. Flutter served on port 8081 and the API returned HTTP 401 for intentionally invalid credentials.

## Mobile logout confirmation (2026-12-11)

- [x] The LIVE toolbar and Profile use the same localized logout alert. The profile widget test covers cancel and confirmation.
- [x] Flutter analysis and all 13 tests passed. Maven verify passed all three Spring/H2 integration tests. Admin lint and production build passed.

## Flutter localization verification - 2026-12-10

- [x] Khmer and English UI in Flutter DEMO and LIVE, with a shared language menu and locally saved preference.
- [x] Flutter analysis passed. All 4 tests passed, including language switching on DEMO and LIVE sign-in, DEMO product search in English, and restoring the saved language.
- [x] Backend Maven verify passed with 2 Spring/H2 integration tests using installed Maven. The Windows wrapper still fails because its JAR has no main manifest attribute.
- [x] Admin lint and production build passed with npm.cmd.

## Flutter mobile UI verification - 2026-12-10

- [x] Shared Cupertino tab bar and refreshed marketplace cards, demo order cards, profile screens, and LIVE sign-in.
- [x] Flutter analysis and all 4 tests passed. The DEMO widget test checked tab navigation, a role change, and profile at 390 x 844.
- [x] Flutter JavaScript web build passed. The Wasm dry run reported incompatibilities in the existing secure-storage web dependency.
- [x] Admin lint and production build passed. Backend Maven verify passed with 2 Spring/H2 integration tests.
- [x] Chrome visual check at 390 x 844 confirmed the redesigned DEMO marketplace in Khmer and English.

## Farmer dashboard verification - 2026-12-10

- [x] Khmer and English farmer overview in DEMO and LIVE with listing, order, delivery, and TEST payment metrics.
- [x] Flutter analysis and all 5 tests passed, including a mocked LIVE dashboard check that verifies the remaining data stays visible when listings fail.
- [x] Backend Maven verify passed with 2 Spring/H2 integration tests. Admin lint and production build passed.

## Kaksekar Admin dashboard verification - 2026-12-10

- [x] Shared DEMO and LIVE overview with marketplace totals, order status, work queues, recent orders, and admin shortcuts. Verified TEST amounts are grouped by currency.
- [x] Chrome checked DEMO sign-in, navigation, issue resolution, and horizontal fit at 390 px. Mocked LIVE API responses verified independent source failures, refresh recovery, delivery counts, and USD/KHR totals.
- [x] Admin lint and production build passed. Backend Maven verify passed with 2 Spring/H2 integration tests. Flutter analysis and all 5 tests passed.
- [ ] End-to-end browser verification against a deployed LIVE API.


## Marketplace verification — 2026-12-10

- [x] Shared marketplace styling, LIVE refresh and pagination, and bilingual order quantity validation.
- [x] DEMO farmer Orders route and LIVE TEST payment reporting with backend-supplied currency.
- [x] Flutter dependencies, formatting, analysis, and seven tests.
- [x] Flutter JavaScript web build. The Wasm dry run flagged the secure-storage web dependency.
- [x] Admin lint and build using npm.cmd.
- [x] Cached Maven test passed two Spring/H2 tests.
- [ ] PostgreSQL migration and deployed REST workflow verification.
- [ ] Android release APK. Flutter Doctor reports missing Android SDK command-line tools.


## Mobile UI redesign verification — 2026-12-10

- [x] Inspected the original Magic Patterns canvas in Chrome.
- [x] Flutter dependencies, formatting, analysis, seven tests, and JavaScript web build passed. The Wasm dry run flagged secure storage.
- [x] Admin lint and build passed.
- [x] Cached Maven passed both Spring/H2 tests.
- [ ] App screenshot pass. The browser host could not open the local preview and native Chrome capture was interrupted.


## LIVE mobile and PostgreSQL — 2026-12-10

- [x] Default Flutter build launches LIVE.
- [x] Spring Boot connected to Supabase PostgreSQL with TLS and validated its existing schema.
- [x] Live API CORS preflight accepted localhost port 8081 and unknown-account sign-in returned HTTP 401.
- [x] Flutter analysis, seven tests and web build passed. Admin lint and build passed. Both Spring/H2 tests passed.
- [x] Registered a requested LIVE Farmer account through Spring Boot, then verified sign-in and logout against Supabase PostgreSQL.
- [ ] Listing and order writes against the configured PostgreSQL database.

## Local backend security configuration — 2026-12-10

- [x] Git ignores the local `application.properties` and the packaged JAR excludes it.
- [x] Maven `clean verify` passed, including both Spring/H2 integration tests.
- [x] The packaged backend connected to Supabase PostgreSQL with verified TLS and Hibernate validated the existing schema. Flyway was disabled for this check.
- [x] `flutter analyze` and all seven Flutter tests passed.
- [x] Admin `npm run lint` and `npm run build` passed.

## Properties layout follow-up — 2026-12-10

- [x] Maven `clean verify` passed in an isolated copy, including both Spring/H2 integration tests. The running API held the original JAR open.
- [x] Confirmed Git still ignores the local file and the new JAR excludes it.
- [x] Flutter analysis and all seven tests passed. Admin lint and build passed.
- [ ] The new JAR selected the default Supabase profile and reached the session pooler. The pooler rejected both connection attempts at its client limit, leaving live schema validation pending for this build.

## Backend resource layout

- [x] Maven `clean verify` passed both Spring/H2 integration tests in an isolated build.
- [x] The JAR contains the configuration YAML, Flyway migrations, and banner. Git and Maven exclude the relocated local `application.properties`.
- [x] Startup loaded the relocated properties and Supabase profile from both the repository root and `farm-backend`, with JDBC disabled for the configuration check.
- [x] Flutter analysis and all seven tests passed. Admin lint and build passed.

## Backend configuration & CORS cleanup — 2026-12-10

- [x] Removed embedded fallback database password from local `application.properties` (`POSTGRES_PASSWORD` must come from the environment).
- [x] Removed base `sslrootcert` empty-string override from `application.yml`, added `../src/main/resources/application.properties` import fallback, capped `supabase` HikariCP pool size (`maximum-pool-size=5`, `minimum-idle=1`), made `flyway.schemas=farmz` explicit, and trimmed `KAKSEKAR_ALLOWED_ORIGINS` entries in `SecurityConfig`.
- [x] `mvn -o test` (with `-javaagent` for ByteBuddy in the sandbox) passed 2/2 tests in `FarmBackendApplicationTests` under H2 `test` profile.
- [x] Verified `supabase` and `dev` profile startup config resolution (`JWT_SECRET` and `POSTGRES_PASSWORD` via environment) up to PostgreSQL connection (network/local Postgres not reachable in sandbox).


## Mobile screenshot refresh

- [x] Flutter analysis passed with no issues.
- [x] All eight Flutter tests passed, including the new LIVE order-details widget test.
- [x] Maven test passed both Spring Boot integration tests using H2 and the locally installed Maven distribution.
- [x] Admin lint and production build passed.
- [ ] Visual verification on a phone or emulator.


## Web startup splash — 2026-12-10

- [x] Verified immediate first-frame removal and slow-start recovery in a JavaScript lifecycle check.
- [x] Flutter analysis, eight Flutter tests and the JavaScript release build with locally served renderer assets passed.
- [x] Backend Maven passed both Spring/H2 tests. Admin lint and build passed.
- [ ] Browser startup timing comparison.


## Mobile sign-in and registration UI — 2026-12-10

- [x] Verified registration blocks mismatched passwords and missing role selection before sending a request. The selected Farmer role reached the mocked registration API.
- [x] Verified one-tap Khmer and English switching at sign-in.
- [x] Flutter analysis, nine tests and JavaScript release web build passed.
- [x] Admin lint and build passed. Both Spring/H2 integration tests passed.


## Farmer listings layout — 2026-12-10

- [x] Verified the empty state at 390 × 844 opens the LIVE create form after a mocked listings response.
- [x] Flutter analysis, ten tests and JavaScript release web build passed.
- [x] Admin lint and build passed. Both Spring/H2 integration tests passed.


## Farmer dashboard, listing editor and profile — 2026-12-10

- [x] Flutter analysis and all ten tests passed, including the mocked KHR listing publish and refresh and dashboard partial response paths.
- [x] Flutter JavaScript release web build passed.
- [x] Admin lint and build passed. Both Spring/H2 integration tests passed.


## Mobile header and modal selections — 2026-12-10

- [x] Source audit found no dropdown or anchored popup controls in mobile.
- [x] Widget tests verified the language sheet and both paths of the close-listing confirmation.
- [x] Flutter analysis, eleven tests and the JavaScript release web build passed.
- [x] Admin lint and build passed. Both Spring/H2 integration tests passed.


## Mobile header action styling — 2026-12-10

- [x] Flutter analysis and all eleven Flutter tests passed, including language selection from the header.
- [x] Admin lint and build passed. Both Spring/H2 integration tests passed.


## Required user name and optional personal details — 2026-12-10

- [x] Flutter analysis, all eleven tests and the JavaScript web build passed. Registration test covers the missing-name guard and omitting optional fields.
- [x] Admin lint and build passed.
- [x] Maven passed all three Spring/H2 integration tests, including name validation and optional field persistence and clearing.
- [x] Ran V1–V10 SQL in an isolated local PostgreSQL database and verified that V10 preserves an existing unnamed account and allows it to save its details.
- [ ] Apply V10 to the configured shared database during the next backend restart with Flyway enabled.


## Mobile registration field order — 2026-12-10

- [x] The registration widget test verifies that Full name is the first field. Flutter analysis and all eleven Flutter tests passed.
- [x] Admin lint and build passed. All three Spring/H2 tests passed.


## Farmer and Buyer mobile profiles — 2026-12-10

- [x] Flutter formatting, analysis, thirteen tests and JavaScript web build passed. The Wasm dry run flagged the existing secure-storage dependency.
- [x] Profile widget tests used mocked LIVE endpoint responses at 320 dp in Khmer and 430 dp in English. They covered role-specific counts, farmer listing navigation, completed purchase history, password changes, issue reporting and logout confirmation.
- [x] Admin lint and build passed. All three Spring/H2 integration tests passed.

## Flutter visual foundations (2026-12-11)

- [x] Updated the shared Flutter theme from the Figma Visual Foundations frame.
- [x] Flutter analysis and all 13 tests passed. Admin lint and build passed. Maven passed all three Spring/H2 integration tests.

## Mobile Figma screen update (2026-12-11)

- [x] Mobile passed Flutter analysis and all 13 widget tests. The JavaScript DEMO web build passed and the Wasm dry run flagged the existing secure-storage dependency.
- [x] Viewed the Khmer DEMO buyer home at the 390 × 844 handoff viewport in the local web preview.
- [x] Admin passed npm lint and production build.
- [x] Backend passed Maven verify with all three Spring/H2 integration tests.
- [ ] Compare the remaining screens and prototype states at device size. See [design decisions](decisions.md#mobile-figma-screen-update-2026-12-11) for open items.

## Mobile splash, onboarding, and account forms (2026-12-11)

- [x] Flutter analysis and all 14 widget tests passed. Coverage includes onboarding completion across relaunches, Khmer and English switching, registration with a role, farmer profile saving, and password change.
- [x] Inspected the splash, welcome, language picker, three slides, create-account, and sign-in screens in the browser at 390 × 844.
- [x] Admin lint and production build passed.
- [x] Backend Maven verify passed all three Spring/H2 integration tests.
- [x] The Flutter JavaScript web build passed. The Wasm dry run flagged the existing secure-storage dependency.

## Buyer and farmer workspace refinement (2026-12-11)

- [x] Flutter analysis and all 14 widget tests passed, including buyer category filtering, order quantity validation, and switching between buyer and farmer workspaces.
- [x] Visually checked buyer Home and the farmer dashboard in the DEMO web preview at 390 × 844.
- [x] The JavaScript DEMO web build passed. The Wasm dry run flagged the existing secure-storage dependency.
- [x] Admin lint and production build passed.
- [x] Backend Maven verify passed all three Spring/H2 integration tests.

## Order flow bug fixes (2026-12-11)

- [x] Flutter analysis and all 16 tests passed, including regressions for oversubscription, mismatched delivery quantities, stock release, and duplicate TEST payment references.
- [x] Admin lint and production build passed.
- [x] Backend Maven verify passed all three Spring/H2 integration tests.
## Mobile on Windows (2026-12-23)

- [x] `flutter run -d chrome --no-pub --no-resident` connected and exited successfully.
- [x] `flutter test --no-pub` passed all 16 tests.
- [ ] `flutter analyze --no-pub` reported 34 issues including Flutter deprecations.

## Backend inventory audit (2026-12-23)

- [x] Maven wrapper verify built the JAR and passed all three Spring/H2 tests, including movement assertions for cancellation and partial delivery.
- [ ] PostgreSQL V11 migration remains unverified. The H2 test profile disables Flyway.

## Windows Supabase startup (2026-12-23)

- [x] Reproduced startup failure from missing JWT_SECRET. Checked launcher environment and simulated prompt paths with temporary values and verified cleanup.
- [ ] Live Supabase startup and Flyway remain unverified. Saved secrets were unreadable in this session.

## Backend resource layout (2026-12-23)

- [x] Maven verify passed all three Spring/H2 tests. Checked the JAR for the root YAML and banner and confirmed both properties files were excluded.

## Kaksekar mobile verification 2026-12-23

- [x] dart format lib test completed. flutter test passed 21 tests, including mocked LIVE requests and DEMO delivery and TEST payment transitions.
- [x] flutter build web produced build/web. The WebAssembly dry run flagged legacy imports. A separate flutter build web --no-wasm-dry-run exited 0.
- [ ] flutter analyze exited nonzero with 38 SDK deprecation notices for Flutter UI imports and localization. No warnings or errors.
- [ ] Android SDK missing in flutter doctor. No Android build, physical device, PostgreSQL, LIVE server, backend or admin checks in this mobile pass.
- [ ] Frame and interaction inventory verified at 123 and 476. Visual comparison limited to two English fixtures. See docs/FIGMA_UI_IMPLEMENTATION.md for partial features.

## Mobile UI/UX polish pass (2026-12-23)

- [x] Refined shared theme, typography, tactile ink feedback, semantic status badges with dots/text, empty-state cards, and notice cards across DEMO and LIVE mobile screens.
- [x] Upgraded navigation tab bar, onboarding step indicators, entry form fields, role options, marketplace product cards, filter chips, quantity stepper presets, product detail & review layouts, order cards & progress timeline, TEST payment/receipt presentation, farmer dashboard metrics, listings, and profile views.
- [x] `dart format lib test` completed cleanly.
- [x] `flutter test --no-pub` passed all 21 tests (including golden capture regeneration for `build/detail.png` and `build/review.png` at 390 × 844).
- [ ] `flutter analyze --no-pub` reported only the 38 pre-existing Flutter 3.47.0-pre SDK import/localization deprecation notices; zero warnings or errors.
- [ ] Backend, admin, and native Android/iOS builds were not run in this mobile-only UI/UX pass.

## Guest Mode and public API security (2026-12-23)

- [x] Audited Spring Security (`SecurityConfig`) and method-level authorization: permitted anonymous `GET` only for `/listings`, `/listings/{id}`, `/listings/{id}/images`, `/catalog/categories`, `/catalog/units`, and `/profiles/farmer/{userId}` while matching `GET /listings/mine` (`ROLE_FARMER`) first and keeping all write/private/admin routes protected (`401` unauthenticated, `403` forbidden).
- [x] Added safe public DTOs (`PublicProductResponse`, `PublicFarmerProfileResponse`) excluding `farmerEmail`, `email`, and personal details; hid closed listings and inactive catalog items from anonymous/non-admin callers; enforced self-or-ADMIN ownership on `GET /profiles/buyer/{userId}`.
- [x] Implemented LIVE Guest Mode in Flutter with **Explore Kaksekar** on Welcome, public Home/Explore/Search/Filter/Categories/Product Detail/Public Farmer Profile/Language/Help & About, reusable `showAuthPromptSheet`, intended destination & order-quantity preservation across sign-in/registration (BUYER or FARMER), and return to the public marketplace on logout while preserving DEMO separation.
- [x] Backend `mvnw.cmd verify` built the JAR and passed all 5 Spring/H2 tests (`FarmBackendApplicationTests` + `GuestAndRoleAccessTests` covering Guest, Buyer, Farmer, and Admin access and PII exclusion).
- [x] Mobile `dart format lib test` completed and `flutter test --no-pub` passed all 26 tests (`demo_store_test`, `produce_flow_test`, `widget_test`, `guest_mode_test`).
- [ ] Mobile `flutter analyze --no-pub` reported 43 pre-existing Flutter 3.47.0-pre SDK import/localization deprecation notices; zero warnings or errors.
- [x] Admin `npm run lint` and `npm run build` passed.
- [ ] PostgreSQL setup and native Android/iOS builds remain with the owner.

## Kaksekar app rename (2026-12-23)

- [x] Maven verify passed 5 H2 tests. Admin lint and build passed. Flutter test --no-pub passed 26 tests.
- [ ] Flutter analyze --no-pub exited 1 with 43 findings. Native desktop and iOS builds were not run.

## Repository-wide Kaksekar rename (2026-12-23)

- [x] Updated the root README, documentation, brand assets, Flutter identifiers, admin package and DEMO references.
- [x] Flutter test passed 26 tests. Flutter web build passed with --no-pub --no-wasm-dry-run. Admin lint and build passed. Maven verify passed 5 H2 tests.
- [ ] Flutter analysis still exits 1 with 43 informational findings. Historical screenshot contents were not refreshed.
