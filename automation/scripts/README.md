# Maestro Mobile Automation Setup & Execution Guide

This guide details how to install, configure, and execute automated regression test suites on Android devices (Google Pixel 4 and Honor X7c) using **Maestro**.

---

## 1. Prerequisites & Installation

### A. Install Android Platform Tools (ADB)
Ensure `adb` is installed and accessible via your terminal:
```bash
adb --version
adb devices
```

### B. Install Maestro CLI
* **macOS / Linux:**
  ```bash
  curl -fsSL "https://get.maestro.mobile.dev" | bash
  ```
* **Windows (via PowerShell or Scoop):**
  ```powershell
  # Using Scoop
  scoop bucket add maestro https://github.com/mobile-dev-inc/scoop-maestro
  scoop install maestro

  # Or download standalone binary from mobile-dev-inc/maestro releases
  ```

---

## 2. Test Execution Commands

### Run a Single Flow
```bash
# Flow 01: Authentication & Input Validation
maestro test automation/flows/01_auth_flow.yaml

# Flow 02: Salon Discovery & Search
maestro test automation/flows/02_search_and_filter.yaml

# Flow 03: Critical E2E Booking Path (P0)
maestro test automation/flows/03_booking_appointment.yaml
```

### Run Entire Automation Suite (Batch Runner)
* **On Windows (PowerShell):**
  ```powershell
  .\automation\scripts\run-all-flows.ps1
  ```
* **On macOS / Linux / Git Bash:**
  ```bash
  chmod +x automation/scripts/run-all-flows.sh
  ./automation/scripts/run-all-flows.sh
  ```

### Live Interactive Debugging (Maestro Studio)
Launch Maestro Studio to inspect UI element hierarchies and test interactive selectors in real-time in your web browser:
```bash
maestro studio
```

---

## 3. Test Flow Architecture

| Flow File | Target Coverage | Key Validations |
| :--- | :--- | :--- |
| `01_auth_flow.yaml` | Sign-in & Registration Navigation | Empty field warnings, invalid credentials snackbar, register form inputs, valid login to Home. |
| `02_search_and_filter.yaml` | Salon Discovery & Catalog | Location search debouncing, empty search fallback, salon detail routing with service tabs. |
| `03_booking_appointment.yaml` | E2E 5-Step Appointment Stepper | Branch selection, service & nail tip shape configs, calendar slot picking, stylist choice, summary review, and payment checkout. |
