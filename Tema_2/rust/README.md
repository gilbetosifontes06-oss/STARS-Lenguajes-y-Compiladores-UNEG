# Multiplicación de Matrices en Rust

Este directorio contiene la implementación en **Rust** del algoritmo de multiplicación de matrices, desarrollado para el benchmark.

El objetivo de este código es evaluar el rendimiento y consumo de memoria de Rust en tareas de procesamiento intensivo, utilizando únicamente bucles explícitos y sin librerías externas de álgebra lineal.

## Requisitos Previos
Para compilar y ejecutar este código, es necesario tener instalado el entorno de Rust. 
Si no lo tienes, puedes instalarlo desde la página oficial: [https://rustup.rs/](https://rustup.rs/)

Para verificar que tienes Rust instalado correctamente, abre una terminal y ejecuta:
 ```bash
rustc --version
cargo --version
```

## Compilación y Ejecución

Debido a que el benchmark requiere medir el rendimiento real, es obligatorio compilar en modo optimizado (`--release`). Si se compila en modo `debug` (por defecto), el tiempo será significativamente mayor y arruinará la comparativa.

### Paso 1: Posicionarse en la carpeta
Abre tu terminal y navega hasta esta carpeta. Asumiendo que estás en la raíz del repositorio, ejecuta:
```bash
cd "TEMA 2/rust"
```

### Paso 2: Compilar en modo optimizado
Ejecuta el siguiente comando para generar el binario optimizado:

```bash
cargo build --release
```

### Paso 3: Ejecutar el programa
El programa recibe el tamaño de la matriz (`n`) como argumento. Para indicar el tamaño, debes escribir el número justo después del nombre del ejecutable, separado por un espacio.

```bash
cargo run --release ´300´