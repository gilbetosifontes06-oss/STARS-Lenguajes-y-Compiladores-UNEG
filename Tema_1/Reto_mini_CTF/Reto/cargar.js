const fs = require('fs');
const readline = require('readline');

const bytes = fs.readFileSync('reto.wasm');

WebAssembly.instantiate(bytes).then(({instance}) => {
    const rl = readline.createInterface({input: process.stdin, output: process.stdout});
    rl.question('Ingrese la clave: ', (respuesta) => {
        const clave = parseInt(respuesta,10);
        const ok = instance.exports.verificar(clave) === 1;
        console.log(ok ? 'Acceso Concedido' : 'Acceso Denegado');
        rl.close();
    });
});