#!/usr/bin/env bash
# One-time project scaffold. Safe to re-run.
set -euo pipefail
cd "$(dirname "$0")/.."
TMP=$(mktemp -d)
flutter create --org com.creditpremium --project-name credit_premium --platforms=android "$TMP/gen" >/dev/null
# copy generated android scaffold without overwriting our files
mkdir -p android
cp -rn "$TMP/gen/android/." android/
rm -rf android/app/src/main/kotlin/com/creditpremium/credit_premium
cp -n "$TMP/gen/.metadata" . 2>/dev/null || true
cp -n "$TMP/gen/analysis_options.yaml" . 2>/dev/null || true
python3 tools/setup_android.py
