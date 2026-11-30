# Virtual Try-On & Canvas Deep Domain Test Cases

> **Component:** AI Virtual Try-On, Computer Vision Pipeline & Custom Flutter Canvas  
> **Technologies:** CameraX, MediaPipe Hand Landmarker, ONNX Runtime (`onnxruntime`), Dart Isolates, Custom Painters  
> **Target Devices:** Google Pixel 4 & Honor X7c  
> **Author:** Mobile QA Lead / Computer Vision QA  
> **Total Test Cases:** 25 Test Cases  

---

## 1. Architectural Overview of the Try-On Pipeline

```
[ CameraX Live Stream / Gallery Image ]
                  │
                  ▼
   [ Dart Isolate: frame_prep.dart ]  ── (Downsampling, Letterboxing, YUV to RGB)
                  │
                  ▼
   [ OnnxService / MediaPipe Native ] ── (YOLO Pose & Segmentation Decoders)
                  │
                  ▼
   [ Fingertip Gate & Nail Tracker ]  ── (Temporal smoothing & NMS filtering)
                  │
                  ▼
   [ Flutter Custom Painter Canvas ]  ── (advanced_nail_painter.dart / Shaders)
                  │
                  ▼
       [ User Interactive UI ]        ── (Color Picker, Shape Switcher, 3D Charms)
```

---

## 2. Test Cases Breakdown

---

### Category A: Camera Lifecycle, Permissions & Hardware Controls

#### TC-VTO-001: Initial Camera Permission Grant Flow (P0)
* **Pre-conditions:** App freshly installed; navigate to `/try-on` or `/snapshot-try-on`.
* **Steps:**
  1. Tap "Bắt đầu thử móng (Live AR Camera)".
  2. Android OS permission dialog displays requesting Camera access.
  3. Select "Trong khi dùng ứng dụng" (While using the app).
* **Expected Result:**
  * Permission granted.
  * CameraX preview initializes within $< 1.2$ seconds without black screen flicker.
  * Live camera stream begins rendering at native aspect ratio.

