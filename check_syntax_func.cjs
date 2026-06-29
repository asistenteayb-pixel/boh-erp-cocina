const fs = require('fs');
const fileNames = ['script1.js', 'script2.js', 'script3.js', 'script4.js'];
let hasError = false;

for (const f of fileNames) {
  const code = fs.readFileSync(f, 'utf8');
  try {
    new Function(code);
    console.log(`${f}: OK`);
  } catch (e) {
    console.error(`${f}: Error: ${e.message}`);
    hasError = true;
  }
}
process.exit(hasError ? 1 : 0);
