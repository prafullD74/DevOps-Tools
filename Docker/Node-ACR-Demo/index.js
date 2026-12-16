const express = require('express');
const app = express();

const PORT = 8082;
const MESSAGE = process.env.APP_MESSAGE || 'Default Message';
const DB_HOST = process.env.DB_HOST || 'Not Set';

app.get('/', (req, res) => {
  res.send(`<h1>${MESSAGE}</h1><p>Connected Database Host: <b>${DB_HOST}</b></p>`);
});

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
