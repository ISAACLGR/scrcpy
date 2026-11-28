# Script para conectar ao Android via Wi-Fi usando scrcpy
$ErrorActionPreference = "Continue"

# Desabilitar MDNS/TLS para evitar conflitos
$env:ADB_MDNS_OPENSCREEN = "disable"

Write-Host "=== Conectar via Wi-Fi ===" -ForegroundColor Cyan
Write-Host ""

# Verificar se há dispositivos USB conectados
& .\adb start-server 2>$null
$usbDevices = & .\adb devices
$hasUSB = $usbDevices | Select-String -Pattern "^\s*[a-zA-Z0-9]+\s+device$"

if ($hasUSB) {
    Write-Host "Dispositivo USB detectado!" -ForegroundColor Yellow
    Write-Host "Deseja ativar o modo ADB via Wi-Fi usando o USB?" -ForegroundColor Yellow
    $activateUSB = Read-Host "Digite 's' para sim, ou Enter para continuar apenas com Wi-Fi"
    
    if ($activateUSB -eq 's' -or $activateUSB -eq 'S') {
        Write-Host ""
        Write-Host "=== Ativar ADB via Wi-Fi usando USB ===" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "Verificando dispositivos USB..." -ForegroundColor Cyan
        & .\adb devices
        
        # Desconectar conexões Wi-Fi existentes para evitar conflitos
        Write-Host ""
        Write-Host "Desconectando conexões Wi-Fi existentes..." -ForegroundColor Cyan
        & .\adb disconnect
        
        Write-Host ""
        Write-Host "Obtendo IP do dispositivo..." -ForegroundColor Cyan
        $ipRouteOutput = & .\adb shell ip route
        Write-Host $ipRouteOutput
        
        # Extrair IP do comando ip route
        $deviceIP = $null
        if ($ipRouteOutput -match "src\s+(\d+\.\d+\.\d+\.\d+)") {
            $deviceIP = $matches[1]
            Write-Host "IP do dispositivo encontrado: $deviceIP" -ForegroundColor Green
        } else {
            Write-Host "Não foi possível obter o IP automaticamente." -ForegroundColor Red
            $deviceIP = Read-Host "Digite o IP do dispositivo manualmente"
        }
        
        Write-Host ""
        Write-Host "Habilitando modo TCP/IP na porta 5555..." -ForegroundColor Cyan
        & .\adb tcpip 5555
        
        Write-Host ""
        Write-Host "Conectando via Wi-Fi..." -ForegroundColor Cyan
        & .\adb connect "$deviceIP`:5555"
        
        Write-Host ""
        Write-Host "Verificando conexão..." -ForegroundColor Cyan
        & .\adb devices
        
        Write-Host ""
        Write-Host "=== Modo Wi-Fi ativado ===" -ForegroundColor Green
        Write-Host "Agora você pode desconectar o cabo USB." -ForegroundColor Yellow
        Write-Host ""
        
        # Perguntar se quer iniciar scrcpy agora
        $startNow = Read-Host "Deseja iniciar o scrcpy agora? (s/n)"
        if ($startNow -eq 's' -or $startNow -eq 'S') {
            Write-Host ""
            Write-Host "Iniciando scrcpy via Wi-Fi..." -ForegroundColor Green
            & .\scrcpy --no-audio -e
            exit
        }
    }
}

Write-Host "Dispositivos na rede local (IPs e MACs):" -ForegroundColor Cyan
Write-Host ""

$devices = Get-NetNeighbor -AddressFamily IPv4 | Where-Object { $_.State -eq 'Reachable' -or $_.State -eq 'Stale' }
$i = 1
$devices | ForEach-Object {
    Write-Host "[$i] $($_.IPAddress) - $($_.LinkLayerAddress)" -ForegroundColor Yellow
    $i++
}

Write-Host ""

# Aceitar índice como parâmetro ou pedir interativamente
if ($args.Count -gt 0 -and $args[0] -match "^\d+$") {
    $deviceIndex = $args[0]
    Write-Host "Indice recebido: $deviceIndex" -ForegroundColor Cyan
} else {
    $deviceIndex = Read-Host "Digite o numero do dispositivo (ex: 1)"
}

if ($deviceIndex -gt 0 -and $deviceIndex -le $devices.Count) {
    $selectedDevice = $devices[$deviceIndex - 1]
    $deviceIP = $selectedDevice.IPAddress
    
    Write-Host "IP selecionado: $deviceIP" -ForegroundColor Green
    Write-Host ""
    
    # Carregar última porta se existir
    $lastPortFile = "last_port.txt"
    $lastPort = "5555"  # Porta padrão configurada pelo adb tcpip
    if (Test-Path $lastPortFile) {
        $lastPort = Get-Content $lastPortFile -Raw
        $lastPort = $lastPort.Trim()
    }
    
    Write-Host "Ultima porta usada: $lastPort" -ForegroundColor Yellow
    
    # Aceitar porta como parâmetro ou pedir interativamente
    if ($args.Count -gt 1 -and $args[1] -match "^\d+$") {
        $devicePort = $args[1]
        Write-Host "Porta recebida: $devicePort" -ForegroundColor Cyan
    } else {
        $devicePort = Read-Host "Digite a porta de depuracao Wi-Fi (ex: 5555) [Enter para usar $lastPort]"
        if ([string]::IsNullOrWhiteSpace($devicePort)) {
            $devicePort = $lastPort
        }
    }
    
    # Salvar porta para próxima vez
    $devicePort | Out-File -FilePath $lastPortFile -NoNewline
    
    Write-Host ""
    
    # Executar comandos ADB com delays
    & .\adb kill-server
    Start-Sleep -Seconds 2
    & .\adb start-server
    Start-Sleep -Seconds 2
    
    # Desconectar todos os dispositivos primeiro
    & .\adb disconnect
    
    # Conectar apenas pelo IP:porta
    & .\adb connect "$deviceIP`:$devicePort"
    
    # Verificar dispositivos
    $devicesOutput = & .\adb devices
    Write-Host $devicesOutput
    
    # Desconectar identificador TLS se existir para evitar conflitos
    if ($devicesOutput -match "adb-.*\._adb-tls-connect\._tcp") {
        Write-Host "Desconectando identificador TLS para evitar conflitos..." -ForegroundColor Cyan
        & .\adb disconnect "*._adb-tls-connect._tcp"
    }
    
    # Verificar dispositivos novamente
    $devicesOutput = & .\adb devices
    Write-Host $devicesOutput
    
    # Verificar se há múltiplos dispositivos (USB + Wi-Fi)
    $deviceCount = ($devicesOutput | Select-String -Pattern "device$" -AllMatches).Matches.Count
    if ($deviceCount -gt 1) {
        Write-Host "Detectados múltiplos dispositivos. Desconectando USB..." -ForegroundColor Yellow
        # Desconectar dispositivos USB (identificadores alfanuméricos)
        $usbDevices = $devicesOutput | Select-String -Pattern "^\s*[a-zA-Z0-9]+\s+device$"
        foreach ($usb in $usbDevices) {
            $usbId = ($usb.Line -split '\s+')[0]
            Write-Host "Desconectando $usbId..." -ForegroundColor Cyan
            & .\adb disconnect $usbId
        }
        Start-Sleep -Seconds 1
        & .\adb devices
    }
    
    # Executar scrcpy com flag -e para selecionar conexão TCP/IP
    Write-Host ""
    Write-Host "Iniciando scrcpy via Wi-Fi..." -ForegroundColor Green
    & .\scrcpy --no-audio -e
} else {
    Write-Host "Indice invalido!" -ForegroundColor Red
}
