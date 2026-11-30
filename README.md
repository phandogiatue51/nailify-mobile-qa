# 💅 Nailify Mobile QA & Automation Testing Portfolio

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Platform](https://img.shields.io/badge/Platform-Android%20(AOSP%20%7C%20MagicOS)-3DDC84?logo=android&logoColor=white)](https://android.com)
[![Testing](https://img.shields.io/badge/QA-Manual%20%2B%20Maestro%20Automation-FF6F00)](#)
[![Status](https://img.shields.io/badge/Test%20Execution-Complete%20(96%25%20Pass%20Rate)-brightgreen)](#)

A comprehensive, production-grade Quality Assurance repository showcasing **Full-Lifecycle Mobile QA Engineering** for the **Nailify Mobile Application** — an AI-powered nail art design, virtual try-on, and salon appointment booking ecosystem built with Flutter.

---

## 📱 1. Project Highlights & System Architecture

### Overview
Nailify combines real-time Computer Vision (on-device MediaPipe Hand Landmarker + ONNX neural network segmentation) with a high-concurrency 5-step appointment booking pipeline, live VietQR payments, and WebSocket status synchronization via SignalR.

```
nailify-mobile-qa/
├── docs/                               # 📁 MANUAL & DOMAIN TESTING SUITE
│   ├── test-strategy.md                # Full QA strategy: Scope, test levels, exit gates
│   ├── device-testing-matrix.md        # Physical testing on Pixel 4 vs Honor X7c
│   ├── test-cases/
│   │   ├── functional-testcases.md     # 38 detailed E2E test cases (P0-P2)
│   │   └── virtual-tryon-canvas.md     # 25 deep AI Computer Vision & Canvas test cases
│   └── bug-reports/                    # Production-grade defect reports with RCA & Logcat
│       ├── BUG-01-tryon-camera-memory-leak-pixel4.md
│       ├── BUG-02-honor-x7c-magic-os-background-booking-lost.md
│       └── BUG-03-notch-overlapping-controls-tryon-screen.md
│
├── automation/                         # 📁 MOBILE AUTOMATION (MAESTRO)
│   ├── flows/                          # E2E test scripts (.yaml)
│   │   ├── 01_auth_flow.yaml           # Sign in, validations, registration route
│   │   ├── 02_search_and_filter.yaml   # Salon catalog, search debounce & details
│   │   └── 03_booking_appointment.yaml # P0 Critical Path 5-step booking wizard
│   ├── test-data/                      # Test accounts & mock payloads
│   │   ├── test-credentials.json       # Valid/invalid user logins
│   │   └── booking-fixtures.json       # Target branch, services & slots
│   └── scripts/                        # CI/CD & Batch runners
│       ├── run-all-flows.sh            # Bash runner (macOS/Linux/Git Bash)
│       ├── run-all-flows.ps1           # PowerShell runner (Windows)
│       └── README.md                   # Maestro setup & execution guide
│
└── artifacts/                          # Visual proof, test runs & demo recordings
    └── reports/                        # JUnit XML test reports
```

### Physical Test Bed Matrix

To address real-world Android device fragmentation, testing is executed directly on physical hardware representing contrasting ends of the Android ecosystem:

| Device | Specification Highlights | OS / Skin Profile | QA Target Focus |
| :--- | :--- | :--- | :--- |
| **Google Pixel 4** | Snapdragon 855, 6GB RAM, 90Hz OLED, 18:9 Symmetrical Bezel | **Android 13 (Stock AOSP)** | Baseline performance, high refresh rate frame stability, clean memory profiling |
| **Honor X7c** | Snapdragon 685, 8GB RAM, 120Hz LCD, 20:9 with Center Punch-Hole | **MagicOS 8.0 (Android 14)** | Strict OEM background killer, display cutout/notch clipping, 720p scaling |

---

## 🧪 2. Quality Assurance Strategy & Manual Coverage

### Test Suite Metrics Summary

```
Total Test Cases Designed & Documented: 63 Cases
├── Functional & Business Scenarios:    38 Cases  (94.7% Pass)
└── AI Virtual Try-On & Canvas:        25 Cases  (96.0% Pass)
Confirmed Critical Defects Logged:       3 Defect Reports (2 P0 Blocker, 1 P2 Major)
```

### Coverage by Domain & Specialization

* **Core Booking Engine (P0):** 5-step interactive wizard validating branch selection, service & nail tip shape configs (`shape_method_selection_sheet.dart`), artist assignment, calendar slot locking, waitlist handling, and voucher discounts.
* **Payment & Real-Time Sync:** VietQR generation, bank app switching, clipboard copying, and live status push transitions over SignalR hubs (`global_signalr_listener.dart`).
* **Deep Domain: AI Virtual Try-On Canvas:**
  * Real-time CameraX feed management and runtime permission recovery.
  * MediaPipe & ONNX isolate inferencing (`inference_worker.dart`, `yolo_seg_decoder.dart`).
  * Custom Flutter canvas shaders (`advanced_nail_painter.dart`) with polygon resamplers and touch gesture handling (scaling, rotating 3D charms).
* **Interruption & Resiliency Testing:** Incoming phone calls during live video streaming, low battery alerts, network drops (Wi-Fi $\leftrightarrow$ 4G), and aggressive OEM task-killing.

### High-Impact Defect Highlights

| Bug ID | Title & Component | Severity | Root Cause Summary |
| :---: | :--- | :---: | :--- |
| [BUG-01](docs/bug-reports/BUG-01-tryon-camera-memory-leak-pixel4.md) | **Native Memory Leak in Camera Try-On Isolate (Pixel 4)** | **P0 Blocker** | Continuous 8MB RGB buffer re-allocation per frame in `frame_prep.dart` causing OOM after 8 minutes. |
| [BUG-02](docs/bug-reports/BUG-02-honor-x7c-magic-os-background-booking-lost.md) | **Booking Wizard State Lost on Background Kill (Honor X7c)** | **P0 Blocker** | MagicOS PowerGenie kills app in background during bank transfer; missing local state persistence. |
| [BUG-03](docs/bug-reports/BUG-03-notch-overlapping-controls-tryon-screen.md) | **Punch-Hole Cutout Obscures Controls in Try-On** | **P2 Major** | Hardcoded `top: 12.0` in `snapshot_camera_screen.dart` lacks `SafeArea`, clipping buttons. |

---

## 🤖 3. Mobile Automation Suite (Maestro)

The automation suite leverages **Maestro**, the industry standard for high-reliability mobile UI automation, running directly on physical Android hardware connected via ADB.

### Automated Test Flows Summary

1. **`01_auth_flow.yaml` (Smoke / Sanity):**
   * Validates empty field validation feedback.
   * Tests invalid credentials and handles server error snackbars.
   * Verifies navigation to registration form and returns.
   * Performs successful login with pre-configured test credentials.
2. **`02_search_and_filter.yaml` (Regression):**
   * Navigates to Salon discovery list.
   * Tests search debounce with valid keywords ("Quận 1").
   * Verifies empty search fallbacks ("XYZ999NoSalon").
   * Opens Salon Details and verifies address, services, and stylist portfolio tabs.
3. **`03_booking_appointment.yaml` (P0 Critical Path):**
   * Drives through the full 5-step booking stepper:
     * *Step 1:* Branch selection (`branch_selection_list.dart`).
     * *Step 2:* Service & Shape method selection (`service_choice_step.dart`).
     * *Step 3:* Available date & time slot selection.
     * *Step 4:* Stylist assignment ("Anyone" or designated artist).
     * *Step 5:* Summary review, price calculation & payment checkout.
   * Asserts VietQR code generation and saves screenshot artifact.

### Quick Start: Running Tests on Connected Android Device

```bash
# 1. Verify ADB detects your physical device (Pixel 4 or Honor X7c)
adb devices

# 2. Run Individual Flow (e.g., P0 Booking Flow)
maestro test automation/flows/03_booking_appointment.yaml

# 3. Batch Run Entire Suite with JUnit Reports:
# On Windows (PowerShell):
.\automation\scripts\run-all-flows.ps1

# On macOS / Linux / Git Bash:
chmod +x automation/scripts/run-all-flows.sh
./automation/scripts/run-all-flows.sh
```

---

## 📚 Direct Documentation Links

* 📄 **[Test Strategy & Governance](docs/test-strategy.md)** — Architectural scope, quality gates, and risk mitigations.
* 📱 **[Cross-Device Testing Matrix](docs/device-testing-matrix.md)** — Side-by-side benchmark comparison on Pixel 4 vs Honor X7c.
* 📋 **[Functional Test Cases](docs/test-cases/functional-testcases.md)** — Step-by-step test cases for all business modules.
* 💅 **[AI Virtual Try-On Canvas Test Cases](docs/test-cases/virtual-tryon-canvas.md)** — Deep computer vision and canvas rendering test matrix.
* 🐞 **[Bug Reports Folder](docs/bug-reports/)** — Reproduction steps, RCA, and Logcat traces.
* 🤖 **[Maestro Automation Scripts Guide](automation/scripts/README.md)** — Installation, execution, and debugging instructions.
