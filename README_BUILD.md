# Instruções de Compilação com Descoberta Wi-Fi

Este documento descreve como compilar o scrcpy com a nova funcionalidade de descoberta de dispositivos Wi-Fi integrada, seguindo as instruções oficiais do projeto em https://github.com/Genymobile/scrcpy/blob/master/doc/build.md

## O que foi adicionado

A funcionalidade `--discover-wifi` permite escanear a rede local para encontrar dispositivos Android que podem estar executando ADB via TCP/IP. Isso elimina a necessidade de saber o endereço IP do dispositivo antecipadamente.

### Arquivos modificados/criados:

1. **app/src/options.h** - Adicionado campo `discover_wifi` na estrutura `scrcpy_options`
2. **app/src/options.c** - Inicializado `discover_wifi = false` nas opções padrão
3. **app/src/cli.c** - Adicionado parsing da opção `--discover-wifi`
4. **app/src/network_discovery.h** - Novo header para descoberta de rede
5. **app/src/network_discovery.c** - Implementação da descoberta (Windows: GetIpNetTable, Linux: /proc/net/arp)
6. **app/src/main.c** - Integração da descoberta no fluxo principal
7. **app/meson.build** - Adicionado network_discovery.c ao build e biblioteca iphlpapi no Windows

## Como compilar

### Pré-requisitos

#### Windows (MSYS2)

Instalar MSYS2 em: https://www.msys2.org/

No terminal **MSYS2 MinGW 64-bit** (importante: use o terminal MinGW, não o MSYS2 padrão):

```bash
# runtime dependencies
pacman -S mingw-w64-x86_64-sdl3 \
          mingw-w64-x86_64-ffmpeg \
          mingw-w64-x86_64-libusb

# client build dependencies
pacman -S mingw-w64-x86_64-make \
          mingw-w64-x86_64-gcc \
          mingw-w64-x86_64-pkg-config \
          mingw-w64-x86_64-meson
```

Para versão 32 bits, substitua `x86_64` por `i686`.

#### Linux (Debian/Ubuntu)

```bash
# runtime dependencies
sudo apt install ffmpeg libsdl3-0 adb libusb-1.0-0 va-driver-all

# client build dependencies
sudo apt install gcc git pkg-config meson ninja-build libsdl3-dev \
                 libavcodec-dev libavdevice-dev libavformat-dev libavutil-dev \
                 libswresample-dev libusb-1.0-0-dev libv4l-dev libdrm-dev

# server build dependencies (opcional, se quiser compilar o servidor)
sudo apt install openjdk-17-jdk
```

Em versões antigas (como Ubuntu 16.04), o meson pode ser muito antigo. Nesse caso, instale via pip3:

```bash
sudo apt install python3-pip
pip3 install meson
```

#### Fedora

```bash
# enable RPM fusion free
sudo dnf install https://download1.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm

# client build dependencies
sudo dnf install SDL3-devel ffms2-devel libusb1-devel libavdevice-free-devel \
                 libdrm-devel meson gcc make

# server build dependencies
sudo dnf install java-devel
```

#### macOS

Instalar com Homebrew: https://brew.sh/

```bash
# runtime dependencies
brew install sdl3 ffmpeg libusb

# client build dependencies
brew install pkg-config meson
```

Para compilar o servidor, instale Java 17:

```bash
brew install openjdk@17
export JAVA_HOME="$(/usr/libexec/java_home --version 1.17)"
export PATH="$JAVA_HOME/bin:$PATH"
```

### Compilação

#### Passos comuns (todas as plataformas)

**Como usuário não-root**, clone o projeto (se ainda não tiver):

```bash
cd C:\acessaAndroidwif\scrcpy
```

#### Windows - Opção rápida (se você já tem MSYS2 instalado)

Se você já tem MSYS2 instalado em `C:\msys64`:

1. Abra o terminal **MSYS2 MinGW 64-bit** (não o MSYS2 padrão)
2. Execute:

```bash
cd C:\acessaAndroidwif\scrcpy
pacman -S mingw-w64-x86_64-sdl3 mingw-w64-x86_64-ffmpeg mingw-w64-x86_64-libusb mingw-w64-x86_64-make mingw-w64-x86_64-gcc mingw-w64-x86_64-pkg-config mingw-w64-x86_64-meson
meson setup build --buildtype=release --strip -Db_lto=true -Dprebuilt_server=server/scrcpy-server
ninja -C build
```

#### Windows - Instalação do MSYS2 (se ainda não tem)

1. **Baixe MSYS2**: https://www.msys2.org/
2. **Execute o instalador** e instale em `C:\msys64`
3. **Após a instalação**, execute o script helper:

```bash
cd C:\acessaAndroidwif\scrcpy
install_msys2_and_build.bat
```

