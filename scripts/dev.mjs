import http from 'node:http';
import { readFile } from 'node:fs/promises';
import { resolve, relative, isAbsolute, extname, sep } from 'node:path';
import { fileURLToPath } from 'node:url';
import { configModule } from './config.mjs';

const root = fileURLToPath(new URL('../', import.meta.url));
const config = configModule();
const port = Number(process.env.PORT || 5173);
const host = '127.0.0.1';
const types = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.svg': 'image/svg+xml',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.webp': 'image/webp'
};

const server = http.createServer(async (req, res) => {
  try {
    const p = decodeURIComponent(new URL(req.url, 'http://localhost').pathname);
    if (p === '/src/config.js') {
      res.writeHead(200, { 'Content-Type': types['.js'], 'Cache-Control': 'no-store' });
      return res.end(config);
    }
    if (p !== '/' && p !== '/index.html' && !/^\/(src|public)\//.test(p)) {
      res.writeHead(404);
      return res.end('Nao encontrado');
    }
    const file = resolve(root, '.' + (p === '/' ? '/index.html' : p));
    const rel = relative(root, file);
    if (!rel || rel === '..' || rel.startsWith('..' + sep) || isAbsolute(rel)) {
      res.writeHead(403);
      return res.end('Acesso negado');
    }
    const body = await readFile(file);
    res.writeHead(200, { 'Content-Type': types[extname(file)] || 'application/octet-stream', 'Cache-Control': 'no-store' });
    res.end(body);
  } catch (error) {
    if (error.code !== 'ENOENT') console.error('Erro HTTP:', error.message);
    res.writeHead(404);
    res.end('Nao encontrado');
  }
});

server.on('error', error => {
  console.error(error.code === 'EADDRINUSE'
    ? `Porta ${port} ocupada. Use outra porta, por exemplo PORT=5174 npm run dev.`
    : `Erro no servidor: ${error.message}`);
  process.exitCode = 1;
});
server.listen(port, host, () => {
  console.log(`AlertaLocal: http://${host}:${port}`);
  console.log('Abra o endereco no navegador. Mantenha este terminal aberto. Ctrl+C para encerrar.');
});
