const { Client } = require('ssh2');
const conn = new Client();
conn.on('ready', () => {
  conn.exec('docker exec thaimassage-prod-db psql -U thaimassage_user -d thaimassage -c "SELECT language_code, translation_value FROM translations WHERE translation_key = \'form_duration\'"', (err, stream) => {
    if (err) throw err;
    let data = '';
    stream.on('close', () => { console.log(data); conn.end(); })
          .on('data', d => data += d.toString());
  });
}).connect({ host: '192.168.0.13', port: 22, username: 'porjai', password: 'Mokcmi217*' });
