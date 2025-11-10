const { spawn } = require('child_process');
const path = require('path');

console.log('🚀 Starting Integrated SisterCheck Backend...');
console.log('==================================================');

// Start Python server
console.log('🐍 Starting Python API server...');
const pythonServer = spawn('python', ['../sistercheck-python/start_server.py'], {
  cwd: path.join(__dirname, '../sistercheck-python'),
  stdio: 'pipe'
});

pythonServer.stdout.on('data', (data) => {
  console.log(`🐍 Python: ${data.toString().trim()}`);
});

pythonServer.stderr.on('data', (data) => {
  console.log(`🐍 Python Error: ${data.toString().trim()}`);
});

pythonServer.on('close', (code) => {
  console.log(`🐍 Python server exited with code ${code}`);
});

// Wait a bit for Python server to start, then start Node.js server
setTimeout(() => {
  console.log('🟢 Starting Node.js API server...');
  const nodeServer = spawn('npm', ['start'], {
    cwd: __dirname,
    stdio: 'pipe'
  });

  nodeServer.stdout.on('data', (data) => {
    console.log(`🟢 Node.js: ${data.toString().trim()}`);
  });

  nodeServer.stderr.on('data', (data) => {
    console.log(`🟢 Node.js Error: ${data.toString().trim()}`);
  });

  nodeServer.on('close', (code) => {
    console.log(`🟢 Node.js server exited with code ${code}`);
  });

  // Handle graceful shutdown
  process.on('SIGINT', () => {
    console.log('\n🛑 Shutting down servers...');
    pythonServer.kill('SIGINT');
    nodeServer.kill('SIGINT');
    process.exit(0);
  });

}, 3000); // Wait 3 seconds for Python server to start

console.log('✅ Both servers will be started automatically');
console.log('🌐 Node.js API will be available at: http://localhost:8000');
console.log('🐍 Python API will be available at: http://localhost:5001');
console.log('🔗 Python API will be proxied through Node.js at: http://localhost:8000/python-api'); 