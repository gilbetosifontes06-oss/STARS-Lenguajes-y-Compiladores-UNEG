# Benchmark de matrices en Mojo

Implementacion en Mojo del benchmark del Tema 2: multiplicacion de matrices
cuadradas de dimension `n x n`, calculando la suma de todos los elementos de
`C = A x B`.

## Requisitos

- **Windows:** WSL2 con Ubuntu (Mojo no corre de forma nativa en Windows).
- **Linux / macOS:** funcionan de forma nativa, sin WSL.
- `uv` y **Mojo 1.2.0**.

## Instalacion

### Windows (WSL2 + Ubuntu)

1. Abrir **PowerShell** y ejecutar (puede pedir permisos de administrador y un reinicio):

   ```powershell
   wsl --install -d Ubuntu
   ```
2. Reiniciar si es necesario y abrir Ubuntu:

   ```powershell
   wsl -d Ubuntu
   ```
3. Dentro de Ubuntu, instalar `uv` y Mojo:

   ```bash
   curl -LsSf https://astral.sh/uv/install.sh | sh
   source "$HOME/.local/bin/env"
   uv tool install "mojo==1.2.0"
   ```

### Linux / macOS

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
source "$HOME/.local/bin/env"
uv tool install "mojo==1.2.0"
```

### Verificar la instalacion

```bash
mojo --version
```

Debe mostrar algo como:

```text
Mojo 1.2.0
```

Si `mojo` no aparece, cerrar y reabrir la terminal, o ejecutar:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

## Ubicarse en el proyecto

Hay que ejecutar el comando **desde la carpeta que contiene `matrices.mojo`**.
Abre una terminal en esa carpeta y verifica su contenido:

```bash
ls
```

`ls` debe mostrar `matrices.mojo` y `README.md`.

> Si la ruta contiene espacios, usa comillas al cambiarte de carpeta:
>
> ```bash
> cd "ruta con espacios"
> ```
>
> Si tienes problemas con la ubicacion de la carpeta, puedes copiarla a tu home
> de Linux y ejecutar desde ahi:
>
> ```bash
> cp -r "ruta/de/la/carpeta" ~/mojo-benchmark
> cd ~/mojo-benchmark
> ```

## Compilación y Ejecución

Debido a que el benchmark requiere medir el rendimiento real, es obligatorio
compilar en modo optimizado. En Mojo la optimización se controla con `-O3` (que
además es el nivel por defecto); si se compila sin optimización, el tiempo será
significativamente mayor y arruinará la comparativa.

### Paso 1: Posicionarse en la carpeta

Abre tu terminal y navega hasta la carpeta que contiene `matrices.mojo`:

```bash
ls
```

Debe mostrar `matrices.mojo` y `README.md`.

### Paso 2: Compilar en modo optimizado

Ejecuta el siguiente comando para generar el binario optimizado (requiere un
compilador C, por ejemplo `build-essential` en Ubuntu):

```bash
sudo apt install build-essential
mojo build -O3 matrices.mojo -o matrices
```

### Paso 3: Ejecutar el programa

El programa recibe el tamaño de la matriz (`n`) como argumento. Para indicar el
tamaño, debes escribir el número justo después del nombre del ejecutable,
separado por un espacio:

```bash
./matrices 300
```

Salida esperada (una sola linea):

```text
443475000
```

Si se ejecuta sin argumentos:

```bash
./matrices
```

Imprime el mensaje de uso:

```text
Uso: mojo matrices.mojo <n>
```

> Tambien puedes ejecutar directamente con `mojo matrices.mojo 300`; Mojo compila
> con `-O3` por defecto. Para comparativas de rendimiento conviene usar el
> binario generado con `mojo build`.

## Detalles de la implementacion

- `A[i][j] = (i + j) mod 10`
- `B[i][j] = (i * j) mod 10`
- `C = A x B` calculado con tres bucles anidados (`i`, `j`, `k`).
- Resultado = suma de todos los elementos de `C`.
- `n` se recibe por argumento e imprime una sola linea.
- Se usa una `List[Int64]` aplanada con indice `i * n + j` para matrices.
- `mojo` compila con `-O3` por defecto (`--optimization-level 3`).

## Medicion

Con el binario optimizado, mide memoria pico y tiempo (en Ubuntu, instalar
`time` si falta):

```bash
sudo apt install time
/usr/bin/time -v ./matrices 300
```
