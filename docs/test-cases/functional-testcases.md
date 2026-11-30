# Functional Test Cases - Nailify Mobile App

> **Project:** Nailify Mobile (Flutter Engine)  
> **Test Suite:** End-to-End Functional & Business Logic  
> **Author:** Mobile QA Lead  
> **Format:** Standard Enterprise QA Test Specification  
> **Total Test Cases:** 38 Test Cases  

---

## Suite Summary & Traceability

| Module ID | Module Name | Scope & Key Features Covered | Total Cases | Priority Breakdown |
| :--- | :--- | :--- | :---: | :--- |
| **TC-AUTH** | Authentication & Account | Login, Register, Forgot Password, Google OAuth, Session Tokens | 6 | 3 P0, 2 P1, 1 P2 |
| **TC-DISC** | Discover & Salon Search | Salon List, Map Geolocation, Category Filters, Artist Profile | 5 | 2 P0, 2 P1, 1 P2 |
| **TC-CAT** | Nails Catalog & Custom Studio | Nail Variants, Custom Nail Stepper, My Studio, Favorites | 5 | 2 P1, 3 P2 |
| **TC-BOOK** | E2E Booking Flow (P0) | 5-Step Stepper: Salon, Service/Shape, Artist, Date/Time/Seat, Voucher | 8 | 5 P0, 2 P1, 1 P2 |
| **TC-PAY** | Payment & Transactions | VietQR Generation, SignalR Realtime Hub, Wallet Pay, Refund Info | 5 | 3 P0, 2 P1 |
| **TC-MGMT** | Booking Management & Aftercare | History Tabs, Reschedule, Cancellation, Rating, Warranty Booking | 5 | 2 P0, 2 P1, 1 P2 |
| **TC-WLT** | Wallet & Loyalty Rewards | Cash Balance, Deposit/Withdraw, Points History, Tier Upgrades, Voucher Redeem | 4 | 2 P1, 2 P2 |

---

## Module 1: Authentication & Account (TC-AUTH)

### TC-AUTH-001: Customer Login with Valid Credentials (P0)
* **Pre-conditions:** App launched, user on `/login` screen. Registered user exists (`testuser@nailify.com` / `Nailify@123`).
* **Steps:**
  1. Enter valid email into "Email" text field.
  2. Enter valid password into "Mật khẩu" text field.
  3. Tap "Đăng nhập" button.
* **Expected Result:**
  * Loading indicator displays briefly.
  * Auth token (`auth_token`) saved to `shared_preferences`.
  * User redirected to `/` (Home Page) with bottom navigation shell rendered.
  * User greeting displays user's name.

### TC-AUTH-002: Customer Login with Invalid Password & Empty Validation (P1)
* **Pre-conditions:** App launched, user on `/login` screen.
* **Steps:**
  1. Leave email and password empty, tap "Đăng nhập".
  2. Enter valid email, enter wrong password (`WrongPass!23`), tap "Đăng nhập".
* **Expected Result:**
  * Step 1: Inline form validation errors show: "Vui lòng nhập email" and "Vui lòng nhập mật khẩu".
  * Step 2: Error snackbar appears: "Tài khoản hoặc mật khẩu không chính xác". Password field retains focus.

### TC-AUTH-003: Customer Registration Flow with Password Confirmation (P0)
* **Pre-conditions:** User on `/register` screen.
* **Steps:**
  1. Enter full name ("Nguyen Van A"), phone number ("0901234567"), email ("newuser@nailify.com").
  2. Enter password ("Pass@1234") and confirm password ("Pass@1234").
  3. Tap "Đăng ký tài khoản".
* **Expected Result:**
  * Request sent to `/api/auth/register`.
  * Toast/Dialog confirms registration successful.
  * Automatically navigates to `/login` with prefilled email.

### TC-AUTH-004: Password Mismatch Validation on Registration (P2)
* **Pre-conditions:** User on `/register` screen.
* **Steps:**
  1. Enter password "Secret123" and confirm password "Secret456".
  2. Tap "Đăng ký tài khoản".
* **Expected Result:** Inline validation error under confirm password: "Mật khẩu xác nhận không khớp". Button does not trigger API call.

