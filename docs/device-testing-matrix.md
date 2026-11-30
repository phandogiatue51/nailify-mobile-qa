# Physical Device Testing Matrix: Google Pixel 4 vs. Honor X7c

> **Application:** Nailify Mobile (Flutter Build 1.0.0+1)  
> **Testing Scope:** Cross-Device Fragmentation, Real Hardware Utilization, OEM Behavior, and Rendering Stability  
> **Devices Evaluated:** Google Pixel 4 (Stock Android 13) & Honor X7c (MagicOS 8.0 / Android 14)  
> **Execution Status:** Complete  

---

## 1. Hardware & OS Device Profiles

This testing matrix contrasts two fundamentally distinct segments of the Android ecosystem:
1. **Google Pixel 4:** Pure Stock Android (AOSP baseline) on a legacy flagship platform with a high-density, notch-free OLED screen and unconstrained standard background processing.
2. **Honor X7c:** Modern mass-market budget hardware featuring a high refresh-rate punch-hole LCD, a tall 20:9 aspect ratio, and Honor's custom **MagicOS 8.0** engine known for aggressive power-saving policies.

| Specification Parameter | Device A: **Google Pixel 4** | Device B: **Honor X7c** | Engineering QA Significance |
| :--- | :--- | :--- | :--- |
| **Model Number / Codename** | G020M (flame) | CLK-LX2 | Identifies specific OEM driver behavior |
| **Operating System** | Android 13 (Build TP1A.221005.002) | MagicOS 8.0 (Android 14 Base) | Stock Android vs OEM modified system framework |
| **SoC (System-on-Chip)** | Qualcomm Snapdragon 855 (7nm) | Qualcomm Snapdragon 685 (6nm) | Legacy flagship CPU/Adreno GPU vs Budget modern cores |
| **RAM Configuration** | 6 GB LPDDR4X | 8 GB Physical (+ 8 GB Honor RAM Turbo) | Swap memory behavior under neural network inference |
| **Display Type & Resolution** | 5.7" Flexible OLED (1080 x 2160 px) | 6.77" TFT LCD (720 x 1610 px) | High DPI (444 ppi) vs Lower DPI (261 ppi) font scaling |
| **Aspect Ratio & Screen Form** | 18:9 (2:1) — Symmetric Bezel, **No Notch** | 20:9 — Center **Punch-Hole Cutout** | SafeArea padding, header clipping, camera preview aspect |
| **Refresh Rate** | 90 Hz Smooth Display | 120 Hz Dynamic Refresh Rate | Flutter frame pacing & vsync synchronization |
| **Camera Hardware** | 12.2 MP, f/1.7, Dual Pixel PDAF, OIS | 108 MP, f/1.75, PDAF | CameraX sensor aspect ratio & live stream FPS |
| **Thermal / Throttling Profile**| Compact body; warms up after 5 min AR | Large vapor heat dissipation; throttles clock speed | Sustained AI model inference performance |
| **OEM Background Policy** | Standard AOSP Doze & App Standby | Strict MagicOS Power-Hungry App Killer | State preservation when switching to banking apps |

---

## 2. Comprehensive Test Execution Matrix

**Legend:**
* ✅ **PASS:** Feature functions seamlessly with no noticeable defects.
* ⚠️ **WARN:** Feature functions with minor cosmetic flaw or degraded performance, but workflow completes.
* ❌ **FAIL:** Severe functional defect, crash, or data loss.

---

### Category 1: Installation, Cold/Warm Launch & Permissions

