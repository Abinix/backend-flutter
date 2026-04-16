// Jalankan: node create_demo.js
// Pastikan backend sudah jalan dulu di port 3000

const http = require('http');

function post(path, body) {
  return new Promise((resolve, reject) => {
    const data = JSON.stringify(body);
    const options = {
      hostname: 'localhost', port: 3000,
      path, method: 'POST',
      headers: { 'Content-Type': 'application/json', 'Content-Length': data.length }
    };
    const req = http.request(options, res => {
      let body = '';
      res.on('data', chunk => body += chunk);
      res.on('end', () => resolve({ status: res.statusCode, data: JSON.parse(body) }));
    });
    req.on('error', reject);
    req.write(data);
    req.end();
  });
}

async function main() {
  console.log('Membuat akun demo...');

  // Register
  const reg = await post('/api/auth/register', {
    name: 'Demo User',
    email: 'demo@taskflow.com',
    password: 'demo123'
  });

  if (reg.status === 201 || reg.status === 409) {
    console.log('✓ Akun demo siap');
    console.log('  Email   : demo@taskflow.com');
    console.log('  Password: demo123');

    // Login untuk dapat token
    const login = await post('/api/auth/login', {
      email: 'demo@taskflow.com', password: 'demo123'
    });

    if (login.status === 200) {
      const token = login.data.data.accessToken;

      // Buat beberapa task demo
      const tasks = [
        { title: 'Kerjakan Laporan UTS', description: 'Buat laporan PDF lengkap beserta screenshot', priority: 'high', status: 'in-progress', dueDate: '2026-03-13' },
        { title: 'Rekam Video Demonstrasi', description: 'Demo aplikasi ~5 menit dengan penjelasan lisan', priority: 'high', status: 'todo', dueDate: '2026-03-13' },
        { title: 'Upload ke GitHub', description: 'Push kode ke repository dan submit link', priority: 'medium', status: 'todo' },
        { title: 'Belajar Flutter', description: 'Pelajari dasar-dasar Flutter dan Dart', priority: 'low', status: 'done' },
        { title: 'Integrasi REST API', description: 'Konek Flutter ke backend Node.js', priority: 'medium', status: 'done' },
      ];

      for (const task of tasks) {
        await new Promise((res, rej) => {
          const data = JSON.stringify(task);
          const req = http.request({
            hostname: 'localhost', port: 3000, path: '/api/tasks', method: 'POST',
            headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${token}`, 'Content-Length': data.length }
          }, r => { r.resume(); r.on('end', res); });
          req.on('error', rej);
          req.write(data); req.end();
        });
      }
      console.log(`✓ ${tasks.length} tugas demo berhasil dibuat`);
      console.log('\nSiap! Jalankan Flutter dan login dengan akun demo.');
    }
  } else {
    console.error('Gagal membuat akun:', reg.data);
  }
}

main().catch(console.error);
