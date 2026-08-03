const { Client } = require('ssh2');
const conn = new Client();
conn.on('ready', () => {
  const sql = "UPDATE admin_users SET password_hash = '\\\\\\/XgePV5spokKht4rsRk1d7L46jBnnbMvBxi' WHERE username = 'admin';";
  conn.exec(echo "" > /tmp/update_admin.sql && docker exec -i thaimassage-prod-db psql -U thaimassage_user -d thaimassage < /tmp/update_admin.sql, (err, stream) => {
    if (err) throw err;
    let data = '';
    stream.on('close', () => { console.log(data); conn.end(); })
          .on('data', d => data += d.toString())
          .stderr.on('data', d => data += d.toString());
  });
}).connect({ host: '192.168.0.13', port: 22, username: 'porjai', password: 'Mokcmi217*' });
