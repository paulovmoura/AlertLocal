import { getConfig } from './config.mjs';
const config = getConfig();
if (config.demo) {
  console.error('Configure SUPABASE_URL e SUPABASE_PUBLISHABLE_KEY no arquivo .env.');
  process.exitCode = 1;
} else {
  const headers = { apikey: config.key };
  if (!config.key.startsWith('sb_publishable_')) headers.Authorization = `Bearer ${config.key}`;
  // Read-only checks against the actual adapter; never write or sign in.
  const data = new Map();
  globalThis.localStorage = {getItem:k=>data.get(k)??null,setItem:(k,v)=>data.set(k,v)};
  try {
    const {SupabaseAPI}=await import('../src/data.js');
    const client=new SupabaseAPI(config);
    const checks=[['Categorias',()=>client.categories()],['Indicadores publicos',()=>client.stats(true)],['Lista de ocorrencias e autores',()=>client.list({size:1})]];
    let list;
    for(const [label,action] of checks){
      try{const result=await action();if(label==='Categorias'&&(!Array.isArray(result)||!result.length))throw Error('Nenhuma categoria retornada. Verifique a migracao.');if(label==='Lista de ocorrencias e autores')list=result;console.log(`OK: ${label}`);}
      catch(error){console.error(`FALHA: ${label}: ${error.message}${error.code?' ('+error.code+')':''}`);process.exitCode=1;}
    }
    // Detail with a nonexistent ID still validates all query relationships.
    const sample=list?.rows?.[0]?.id||'00000000-0000-0000-0000-000000000000';
    try{await client.detail(sample);console.log('OK: Detalhes, contribuicoes e historico');}catch(error){if(!list?.rows?.length&&error.message==='Ocorrência não encontrada ou indisponível.')console.log('OK: Consultas de detalhes e historico (nenhum registro publico para visualizar)');else{console.error(`FALHA: Detalhes: ${error.message}${error.code?' ('+error.code+')':''}`);process.exitCode=1;}}
    if(!process.exitCode)console.log('Consultas publicas validadas. Login, uploads e moderacao exigem testes autenticados.');
  } catch(error){console.error('Nao foi possivel verificar o Supabase:',error.message);process.exitCode=1;}
}
