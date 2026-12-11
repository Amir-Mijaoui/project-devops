const http = require('http');

const PORT = process.env.PORT || 3000;

const server = http.createServer((req, res) => {
  if (req.url === '/health') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({
      status: 'ok',
      nodeVersion: process.version,
      timestamp: new Date().toISOString()
    }));
    return;
  }

  res.writeHead(200, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify({
    message: 'project-devops service is running',
    nodeVersion: process.version
  }));
});

server.listen(PORT, '0.0.0.0', () => {
  console.log(`Server listening on port ${PORT} (Node ${process.version})`);
});
