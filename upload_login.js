const { Client } = require('ssh2');
const fs = require('fs');
const conn = new Client();
conn.on('ready', () => {
  conn.exec('cat > /home/porjai/thaimassage-production/frontend/admin/login.html', (err, stream) => {
    if (err) throw err;
    const localFileContent = fs.readFileSync('frontend/admin/login.html', 'utf8');
    stream.write(localFileContent);
    stream.end();
    stream.on('close', () => { console.log('Done uploading login.html'); conn.end(); });
  });
}).connect({ host: '192.168.0.13', port: 22, username: 'porjai', password: 'Mokcmi217*' });
