@echo off
cd /d "%~dp0"

where node >nul 2>nul
if errorlevel 1 (
  echo Error: Node.js no esta instalado o no esta en el PATH.
  exit /b 1
)

where npm >nul 2>nul
if errorlevel 1 (
  echo Error: npm no esta instalado o no esta en el PATH.
  exit /b 1
)

echo Instalando dependencias de Tema_1/Reto_mini_CTF...

if exist "package-lock.json" (
  call npm ci
) else (
  call npm install
)

if errorlevel 1 (
  echo Error: no se pudieron instalar las dependencias.
  exit /b 1
)

if not exist "node_modules\.bin\wat2wasm.cmd" (
  echo Error: no se encontro wat2wasm despues de la instalacion.
  exit /b 1
)

echo.
echo Dependencias instaladas correctamente.
echo Herramientas WABT disponibles en: node_modules\.bin
exit /b 0
