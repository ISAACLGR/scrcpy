#!/bin/bash
cd /c/acessaAndroidwif/scrcpy

echo "Instalando dependências de build..."
pacman -S --needed --noconfirm mingw-w64-x86_64-make mingw-w64-x86_64-gcc mingw-w64-x86_64-pkg-config mingw-w64-x86_64-meson mingw-w64-x86_64-ninja mingw-w64-x86_64-python mingw-w64-x86_64-yasm mingw-w64-x86_64-nasm git mingw-w64-x86_64-autoconf mingw-w64-x86_64-automake mingw-w64-x86_64-libtool

echo "Verificando ferramentas instaladas..."
which make gcc pkg-config meson ninja python yasm nasm git autoreconf

echo "Compilando dependências (SDL3, FFmpeg, libusb)..."
cd app/deps
bash adb_windows.sh
bash sdl.sh win64 native shared
bash dav1d.sh win64 native shared
bash ffmpeg.sh win64 native shared
bash libusb.sh win64 native shared
cd ../..

echo "Configurando build com meson..."
DEPS_INSTALL_DIR="/c/acessaAndroidwif/scrcpy/app/deps/work/install/win64-native-shared"
export PKG_CONFIG_LIBDIR="$DEPS_INSTALL_DIR/lib/pkgconfig"
meson setup build -Dc_args="-I$DEPS_INSTALL_DIR/include" -Dc_link_args="-L$DEPS_INSTALL_DIR/lib" --buildtype=release --strip -Db_lto=true -Dprebuilt_server=server/scrcpy-server -Dportable=true

echo "Compilando com ninja..."
ninja -C build

echo "Copiando para release..."
mkdir -p build-win64/scrcpy-win64-v5.0.1
cp build/app/scrcpy.exe build-win64/scrcpy-win64-v5.0.1/
cp app/data/scrcpy-noconsole.vbs build-win64/scrcpy-win64-v5.0.1/
cp app/data/scrcpy.png build-win64/scrcpy-win64-v5.0.1/
cp app/data/disconnected.png build-win64/scrcpy-win64-v5.0.1/
cp app/data/open_a_terminal_here.bat build-win64/scrcpy-win64-v5.0.1/
cp LICENSE build-win64/scrcpy-win64-v5.0.1/LICENSE.txt
cp README.md build-win64/scrcpy-win64-v5.0.1/
cp server/scrcpy-server build-win64/scrcpy-win64-v5.0.1/

echo "Copiando DLLs..."
cp "$DEPS_INSTALL_DIR"/bin/*.dll build-win64/scrcpy-win64-v5.0.1/ 2>/dev/null || true

echo "Copiando ADB do release existente..."
if [ -f "/c/acessaAndroidwif/scrcpy-win64-v5.0/scrcpy-win64-v5.0/adb.exe" ]; then
    cp /c/acessaAndroidwif/scrcpy-win64-v5.0/scrcpy-win64-v5.0/adb.exe build-win64/scrcpy-win64-v5.0.1/
    cp /c/acessaAndroidwif/scrcpy-win64-v5.0/scrcpy-win64-v5.0/AdbWinApi.dll build-win64/scrcpy-win64-v5.0.1/
    cp /c/acessaAndroidwif/scrcpy-win64-v5.0/scrcpy-win64-v5.0/AdbWinUsbApi.dll build-win64/scrcpy-win64-v5.0.1/
fi

echo "Build concluído! Release em build-win64/scrcpy-win64-v5.0.1/"
