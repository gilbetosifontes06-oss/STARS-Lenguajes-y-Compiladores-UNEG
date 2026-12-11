# Multiplicación de Matrices en R

Este directorio contiene la implementación en **R** del algoritmo de multiplicación de matrices, desarrollado para el benchmark.

El objetivo de este código es evaluar el rendimiento y consumo de memoria de R en tareas de procesamiento intensivo, utilizando únicamente bucles explícitos y sin librerías externas de álgebra lineal.

## Requisitos Previos
Para ejecutar este código, es necesario tener instalado el entorno de R.
Si no lo tienes, puedes instalarlo desde la página oficial: [https://cran.r-project.org/](https://cran.r-project.org/)

Para verificar que tienes R instalado correctamente, abre una terminal y ejecuta:
```bash
R --version
Rscript --version
```

## Ejecución

A diferencia de un lenguaje compilado, R es interpretado, por lo que no requiere un paso de compilación. Para ejecutar el script de forma no interactiva se utiliza `Rscript`.

### Paso 1: Posicionarse en la carpeta
Abre tu terminal y navega hasta esta carpeta. Asumiendo que estás en la raíz del repositorio, ejecuta:
```bash
cd "Tema_2/r"
```

### Paso 2: Ejecutar el programa
El programa recibe el tamaño de la matriz (`n`) como argumento. Para indicar el tamaño, debes escribir el número justo después del nombre del script, separado por un espacio.

```bash
Rscript matrices.R 300
```

Si se omite el argumento, el programa usa `n = 10` por defecto.

## Salida Esperada

El programa imprime una sola línea con la suma de control (la suma de todos los elementos de la matriz resultante `C`). Para un valor de `n` múltiplo de 10, el resultado es un entero exacto dado por:

```text
suma = 16.425 * n^3
```

Por ejemplo, para `n = 10` la salida esperada es `16425`.
