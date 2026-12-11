# matrices.R
# Multiplicación de matrices n x n con tres bucles anidados y suma de control

args <- commandArgs(trailingOnly = TRUE)

n <- if (length(args) >= 1) as.integer(args[1]) else 10L
if (is.na(n) || n <= 0L) {
  stop("El argumento 'n' debe ser un entero positivo.")
}

# Inicializar matrices A, B y C de dimensión n x n
A <- matrix(0, nrow = n, ncol = n)
B <- matrix(0, nrow = n, ncol = n)
C <- matrix(0, nrow = n, ncol = n)

# Generar datos de entrada con índices desde 0:
# A[i][j] = (i + j) mod 10
# B[i][j] = (i * j) mod 10
for (i0 in 0:(n - 1L)) {
  for (j0 in 0:(n - 1L)) {
    A[i0 + 1L, j0 + 1L] <- (i0 + j0) %% 10
    B[i0 + 1L, j0 + 1L] <- (i0 * j0) %% 10
  }
}

# Multiplicación de matrices n x n con tres bucles anidados
for (i0 in 0:(n - 1L)) {
  for (j0 in 0:(n - 1L)) {
    acumulado <- 0
    for (k0 in 0:(n - 1L)) {
      acumulado <- acumulado + A[i0 + 1L, k0 + 1L] * B[k0 + 1L, j0 + 1L]
    }
    C[i0 + 1L, j0 + 1L] <- acumulado
  }
}

# Calcular la suma de todos los elementos de C
suma_control <- sum(C)

# Imprimir una sola línea con la suma de control
cat(sprintf("%.0f\n", suma_control))