| Test ID | Test Scenario | Pixel 4 (Stock Android 13) | Honor X7c (MagicOS 8.0) | Observation & Technical Notes |
| :--- | :--- | :---: | :---: | :--- |
| **MAT-01** | Clean APK Installation via ADB & First Launch | ✅ PASS | ✅ PASS | Installed cleanly. TargetSDK 34 compliant. |
| **MAT-02** | Cold Start Time (Process start to Interactive Home) | ✅ PASS (1.82s) | ⚠️ WARN (2.74s) | Pixel 4's Snapdragon 855 faster I/O; Honor X7c slower storage read on initial JIT asset decompression. |
| **MAT-03** | Warm Start Time (Resuming from Background) | ✅ PASS (0.41s) | ✅ PASS (0.62s) | Warm restart within 2 minutes is smooth on both devices. |
| **MAT-04** | Runtime Camera Permission Request Dialog | ✅ PASS | ✅ PASS | Handled via `permission_handler`. Dialog correctly asks "While using the app" / "Only this time". |
| **MAT-05** | Camera Permission Denied Behavior | ✅ PASS | ✅ PASS | Custom permission banner displays guidance to open Settings via `openAppSettings()`. |
| **MAT-06** | Permission Revoked from System Settings while App Running | ✅ PASS | ✅ PASS | OS terminates process cleanly; on relaunch, app detects revoked status and prompts user. |

---

### Category 2: UI Layout, Safe Area & Notch / Display Cutout

| Test ID | Test Scenario | Pixel 4 (18:9 No Notch) | Honor X7c (20:9 Punch-Hole) | Observation & Technical Notes |
| :--- | :--- | :---: | :---: | :--- |
| **MAT-07** | Home Page Top Header & Search Bar Padding | ✅ PASS | ✅ PASS | `SafeArea` handles standard status bar padding properly. |
| **MAT-08** | Booking Step Indicator & Action Bar Visibility | ✅ PASS | ✅ PASS | Bottom navigation bar aligns above Android system navigation pills on both. |
| **MAT-09** | Virtual Try-On Camera Preview & Overlay Controls | ✅ PASS | ❌ **FAIL** (See BUG-03) | **On Honor X7c**, the center punch-hole cutout overlaps and intercepts touch clicks on the top "Close" and "Flash" icons in `SnapshotCameraScreen` because `top: 0` without `SafeArea(top: true)`. |
| **MAT-10** | Custom Nail Stepper on 720p Resolution | ✅ PASS | ⚠️ WARN | On Honor X7c (720x1610, 261 ppi), some text labels inside the stepper cards wrap to 2 lines where Pixel 4 kept 1 line. Needs flexible layout check. |
| **MAT-11** | Soft Keyboard Popup (`adjustResize` on Form Inputs) | ✅ PASS | ✅ PASS | When typing in Register/Login form, inputs scroll smoothly into viewport above keyboard. |

---

### Category 3: AI Virtual Try-On, CameraX & Canvas Rendering

| Test ID | Test Scenario | Pixel 4 (Snapdragon 855) | Honor X7c (Snapdragon 685) | Observation & Technical Notes |
| :--- | :--- | :---: | :---: | :--- |
| **MAT-12** | CameraX Feed Initialization & Aspect Ratio | ✅ PASS | ✅ PASS | Camera preview fills screen without distortion or stretching. |
| **MAT-13** | MediaPipe Hand Landmarker Model Loading Speed | ✅ PASS (1.1s) | ⚠️ WARN (2.4s) | Model loading into memory on Honor X7c takes more than double the time due to lower single-core memory bandwidth. |
| **MAT-14** | Real-Time Fingertip Tracking Stability | ✅ PASS | ✅ PASS | Hand landmarks track fingers accurately under natural lighting. |
| **MAT-15** | Nail Canvas Texture Mapping & Polygon Resampling | ✅ PASS | ✅ PASS | `advanced_nail_painter.dart` renders custom nail art and shaders with crisp edges. |
| **MAT-16** | Frame Rate (FPS) during Active Live Try-On | ✅ PASS (52–58 FPS) | ⚠️ WARN (28–34 FPS) | Pixel 4 runs smoothly near 60 FPS; Honor X7c drops close to 30 FPS under heavy isolate compute. |
| **MAT-17** | Continuous 10-Minute AI Camera Session (Thermal & Leak) | ❌ **FAIL** (See BUG-01) | ⚠️ WARN | **On Pixel 4**, continuous camera streaming caused native heap RAM to swell past 480MB, resulting in garbage collection spikes and eventual frame freezing after ~8 minutes. |
| **MAT-18** | Snapshot Mode: Capture Still Photo & Auto-Segment Nails | ✅ PASS | ✅ PASS | Single photo capture triggers isolate segmentation; results display cleanly on preview board. |

