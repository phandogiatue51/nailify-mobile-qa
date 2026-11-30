# Bug Report: BUG-01 - Native Memory Leak in Camera Try-On Isolate on Pixel 4

> **Bug ID:** BUG-01  
> **Title:** Memory Leak and Frame Freezing in `inference_worker.dart` during Sustained AI Camera Try-On  
> **Severity:** **P0 - Blocker**  
> **Priority:** High  
> **Status:** Open / Confirmed  
> **Environment:** Google Pixel 4 (Android 13, Snapdragon 855, 6GB RAM, Build TP1A.221005.002)  
> **Affected Component:** `lib/features/try-on/isolate/inference_worker.dart`, `raw_camera_frame.dart`  
> **Regression:** Yes (Occurs after ~7-8 minutes of continuous camera tracking)  

---

## 1. Description

When the user enters the Live AR Try-On screen (`/try-on`) and keeps the camera feed active for longer than 7 minutes while testing various nail designs and color variants, the app's native memory consumption continuously escalates from an initial baseline of ~140 MB up to over 510 MB.

Eventually, the UI thread experiences severe frame drops (dropping from 55 FPS to $< 10$ FPS), culminating in an unhandled native crash (`SIGSEGV` / `OutOfMemoryError`) or complete freezing of the camera preview.

---

## 2. Steps to Reproduce

1. Launch Nailify app on Google Pixel 4.
2. Log in with a valid customer account.
3. On Home Page, tap "Thử móng ngay (Virtual Try-on)" -> Select "Live AR Camera".
4. Grant Camera permission if prompted.
5. Place hand in front of the rear camera and keep tracking active.
6. Switch nail shapes and colors every 30–60 seconds to simulate natural user interaction.
7. Observe device temperature, frame rate, and native memory via Android Studio Profiler / `adb shell dumpsys meminfo com.nailify.nailify_mobile`.

---

## 3. Expected vs. Actual Result

* **Expected Result:**
  * Camera frame buffers should be recycled immediately after inference completion.
  * Native heap memory should stabilize under 300 MB throughout prolonged sessions.
  * Frame rate should remain stable at $\ge 50$ FPS on Snapdragon 855 without crashing.
* **Actual Result:**
  * Memory climbs linearly at ~45 MB per minute.
  * After ~8 minutes (around 500 MB heap), Android garbage collection triggers aggressive blocking sweeps (`Concurrent mark compact GC freed... alloc failure`).
  * Camera preview freezes; the Dart isolate stops processing messages from the main thread.

---

## 4. Logcat & Stacktrace Evidence

```text
2026-11-30 14:15:22.418 18452-18490/com.nailify.nailify_mobile I/flutter: [TryOnIsolate] Frame received: 1920x1080 YUV420
2026-11-30 14:18:05.102 18452-18452/com.nailify.nailify_mobile I/art: Starting a concurrent mark compact GC Alloc
2026-11-30 14:21:44.891 18452-18452/com.nailify.nailify_mobile W/art: Large object allocation of 8294400 bytes took 24.128ms
2026-11-30 14:23:10.512 18452-18512/com.nailify.nailify_mobile E/flutter: [ERROR:flutter/runtime/dart_isolate.cc(144)] Unhandled exception:
Out of Memory
#0      Uint8List._create (dart:typed_data-patch/typed_data_patch.dart:2124:3)
#1      FramePrep.yuv420ToRgb (package:nailify_mobile/features/try-on/isolate/frame_prep.dart:48:20)
#2      InferenceWorker._processFrame (package:nailify_mobile/features/try-on/isolate/inference_worker.dart:112:35)
<asynchronous suspension>
2026-11-30 14:23:10.590 18452-18452/com.nailify.nailify_mobile A/libc: Fatal signal 11 (SIGSEGV), code 1 (SEGV_MAPERR), fault addr 0x0 in tid 18512 (1.ui)
```

---

## 5. Root Cause Analysis (RCA)

In `lib/features/try-on/isolate/frame_prep.dart`, incoming `CameraImage` planes are converted to RGB format by allocating a new `Uint8List` buffer on each frame:

```dart
// Problematic code in frame_prep.dart:
Uint8List yuv420ToRgb(RawCameraFrame frame) {
  // A new 8MB buffer is allocated at 30-60 times per second!
  final rgbBuffer = Uint8List(frame.width * frame.height * 3);
  ...
  return rgbBuffer; // Old buffers rely purely on asynchronous Dart GC
}
```

Because frames arrive at 30-60 FPS, memory allocation heavily outpaces Dart GC cleanup. The native image buffers are not proactively reused or recycled into a fixed object pool.

---

## 6. Suggested Fix / Engineering Recommendation

1. **Implement a Reusable Frame Buffer Pool:** Allocate a single shared pair of `Uint8List` buffers inside the isolate and swap them (ping-pong buffering) instead of instantiating new arrays every frame.
2. **Backpressure Throttling:** If the previous frame's inference has not completed in `inference_worker.dart`, drop intermediate camera frames immediately using a boolean flag (`_isProcessingFrame`) rather than buffering them into the isolate `ReceivePort` queue.
3. Explicitly invoke `frame.planes.clear()` and dispose raw native buffers immediately.
