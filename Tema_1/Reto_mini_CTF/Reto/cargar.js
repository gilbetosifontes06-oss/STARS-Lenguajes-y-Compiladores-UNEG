const fs = require('fs');
const readline = require('readline/promises');

const OK = '\x1b[32m', FAIL = '\x1b[31m', RESET = '\x1b[0m';

async function main() {
  const bytes = fs.readFileSync('reto.wasm');
  const { instance } = await WebAssembly.instantiate(bytes);
  const rl = readline.createInterface({ input: process.stdin, output: process.stdout });
  const respuesta = (await rl.question('Ingrese la clave: ')).trim();
  rl.close();

  if (!/^\d+$/.test(respuesta)) {
    console.error(`${FAIL}Error: la clave debe ser un entero.${RESET}`);
    process.exitCode = 1;
    return;
  }

  const ok = instance.exports.verificar(Number(respuesta)) === 1;
  console.log(ok ? `${OK}Acceso Concedido${RESET}` : `${FAIL}Acceso Denegado${RESET}`);
  if (!ok) process.exitCode = 1;
}

main().catch((err) => {
  console.error(`${FAIL}Error: ${err.message}${RESET}`);
  process.exitCode = 1;
});