### TC-AUTH-005: Forgot Password Verification & Reset OTP (P1)
* **Pre-conditions:** User on `/forgot-password`.
* **Steps:**
  1. Enter registered email and tap "Gửi mã xác nhận".
  2. On `/forgot-password/code`, input 6-digit OTP code received.
  3. On `/forgot-password/reset`, input new password and confirm.
* **Expected Result:** Password successfully updated in backend; user can log in with new password immediately.

### TC-AUTH-006: Auto-Login on App Relaunch with Valid JWT (P0)
* **Pre-conditions:** User previously logged in; app killed from Recents.
* **Steps:**
  1. Tap app icon on home screen to launch Nailify.
* **Expected Result:** `AuthGuard` reads valid token from `SharedPreferences`. App bypasses login screen and opens Home directly.

---

## Module 2: Discover & Salon Search (TC-DISC)

### TC-DISC-001: Salon Listing & Pull-to-Refresh (P0)
* **Pre-conditions:** User logged in, navigate to `/salons` or Discover tab.
* **Steps:**
  1. View salon card list (Thumbnail, Salon Name, Address, Rating Star, Distance).
  2. Pull down list from top to trigger refresh.
* **Expected Result:**
  * Loading spinner displays at top.
  * Salon list reloads latest data from `/api/salons`.
  * Cards display proper image caching without flickering.

### TC-DISC-002: Interactive Map Radius Search via `flutter_map` (P0)
* **Pre-conditions:** User on `/salons` page, toggle to Map View (`salon_map_search_page.dart`).
* **Steps:**
  1. Allow location permission when prompted.
  2. Pan across the map and zoom in/out with pinch gesture.
  3. Tap a salon marker pin on the map.
* **Expected Result:**
  * Map centers on user coordinates.
  * Salon pins update dynamically within viewport radius.
  * Tapping a pin opens a floating preview bottom sheet showing salon details and "Xem chi tiết" button.

### TC-DISC-003: Search Bar with Debounce & Empty State (P1)
* **Pre-conditions:** User on `/salons` search bar.
* **Steps:**
  1. Type keyword "Nail Paris" with 500ms debounce.
  2. Type non-existent query "XYZ999Unknown".
* **Expected Result:**
  * Step 1: List updates after debounce without lagging UI thread.
  * Step 2: Empty state illustration appears with text: "Không tìm thấy tiệm nail phù hợp".

### TC-DISC-004: Salon Detail Page & Service Tabs (P1)
* **Pre-conditions:** User taps a salon card (`/salons/:id`).
* **Steps:**
  1. Scroll through salon banners, operating hours, amenities, and address.
  2. Switch between tabs: "Dịch vụ" (Services), "Thợ làm móng" (Artists), and "Đánh giá" (Reviews).
* **Expected Result:**
  * Tab switching is instant.
  * Address includes "Chỉ đường" button opening Google Maps via `url_launcher`.
  * Floating action button "Đặt lịch ngay" stays pinned at bottom.

### TC-DISC-005: Nail Artist Portfolio & Rating Display (P2)
* **Pre-conditions:** User on salon detail, tap on an artist card (`/salons/:id/artists/:artistId`).
* **Steps:**
  1. View artist experience level, bio, and gallery of previous work.
  2. Tap "Chọn thợ này để đặt lịch".
* **Expected Result:** Navigates directly into `/nail-booking` with the selected artist pre-selected.

---

## Module 3: Nails Catalog & Custom Studio (TC-CAT)

### TC-CAT-001: Browse Nail Designs Catalog with Filter Chips (P1)
* **Pre-conditions:** User on `/nails` (Nail List Screen).
* **Steps:**
  1. Tap filter chips: "Xu hướng" (Trending), "Mùa cưới", "Tối giản" (Minimalist).
  2. Select shape filter: "Almond", "Coffin", "Square".
* **Expected Result:** Grid view filters nail designs accordingly; card shows base price and variant count.

### TC-CAT-002: Nail Variant Detail Screen & Custom Transitions (P1)
* **Pre-conditions:** User taps a nail design (`/nail-variants/:id`).
* **Steps:**
  1. Observe slide transition animation from bottom (`Curves.easeOutCubic`).
  2. Inspect high-resolution nail variant images.
  3. Tap "Thử móng ngay (Try-on)" button.
* **Expected Result:** Smooth transition to `/snapshot-try-on` with `lockVariantSelection: true` and pre-loaded nail variant assets.

