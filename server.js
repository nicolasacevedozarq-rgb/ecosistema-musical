import { createApp } from './backend/dist/index.js';

const port = Number(process.env.PORT ?? 8080);
const host = process.env.K_SERVICE ? '0.0.0.0' : '127.0.0.1';
const app = createApp();

app.listen(port, host, () => {
  console.log(`Ecosistema Musical running on http://localhost:${port}`);
});
