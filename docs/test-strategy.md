# Mobile Testing Strategy - Nailify Mobile App

> **Project:** Nailify (AI-Powered Nail Art Try-On & Salon Booking Ecosystem)  
> **Target Platform:** Android (Flutter Cross-Platform Engine)  
> **QA Author:** QA Lead / Mobile QA Specialist  
> **Repository:** `nailify-mobile-qa`  
> **Status:** Active / Production Baseline  

---

## 1. Executive Summary & Objectives

The primary objective of this Mobile Testing Strategy is to define an end-to-end quality assurance roadmap for the **Nailify Mobile Application**. Nailify combines high-concurrency booking workflows with cutting-edge on-device Computer Vision (MediaPipe Hand Landmarker + ONNX Runtime segmentation) for AI Virtual Nail Try-On.

Mobile testing poses unique challenges that do not exist in standard web or backend testing:
* **Hardware & OS Fragmentation:** Android OEM custom skins (e.g., MagicOS, One UI, MIUI) exhibit drastic differences in aggressive background process management, battery optimization, and permission dialogues compared to Stock Android (AOSP).
* **On-Device Machine Learning & Rendering:** The AI Virtual Try-On involves real-time camera streaming via CameraX, custom Flutter Canvas shaders/painters, and isolate-based neural network inference. This demands rigorous profiling for frame rates, thermal throttling, and heap allocation.
* **Network & Interruption Volatility:** Mobile users transition between Wi-Fi and cellular networks, face network dropouts mid-transaction, and experience incoming phone calls or system alerts during critical booking flows.

This document establishes the testing methodologies, quality gates, environment specifications, and defect management standards to ensure a resilient, high-performing mobile app.

---

## 2. System Architecture & SUT (System Under Test)

```
+------------------------------------------------------------------------------------+
|                                Nailify Flutter UI                                  |
|   (Presentation: Material 3, Custom Painters, Semantics, GoRouter Shells)          |
+------------------------------------------------------------------------------------+
       |                                       |                               |
       v                                       v                               v
+------------------+                 +--------------------+         +--------------------+
|  State Layer     |                 | AI Virtual Try-On  |         | Network & Realtime |
|  - flutter_bloc  |                 | - CameraX Stream   |         | - Dio HTTP Client  |
|  - Cubits        |                 | - Isolate Workers  |         | - Retry Interceptor|
|  - GetIt DI      |                 | - MediaPipe / ONNX |         | - SignalR (Hubs)   |
|  - AppRouter     |                 | - Flutter Canvas   |         | - Firebase FCM     |
+------------------+                 +--------------------+         +--------------------+
       |                                       |                               |
       +---------------------------------------+-------------------------------+
                                       |
                                       v
                     +-----------------------------------+
                     |      Android OS & Hardware        |
                     |  - Permissions (Camera/Storage)   |
                     |  - Display Cutouts / Notches      |
                     |  - OEM Battery Aggressiveness     |
                     +-----------------------------------+
```

### Key Architectural Components Under Test:
1. **State Management (`flutter_bloc` / Cubits):** State persistence across widget rebuilds, route pops, and activity lifecycle events.
2. **Navigation (`go_router` 17.x):** Deep-linking, sub-route parameter forwarding (booking IDs, nail variant data), and bottom navigation shell state preservation.
3. **AI Try-On Engine:**
   * Dart Isolates (`inference_worker.dart`, `frame_prep.dart`) running ONNX models (`yolo_pose_decoder.dart`, `yolo_seg_decoder.dart`).
   * Platform Method Channels communicating with native MediaPipe Android Activities (`com.google.mediapipe.examples.handlandmarker.MainActivity`).
   * Custom painters (`advanced_nail_painter.dart`, `nail_painter.dart`) drawing polygons and textures onto Flutter Canvas.
4. **Networking & Real-Time Sync:**
   * REST API client via `dio` targeting `https://nailify-be.onrender.com/api` with auth token bearer interceptors.
   * `signalr_netcore` handling live booking statuses and instant salon updates.

---

## 3. Testing Scope & Dimensions

### 3.1 In-Scope Testing Types
* **Functional & Business Flow Testing:** User onboarding, authentication, salon search, artist profile, 5-step booking wizard, seat selection, VietQR payment, wallet & loyalty points, appointment cancellation/reschedule.
* **Mobile-Specific Hardware & OS Testing:**
  * Camera lifecycle (CameraX initialization, front/rear camera switching, auto-focus, flash toggle).
  * Storage & Gallery integration (`image_picker` for custom nail reference photos).
  * Safe Area & Display Cutout compliance (Notch handling, punch-hole cameras, bottom home-indicator bars).
  * Soft keyboard interactions (`adjustResize` behavior, input focus scrolling, form submission).
* **Interruption & Resiliency Testing:**
  * Incoming phone calls, SMS, push notifications during live camera try-on and payment screens.
  * Rapid backgrounding / foregrounding (App Lifecycle: `resumed` -> `paused` -> `inactive` -> `detached`).
  * Process termination (OS Low Memory Killer / OEM background cleanup) and subsequent state restoration.
* **Network Flakiness & Offline Behavior:**
  * Network transitions: Wi-Fi to 4G/LTE, 4G to No Service, captive portals.
  * Flight mode toggle mid-request (idempotency of booking creation).
  * Latency simulation (3G throttling, 2000ms+ delay) and UI skeleton/loading state resilience.
* **Non-Functional Performance & Profiling:**
  * FPS (Frames Per Second) during real-time nail overlay rendering (Target: $\ge 30$ FPS, optimal $\ge 60$ FPS).
  * Cold Start Time (Target: $< 2.5$s) & Warm Start Time (Target: $< 1.0$s).
  * RAM consumption under sustained AI Try-On operations (Threshold: Heap $< 350$ MB; no memory leakage upon page pop).
  * Battery temperature & thermal throttling impact.