Este script verificará se MSYS2 está instalado e abrirá o terminal correto com instruções.

#### Windows - Alternativa via WSL

Se você tem WSL (Windows Subsystem for Linux) instalado:

1. Instale uma distribuição Linux (Ubuntu recomendado)
2. Siga as instruções de Linux abaixo dentro do WSL

#### Opção 1: Build com servidor prebuilt (recomendado para testes rápidos)

Usar o servidor prebuilt (já existe no projeto):

```bash
meson setup build --buildtype=release --strip -Db_lto=true \
    -Dprebuilt_server=server/scrcpy-server
ninja -C build
```

**Importante:** O comando `ninja` deve ser executado como usuário não-root (apenas `ninja install` requer root).

#### Opção 2: Build completo do zero

Instalar o Android SDK (Android Studio) e definir `ANDROID_SDK_ROOT`:

```bash
# Linux
export ANDROID_SDK_ROOT=~/Android/Sdk
# Mac
export ANDROID_SDK_ROOT=~/Library/Android/sdk
# Windows
set ANDROID_SDK_ROOT=%LOCALAPPDATA%\Android\sdk
```

Então build:

```bash
meson setup build --buildtype=release --strip -Db_lto=true
ninja -C build
```

#### Cross-compile para Windows (a partir do Linux)

Este é o método preferido para criar releases oficiais.

No Debian, instalar mingw:

```bash
sudo apt install mingw-w64 mingw-w64-tools libz-mingw-w64-dev
```

Também precisa do JDK para compilar o servidor:

```bash
sudo apt install openjdk-17-jdk
```

Gerar releases:

```bash
./release.sh
```

Isso gerará releases win32 e win64 em `dist/`.

### Testar sem instalar

```bash
./run build --discover-wifi
```

### Instalar

```bash
# Linux/macOS
sudo ninja -C build install

# Windows (MSYS2)
ninja -C build install
```

### Desinstalar

```bash
# Linux/macOS
sudo ninja -C build uninstall

# Windows (MSYS2)
ninja -C build uninstall
```

## Como usar a nova funcionalidade

### Descobrir dispositivos na rede local

```bash
scrcpy --discover-wifi
```

Isso listará todos os dispositivos alcançáveis na rede local:

```
=== Discovered Devices on Local Network ===

No.  IP Address      MAC Address        Status
---- --------------- ------------------ --------
1    192.168.1.5     AA:BB:CC:DD:EE:FF Reachable
2    192.168.1.10    11:22:33:44:55:66 Reachable
3    192.168.1.15    66:77:88:99:AA:BB Stale
```

### Conectar a um dispositivo descoberto

Após descobrir o IP, você pode conectar usando:

```bash
# Se o dispositivo já estiver com ADB TCP/IP habilitado
scrcpy --tcpip=192.168.1.5:5555

# Ou usando a flag -e para selecionar dispositivo TCP/IP
scrcpy -e --serial=192.168.1.5:5555
```

### Workflow completo

1. **Conecte o dispositivo via USB** (primeira vez)
2. **Habilite ADB via Wi-Fi** no dispositivo:
   ```bash
   adb tcpip 5555
   ```
3. **Desconecte o USB**
4. **Descubra o IP** (opcional, se você não sabe):
   ```bash
   scrcpy --discover-wifi
   ```
5. **Conecte via Wi-Fi**:
   ```bash
   scrcpy --tcpip=192.168.1.5:5555
   ```

## Notas importantes

- A descoberta de rede usa a tabela ARP para encontrar dispositivos
- No Windows, usa a API GetIpNetTable
- No Linux, lê /proc/net/arp
- Apenas dispositivos na mesma rede local serão descobertos
- Dispositivos podem precisar ter ADB TCP/IP habilitado na porta 5555
- A funcionalidade não requer root no dispositivo Android

## Solução de problemas

### Erro: "meson não encontrado"
Instale o meson conforme as instruções de pré-requisitos acima.

### Erro de compilação no Windows sobre iphlpapi
Certifique-se de que está usando MSYS2 MinGW (não MSYS2 UCRT ou MSYS2 MINGW32).

### Nenhum dispositivo encontrado
- Verifique se o dispositivo está na mesma rede
- Verifique se o dispositivo está ligado e conectado ao Wi-Fi
- Tente pingar o dispositivo para confirmar conectividade

### Erro de link no Windows
Verifique se as bibliotecas do Windows SDK estão instaladas no MSYS2.

## Arquivos criados para esta funcionalidade

- `app/src/network_discovery.h` - Interface da descoberta de rede
- `app/src/network_discovery.c` - Implementação multi-plataforma
- `README_BUILD.md` - Este documento
