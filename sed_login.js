const { Client } = require('ssh2');
const conn = new Client();
conn.on('ready', () => {
  conn.exec('sed -i "/Default credentials:/,+2d" /home/porjai/thaimassage-production/frontend/admin/login.html && sed -i "/<div class=\\"mt-6 text-center text-sm text-gray-500\\">/,+3d" /home/porjai/thaimassage-production/frontend/admin/login.html', (err, stream) => {
    if (err) throw err;
    let data = '';
    stream.on('close', () => { console.log('Done sed:', data); conn.end(); })
          .on('data', d => data += d.toString())
          .stderr.on('data', d => data += d.toString());
  });
}).connect({ host: '192.168.0.13', port: 22, username: 'porjai', password: 'Mokcmi217*' });
