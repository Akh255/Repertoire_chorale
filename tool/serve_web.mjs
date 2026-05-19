import { createServer } from 'node:http';
import { readFile } from 'node:fs/promises';
import path from 'node:path';

const root = path.resolve('build/web');
const port = Number.parseInt(process.env.PORT ?? '5173', 10);

const types = {
  '.css': 'text/css',
  '.html': 'text/html',
  '.js': 'text/javascript',
  '.json': 'application/json',
  '.png': 'image/png',
  '.svg': 'image/svg+xml',
  '.wasm': 'application/wasm',
};

createServer(async (request, response) => {
  try {
    const urlPath = decodeURIComponent(request.url?.split('?')[0] ?? '/');
    const target = urlPath === '/' || path.extname(urlPath) === ''
      ? 'index.html'
      : urlPath.replace(/^\/+/, '');
    const filePath = path.join(root, target);
    const body = await readFile(filePath);

    response.writeHead(200, {
      'Content-Type': types[path.extname(filePath)] ?? 'application/octet-stream',
    });
    response.end(body);
  } catch {
    response.writeHead(404);
    response.end('Not found');
  }
}).listen(port, '127.0.0.1', () => {
  console.log(`Serving ${root} at http://localhost:${port}`);
});
