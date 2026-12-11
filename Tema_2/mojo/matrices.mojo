from std.sys import argv


def main() raises:
    var args = argv()
    if len(args) < 2:
        print("Uso: mojo matrices.mojo <n>")
        return

    var n = Int(String(args[1]))

    var a = List[Int64](length=n * n, fill=0)
    var b = List[Int64](length=n * n, fill=0)
    var c = List[Int64](length=n * n, fill=0)

    for i in range(n):
        for j in range(n):
            a[i * n + j] = Int64((i + j) % 10)
            b[i * n + j] = Int64((i * j) % 10)

    for i in range(n):
        for j in range(n):
            var acc: Int64 = 0
            for k in range(n):
                acc += a[i * n + k] * b[k * n + j]
            c[i * n + j] = acc

    var total: Int64 = 0
    for i in range(n):
        for j in range(n):
            total += c[i * n + j]

    print(total)