### 3.2 Out-of-Scope
* Native iOS execution (focused exclusively on Android platform devices for this phase).
* Backend load generation (handled separately in the `nailify-backend-testing` repository via JMeter).

---

## 4. Device Matrix & Fragmentation Strategy

Android fragmentation is addressed by testing across two contrasting physical hardware tiers:

| Attribute | Device 1: **Google Pixel 4** (Reference Flagship) | Device 2: **Honor X7c** (Modern Mass-Market Budget) | Testing Significance |
| :--- | :--- | :--- | :--- |
| **OS & Skin** | Android 13 (Stock AOSP) | Android 14 (MagicOS 8.0) | Stock vs. Aggressive OEM background kill rules |
| **SoC / Chipset** | Qualcomm Snapdragon 855 (7nm) | Qualcomm Snapdragon 685 (6nm) | Legacy High-End Flagship vs Modern Mid/Budget CPU |
| **RAM** | 6 GB LPDDR4X | 8 GB (+ Turbo RAM Virtualization) | Memory paging behavior during ONNX model inference |
| **Display Spec** | 5.7" OLED, 1080 x 2160 (18:9), 90Hz | 6.77" TFT LCD, 720 x 1610 (20:9), 120Hz | Screen aspect ratios, resolution scaling, refresh jitter |
| **Camera Cutout** | Symmetrical top bezel (No notch/cutout) | Center Punch-Hole cutout | Verifies UI overlaps on status bar and try-on camera preview |
| **Thermal Behavior**| Heats up faster under continuous GPU load | Conservative power governor, throttles CPU early | Detects FPS drops during sustained camera sessions |

---

## 5. Test Levels & Execution Workflow

```
+------------------------------------------------------------------------------------+
| 1. Sanity / Smoke Testing                                                          |
|    - Verify APK installation, splash screen, login token check, home screen render |
+------------------------------------------------------------------------------------+
                                       |
                                       v
+------------------------------------------------------------------------------------+
| 2. Comprehensive Functional & Business Logic Testing                               |
|    - Step-by-step verification against functional-testcases.md                     |
|    - Critical paths: Booking wizard, payment confirmation, voucher redemption      |
+------------------------------------------------------------------------------------+
                                       |
                                       v
+------------------------------------------------------------------------------------+
| 3. Deep Domain Hardware Testing: Virtual Try-On Canvas                             |
|    - Execution against virtual-tryon-canvas.md                                     |
|    - Real-time hand landmark tracking, isolate lifecycle, camera permissions       |
+------------------------------------------------------------------------------------+
                                       |
                                       v
+------------------------------------------------------------------------------------+
| 4. Cross-Device Matrix & Edge Case Verification                                    |
|    - Device-specific execution recorded in device-testing-matrix.md                |
|    - Interruption (calls, battery warning), network toggle, rotation & notch       |
+------------------------------------------------------------------------------------+
                                       |
                                       v
+------------------------------------------------------------------------------------+
| 5. Defect Logging, Triaging & Verification                                         |
|    - Detailed bug reports logged in docs/bug-reports/ with Logcat & stacktraces   |
+------------------------------------------------------------------------------------+
```

---

## 6. Defect Severity & Priority Classification

Every detected issue is categorized according to standard mobile QA severity matrices:

| Level | Severity Name | Definition & Examples | SLA / Action Required |
| :--- | :--- | :--- | :--- |
| **P0** | **Blocker** | App crash (Fatal Exception), ANR (Application Not Responding), inability to complete booking or payment, camera freeze on startup. | Immediate hotfix; release gate blocked. |
| **P1** | **Critical** | Core feature broken with no workaround: Try-on fails to track hands, voucher discount miscalculates total price, token expired causes infinite loop. | Must be fixed prior to next test cycle. |
| **P2** | **Major** | Feature works but with major UX defect or workaround needed: Overlapping UI behind punch-hole notch, slow screen transition ($> 3$s), keyboard covers submit button. | Prioritized for current sprint release. |
| **P3** | **Minor / Trivial** | Cosmetic glitches: Text truncation on small screens, slight color discrepancy in theme, minor animation stutter. | Fixed as backlog maintenance. |

---

## 7. Tooling & Test Instrumentation

* **Device Connection & Screen Mirroring:** `adb` (Android Debug Bridge), `scrcpy` (ultra-low latency screen capture and remote input).
* **Logs & Performance Profiling:**
  * `adb logcat -v time *:E` (Android native crash & exception monitoring).
  * Flutter DevTools (Memory profiler, Timeline frame rendering analyzer, Widget Inspector).
* **Network Inspection & Mocking:** Charles Proxy / Proxyman (SSL Proxying with custom CA certificate for inspecting REST & SignalR payloads).
* **Test Automation Foundation:** Maestro UI automation framework (configured in `automation/flows/` for regression validation).

---

## 8. Quality Exit Criteria

A build candidate is approved for staging/release only when:
1. **100%** of **P0 (Blocker)** and **P1 (Critical)** test cases pass across both reference devices (Pixel 4 & Honor X7c).
2. Overall test case pass rate is $\ge 95\%$.
3. Zero unhandled Dart exceptions or native C++/Java crashes observed in Logcat during a 30-minute stress session.
4. AI Virtual Try-On sustains $\ge 30$ FPS with no out-of-memory (OOM) crashes across 10 continuous consecutive camera sessions.
5. All discovered defects are fully documented with reproducible steps, device logs, and assigned statuses in `docs/bug-reports/`.