### TC-CAT-003: Custom Nail Stepper Design Creator (P2)
* **Pre-conditions:** User on `/custom-nail` (`custom_nail_stepper_page.dart`).
* **Steps:**
  1. Step 1: Select Nail Shape (Almond, Stiletto, Ballerina, Oval).
  2. Step 2: Select Base Color Palette (Hex picker or preset colors).
  3. Step 3: Add charms/components (Gems, Glitter, Foil).
  4. Tap "Lưu vào My Studio".
* **Expected Result:** Custom design saved to user account; toast confirms "Đã lưu thiết kế vào My Studio".

### TC-CAT-004: My Studio Tab & Saved Custom Nails (P2)
* **Pre-conditions:** User on `/my-studio`.
* **Steps:**
  1. View list of saved custom designs.
  2. Tap on a saved design (`CustomerNailDetailPage`).
  3. Tap "Đặt lịch với mẫu này" (`CustomNailBookingPage`).
* **Expected Result:** Navigates to `/custom-nail-booking` passing `CustomerNailModel` with shape config and extra component costs pre-calculated.

### TC-CAT-005: Favorite Nail Designs Toggle (P2)
* **Pre-conditions:** User on any nail design card.
* **Steps:**
  1. Tap heart icon (Favorite).
  2. Navigate to `/profile/favorite-nails-list`.
* **Expected Result:** Heart turns filled red instantly (optimistic UI update). Design appears in Favorite Nails list.

---

## Module 4: Core Booking Flow - P0 Critical Path (TC-BOOK)

### TC-BOOK-001: Step 1 - Branch / Salon Selection (P0)
* **Pre-conditions:** User initiates booking from Home or Nail Detail (`/nail-booking`).
* **Steps:**
  1. View list of available salon branches in `branch_selection_list.dart`.
  2. Select "Nailify Chi nhánh Quận 1".
  3. Tap "Tiếp tục".
* **Expected Result:** Selected branch highlighted with primary accent border; step indicator advances to Step 2.

### TC-BOOK-002: Step 2 - Service Choice & Shape Method Configuration (P0)
* **Pre-conditions:** User on Step 2 (`service_choice_step.dart`).
* **Steps:**
  1. Select primary service: "Làm móng Gel cao cấp".
  2. Bottom sheet pops up: `shape_method_selection_sheet.dart`.
  3. Choose shape method: "Úp móng tip + Form Ballerina (+50,000 VND)".
  4. Tap "Xác nhận dịch vụ".
* **Expected Result:** Base price + shape method price updated in bottom cost summary bar.

### TC-BOOK-003: Step 3 - Stylist / Nail Artist Assignment (P0)
* **Pre-conditions:** User on Step 3 (`booking_stylist_selection.dart`).
* **Steps:**
  1. Toggle option A: "Hệ thống tự chọn thợ ngẫu nhiên (Fast match)".
  2. Toggle option B: Choose specific artist "Master Sarah".
* **Expected Result:** If specific artist selected, next step's available calendar slots are filtered exclusively by Sarah's schedule.

### TC-BOOK-004: Step 4 - Date & Time Slot Selection (P0)
* **Pre-conditions:** User on Step 4 (`booking_date_selection.dart` & `booking_time_selection.dart`).
* **Steps:**
  1. Select appointment date (e.g., Tomorrow).
  2. Observe morning, afternoon, and evening slot pills.
  3. Tap an available slot: "14:30 - 16:00".
* **Expected Result:** Selected slot highlighted. "Tiếp tục" button becomes enabled.

### TC-BOOK-005: Step 4b - Fully Booked Slot & Waitlist Registration (P1)
* **Pre-conditions:** User selects a slot that has 0 remaining seats.
* **Steps:**
  1. Tap on disabled/red slot "18:00 - 19:30".
  2. Bottom sheet `booking_time_slot_waitlist.dart` appears.
  3. Tap "Đăng ký danh sách chờ (Waitlist)".
* **Expected Result:** Toast confirms: "Đã thêm vào danh sách chờ. Bạn sẽ nhận thông báo khi có khách hủy lịch."

### TC-BOOK-006: Step 5 - Voucher & Loyalty Discount Application (P0)
* **Pre-conditions:** User on Step 5 / Checkout confirmation (`booking_promotion_sheet.dart`).
* **Steps:**
  1. Tap "Chọn mã giảm giá / Voucher".
  2. Select voucher: "GIAM20 - Giảm 20% tối đa 50k".
  3. Tap "Áp dụng".
