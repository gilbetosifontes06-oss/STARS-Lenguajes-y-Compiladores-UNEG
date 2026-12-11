<#
.SYNOPSIS
    Benchmark de multiplicación de matrices n x n en R, Python, Rust y Mojo.

.DESCRIPTION
    Ejecuta los cuatro programas del Tema_2 en contenedores Linux (Docker sobre WSL2),
    con una corrida de calentamiento, N repeticiones medidas y una medición aparte de
    memoria pico (RSS). Al final imprime una tabla resumen con mínimo, promedio, máximo,
    desviación estándar, memoria pico y la suma de control.

    Requiere Docker Desktop en ejecución. Si las imágenes no existen, el script las
    construye automáticamente (descarga las imágenes base la primera vez).

.PARAMETER N
    Tamaño de la matriz (por defecto 300).

.PARAMETER Repeticiones
    Número de repeticiones medidas, sin contar el calentamiento (por defecto 5).

.PARAMETER Reconstruir
    Fuerza la reconstrucción de las imágenes Docker aunque ya existan.

.EXAMPLE
    .\benchmark.ps1
    Ejecuta el benchmark con n=300 y 5 repeticiones.

.EXAMPLE
    .\benchmark.ps1 -N 100 -Repeticiones 10
    Ejecuta con una matriz de 100x100 y 10 repeticiones.

.NOTES
    Si PowerShell bloquea la ejecución de scripts, usa:
    powershell -NoProfile -ExecutionPolicy Bypass -File .\benchmark.ps1
#>
[CmdletBinding()]
param(
    [int]$N = 300,
    [int]$Repeticiones = 5,
    [switch]$Reconstruir
)

$ErrorActionPreference = 'Stop'

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$proj      = Split-Path -Parent $scriptDir
$runner    = Join-Path $scriptDir 'bench.sh'

if (-not (Test-Path -LiteralPath $runner)) {
    throw "No se encontró bench.sh en: $scriptDir"
}

function Test-ImagenDocker {
    param([string]$Tag)
    docker image inspect $Tag *> $null
    return ($LASTEXITCODE -eq 0)
}

