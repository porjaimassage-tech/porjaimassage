const { Client } = require('ssh2');
const conn = new Client();
conn.on('ready', () => {
  conn.exec('sed -i "s/TELEGRAM_CHAT_ID=8836839864/TELEGRAM_CHAT_ID=-1003831879655/g" /home/porjai/thaimassage-production/backend/.env.production && cd /home/porjai/thaimassage-production && docker compose up -d backend', (err, stream) => {
    if (err) throw err;
    let data = '';
    stream.on('close', () => { console.log('Done:', data); conn.end(); })
          .on('data', d => data += d.toString())
          .stderr.on('data', d => data += d.toString());
  });
}).connect({ host: '192.168.0.13', port: 22, username: 'porjai', password: 'Mokcmi217*' });
