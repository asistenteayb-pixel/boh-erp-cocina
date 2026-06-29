import fetch from 'node-fetch';
async function test() {
  try {
    const res = await fetch('http://localhost:3000/api/proxy.php', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({table: 'usuarios', action: 'select'})
    });
    console.log(await res.text());
  } catch (e) {
    console.log(e);
  }
}
test();