---

### Category 4: 5-Step Booking Wizard & Data Entry

| Test ID | Test Scenario | Pixel 4 (Stock Android 13) | Honor X7c (MagicOS 8.0) | Observation & Technical Notes |
| :--- | :--- | :---: | :---: | :--- |
| **MAT-19** | Step 1: Salon Selection & Map Interactive Search | ✅ PASS | ✅ PASS | `flutter_map` pins render accurately, gesture zoom and drag work seamlessly. |
| **MAT-20** | Step 2: Service & Nail Variant Configurator | ✅ PASS | ✅ PASS | Selecting shape (Ballerina, Almond, Stiletto) updates pricing and summary dynamically. |
| **MAT-21** | Step 3: Stylist / Artist Choice (Random vs Specific) | ✅ PASS | ✅ PASS | Displays artist portfolio, rating badge, and current availability status. |
| **MAT-22** | Step 4: Date, Time Slot & Waitlist Selection | ✅ PASS | ✅ PASS | Blocked/Booked time slots are correctly disabled; seat selection sheet functions properly. |
| **MAT-23** | Step 5: Voucher Sheet, Loyalty Points & Total Calc | ✅ PASS | ✅ PASS | Applying a 20% discount voucher calculates the deduction and updates net total instantly. |

---

### Category 5: Real-Time Sync, Payment & External App Switching

| Test ID | Test Scenario | Pixel 4 (Stock Android 13) | Honor X7c (MagicOS 8.0) | Observation & Technical Notes |
| :--- | :--- | :---: | :---: | :--- |
| **MAT-24** | VietQR Dynamic Payment Code Generation | ✅ PASS | ✅ PASS | `qr_flutter` renders QR cleanly; scanning with banking app decodes valid Napas247 payload. |
| **MAT-25** | SignalR WebSocket Live Booking Status Reception | ✅ PASS | ✅ PASS | Booking status transitions from `Pending` -> `Confirmed` in real-time via SignalR hub. |
| **MAT-26** | Switching to Banking App and Returning to Nailify | ✅ PASS | ❌ **FAIL** (See BUG-02) | **On Honor X7c**, switching to MBBank / Vietcombank app for > 45 seconds causes MagicOS to kill the background Nailify process; returning to Nailify reloads home screen, losing the booking checkout session! |
| **MAT-27** | Webview Payment URL Redirection (`url_launcher`) | ✅ PASS | ✅ PASS | Deep-link redirects back to `/payment-success` upon transaction completion. |

---

### Category 6: Memory, App Lifecycle & Interruptions

| Test ID | Test Scenario | Pixel 4 (Stock Android 13) | Honor X7c (MagicOS 8.0) | Observation & Technical Notes |
| :--- | :--- | :---: | :---: | :--- |
| **MAT-28** | Incoming Phone Call during Live Try-On | ✅ PASS | ✅ PASS | Camera feed pauses gracefully; on call dismiss, CameraX resumes stream without crash. |
| **MAT-29** | Low Battery Warning Modal (20% & 10%) | ✅ PASS | ✅ PASS | System dialog displays above app without corrupting Flutter Canvas rendering. |
| **MAT-30** | Rapid App Minimizing & Restoring (10 cycles) | ✅ PASS | ✅ PASS | State maintained; no ANR or frozen UI detected. |
| **MAT-31** | Device Auto-Screen Lock & Unlock | ✅ PASS | ✅ PASS | Waking up device restores previous screen; secure storage retains auth token. |

---

### Category 7: Network Resiliency & State Recovery

