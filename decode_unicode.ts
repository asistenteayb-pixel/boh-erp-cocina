import * as fs from 'fs';
import * as path from 'path';

const filePath = path.join(process.cwd(), 'index.html');
let content = fs.readFileSync(filePath, 'utf-8');

// Also check for \uXXXX encoded characters
content = content.replace(/\\u([0-9a-fA-F]{4})/g, (match, grp) => {
  return String.fromCharCode(parseInt(grp, 16));
});

// Write the modified content back
fs.writeFileSync(filePath, content, 'utf-8');
console.log('Unicode escapes decoded in index.html!');
