#!/bin/bash
set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DIR"

echo "=============================================="
echo " LifeTime macOS App Builder"
echo "=============================================="

# Step 1: Detect build tools and SDK
echo "[Step 1/5] Detecting macOS SDK..."
SDK_PATH=$(xcrun --show-sdk-path 2>/dev/null || true)
if [ -d "/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk" ]; then
    SDK_PATH="/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk"
fi
echo "  Found SDK: $SDK_PATH"

# Step 2: Prepare build cache and clean old binaries
echo "[Step 2/5] Preparing build directories..."
CACHE_DIR="/tmp/lifetime-swift-cache"
mkdir -p "$CACHE_DIR"
rm -f LifeTimeAppBinary
mkdir -p LifeTime.app/Contents/MacOS LifeTime.app/Contents/Resources

# Step 3: Compile Swift sources
echo "[Step 3/5] Compiling Swift sources..."
swiftc -sdk "$SDK_PATH" \
  -swift-version 5 \
  -module-cache-path "$CACHE_DIR" \
  -parse-as-library \
  -target arm64-apple-macos13.0 \
  LifeTime/Sources/Model.swift \
  LifeTime/Sources/Parser.swift \
  LifeTime/Sources/Stats.swift \
  LifeTime/Sources/Templates.swift \
  LifeTime/Sources/Store.swift \
  LifeTime/Sources/Clock.swift \
  LifeTime/Sources/ProductivityTimer.swift \
  LifeTime/Sources/FocusTarget.swift \
  LifeTime/Sources/Views.swift \
  LifeTime/Sources/main.swift \
  -o LifeTimeAppBinary
echo "  Compilation succeeded."

# Step 4: Package into macOS .app bundle
echo "[Step 4/5] Packaging LifeTime.app bundle..."
cp LifeTimeAppBinary LifeTime.app/Contents/MacOS/LifeTime
chmod +x LifeTime.app/Contents/MacOS/LifeTime

cat << 'EOF' > LifeTime.app/Contents/Info.plist
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>LifeTime</string>
    <key>CFBundleIdentifier</key>
    <string>com.sem.LifeTime</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>LifeTime</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

# Step 5: Sign application bundle
echo "[Step 5/5] Codesigning app bundle..."
xattr -cr LifeTime.app
codesign --force --deep --sign - LifeTime.app

echo "=============================================="
echo " [Done] Build complete: LifeTime.app is ready."
echo "=============================================="
