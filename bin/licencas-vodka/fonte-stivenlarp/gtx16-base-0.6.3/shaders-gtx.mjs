// Gera bin\shader-replace-gtx: os shaders de substituicao sem nenhuma consulta de raio (GTX serie 16, tier 1.0).
// Uso: node shaders-gtx.mjs <fonte do vodka> <shader-replace original compilado> <saida>
// Ideia original: EkaL (KittyX FPS). Com LARP_RT=miss, todo raio "nao acerta nada" e o shader segue pelo proprio caminho.
import fs from 'fs';import path from 'path';import {execFile} from 'child_process';import {promisify} from 'util';
const run=promisify(execFile),[fonte,pronto,saida]=process.argv.slice(2);
const DXC='C:/Program Files (x86)/Windows Kits/10/bin/10.0.26100.0/x64/dxc.exe';
const src=path.join(fonte,'shaders/replace'),tmp=path.join(fonte,'target/shaders-gtx');
fs.rmSync(tmp,{recursive:true,force:true});fs.cpSync(path.join(fonte,'shaders'),tmp,{recursive:true});
fs.mkdirSync(saida,{recursive:true});if(fs.readdirSync(saida).length)throw Error('a saida precisa estar vazia');
const usa=/\bRayQuery\s*<|\bRaytracingAccelerationStructure\b/,dir=path.join(tmp,'replace'),mudou=new Set();
for(const f of fs.readdirSync(dir)){if(!/\.hlsli?$/.test(f))continue;const t=fs.readFileSync(path.join(dir,f),'utf8');
 if(!usa.test(t))continue;mudou.add(f);
 fs.writeFileSync(path.join(dir,f),'#include "gtx_no_rt.hlsli"\n#line 1\n'+t.replace(/\bRaytracingAccelerationStructure\b/g,'ByteAddressBuffer').replace(/\bRayQuery\s*</g,'GtxNoRtQuery<'))}
// quem inclui um arquivo mudado tambem precisa ser refeito
for(let n=-1;n!==mudou.size;){n=mudou.size;for(const f of fs.readdirSync(dir)){if(!/\.hlsli?$/.test(f)||mudou.has(f))continue;
 const inc=[...fs.readFileSync(path.join(dir,f),'utf8').matchAll(/#include\s+"([^"]+)"/g)].map(m=>path.basename(m[1]));if(inc.some(i=>mudou.has(i)))mudou.add(f)}}
const prof={compute:'cs_6_6',pixel:'ps_6_6',vertex:'vs_6_6',mesh:'ms_6_6'},fila=fs.readdirSync(dir).filter(f=>f.endsWith('.hlsl')),erros=[];let refeitos=0,iguais=0;
await Promise.all([1,2,3,4].map(async()=>{for(let f;f=fila.shift();){const nome=f.slice(0,-5),de=path.join(pronto,nome+'.dxil'),para=path.join(saida,nome+'.dxil');
 if(!fs.existsSync(de)){console.log('fora do pacote original, pulado:',nome);continue}
 if(!mudou.has(f)){fs.copyFileSync(de,para);iguais++;}
 else{try{await run(DXC,['-nologo','-T',prof[nome.split('.')[1]],'-E','main','-HV','2021','-O3','-Qstrip_reflect',path.join(dir,f),'-Fo',para]);
  const {stdout}=await run(DXC,['-dumpbin',para],{maxBuffer:1<<28});
  const ruim=/rayQuery_|allocateRayQuery|Raytracing Tier|RTAccel/i.exec(stdout);if(ruim)erros.push(nome+': ainda usa '+ruim[0]);refeitos++;
  const pos=[...stdout.matchAll(/^; \S+\s+UAV\s+byte\s+r\/w\s+\S+\s+(u25[0-5]),space1/gm)].map(m=>m[1]);if(pos.length)console.log('ainda liga',nome,pos.join())}
  catch(e){erros.push(nome+': '+String(e.stderr||e.message).slice(0,500))}}
 for(const x of ['interface'])if(fs.existsSync(path.join(pronto,nome+'.'+x)))fs.copyFileSync(path.join(pronto,nome+'.'+x),path.join(saida,nome+'.'+x))}}));
console.log({refeitos,iguais,erros:erros.length});if(erros.length){console.log(erros.slice(0,12).join('\n'));process.exit(1)}