#### TC-VTO-002: Camera Permission Denied & Re-Request Behavior (P1)
* **Pre-conditions:** User navigates to `/try-on`.
* **Steps:**
  1. On system permission dialog, select "Từ chối" (Don't allow).
  2. Tap "Thử lại".
  3. Deny a second time ("Không hỏi lại").
* **Expected Result:**
  * App displays a helpful permission recovery banner: "Nailify cần quyền máy ảnh để quét bàn tay của bạn."
  * "Mở Cài đặt" button opens system App Info settings via `openAppSettings()`.
  * Camera stream does not crash with unhandled platform exception.

#### TC-VTO-003: Front vs. Rear Camera Switching (P1)
* **Pre-conditions:** Live AR camera active on rear camera.
* **Steps:**
  1. Tap the camera flip button in top-right corner.
  2. Position hand in front of the front selfie camera.
* **Expected Result:**
  * Camera stream flips cleanly within $< 800$ms.
  * Mirror image mode is applied automatically for front camera so user's right hand corresponds to right side of screen.

#### TC-VTO-004: Torch / Flash Toggle under Dim Lighting (P2)
* **Pre-conditions:** Live camera active on rear sensor in low-light room.
* **Steps:**
  1. Tap the Flash icon in camera controls.
* **Expected Result:** Device flash turns on torch mode; preview brightness increases; hand landmarker detects fingertips with higher confidence score.

#### TC-VTO-005: Interruption by Incoming Call during Active Camera Stream (P0)
* **Pre-conditions:** User actively testing nail designs on live camera.
* **Steps:**
  1. Trigger an incoming phone call to the device.
  2. Accept call or decline after 5 seconds.
  3. Return to Nailify app.
* **Expected Result:**
  * Camera feed unbinds gracefully during call (no Camera2 deadlock).
  * On returning to app, CameraX rebinds automatically; hand tracking resumes without requiring user to restart try-on.

---

### Category B: Hand Detection & Computer Vision Pipeline (MediaPipe & ONNX)

#### TC-VTO-006: Single Hand Detection - Optimal Posture (P0)
* **Pre-conditions:** Live AR Try-on active.
* **Steps:**
  1. Hold single hand palm-down (back of hand facing camera) at distance of 25–35 cm.
  2. Keep all 5 fingers relaxed and slightly spread.
* **Expected Result:**
  * `fingertip_gate.dart` identifies all 5 fingertips (Thumb, Index, Middle, Ring, Pinky).
  * Green tracking bounding boxes or nail overlays snap onto nail plates with jitter $< 2$ pixels.

#### TC-VTO-007: Left Hand vs. Right Hand Automatic Orientation (P1)
* **Pre-conditions:** Live AR active.
* **Steps:**
  1. Show left hand to camera; observe finger assignments.
  2. Withdraw left hand and present right hand.
* **Expected Result:**
  * `try_on_finger_selector.dart` dynamically updates finger index mapping (Thumb is left-most on right hand, right-most on left hand).
  * Applied nail colors map to correct anatomical fingers.

#### TC-VTO-008: Variable Distance & Scaling Resilience (P1)
* **Pre-conditions:** User holding hand in front of camera.
* **Steps:**
  1. Move hand closer to lens ($10\text{ cm}$ - close-up).
  2. Move hand farther away ($60\text{ cm}$ - distance).
* **Expected Result:**
  * At 10 cm: Nail overlay scales up proportionally; texture remains crisp.
  * At 60 cm: System continues tracking until hand bounding box drops below confidence threshold ($0.45$), at which point overlay fades out smoothly rather than jumping erratically.

#### TC-VTO-009: Background Clutter & Skin Tone Diversity (P1)
* **Pre-conditions:** Test under varied real-world environments.
* **Steps:**
  1. Test against complex patterned tablecloth and wooden desk background.
  2. Test with different skin tones (Fitzpatrick skin types I through VI).
* **Expected Result:**
  * Background texture is not falsely recognized as hands/fingers (`nms.dart` suppresses false positives).
  * Segmentation mask reconstructs nail contours accurately across diverse skin tones.

#### TC-VTO-010: Edge Case - Partial Occlusion & Folded Fingers (P2)
* **Pre-conditions:** Live try-on active.
* **Steps:**
  1. Fold thumb or pinky finger underneath palm (only 3 or 4 fingers visible).
  2. Wear rings and jewelry on fingers.
* **Expected Result:**
  * Only visible fingertips receive nail overlays.
  * Folded fingers do not cause ghost overlays or crash the polygon decoder.

#### TC-VTO-011: Multi-Hand In-Frame Edge Case (P2)
* **Pre-conditions:** Live try-on active.
* **Steps:**
  1. Introduce a second hand into camera view simultaneously.
* **Expected Result:**
  * Pipeline locks onto the primary/closer hand with highest confidence score.
  * Overlays do not flicker randomly between both hands.

---

### Category C: Flutter Canvas Rendering & Nail Shaders

#### TC-VTO-012: Nail Shape Switching & Geometry Scaling (P0)
* **Pre-conditions:** Live or Snapshot Try-on displaying nail overlays.
* **Steps:**
  1. Tap shape selector chip: **Almond**.
  2. Tap shape selector chip: **Stiletto** (Pointed).
  3. Tap shape selector chip: **Ballerina / Coffin** (Tapered square).
  4. Tap shape selector chip: **Square**.
* **Expected Result:**
  * `nail_shape_selector.dart` triggers immediate redraw on `advanced_nail_painter.dart`.
  * The tip geometry smoothly transforms while retaining anchor coordinates at the nail cuticle base.

#### TC-VTO-013: Color Palette & Hex Shade Variation (P0)
* **Pre-conditions:** Try-on overlay active.
* **Steps:**
  1. In `try_on_color_selector.dart`, pick preset shades: Crimson Red (`#D32F2F`), Nude Pink (`#F8BBD0`), Midnight Black (`#212121`).
  2. Open custom color picker wheel and drag hue/saturation.
* **Expected Result:**
  * Selected color renders on nail canvas in real-time.
  * Specular highlight / gloss reflection remains visible on top of the color, providing realistic 3D appearance.

#### TC-VTO-014: Surface Finish / Texture Selection (P1)
* **Pre-conditions:** Try-on active.
* **Steps:**
  1. In `nail_surface_selector.dart`, toggle surface finishes:
     * **Glossy** (High specular shine)
     * **Matte** (Flat diffuse shader)
     * **Chrome / Metallic** (Specular gradient reflection)
     * **Glitter / Sparkle** (Noise texture blend)
* **Expected Result:** Canvas shader applies appropriate blend mode and lighting reflection according to chosen surface finish.

#### TC-VTO-015: Individual Finger Customization (Per-Finger Design) (P1)
* **Pre-conditions:** User selects "Tùy chỉnh từng ngón" in `try_on_finger_selector.dart`.
* **Steps:**
  1. Select **Ring Finger** (Ngón áp út); apply French Ombré pattern with glitter.
  2. Select remaining fingers; apply solid Pastel Pink.
* **Expected Result:**
  * Only the ring finger displays the accent design.
  * Other 4 fingers retain the solid base color without cross-bleeding.

#### TC-VTO-016: 3D Charms & Decals Placement via Gestures (P1)
* **Pre-conditions:** User on placement mode (`try_on_placement_controls.dart`).
* **Steps:**
  1. Select a diamond charm from `component_grid.dart`.
  2. Tap to place onto the middle fingernail canvas.
  3. Drag charm with single touch to adjust position.
  4. Use two-finger pinch to scale charm up/down; rotate with twist gesture.
* **Expected Result:**
  * Charm follows touch coordinates seamlessly.
  * Anchor stays constrained within the boundaries of the middle fingernail polygon.

---

### Category D: Snapshot Mode & Photo Upload (Gallery)

#### TC-VTO-017: Still Photo Capture with Positioning Guide (P0)
* **Pre-conditions:** User selects "Chụp ảnh bàn tay" (Snapshot Mode) (`nail_snapshot_page.dart`).
* **Steps:**
  1. Align hand inside the dotted hand guide outline on screen.
  2. Tap the shutter capture button.
* **Expected Result:**
  * Haptic feedback triggers on capture.
  * Photo freezes, isolate processes segmentation (`marching_squares.dart` & `polygon_resampler.dart`).
  * Navigates to `snapshot_preview_screen.dart` with nails highlighted and ready for styling.

#### TC-VTO-018: Upload Hand Photo from Device Gallery (P0)
* **Pre-conditions:** User on `/snapshot-try-on`.
* **Steps:**
  1. Tap "Chọn ảnh từ thư viện" (Gallery icon).
  2. Pick high-resolution hand photo ($4000\times3000$ JPEG).
* **Expected Result:**
  * `image_picker` retrieves file path.
  * Image is downscaled safely in isolate before ONNX inference without causing `OutOfMemoryError`.
  * Nail masks render accurately over photo within $< 2.0$ seconds.

#### TC-VTO-019: Cloud Segmentation Fallback via Roboflow API (P1)
* **Pre-conditions:** Device running on low-end hardware where local ONNX model fails to initialize.
* **Steps:**
  1. Trigger snapshot processing.
  2. On local isolate failure, verify automatic fallback to `roboflow_cloud_service.dart`.
* **Expected Result:**
  * App displays brief banner: "Đang xử lý nâng cao qua máy chủ AI...".
  * Cloud returns polygon coordinate JSON; UI renders nails accurately.

#### TC-VTO-020: Before / After Split-Screen Comparison Slider (P2)
* **Pre-conditions:** User on snapshot preview with nail design applied.
* **Steps:**
  1. Drag the center vertical comparison divider from right to left.
* **Expected Result:**
  * Left side shows styled Try-On nails; right side reveals natural original nails.
  * Slider motion is smooth ($\ge 60$ FPS) with no tearing.

---

### Category E: Performance, Thermal & Memory Stress

#### TC-VTO-021: Sustained 10-Minute Live Try-On Memory Profile (P0)
* **Pre-conditions:** Connect device via USB debugging; start Android Studio Profiler.
* **Steps:**
  1. Open Live Try-On camera.
  2. Keep hand in frame for 10 minutes continuously while switching colors and shapes every 60 seconds.
  3. Monitor Java Heap, Native C++ Heap, and Garbage Collector activity.
* **Expected Result:**
  * Native memory stays below $350$ MB.
  * Every camera frame buffer is recycled cleanly via `raw_camera_frame.dart`.
  * *(Bug logged for Pixel 4 failure: BUG-01).*

#### TC-VTO-022: Frame Rate & UI Responsiveness under Rapid Movement (P1)
* **Pre-conditions:** Run `adb shell dumpsys gfxinfo com.nailify.nailify_mobile framestats`.
* **Steps:**
  1. Move hand swiftly from side to side in front of camera.
* **Expected Result:**
  * App does not drop below $24$ FPS on budget devices (Honor X7c) and maintains $\ge 50$ FPS on flagship (Pixel 4).
  * No ANR (Application Not Responding) dialog triggered.

#### TC-VTO-023: Memory Deallocation upon Screen Exit (P0)
* **Pre-conditions:** User active in AR Try-On screen consuming ~300MB RAM.
* **Steps:**
  1. Tap Back button to return to Home page (`/`).
  2. Check memory profiler.
* **Expected Result:**
  * Camera controller disposed (`controller.dispose()`).
  * Dart isolates terminated (`inferenceWorker.dispose()`).
  * Memory footprint drops back to baseline within 5 seconds.

---

### Category F: Export, Social Share & Booking Conversion

#### TC-VTO-024: Save Custom Try-On Design to "My Studio" (P1)
* **Pre-conditions:** User completes custom design with Ballerina shape, French Ombré and diamond stones.
* **Steps:**
  1. Tap "Lưu thiết kế" button (`save_nail_design_dialog.dart`).
  2. Enter design name: "Bộ Móng Dự Tiệc Cưới".
  3. Tap "Xác nhận lưu".
* **Expected Result:** Design saved to backend `/api/custom-nails`; appears immediately in `/my-studio` tab.

#### TC-VTO-025: One-Tap "Đặt lịch với bộ móng này" Conversion (P0)
* **Pre-conditions:** User satisfied with try-on look.
* **Steps:**
  1. Tap primary action button: "Đặt lịch làm mẫu này ngay".
* **Expected Result:**
  * Deep-links directly into `/custom-nail-booking`.
  * Pre-fills chosen shape method, length, base color hex, and applied accessories into booking cart.
  * User can proceed directly to branch & time slot selection without rebuilding design.

---

## 3. Test Execution Summary

| Test Category | Total | Pass | Fail | Pass Rate |
| :--- | :---: | :---: | :---: | :---: |
| Category A: Camera & Hardware | 5 | 5 | 0 | 100% |
| Category B: Hand Detection & CV | 6 | 6 | 0 | 100% |
| Category C: Canvas Rendering | 5 | 5 | 0 | 100% |
| Category D: Snapshot & Upload | 4 | 4 | 0 | 100% |
| Category E: Performance & Memory | 3 | 2 | 1 (BUG-01) | 66.7% |
| Category F: Export & Booking | 2 | 2 | 0 | 100% |
| **Total** | **25** | **24** | **1** | **96.0%** |
