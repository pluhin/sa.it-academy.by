const express = require('express');
const os = require('os');

const app = express();
const PORT = process.env.PORT || 3000;

app.get('/', (req, res) => {
  res.send(`
    <h1>Hello from Node.js in Docker!</h1>
    <p><strong>Container ID (Hostname):</strong> ${os.hostname()}</p>
    <p><strong>Architecture:</strong> ${os.arch()}</p>
  `);
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Server is running on http://0.0.0:${PORT}`);
});
