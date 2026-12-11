use std::env;
use std::process;

fn main() {
    // 1. Lee valor de n
    let args: Vec<String> = env::args().collect();
    
    if args.len() < 2 {
        eprintln!("Error: Debe colocar el tamaño de la matriz (n).");
        eprintln!("Uso: {} <n>", args[0]);
        process::exit(1);
    }

    let n: usize = args[1].parse().expect("Debe ser un número entero válido");

    // 2. Inicializar matrices 
    let mut a = vec![vec![0u64; n]; n];
    let mut b = vec![vec![0u64; n]; n];
    let mut c = vec![vec![0u64; n]; n];

    for i in 0..n {
        for j in 0..n {
            a[i][j] = ((i + j) % 10) as u64;
            b[i][j] = ((i * j) % 10) as u64;
        }
    }

    // 3. Multiplicación de matrices
    for i in 0..n {
        for j in 0..n {
            let mut acumulado = 0u64;
            for k in 0..n {
                acumulado += a[i][k] * b[k][j];
            }
            c[i][j] = acumulado;
        }
    }

    // 4. Calcular suma de control (todos los elementos de C)
    let mut suma = 0u64;
    for i in 0..n {
        for j in 0..n {
            suma += c[i][j];
        }
    }

    // 5. Imprimir suma de control
    println!("{}", suma);
}