# Benchmark — Multiplicación de matrices n x n (Tema 2)

## 1. Objetivo

Comparar el rendimiento del **mismo algoritmo** implementado en R, Python, Rust y Mojo,
midiendo **tiempo de ejecución** y **consumo de memoria pico** bajo condiciones controladas.

## 2. Algoritmo evaluado

Multiplicación clásica de matrices cuadradas `C = A x B` con tres bucles anidados
explícitos (sin librerías de álgebra lineal):

- `A[i][j] = (i + j) mod 10`
- `B[i][j] = (i * j) mod 10`
- `C[i][j] = Σ_k A[i][k] * B[k][j]`
- Suma de control final: `resultado = Σ C[i][j]`

Con `n = 300` se realizan **27 000 000** de multiplicaciones-suma en el bucle interno.
La suma de control esperada es `16.425 · n³ = 443 475 000`, idéntica en los cuatro lenguajes.

## 3. Condiciones controladas

| Elemento | Especificación |
|---|---|
| CPU | Intel Core i5-11400 @ 2.60 GHz (6 núcleos / 12 hilos) |
| Memoria RAM | 16 GB (15.8 GiB) |
| Sistema operativo (host) | Windows 10 Pro 22H2, compilación 19045, 64 bits |
| Entorno de ejecución | Contenedores Linux (Debian) sobre WSL2 / Docker Desktop |
| Versión de Python | CPython 3.12.16 |
| Versión de R | GNU R 4.4.2 |
| Versión de Rust | rustc 1.100.1 |
| Versión de Mojo | Mojo 1.2.0 |
| Tamaño de matriz (n) | 300 |
| Repeticiones medidas | 5 (+ 1 de calentamiento descartada) |
| Fecha de la corrida | 2026-12-11 |

## 4. Metodología

1. Los cuatro programas se ejecutaron sobre el **mismo host** y en **contenedores Linux**
   equivalentes, de forma **secuencial** (sin competencia entre lenguajes).
2. Rust se compiló en modo optimizado (`rustc -C opt-level=3`) y Mojo con `mojo build -O3`.
   El tiempo de compilación **no** se incluye en la medición.
3. Antes de medir se realizó **una corrida de calentamiento** que se descarta.
4. Cada repetición se cronometró con reloj de nanosegundos (`date +%s%N`) **dentro** del
   contenedor, para que el arranque de Docker no contamine los tiempos (crítico en Rust/Mojo).
5. La **memoria pico** se midió con GNU `time -f %M` (RSS máximo en KB) en una corrida aparte.
6. Se verificó que los cuatro lenguajes produjeran la **misma suma de control**.

## 5. Resultados — tabla comparativa

| Lenguaje de Programación | Paradigma Dominante | Mecanismo de Ejecución y Compilación | Tiempo de Ejecución Promedio (ms) | Consumo de Memoria Pico (MB) |
|---|---|---|---|---|
| R | Imperativo, OO | Interpretado / Bytecode VM (GNU R) | **2026.44** | **80.38** |
| Python | Multiparadigma (OO, imperativo, funcional) | Interpretado (CPython / VM) | **1510.14** | **13.29** |
| Rust | Multiparadigma (funcional, imperativo) | Compilación Nativa (LLVM) | **28.30** | **3.87** |
| Mojo | Multiparadigma | Compilación Nativa / MLIR + LLVM (CPU / GPU) | **69.61** | **12.09** |

## 6. Estadísticas detalladas

| Lenguaje | Mín (ms) | Promedio (ms) | Máx (ms) | Desv. est. (ms) | Memoria pico (MB) | Checksum |
|---|---|---|---|---|---|---|
| Python | 1437.01 | 1510.14 | 1559.22 | 58.50 | 13.29 | 443475000 |
| R | 1995.64 | 2026.44 | 2057.66 | 28.04 | 80.38 | 443475000 |
| Rust | 26.76 | 28.30 | 31.87 | 2.08 | 3.87 | 443475000 |
| Mojo | 68.02 | 69.61 | 72.15 | 1.65 | 12.09 | 443475000 |

**Nota de variabilidad:** los tiempos varían entre ejecuciones (típicamente 5–15 %, más en
Python/R por ser interpretados y en Rust por durar pocos milisegundos). La tabla corresponde
a una corrida representativa; se recomienda repetir el script y comparar medianas.

## 7. Validación

Los cuatro lenguajes imprimieron el mismo valor:

```
443475000
```

Esto confirma que todos resolvieron exactamente el mismo problema con los mismos datos de
entrada y el mismo tamaño de matriz.

## 8. Interpretación

- **Rust es el más rápido:** ~53× más rápido que Python y ~2.5× más rápido que Mojo.
- **Mojo** queda segundo, muy por delante de los interpretados, pero por detrás de Rust
  en esta implementación (el acceso a la `List` con verificación de límites y el diseño del
  bucle influyen).
- **Python** es ~1.34× más rápido que R en este caso; ambos son órdenes de magnitud más
  lentos que los compilados.
- **Memoria:** R es el que más consume (~80 MB de runtime), seguido de Python (~13 MB) y
  Mojo (~12 MB); Rust es el más austero (~4 MB).
- La tendencia general es coherente: **compilado nativo > interpretado**, y el consumo de
  memoria sigue el peso del runtime de cada lenguaje.

## 9. Reproducibilidad

Requisitos: **Docker Desktop en ejecución**. La primera vez, el script descarga las imágenes
base y construye las imágenes de benchmark; luego reutiliza la caché.

Desde PowerShell, en la carpeta `Tema_2/benchmark`:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\benchmark.ps1
```

Parámetros opcionales:

```powershell
# Cambiar tamaño de matriz y número de repeticiones
powershell -NoProfile -ExecutionPolicy Bypass -File .\benchmark.ps1 -N 100 -Repeticiones 10

# Forzar la reconstrucción de las imágenes Docker
powershell -NoProfile -ExecutionPolicy Bypass -File .\benchmark.ps1 -Reconstruir
```

El script imprime, por cada lenguaje, las líneas `RUN <i> <ns> <checksum>`, la línea
`MEM_KB <kb>` y, al final, una tabla resumen con mínimo, promedio, máximo, desviación,
memoria pico y validación del checksum.

Archivos de la carpeta:

- `benchmark.ps1` — orquestador (Docker, construcción de imágenes, estadísticas).
- `bench.sh` — runner que se ejecuta dentro de cada contenedor (calentamiento, repeticiones, memoria).
- `benchmark_resultados.md` — este documento.

## 10. Limitaciones y consideraciones

- **No es una comparación puramente "de lenguaje".** Las estructuras de datos difieren:
  Python usa listas de listas, Rust `Vec<Vec<u64>>`, Mojo una `List[Int64]` plana, y R una
  matriz. La localidad de caché influye en el rendimiento.
- En Python y R el tiempo incluye el arranque del intérprete (~15–50 ms), despreciable frente
  a más de un segundo; en Rust/Mojo el arranque del proceso (~1–3 ms) sí pesa algo sobre
  ~28–70 ms.
- La ejecución se hizo en **contenedores Linux sobre WSL2**, no en Windows nativo; la
  virtualización introduce una sobrecarga pequeña pero presente.
- Para un informe aún más robusto se recomienda: más repeticiones (10–20), fijar el plan de
  energía en "Alto rendimiento", cerrar aplicaciones de fondo y reportar **medianas** además
  de promedios.