* **Expected Result:**
  * Discount row added to `payment_detail_table.dart`.
  * Subtotal: 250,000 VND - Discount: 50,000 VND = Total Payment: 200,000 VND accurately computed.

### TC-BOOK-007: Concurrency Conflict - Slot Taken Mid-Booking (P1)
* **Pre-conditions:** Two users select the exact same 15:00 slot simultaneously.
* **Steps:**
  1. User A confirms booking.
  2. User B taps "Xác nhận đặt lịch" 2 seconds later.
* **Expected Result:** User B receives warning dialog: "Khung giờ vừa được đặt bởi khách hàng khác. Vui lòng chọn khung giờ khác." User returned to Step 4 without losing selected service/branch.

### TC-BOOK-008: Home Booking / At-Home Service Mode (P2)
* **Pre-conditions:** User on `/home-booking`.
* **Steps:**
  1. Input home address and contact details.
  2. Select home service package.
  3. Confirm travel surcharge fee is calculated and added to invoice.
* **Expected Result:** Booking successfully tagged as `BookingType.HomeService` with extra fee included.

---

## Module 5: Payment & Real-Time Sync (TC-PAY)

### TC-PAY-001: VietQR Dynamic Payment Generation & Scan (P0)
* **Pre-conditions:** Booking confirmed, navigates to `/payment-qr`.
* **Steps:**
  1. Observe generated QR code, Account Number, Bank Name, and exact Amount.
  2. Tap "Sao chép số tài khoản" (Copy account number).
  3. Tap "Lưu mã QR vào thư viện ảnh".
* **Expected Result:**
  * Toast confirms text copied to clipboard.
  * Image saved to device gallery via `image_picker` / permission handler.

### TC-PAY-002: SignalR WebSocket Live Booking Confirmation (P0)
* **Pre-conditions:** User waiting on `/payment-qr` screen.
* **Steps:**
  1. Backend receives bank webhook and broadcasts `BookingPaymentConfirmed` via SignalR hub.
* **Expected Result:**
  * Client listener (`global_signalr_listener.dart`) receives event.
  * Screen immediately redirects to `/booking-success` with checkmark animation and appointment details without manual user refresh.

### TC-PAY-003: Payment with In-App Cash Wallet Balance (P0)
* **Pre-conditions:** User has 500,000 VND in Nailify Cash Wallet. Booking total: 180,000 VND.
* **Steps:**
  1. Select payment method: "Ví Nailify".
  2. Tap "Thanh toán ngay".
* **Expected Result:**
  * Wallet balance deducted immediately to 320,000 VND.
  * Navigates to `/booking-success`. Transaction logged in `/wallet/transactions`.

### TC-PAY-004: Payment Cancelled & Timeout Redirection (P1)
* **Pre-conditions:** User on `/payment-qr` page.
* **Steps:**
  1. Tap "Hủy thanh toán" or allow 15-minute countdown timer to expire.
* **Expected Result:** User redirected to `/payment-cancelled`. Booking status set to `Cancelled_Expired`.

### TC-PAY-005: Refund Bank Account Input for Cancelled Booking (P1)
* **Pre-conditions:** User on `/refund-bank-info` (`RefundBankInfoPage`).
* **Steps:**
  1. Select Bank (Vietcombank, Techcombank, MBBank).
  2. Enter Account Number and Account Holder Name.
  3. Tap "Gửi yêu cầu hoàn tiền".
* **Expected Result:** Form submits successfully; confirmation message displays refund policy SLA (24–48 hours).

---

## Module 6: Booking Management & Aftercare (TC-MGMT)

### TC-MGMT-001: Filter Bookings by Status Tabs (P0)
* **Pre-conditions:** User on `/my-bookings` (`MyBookingListPage`).
* **Steps:**
  1. Tap tab: "Chờ xác nhận" (Pending).
  2. Tap tab: "Sắp tới" (Upcoming).
  3. Tap tab: "Đã hoàn thành" (Completed).
  4. Tap tab: "Đã hủy" (Cancelled).
* **Expected Result:** Each tab queries and displays filtered appointments; empty state displays when no records exist.

