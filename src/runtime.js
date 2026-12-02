import createModule from 'vampire-emscripten';
import compressedWasm from 'vampire-wasm-binary';

export async function createVampire(options) {
  const compressed = Uint8Array.from(atob(compressedWasm), character => character.charCodeAt(0));
  const stream = new Blob([compressed]).stream().pipeThrough(new DecompressionStream('gzip'));
  const wasmBinary = await new Response(stream).arrayBuffer();
  return createModule({ ...options, wasmBinary, mainScriptUrlOrBlob: import.meta.url });
}
