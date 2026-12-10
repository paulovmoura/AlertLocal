import {cp,mkdir,rm,writeFile} from 'node:fs/promises';
import {configModule} from './config.mjs';
const config=configModule();
await rm('dist',{recursive:true,force:true}); await mkdir('dist',{recursive:true});
for(const p of ['index.html','src','public']) await cp(p,`dist/${p}`,{recursive:true});
await writeFile('dist/src/config.js',config);
console.log('Build concluido: dist/');
