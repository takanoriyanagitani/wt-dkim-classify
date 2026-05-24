//@ts-expect-error
import { readFile } from "node:fs/promises";

(async () => {
  /** @type {string} */
  const wasm = "./dkim2asn1der.wasm";

  const pbytes = readFile(wasm);
  const pwasm = pbytes.then(WebAssembly.instantiate);

  const { instance } = await pwasm;
  const { exports } = instance;
  const { dkimptr2class, dkimptrs2classes, memory } = exports;

  const hdr = `
    (ignore comments)
    (just for demo; not correct email header)
    Authentication-Results: example.com;
    dkim=pass (comments 1)
    dkim=fail (comments 2)
    dkim=none (comments 3)
  `;

  const buf = Buffer.from(hdr);
  const needle = Buffer.from("dkim=");

  const haystack = buf;

  const off0 = haystack.indexOf(needle);
  const off1 = haystack.indexOf(needle, off0 + 1);
  const off2 = haystack.indexOf(needle, off1 + 1);

  const ptr0 = off0 + 5;
  const ptr1 = off1 + 5;
  const ptr2 = off2 + 5;

  const blen = buf.length;
  const view = new Uint8Array(memory.buffer, 0, blen);

  view.set(buf);

  const rslt0 = dkimptr2class(ptr0);
  const rslt1 = dkimptr2class(ptr1);
  const rslt2 = dkimptr2class(ptr2);

  console.info({rslt0, rslt1, rslt2});

  const ptrs = Buffer.allocUnsafe(8);

  ptrs.writeUInt16LE(ptr0, 0);
  ptrs.writeUInt16LE(ptr1, 2);
  ptrs.writeUInt16LE(ptr2, 4);
  ptrs.writeUInt16LE(32768, 6);

  const results = dkimptrs2classes(ptrs.readBigUInt64LE());
  const obuf = Buffer.allocUnsafe(4);
  obuf.writeUInt32LE(results);
  console.info(obuf);

})();
