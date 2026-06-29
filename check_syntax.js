const acorn = require('acorn');
const fs = require('fs');

const fileNames = ['script1.js', 'script2.js', 'script3.js', 'script4.js'];
let hasError = false;

for (const f of fileNames) {
  const code = fs.readFileSync(f, 'utf8');
  try {
    acorn.parse(code, { ecmaVersion: 2022 });
    console.log(`${f}: OK`);
  } catch (e) {
    console.error(`${f}: Error at line ${e.loc.line}, col ${e.loc.column}: ${e.message}`);
    hasError = true;
  }
}
process.exit(hasError ? 1 : 0);
