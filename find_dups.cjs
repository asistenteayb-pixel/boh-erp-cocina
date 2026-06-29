const fs = require('fs');
const content = fs.readFileSync('index.html', 'utf8');

const idRegex = /\bid="([^"]+)"/g;
let match;
const ids = new Set();
const dups = new Set();
while ((match = idRegex.exec(content)) !== null) {
  const id = match[1];
  if (ids.has(id)) {
    dups.add(id);
  } else {
    ids.add(id);
  }
}
console.log(Array.from(dups));
