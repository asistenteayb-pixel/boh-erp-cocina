const fs = require('fs');
const html = fs.readFileSync('index.html', 'utf8');
const tableCode = html.substring(112638, 112638 + 2000);
console.log(tableCode);
