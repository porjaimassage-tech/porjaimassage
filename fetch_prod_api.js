const { Client } = require('ssh2');
const conn = new Client();
conn.on('ready', () => {
  conn.exec('curl -s http://localhost/api/services?lang=th', (err, stream) => {
    if (err) throw err;
    let data = '';
    stream.on('close', () => { console.log(data.substring(0, 500)); conn.end(); })
          .on('data', d => data += d.toString());
  });
}).connect({ host: '192.168.0.13', port: 22, username: 'porjai', password: 'Mokcmi217*' });
