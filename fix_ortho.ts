import * as fs from 'fs';
import * as path from 'path';

const filePath = path.join(process.cwd(), 'index.html');
let content = fs.readFileSync(filePath, 'utf-8');

content = content.replace(/Órden/g, 'Orden');
content = content.replace(/Órdenes/g, 'Órdenes'); // this is correct, but let's keep it.
content = content.replace(/e Rendimientos/g, 'y Rendimientos');

fs.writeFileSync(filePath, content);
console.log("Replaced orthographic errors.");
