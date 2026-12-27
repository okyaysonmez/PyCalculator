#!/usr/bin/env bash
set -euo pipefail

BUNDLE_ID="${BUNDLE_ID:-com.okyaysonmez.pycalculator}"
APP_DISPLAY_NAME="${APP_DISPLAY_NAME:-Simple PyCalculator}"

if [ ! -d "ios/Runner.xcodeproj" ]; then
  echo "Generating fresh iOS platform scaffold via Flutter..."
  TMP_DIR="$(mktemp -d)"
  trap 'rm -rf "$TMP_DIR"' EXIT

  flutter create "$TMP_DIR/py_calculator" \
    --platforms=ios \
    --org com.okyaysonmez \
    --project-name py_calculator

  cp -R "$TMP_DIR/py_calculator/ios" ./ios
fi

PBXPROJ="ios/Runner.xcodeproj/project.pbxproj"
if [ -f "$PBXPROJ" ]; then
  echo "Setting iOS PRODUCT_BUNDLE_IDENTIFIER to $BUNDLE_ID and iPhone-only device family..."
  sed -i '' "s/PRODUCT_BUNDLE_IDENTIFIER = com\\.okyaysonmez\\.pyCalculator;/PRODUCT_BUNDLE_IDENTIFIER = ${BUNDLE_ID};/g" "$PBXPROJ"
  sed -i '' "s/PRODUCT_BUNDLE_IDENTIFIER = com\\.okyaysonmez\\.pyCalculator\\.RunnerTests;/PRODUCT_BUNDLE_IDENTIFIER = ${BUNDLE_ID}.RunnerTests;/g" "$PBXPROJ"
  sed -i '' 's/TARGETED_DEVICE_FAMILY = "1,2";/TARGETED_DEVICE_FAMILY = 1;/g' "$PBXPROJ"
fi

PLIST="ios/Runner/Info.plist"
if [ -f "$PLIST" ] && [ -x "/usr/libexec/PlistBuddy" ]; then
  echo "Configuring Info.plist (Portrait-only, light status bar, app name)..."
  /usr/libexec/PlistBuddy -c "Set :CFBundleDisplayName \"${APP_DISPLAY_NAME}\"" "$PLIST" 2>/dev/null || \
    /usr/libexec/PlistBuddy -c "Add :CFBundleDisplayName string \"${APP_DISPLAY_NAME}\"" "$PLIST"

  /usr/libexec/PlistBuddy -c "Set :CFBundleName \"${APP_DISPLAY_NAME}\"" "$PLIST" 2>/dev/null || \
    /usr/libexec/PlistBuddy -c "Add :CFBundleName string \"${APP_DISPLAY_NAME}\"" "$PLIST"

  # Lock iPhone orientation to portrait only (no landscape scientific view)
  # and set UIRequiresFullScreen=true to satisfy App Store Connect (avoids error 90474).
  /usr/libexec/PlistBuddy -c "Delete :UISupportedInterfaceOrientations" "$PLIST" 2>/dev/null || true
  /usr/libexec/PlistBuddy -c "Add :UISupportedInterfaceOrientations array" "$PLIST"
  /usr/libexec/PlistBuddy -c "Add :UISupportedInterfaceOrientations:0 string UIInterfaceOrientationPortrait" "$PLIST"

  /usr/libexec/PlistBuddy -c "Delete :UISupportedInterfaceOrientations~ipad" "$PLIST" 2>/dev/null || true

  /usr/libexec/PlistBuddy -c "Set :UIRequiresFullScreen true" "$PLIST" 2>/dev/null || \
    /usr/libexec/PlistBuddy -c "Add :UIRequiresFullScreen bool true" "$PLIST"

  # Use light status bar icons on OLED black background.
  /usr/libexec/PlistBuddy -c "Set :UIStatusBarStyle UIStatusBarStyleLightContent" "$PLIST" 2>/dev/null || \
    /usr/libexec/PlistBuddy -c "Add :UIStatusBarStyle string UIStatusBarStyleLightContent" "$PLIST"

  # Declare no non-exempt encryption so TestFlight/App Store Connect skips manual export compliance prompt.
  /usr/libexec/PlistBuddy -c "Set :ITSAppUsesNonExemptEncryption false" "$PLIST" 2>/dev/null || \
    /usr/libexec/PlistBuddy -c "Add :ITSAppUsesNonExemptEncryption bool false" "$PLIST"
fi

# Replace default Flutter iOS app icons with our custom 1024x1024 opaque app icon.
APP_ICON_SRC="assets/icon/app_icon.png"
ICONSET_DIR="ios/Runner/Assets.xcassets/AppIcon.appiconset"
if [ -f "$APP_ICON_SRC" ] && [ -d "$ICONSET_DIR" ]; then
  echo "Installing custom app icon into $ICONSET_DIR..."
  for target_icon in "$ICONSET_DIR"/*.png; do
    [ -f "$target_icon" ] || continue
    px_w="$(sips -g pixelWidth "$target_icon" | awk '/pixelWidth:/ {print $2}')"
    px_h="$(sips -g pixelHeight "$target_icon" | awk '/pixelHeight:/ {print $2}')"
    if [ -n "$px_w" ] && [ -n "$px_h" ]; then
      sips -z "$px_h" "$px_w" "$APP_ICON_SRC" --out "$target_icon" >/dev/null
    fi
  done
fi

# Make launch screen background OLED black to avoid white flash on startup.
LAUNCH_STORYBOARD="ios/Runner/Base.lproj/LaunchScreen.storyboard"
if [ -f "$LAUNCH_STORYBOARD" ]; then
  sed -i '' 's/red="1" green="1" blue="1"/red="0" green="0" blue="0"/g' "$LAUNCH_STORYBOARD"
fi

echo "iOS configuration complete."
