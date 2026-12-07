// Troca " | larp " por " | StivenLarp " no titulo da janela do larp.exe 1.2.3.
// O modelo de formatacao (Rust) e copiado para o espaco livre no fim de .rdata, com o
// primeiro trecho maior, e o unico LEA que aponta para ele passa a apontar para a copia.
const fs = require('fs');
const file = process.argv[2];
const b = fs.readFileSync(file);
const pe = b.readUInt32LE(0x3c), ns = b.readUInt16LE(pe + 6), osz = b.readUInt16LE(pe + 20);
const secs = [];
for (let i = 0; i < ns; i++) {
  const o = pe + 24 + osz + i * 40;
  secs.push({ hdr: o, name: b.toString('latin1', o, o + 8).replace(/\0/g, ''), vs: b.readUInt32LE(o + 8),
    va: b.readUInt32LE(o + 12), rs: b.readUInt32LE(o + 16), ro: b.readUInt32LE(o + 20) });
}
const text = secs.find(s => s.name === '.text'), rd = secs.find(s => s.name === '.rdata');
const f2r = (s, off) => off - s.ro + s.va, r2f = (s, rva) => rva - s.va + s.ro;

const leaFile = 0x261f95;                 // rel32 do LEA (48 8d 15 xx xx xx xx)
if (b.readUInt16LE(leaFile - 3) !== 0x8d48 || b[leaFile - 1] !== 0x15) throw 'LEA nao confere';
const tplRva = f2r(text, leaFile) + 4 + b.readInt32LE(leaFile);
let p = r2f(rd, tplRva);
if (b[p] !== 8 || b.toString('latin1', p + 1, p + 9) !== ' | larp ') throw 'modelo nao confere';
const dw = b.indexOf(Buffer.from(' draws/frame', 'latin1'), p); if (dw < 0 || dw - p > 80) throw 'fim do modelo nao achado';
let end = dw + 12; if (b[end] !== 0) throw 'terminador nao confere';  // 00 depois de ' draws/frame'
const tail = b.slice(p + 9, end + 1);     // resto do modelo, com o 00 final
const lit = Buffer.from(' | StivenLarp ', 'latin1');
const tpl = Buffer.concat([Buffer.from([lit.length]), lit, tail]);

const caveRva = rd.va + ((rd.vs + 15) & ~15);
const caveFile = r2f(rd, caveRva);
if (caveRva + tpl.length > rd.va + rd.rs) throw 'sem espaco em .rdata';
for (let i = caveFile; i < caveFile + tpl.length; i++) if (b[i] !== 0) throw 'espaco nao esta livre';
tpl.copy(b, caveFile);
b.writeUInt32LE(caveRva + tpl.length - rd.va, rd.hdr + 8);          // VirtualSize cobre a copia
b.writeInt32LE(caveRva - (f2r(text, leaFile) + 4), leaFile);        // LEA aponta para a copia
fs.writeFileSync(file, b);
console.log('ok: modelo', tplRva.toString(16), '->', caveRva.toString(16), 'bytes', tpl.length);
console.log(JSON.stringify(tpl.toString('latin1')));
