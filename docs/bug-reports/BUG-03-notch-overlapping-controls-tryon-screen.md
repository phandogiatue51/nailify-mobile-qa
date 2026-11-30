# Bug Report: BUG-03 - Punch-Hole Display Cutout Obscures Controls in Try-On

> **Bug ID:** BUG-03  
> **Title:** Center Punch-Hole Display Cutout Overlaps and Blocks Touch Target on Camera Action Bar  
> **Severity:** **P2 - Major**  
> **Priority:** Medium  
> **Status:** Open / Confirmed  
> **Environment:** Honor X7c (CLK-LX2, 6.77" 20:9 LCD, Center Punch Hole Cutout, MagicOS 8.0)  
> **Affected Component:** `lib/features/try-on/presentation/widgets/snapshot_camera_screen.dart`  
> **UI Issue Type:** Display Cutout / Safe Area Inset Violation  

---

## 1. Description

On devices equipped with modern tall aspect ratios (20:9) and a centered front-facing punch-hole camera cutout (such as the Honor X7c), the top navigation bar of `snapshot_camera_screen.dart` renders directly beneath the camera hole.

The center status text ("Đưa bàn tay vào khung hình") and adjacent top icons ("Đèn flash", "Đóng camera") are partially clipped by the black cutout hole. Furthermore, touch events in that top region are intercepted by Android's cutout margin, making it difficult or impossible for users to tap the "Close / Back" button without repeatedly poking below the sensor.

---

## 2. Steps to Reproduce

1. Open Nailify app on an Honor X7c (or Android Emulator with a centered punch-hole display cutout profile).
2. Go to `/snapshot-try-on` -> Tap "Mở máy ảnh chụp mẫu".
3. Observe the top action bar overlaying the camera viewfinder.
4. Attempt to tap the top "X" (Close) button or read the top instruction banner.

---

## 3. Expected vs. Actual Result

* **Expected Result:**
  * Top controls and instruction headers must be wrapped in `SafeArea(top: true)`.
  * The buttons should render safely below the status bar and physical camera punch hole.
* **Actual Result:**
  * The top control row is rendered with hardcoded `top: 8.0` inside a `Positioned` widget.
  * The punch-hole cut physically obstructs the instruction text and partially covers the touch hit-box of the action buttons.

---

## 4. Visual Layout Comparison

```
+--------------------------------------------------------+
|                      [ O ] (Punch-hole camera)         |  <-- Hardware Hole
|    [X Close]      Đưa bàn tay vào khung      [⚡ Flash]|  <-- Overlapped UI (BUGGY)
+--------------------------------------------------------+
                       vs.
+--------------------------------------------------------+
|                      [ O ] (Punch-hole camera)         |  <-- Hardware Hole
|                                                        |  <-- SafeArea inset
|    [X Close]      Đưa bàn tay vào khung      [⚡ Flash]|  <-- Properly padded (FIXED)
+--------------------------------------------------------+
```

---

## 5. Root Cause Analysis (RCA)

In `lib/features/try-on/presentation/widgets/snapshot_camera_screen.dart`, the overlay stack is positioned without querying `MediaQuery.of(context).padding.top` or using a `SafeArea` widget:

```dart
// Problematic code in snapshot_camera_screen.dart:
Positioned(
  top: 12.0, // Hardcoded top margin causes collision with display cutout!
  left: 16.0,
  right: 16.0,
  child: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      IconButton(icon: Icon(Icons.close), onPressed: () => Navigator.pop(context)),
      Text("Đưa bàn tay vào khung"),
      IconButton(icon: Icon(Icons.flash_on), onPressed: _toggleFlash),
    ],
  ),
)
```

---

## 6. Suggested Fix

Wrap the `Positioned` widget or the child `Row` with `SafeArea`:

```dart
Positioned(
  top: 0,
  left: 0,
  right: 0,
  child: SafeArea(
    top: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(...),
    ),
  ),
)
```
