async function test() {
  const res = await fetch('http://localhost:3000/api/proxy.php', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({table: 'detalle_solicitud', action: 'select', select: '*, solicitudes(*), insumos(*)', conditions: [], orders: [{col: 'solicitudes.hora_solicitud', opts: {ascending: false}}]})
  });
  console.log(await res.text());
}
test();
