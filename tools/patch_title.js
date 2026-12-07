// Titulo da janela do larp.exe (LarpCity 1.2.4):
//   antes:  "<jogo> | LarpCity v1.2.4 60 fps ..."
//   depois: "<jogo> | StivenLarp (LarpCity v1.2.4) 60 fps ..."
// O modelo de formatacao (Rust) comeca com o trecho " | LarpCity ", seguido do argumento da versao
// (c0) e do trecho " " (01 20). O modelo novo e copiado para o espaco livre no fim de .rdata, e o
// unico LEA que aponta para o modelo antigo passa a apontar para a copia. Uso: node patch_title.js larp.exe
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

// modelo: 0c " | LarpCity " c0 01 20 ... " draws/frame" 00
const head = Buffer.from('\x0c | LarpCity \xc0\x01 ', 'latin1');
const p = b.indexOf(head, rd.ro);
if (p < 0 || p > rd.ro + rd.rs) throw 'modelo " | LarpCity " nao achado (ja corrigido?)';
if (b.indexOf(head, p + 1) >= 0 && b.indexOf(head, p + 1) < rd.ro + rd.rs) throw 'modelo aparece mais de uma vez';
const dw = b.indexOf(Buffer.from(' draws/frame', 'latin1'), p);
if (dw < 0 || dw - p > 80) throw 'fim do modelo nao achado';
const end = dw + 12; if (b[end] !== 0) throw 'terminador nao confere';
const tplRva = f2r(rd, p);

// o LEA rip-relativo (REX.W 8d, modrm mod=00 rm=101) que aponta para o modelo
const leas = [];
for (let i = text.ro; i < text.ro + text.rs - 7; i++) {
  if ((b[i] === 0x48 || b[i] === 0x4c) && b[i + 1] === 0x8d && (b[i + 2] & 0xc7) === 0x05) {
    const rel = i + 3;
    if (f2r(text, rel) + 4 + b.readInt32LE(rel) === tplRva) leas.push(rel);
  }
}
if (leas.length !== 1) throw 'esperava 1 LEA para o modelo, achei ' + leas.length;
const leaFile = leas[0];

const lit1 = Buffer.from(' | StivenLarp (LarpCity ', 'latin1');
const lit2 = Buffer.from(') ', 'latin1');
const tail = b.slice(p + head.length, end + 1);  // resto do modelo (argumento do fps em diante), com o 00
const tpl = Buffer.concat([Buffer.from([lit1.length]), lit1, Buffer.from([0xc0, lit2.length]), lit2, tail]);

const caveRva = rd.va + ((rd.vs + 15) & ~15);
const caveFile = r2f(rd, caveRva);
if (caveRva + tpl.length > rd.va + rd.rs) throw 'sem espaco em .rdata';
for (let i = caveFile; i < caveFile + tpl.length; i++) if (b[i] !== 0) throw 'espaco nao esta livre';
tpl.copy(b, caveFile);
b.writeUInt32LE(caveRva + tpl.length - rd.va, rd.hdr + 8);          // VirtualSize cobre a copia
b.writeInt32LE(caveRva - (f2r(text, leaFile) + 4), leaFile);        // LEA aponta para a copia
fs.writeFileSync(file, b);
console.log('ok: LEA em', leaFile.toString(16), 'modelo', tplRva.toString(16), '->', caveRva.toString(16), 'bytes', tpl.length);
console.log(JSON.stringify(tpl.toString('latin1')));
