import * as fs from 'fs';
import * as path from 'path';

const filePath = path.join(process.cwd(), 'index.html');
const content = fs.readFileSync(filePath, 'utf-8');

const tableStarts = (content.match(/<table/g) || []).length;
const tableEnds = (content.match(/<\/table/g) || []).length;
console.log(`<table>: ${tableStarts}, </table>: ${tableEnds}`);

const theadStarts = (content.match(/<thead/g) || []).length;
const theadEnds = (content.match(/<\/thead/g) || []).length;
console.log(`<thead>: ${theadStarts}, </thead>: ${theadEnds}`);

const tbodyStarts = (content.match(/<tbody/g) || []).length;
const tbodyEnds = (content.match(/<\/tbody/g) || []).length;
console.log(`<tbody>: ${tbodyStarts}, </tbody>: ${tbodyEnds}`);

const trStarts = (content.match(/<tr/g) || []).length;
const trEnds = (content.match(/<\/tr/g) || []).length;
console.log(`<tr>: ${trStarts}, </tr>: ${trEnds}`);
