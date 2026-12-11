import sys

def multiplicar_matrices(n: int) -> int:
    # Inicialización de matrices A y B (índices desde 0)
    A = [[(i + j) % 10 for j in range(n)] for i in range(n)]
    B = [[(i * j) % 10 for j in range(n)] for i in range(n)]
    C = [[0 for _ in range(n)] for _ in range(n)]

    # Multiplicación clásica con tres bucles anidados explícitos
    for i in range(n):
        for j in range(n):
            acumulado = 0
            for k in range(n):
                acumulado += A[i][k] * B[k][j]
            C[i][j] = acumulado

    # Suma de control de todos los elementos de C
    resultado = 0
    for i in range(n):
        for j in range(n):
            resultado += C[i][j]

    return resultado

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Uso: python3 matrices.py <n>", file=sys.stderr)
        sys.exit(1)

    n = int(sys.argv[1])
    print(multiplicar_matrices(n))