function Build-ImagenesBenchmark {
    $mojoDockerfile = @'
FROM python:3.12-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates build-essential \
    && rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir mojo==1.2.0
'@

    $timeDockerfile = @'
ARG BASE
FROM ${BASE}
RUN apt-get update \
    && apt-get install -y --no-install-recommends time \
    && rm -rf /var/lib/apt/lists/*
'@

    $tmp = Join-Path $env:TEMP ('bench-docker-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tmp | Out-Null
    try {
        $mojoDf = Join-Path $tmp 'Dockerfile.mojo'
        $timeDf = Join-Path $tmp 'Dockerfile.time'
        Set-Content -LiteralPath $mojoDf -Value $mojoDockerfile -Encoding Ascii
        Set-Content -LiteralPath $timeDf -Value $timeDockerfile -Encoding Ascii

        $necesitaMojo = $Reconstruir -or -not (Test-ImagenDocker 'matrices-mojo:1.2.0')
        if ($necesitaMojo) {
            Write-Host 'Construyendo imagen matrices-mojo:1.2.0 (Mojo 1.2.0)...'
            docker build -f $mojoDf -t 'matrices-mojo:1.2.0' $tmp
            if ($LASTEXITCODE -ne 0) { throw 'Falló la construcción de matrices-mojo:1.2.0' }
        }

        $bases = @(
            @{ Tag = 'bench-python:latest'; Base = 'python:3.12-slim' },
            @{ Tag = 'bench-r:latest';      Base = 'r-base:4.4.2' },
            @{ Tag = 'bench-rust:latest';   Base = 'rust:1-slim' },
            @{ Tag = 'bench-mojo:latest';   Base = 'matrices-mojo:1.2.0' }
        )

        foreach ($b in $bases) {
            if ($Reconstruir -or -not (Test-ImagenDocker $b.Tag)) {
                Write-Host ("Construyendo {0} desde {1}..." -f $b.Tag, $b.Base)
                docker build --build-arg "BASE=$($b.Base)" -f $timeDf -t $b.Tag $tmp
                if ($LASTEXITCODE -ne 0) { throw ("Falló la construcción de {0}" -f $b.Tag) }
            }
        }
    }
    finally {
        Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

Write-Host 'Verificando Docker...'
docker info --format '{{.ServerVersion}}' *> $null
if ($LASTEXITCODE -ne 0) {
    throw 'Docker no está disponible. Inicia Docker Desktop y vuelve a intentar.'
}
$serverVersion = docker info --format '{{.ServerVersion}}'
Write-Host ("Docker OK (servidor {0})" -f $serverVersion)

Build-ImagenesBenchmark

$casos = @(
    @{ Nombre = 'Python'; Lang = 'python'; Imagen = 'bench-python:latest' },
    @{ Nombre = 'R';      Lang = 'r';      Imagen = 'bench-r:latest' },
    @{ Nombre = 'Rust';   Lang = 'rust';   Imagen = 'bench-rust:latest' },
    @{ Nombre = 'Mojo';   Lang = 'mojo';   Imagen = 'bench-mojo:latest' }
)

Write-Host ''
Write-Host ("Configuración: n={0}, repeticiones={1} (más 1 de calentamiento)" -f $N, $Repeticiones)

$resultados = @()

foreach ($caso in $casos) {
    Write-Host ''
    Write-Host ("===== {0} =====" -f $caso.Nombre)

    $salida = docker run --rm `
        -e "N=$N" `
        -e "REPS=$Repeticiones" `
        -e "LANG_NAME=$($caso.Lang)" `
        --mount "type=bind,source=$proj,target=/work,readonly" `
        --mount "type=bind,source=$scriptDir,target=/scripts,readonly" `
        --entrypoint bash `
        $caso.Imagen /scripts/bench.sh 2>&1

    if ($LASTEXITCODE -ne 0) {
        $salida | ForEach-Object { Write-Host ([string]$_) }
        throw ("Falló la ejecución de {0}." -f $caso.Nombre)
    }

    $salida | ForEach-Object { Write-Host ([string]$_) }

    $tiempos  = @()
    $memKb    = $null
    $checksum = $null

    foreach ($linea in $salida) {
        $texto = [string]$linea
        if ($texto -match '^RUN\s+\d+\s+(\d+)\s+(\S+)\s*$') {
            $tiempos += ([double]$Matches[1]) / 1e6
            $checksum = $Matches[2]
        }
        elseif ($texto -match '^MEM_KB\s+(\d+)') {
            $memKb = [double]$Matches[1]
        }
    }

    if ($tiempos.Count -eq 0) {
        throw ("No se obtuvieron tiempos para {0}." -f $caso.Nombre)
    }

    $stats = $tiempos | Measure-Object -Average -Minimum -Maximum
    $promedio = $stats.Average

    if ($tiempos.Count -gt 1) {
        $sumaCuadrados = ($tiempos | ForEach-Object { [math]::Pow($_ - $promedio, 2) } | Measure-Object -Sum).Sum
        $desv = [math]::Sqrt($sumaCuadrados / ($tiempos.Count - 1))
    }
    else {
        $desv = 0
    }

    $resultados += [pscustomobject]@{
        Lenguaje     = $caso.Nombre
        N            = $N
        Repeticiones = $tiempos.Count
        Min_ms       = [math]::Round($stats.Minimum, 3)
        Promedio_ms  = [math]::Round($promedio, 3)
        Max_ms       = [math]::Round($stats.Maximum, 3)
        Desv_ms      = [math]::Round($desv, 3)
        Memoria_MB   = if ($null -ne $memKb) { [math]::Round($memKb / 1024, 2) } else { $null }
        Checksum     = $checksum
    }
}

Write-Host ''
Write-Host '===== RESULTADOS ====='
$resultados | Format-Table -AutoSize

$checksums = @($resultados | Select-Object -ExpandProperty Checksum -Unique)
if ($checksums.Count -eq 1) {
    Write-Host ("Validación OK: los 4 lenguajes dieron el mismo checksum ({0})." -f $checksums[0])
}
else {
    Write-Warning ("Los checksums NO coinciden: {0}" -f ($checksums -join ', '))
}
