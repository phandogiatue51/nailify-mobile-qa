# Bug Report: BUG-02 - Booking Wizard State Lost on Background Task Kill (Honor X7c)

> **Bug ID:** BUG-02  
> **Title:** Booking Wizard State Lost When App Sent to Background for Banking App Payment on Honor X7c  
> **Severity:** **P0 - Blocker**  
> **Priority:** Critical  
> **Status:** Open / Confirmed  
> **Environment:** Honor X7c (CLK-LX2, MagicOS 8.0 / Android 14, Snapdragon 685, 8GB RAM)  
> **Affected Component:** `lib/features/nail_booking/presentation/cubit/nail_booking_cubit.dart`, `payment_qr_page.dart`  
> **User Impact:** High (Customer loses booking data and appointment slot after making payment in banking app)  

---

## 1. Description

When a customer progresses to Step 5 of the booking flow or the VietQR payment screen (`/payment-qr`), switches to their external banking app (e.g., Vietcombank, MBBank) to scan and pay, and returns to Nailify after $> 45$ seconds, MagicOS 8.0's aggressive PowerGenie engine terminates the background Nailify process.

Upon switching back to Nailify, the Flutter engine cold-boots back to the initial route (`/` - HomePage) instead of restoring the active checkout or payment screen. The customer's selected salon branch, stylist, custom shape configuration, and time slot are completely wiped, leaving the customer stranded even though money was transferred.

---

## 2. Steps to Reproduce

1. Open Nailify on Honor X7c (MagicOS 8.0).
2. Go to `/nail-booking`, select Branch, Service (Nail Gel + Ballerina Shape), Stylist, Date & Time Slot.
3. Apply voucher `GIAM20` and tap "Xác nhận đặt lịch".
4. On `/payment-qr`, tap "Sao chép số tài khoản" or note the payment code.
5. Press Home or swipe up to open the device app switcher.
6. Open any banking app or heavy app (Chrome / Camera) and interact for 45–60 seconds.
7. Return to Nailify via recent apps launcher.

---

## 3. Expected vs. Actual Result

* **Expected Result:**
  * App state should be persisted locally.
  * When returning, the app restores `/payment-qr` with the active transaction countdown timer, or queries the backend to display `/booking-success`.
* **Actual Result:**
  * Nailify relaunches with the initial splash screen and lands on `/` (Home).
  * In-memory `NailBookingCubit` state is reset to initial empty state.
  * User must navigate to `/my-bookings` manually to check if their appointment registered.

---

## 4. Logcat Evidence

```text
2026-11-30 14:32:10.120 1205-1840/system_process I/ActivityManager: Background app killed: com.nailify.nailify_mobile (adj 905, pss 284120K) by HwPowerGenie/KillRule
2026-11-30 14:33:02.845 1205-2450/system_process I/ActivityManager: START u0 {act=android.intent.action.MAIN cat=[android.intent.category.LAUNCHER] flg=0x10200000 cmp=com.nailify.nailify_mobile/.MainActivity}
2026-11-30 14:33:03.110 21542-21542/com.nailify.nailify_mobile I/flutter: [AppRouter] Initial route loaded: /
2026-11-30 14:33:03.240 21542-21542/com.nailify.nailify_mobile I/flutter: [NailBookingCubit] State initialized with default empty booking draft.
```

---

## 5. Root Cause Analysis (RCA)

1. `NailBookingCubit` is maintained as a transient in-memory Cubit provided at the widget tree level without persistent storage.
2. In Android, aggressive OEM battery management (such as Huawei/Honor PowerGenie, Xiaomi MIUI Battery Saver, and Oppo ColorOS) routinely reclaims processes consuming $> 250$ MB when backgrounded.
3. Because Nailify does not implement `HydratedBloc` or serialize the active `BookingDraft` into `SharedPreferences` upon each step completion, process death erases the entire wizard session.

---

## 6. Suggested Fix / Engineering Recommendation

1. **Persist Booking State in Local Storage:**
   * Integrate `hydrated_bloc` or serialize the `NailBookingState` into `SharedPreferences` / `sqflite` whenever state transitions occur.
2. **Resume Active Pending Booking on Launch:**
   * In `AppRouter`'s initialization logic, check if an unfinalized booking or pending payment transaction exists. If found and timestamp is $< 15$ minutes old, restore route `/payment-qr` with the saved `bookingId`.
3. **Android Manifest Config:**
   * Configure `android:keepAlive="true"` and handle `onSaveInstanceState` in `MainActivity.kt` to pass the active route back to Flutter via initial extra parameters.
