import * as fs from 'fs';
import * as path from 'path';

const filePath = path.join(process.cwd(), 'index.html');
const content = fs.readFileSync(filePath, 'utf-8');

const regex = /<h[1-6][^>]*>(.*?)<\/h[1-6]>/gi;
let match;
while ((match = regex.exec(content)) !== null) {
  const innerText = match[1];
  console.log(innerText);
}