| Test ID | Test Scenario | Pixel 4 (Stock Android 13) | Honor X7c (MagicOS 8.0) | Observation & Technical Notes |
| :--- | :--- | :---: | :---: | :--- |
| **MAT-32** | Wi-Fi to 4G Cellular Seamless Handover | ✅ PASS | ✅ PASS | `connectivity_plus` detects connection change; in-flight requests succeed via Dio retry. |
| **MAT-33** | Offline Mode / Airplane Mode during Form Submit | ✅ PASS | ✅ PASS | Clear error snackbar: "Không có kết nối mạng. Vui lòng kiểm tra lại." (No infinite spinner). |
| **MAT-34** | 2000ms Simulated High Latency | ✅ PASS | ✅ PASS | Shimmer loading placeholders render cleanly; prevents duplicate button clicks (debounced). |

---

## 3. Hardware Performance Benchmark Summary

Metrics gathered across 10 sample runs using Android Studio Profiler, `adb shell dumpsys gfxinfo`, and `adb logcat`:

| Performance Metric | Google Pixel 4 | Honor X7c | Target Threshold | Evaluation |
| :--- | :---: | :---: | :---: | :--- |
| **Cold Start Time** | **1.82 s** | **2.74 s** | $< 2.50\text{ s}$ | Pixel 4 meets target; Honor X7c slightly exceeds due to budget storage speed. |
| **Warm Start Time** | **0.41 s** | **0.62 s** | $< 1.00\text{ s}$ | Both devices perform well within limits. |
| **Memory (Baseline UI)** | 142 MB | 158 MB | $< 200\text{ MB}$ | Clean baseline footprint for Flutter 3 app. |
| **Memory (Live AI Try-On)** | **460 MB (Spikes to 510MB)** | **320 MB** | $< 350\text{ MB}$ | **Pixel 4 demonstrates uncollected native image buffers in isolate.** |
| **Average Try-On FPS** | **54.2 FPS** | **31.8 FPS** | $\ge 30\text{ FPS}$ | Pixel 4 is fluid; Honor X7c hovers right at the 30 FPS viability threshold. |
| **Dropped Frames (% of total)** | 3.4% | 11.2% | $< 10.0\%$ | Honor X7c shows higher frame drop rate during rapid hand movements. |
| **Battery Drain (15 min Try-On)** | 6.2% | 3.8% | $< 5.0\%$ | Pixel 4 draws higher power due to Snapdragon 855 thermals and 90Hz OLED. |
| **Thermal Rise after 15 min** | $+6.8^\circ\text{C}$ (Noticeably warm) | $+3.2^\circ\text{C}$ (Normal warm) | $< +5.0^\circ\text{C}$ | Pixel 4 compact chassis limits heat dispersion. |

---

## 4. Key Cross-Device Quirks & Discovered Defects

1. **Defect BUG-01 (Pixel 4):**
   * *Issue:* Native memory leak in `isolate/inference_worker.dart` when streaming camera frames for over 8 minutes.
   * *Root Cause:* `Image` and raw YUV byte arrays from CameraX stream were not being proactively disposed before the next frame was queued in the Dart isolate.
2. **Defect BUG-02 (Honor X7c / MagicOS):**
   * *Issue:* Loss of in-progress Booking state when multitasking to banking apps for payment.
   * *Root Cause:* MagicOS 8.0 aggressively kills apps in background that consume $> 250$MB RAM. The Flutter app lacked local state persistence (HydratedBloc or SharedPreferences caching) for the active booking wizard step.
3. **Defect BUG-03 (Honor X7c / Punch-Hole Notch):**
   * *Issue:* Punch-hole camera obscures top action buttons on `snapshot_camera_screen.dart`.
   * *Root Cause:* Missing `SafeArea` wrapper around the camera overlay control stack.

---

## 5. Conclusion & QA Sign-Off

* **Google Pixel 4 Verdict:** Excellent rendering smoothness, precise gesture responsiveness, and fast UI navigation. However, the camera isolate memory leak (BUG-01) must be resolved to protect longer customer try-on sessions.
* **Honor X7c Verdict:** Represents real-world mass-market consumer conditions. Requires UI SafeArea fixes for punch-hole cameras (BUG-03) and state caching to survive OEM background eviction (BUG-02).
* **Overall Assessment:** The Nailify mobile client demonstrates solid architectural foundations; with the 3 highlighted defects resolved, the app will achieve Tier-1 cross-device production stability.
