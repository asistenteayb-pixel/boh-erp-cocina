import * as fs from 'fs';
import * as path from 'path';

const filePath = path.join(process.cwd(), 'index.html');
const content = fs.readFileSync(filePath, 'utf-8');

const matches = content.match(/&[a-zA-Z]+;/g);
if (matches) {
    const unique = [...new Set(matches)];
    console.log("Entities found:", unique);
} else {
    console.log("No entities found.");
}
