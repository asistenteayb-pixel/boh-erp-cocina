import * as fs from 'fs';
import * as path from 'path';

const filePath = path.join(process.cwd(), 'index.html');
const content = fs.readFileSync(filePath, 'utf-8');

const regex = /<script.*?>([\s\S]*?)<\/script>/gi;
let match;
let i = 1;
while ((match = regex.exec(content)) !== null) {
  const code = match[1];
  fs.writeFileSync(`script${i}.js`, code);
  i++;
}
