import fs from 'fs';

let content = fs.readFileSync('index.html', 'utf8');

const startIndex = content.indexOf('<template id="tpl-admin-users">');
const endIndex = content.indexOf('</template>', startIndex) + '</template>'.length;

if (startIndex !== -1) {
  content = content.slice(0, startIndex) + content.slice(endIndex);
  fs.writeFileSync('index.html', content);
  console.log('Removed tpl-admin-users');
}