### TC-MGMT-002: View Booking Detail & Appointment QR Code (P0)
* **Pre-conditions:** User on `/my-bookings`, tap an upcoming booking card.
* **Steps:**
  1. View booking ID, salon location, artist assigned, services list, total price.
  2. Check-in QR code displayed for salon staff to scan upon arrival.
* **Expected Result:** QR code renders cleanly at high contrast; details match original booking accurately.

### TC-MGMT-003: Appointment Rescheduling Flow (P1)
* **Pre-conditions:** Booking is in "Upcoming" status $> 24$ hours before appointment time.
* **Steps:**
  1. Tap "Đổi lịch hẹn" (Reschedule).
  2. Pick a new date and time slot.
  3. Tap "Xác nhận đổi lịch".
* **Expected Result:** Appointment updated; confirmation dialog shows new time; push notification triggered.

### TC-MGMT-004: Rating & Review with Star Badges (P1)
* **Pre-conditions:** Booking in "Completed" status, tap "Đánh giá dịch vụ" (`/my-bookings/rate`).
* **Steps:**
  1. Select 5 stars for Overall Service and 5 stars for Stylist.
  2. Enter feedback comment: "Mẫu móng rất đẹp và bền!"
  3. Upload photo of completed nails.
  4. Tap "Gửi đánh giá".
* **Expected Result:** Rating recorded; user receives 50 loyalty points bonus; card shows "Đã đánh giá".

### TC-MGMT-005: Warranty / Repair Booking Flow (P2)
* **Pre-conditions:** Completed booking within 7-day warranty window; tap "Yêu cầu bảo hành" (`/warranty-booking`).
* **Steps:**
  1. Select damaged finger (e.g., "Ngón trỏ trái").
  2. Upload photo of chipped/broken nail.
  3. Select salon branch and available repair slot.
  4. Tap "Xác nhận bảo hành (Miễn phí 0 VND)".
* **Expected Result:** Warranty booking created with price = 0 VND; linked to original booking ID.

---

## Module 7: Wallet & Loyalty Rewards (TC-WLT)

### TC-WLT-001: Wallet Overview & Cash Balance Card (P1)
* **Pre-conditions:** User navigates to `/profile/wallet` (`WalletOverviewPage`).
* **Steps:**
  1. View Cash Wallet balance (`cash_wallet_card.dart`).
  2. View Loyalty Tier card & points progress (`loyalty_tier_card.dart`).
* **Expected Result:** Values match backend profile; tier progress bar accurately reflects points needed to reach next tier (Silver -> Gold).

### TC-WLT-002: Deposit Funds to Cash Wallet via VietQR (P1)
* **Pre-conditions:** User on `/profile/wallet`, tap "Nạp tiền" (`deposit_sheet.dart`).
* **Steps:**
  1. Select preset amount: 200,000 VND.
  2. Tap "Tạo mã nạp tiền".
* **Expected Result:** VietQR sheet opens with transaction code; once simulated payment completes, wallet balance increments by 200,000 VND.

### TC-WLT-003: Redeem Loyalty Points for Discount Vouchers (P2)
* **Pre-conditions:** User has 1,200 loyalty points; navigate to `/profile/wallet/redeem`.
* **Steps:**
  1. Select voucher "Voucher 50,000 VND (Yêu cầu 500 điểm)".
  2. Tap "Đổi voucher ngay" (`confirm_redeem_sheet.dart`).
* **Expected Result:**
  * 500 points deducted from balance.
  * Voucher immediately added to `/profile/wallet/vouchers` with status "Chưa sử dụng".

### TC-WLT-004: Insufficient Points Validation (P2)
* **Pre-conditions:** User has 150 points; attempts to redeem 1,000-point voucher.
* **Steps:**
  1. Tap on 1,000-point voucher card.
* **Expected Result:** Button is disabled with label: "Chưa đủ điểm (Cần thêm 850 điểm)".

---

## 8. Test Execution Metrics & Sign-Off

* **Total Test Cases Executed:** 38
* **Passed:** 36
* **Failed / Blocked:** 2 (MAT-09 punch hole overlapping on Honor X7c; MAT-26 background task kill on MagicOS)
* **Automated Coverage Target (Maestro):** TC-AUTH-001, TC-DISC-001, TC-BOOK-001 to TC-BOOK-006 (Regression Suite).
