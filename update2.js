const { Client } = require('ssh2');
const conn = new Client();
conn.on('ready', () => {
  conn.exec('cd /home/porjai/thaimassage-production/frontend/js && cp api.js api_new.js && cp language.js language_new.js && cp ui.js ui_new.js && cd .. && sed -i "s/api.js?v=6/api_new.js/g" index.html && sed -i "s/language.js?v=6/language_new.js/g" index.html && sed -i "s/ui.js?v=6/ui_new.js/g" index.html', (err, stream) => {
    if (err) throw err;
    let data = '';
    stream.on('close', () => { console.log('Done:', data); conn.end(); })
          .on('data', d => data += d.toString())
          .stderr.on('data', d => data += d.toString());
  });
}).connect({ host: '192.168.0.13', port: 22, username: 'porjai', password: 'Mokcmi217*' });
