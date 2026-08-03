const { Client } = require('ssh2');
const conn = new Client();
conn.on('ready', () => {
  conn.exec('echo "\n# Telegram Bot API\nTELEGRAM_BOT_TOKEN=8952504535:AAErWT3UL2Db_b7jtSTsj6LtMZuaW9PxYkQ\nTELEGRAM_CHAT_ID=8836839864\n" >> /home/porjai/thaimassage-production/backend/.env.production && cd /home/porjai/thaimassage-production && docker compose restart backend', (err, stream) => {
    if (err) throw err;
    let data = '';
    stream.on('close', () => { console.log('Done restarting backend:', data); conn.end(); })
          .on('data', d => data += d.toString())
          .stderr.on('data', d => data += d.toString());
  });
}).connect({ host: '192.168.0.13', port: 22, username: 'porjai', password: 'Mokcmi217*' });
