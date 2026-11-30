#!/bin/bash
# ==============================================================================
# Nailify Mobile Automation Test Runner (Maestro)
# Supports Linux / macOS / Git Bash
# ==============================================================================

set -e

echo "=========================================================="
echo "💅 Running Nailify Mobile Test Suite (Maestro)..."
echo "=========================================================="

# Check ADB Device Connection
if ! command -v adb &> /dev/null; then
    echo "❌ Error: ADB command not found. Please ensure Android SDK platform-tools are in PATH."
    exit 1
fi

DEVICE_COUNT=$(adb devices | grep -v "List" | grep "device" | wc -l)
if [ "$DEVICE_COUNT" -eq 0 ]; then
    echo "⚠️ Warning: No connected Android device found via ADB."
    echo "👉 Please connect Google Pixel 4 or Honor X7c with USB Debugging enabled."
fi

# Ensure output directory exists
mkdir -p artifacts/reports

echo "🚀 [1/3] Executing Flow 01: Authentication..."
maestro test automation/flows/01_auth_flow.yaml --format junit --output artifacts/reports/auth-report.xml

echo "🚀 [2/3] Executing Flow 02: Salon Discovery & Filter..."
maestro test automation/flows/02_search_and_filter.yaml --format junit --output artifacts/reports/discovery-report.xml

echo "🚀 [3/3] Executing Flow 03: Critical E2E Booking Path..."
maestro test automation/flows/03_booking_appointment.yaml --format junit --output artifacts/reports/booking-report.xml

echo "=========================================================="
echo "✅ All Maestro Flows Executed Successfully!"
echo "📁 Test reports saved in artifacts/reports/"
echo "=========================================================="
