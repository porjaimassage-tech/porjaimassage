const { Client } = require('ssh2');
const conn = new Client();
conn.on('ready', () => {
  conn.exec('cat /home/porjai/thaimassage-production/frontend/index.html | md5sum', (err, stream) => {
    if (err) throw err;
    let data = '';
    stream.on('close', () => { console.log('Remote: ' + data); conn.end(); })
          .on('data', d => data += d.toString());
  });
}).connect({ host: '192.168.0.13', port: 22, username: 'porjai', password: 'Mokcmi217*' });
