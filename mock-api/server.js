const http = require('http');

const routes = {
  '/api-a': [
    {
      id: 'USR-001',
      name: {
        value: '張小明sss',
        cellStyle: { fontWeight: 'bold', fontSize: 12, background: 'red' },
      },
      status: { value: 'active' },
      time: { value: '' },
      handler: { value: undefined },
      tx: undefined,
      handler2: { value: null },
      tx2: null
    },
    {
      id: 'USR-002',
      name: { value: '李華s' },
      status: { value: 'pending' },
    },
  ],
  '/api-b': [
    {
      rowId: 'USR-001',
      name: {
        value: 'active',
        cellStyle: { color: 'gdddreen', fontSize: 66 },
      },
      progress: { value: 99 },
      vvvv: { value: 99 },
      status: undefined,
      handler: { value: undefined },
      tx: undefined,
      handler2: { value: null },
      tx2: { value: 'tx2' }

    },
    {
      rowId: 'USR-002',
      name: { value: null },
    },
  ],
};

const server = http.createServer((req, res) => {
  const url = req.url.split('?')[0];
  const data = routes[url];

  if (url === '/api-a') {
    res.writeHead(500, { 'Content-Type': 'application/json' });
    res.end();
    return;
  }

  if (!data) {
    res.writeHead(404, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ error: 'Not Found' }));
    return;
  }

  res.writeHead(200, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify(data));
});

server.listen(80, () => {
  console.log('Mock API server running on port 80');
});
