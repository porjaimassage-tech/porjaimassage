const { Client } = require('ssh2');
const conn = new Client();
conn.on('ready', () => {
  conn.exec('if [ -f /home/porjai/thaimassage-production/frontend/admin/index.html ]; then sed -i "/Default credentials:/,+2d" /home/porjai/thaimassage-production/frontend/admin/index.html && sed -i "/<div class=\\"mt-6 text-center text-sm text-gray-500\\">/,+3d" /home/porjai/thaimassage-production/frontend/admin/index.html; fi', (err, stream) => {
    if (err) throw err;
    let data = '';
    stream.on('close', () => { console.log('Done sed index:', data); conn.end(); })
          .on('data', d => data += d.toString())
          .stderr.on('data', d => data += d.toString());
  });
}).connect({ host: '192.168.0.13', port: 22, username: 'porjai', password: 'Mokcmi217*' });
