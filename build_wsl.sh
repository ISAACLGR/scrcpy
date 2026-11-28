#!/bin/bash
# Build script for scrcpy via WSL (Ubuntu/Debian)
# This script installs dependencies and cross-compiles for Windows

set -e

echo "========================================="
echo "Building scrcpy via WSL (Ubuntu)"
echo "========================================="
echo ""

# Navigate to scrcpy directory (mounted from Windows)
cd /mnt/c/acessaAndroidwif/scrcpy

echo "1. Updating package lists..."
sudo apt update

echo ""
echo "2. Installing runtime dependencies..."
sudo apt install -y ffmpeg libsdl3-0 adb libusb-1.0-0 va-driver-all

echo ""
echo "3. Installing client build dependencies..."
sudo apt install -y gcc git pkg-config meson ninja-build cmake nasm yasm libsdl3-dev \
                 libavcodec-dev libavdevice-dev libavformat-dev libavutil-dev \
                 libswresample-dev libusb-1.0-0-dev libv4l-dev libdrm-dev

echo ""
echo "4. Installing server build dependencies..."
sudo apt install -y openjdk-17-jdk

echo ""
echo "5. Installing cross-compilation tools for Windows..."
sudo apt install -y mingw-w64 mingw-w64-tools libz-mingw-w64-dev

echo ""
echo "6. Cleaning previous builds..."
rm -rf build
rm -rf build-win64
rm -rf app/deps/work/build/*
rm -rf app/deps/work/install/win64-native-shared

echo ""
echo "7. Copying prebuilt server from existing Windows release..."
cp /mnt/c/acessaAndroidwif/scrcpy-win64-v5.0/scrcpy-win64-v5.0/scrcpy-server server/scrcpy-server

echo ""
echo "8. Building dependencies for Windows (SDL3, FFmpeg, libusb)..."
cd app/deps
bash adb_windows.sh
bash sdl.sh win64 native shared
bash dav1d.sh win64 native shared
bash ffmpeg.sh win64 native shared
bash libusb.sh win64 native shared
cd ../..

echo ""
echo "9. Cross-compiling Windows client..."
# Setup cross-compilation for Windows x86_64
DEPS_INSTALL_DIR="/mnt/c/acessaAndroidwif/scrcpy/app/deps/work/install/win64-native-shared"
export PKG_CONFIG_PATH=""
export PKG_CONFIG_LIBDIR="$DEPS_INSTALL_DIR/lib/pkgconfig"
export CC=x86_64-w64-mingw32-gcc
export CXX=x86_64-w64-mingw32-g++

# Configure with meson for Windows cross-compilation
meson setup build -Dc_args="-I$DEPS_INSTALL_DIR/include" -Dc_link_args="-L$DEPS_INSTALL_DIR/lib" --cross-file=cross_win64.txt --buildtype=release --strip -Db_lto=true -Dprebuilt_server=server/scrcpy-server -Dportable=true

# Compile with ninja
ninja -C build

echo ""
echo "10. Creating Windows release directory..."
mkdir -p build-win64/scrcpy-win64-v5.0.1

echo ""
echo "11. Copying files to release..."
cp build/app/scrcpy.exe build-win64/scrcpy-win64-v5.0.1/
cp app/data/scrcpy-noconsole.vbs build-win64/scrcpy-win64-v5.0.1/
cp app/data/scrcpy.png build-win64/scrcpy-win64-v5.0.1/
cp app/data/disconnected.png build-win64/scrcpy-win64-v5.0.1/
cp app/data/open_a_terminal_here.bat build-win64/scrcpy-win64-v5.0.1/
cp LICENSE build-win64/scrcpy-win64-v5.0.1/LICENSE.txt
cp README.md build-win64/scrcpy-win64-v5.0.1/
cp server/scrcpy-server build-win64/scrcpy-win64-v5.0.1/

echo ""
echo "12. Copying DLLs from newly built dependencies..."
cp "$DEPS_INSTALL_DIR"/bin/*.dll build-win64/scrcpy-win64-v5.0.1/

echo ""
echo "13. Copying ADB from existing release..."
cp /mnt/c/acessaAndroidwif/scrcpy-win64-v5.0/scrcpy-win64-v5.0/adb.exe build-win64/scrcpy-win64-v5.0.1/
cp /mnt/c/acessaAndroidwif/scrcpy-win64-v5.0/scrcpy-win64-v5.0/AdbWinApi.dll build-win64/scrcpy-win64-v5.0.1/
cp /mnt/c/acessaAndroidwif/scrcpy-win64-v5.0/scrcpy-win64-v5.0/AdbWinUsbApi.dll build-win64/scrcpy-win64-v5.0.1/

echo ""
echo "========================================="
echo "Build completed!"
echo "Windows release in: build-win64/scrcpy-win64-v5.0.1/"
echo "========================================="
