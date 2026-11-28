#!/bin/bash
# Execute este script dentro do terminal MSYS2 MinGW 64-bit
# Menu Iniciar > MSYS2 MinGW 64-bit

cd /c/acessaAndroidwif/scrcpy

# Adicionar mingw64/bin ao PATH explicitamente
export PATH="/mingw64/bin:$PATH"

echo "========================================="
echo "Build do scrcpy com Wi-Fi Discovery"
echo "========================================="
echo ""

echo "1. Instalando ferramentas de build mingw..."
pacman -S --needed --noconfirm mingw-w64-x86_64-make mingw-w64-x86_64-gcc mingw-w64-x86_64-pkg-config mingw-w64-x86_64-meson mingw-w64-x86_64-ninja mingw-w64-x86_64-python mingw-w64-x86_64-yasm mingw-w64-x86_64-nasm git mingw-w64-x86_64-cmake

echo ""
echo "2. Instalando ferramentas base (autoconf, automake, libtool)..."
pacman -S --needed --noconfirm autoconf automake libtool

echo ""
echo "3. Verificando ferramentas instaladas..."
echo "make: $(which make || echo 'NOT FOUND')"
echo "gcc: $(which gcc || echo 'NOT FOUND')"
echo "pkg-config: $(which pkg-config || echo 'NOT FOUND')"
echo "meson: $(which meson || echo 'NOT FOUND')"
echo "ninja: $(which ninja || echo 'NOT FOUND')"
echo "python: $(which python || echo 'NOT FOUND')"
echo "yasm: $(which yasm || echo 'NOT FOUND')"
echo "nasm: $(which nasm || echo 'NOT FOUND')"
echo "git: $(which git || echo 'NOT FOUND')"
echo "cmake: $(which cmake || echo 'NOT FOUND')"
echo "autoreconf: $(which autoreconf || echo 'NOT FOUND')"

echo ""
echo "4. Limpando builds antigos..."
rm -rf app/deps/work/build/*
rm -rf app/deps/work/install/win64-native-shared
rm -rf build
echo "Builds antigos limpos."

echo ""
echo "5. Compilando dependências (SDL3, FFmpeg, libusb)..."
cd app/deps
bash adb_windows.sh
bash sdl.sh win64 native shared
bash dav1d.sh win64 native shared
bash ffmpeg.sh win64 native shared
bash libusb.sh win64 native shared
cd ../..

echo ""
echo "6. Configurando build com meson..."
DEPS_INSTALL_DIR="/c/acessaAndroidwif/scrcpy/app/deps/work/install/win64-native-shared"
export PKG_CONFIG_LIBDIR="$DEPS_INSTALL_DIR/lib/pkgconfig"
meson setup build -Dc_args="-I$DEPS_INSTALL_DIR/include" -Dc_link_args="-L$DEPS_INSTALL_DIR/lib" --buildtype=release --strip -Db_lto=true -Dprebuilt_server=server/scrcpy-server -Dportable=true

echo ""
echo "7. Compilando com ninja..."
ninja -C build

echo ""
echo "8. Copiando para release..."
mkdir -p build-win64/scrcpy-win64-v5.0.1
cp build/app/scrcpy.exe build-win64/scrcpy-win64-v5.0.1/
cp app/data/scrcpy-noconsole.vbs build-win64/scrcpy-win64-v5.0.1/
cp app/data/scrcpy.png build-win64/scrcpy-win64-v5.0.1/
cp app/data/disconnected.png build-win64/scrcpy-win64-v5.0.1/
cp app/data/open_a_terminal_here.bat build-win64/scrcpy-win64-v5.0.1/
cp LICENSE build-win64/scrcpy-win64-v5.0.1/LICENSE.txt
cp README.md build-win64/scrcpy-win64-v5.0.1/
cp server/scrcpy-server build-win64/scrcpy-win64-v5.0.1/
cp "$DEPS_INSTALL_DIR"/bin/*.dll build-win64/scrcpy-win64-v5.0.1/
cp /c/acessaAndroidwif/scrcpy-win64-v5.0/scrcpy-win64-v5.0/adb.exe build-win64/scrcpy-win64-v5.0.1/
cp /c/acessaAndroidwif/scrcpy-win64-v5.0/scrcpy-win64-v5.0/AdbWinApi.dll build-win64/scrcpy-win64-v5.0.1/
cp /c/acessaAndroidwif/scrcpy-win64-v5.0/scrcpy-win64-v5.0/AdbWinUsbApi.dll build-win64/scrcpy-win64-v5.0.1/

echo ""
echo "========================================="
echo "Build concluído!"
echo "Release em: build-win64/scrcpy-win64-v5.0.1/"
echo "========================================="
