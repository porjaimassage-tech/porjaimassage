const { Client } = require('ssh2');
const conn = new Client();
conn.on('ready', () => {
  conn.exec('docker exec thaimassage-prod-db psql -U thaimassage_user -d thaimassage -c "SELECT id, username, password_hash FROM admin_users"', (err, stream) => {
    if (err) throw err;
    let data = '';
    stream.on('close', () => { console.log(data); conn.end(); })
          .on('data', d => data += d.toString())
          .stderr.on('data', d => data += d.toString());
  });
}).connect({ host: '192.168.0.13', port: 22, username: 'porjai', password: 'Mokcmi217*' });
