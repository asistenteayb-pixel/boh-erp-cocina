const fs = require('fs');
const html = fs.readFileSync('index.html', 'utf8');

const tableRegex = /<table[^>]*>([\s\S]*?)<\/table>/gi;
let match;
let i = 1;
while ((match = tableRegex.exec(html)) !== null) {
  const content = match[1];
  const tbodies = (content.match(/<tbody/gi) || []).length;
  if (tbodies !== 1) {
    console.log(`Table ${i} at index ${match.index} has ${tbodies} tbodies`);
  }
  i++;
}

const totalTbodies = (html.match(/<tbody/gi) || []).length;
console.log(`Total tbodies in tables vs document: ${(html.match(/<table/gi)||[]).length} / ${totalTbodies}`);
