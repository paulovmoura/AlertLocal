import { getConfig } from './config.mjs';
const config = getConfig();
if (config.demo) {
  console.error('Configure SUPABASE_URL e SUPABASE_PUBLISHABLE_KEY no arquivo .env.');
  process.exitCode = 1;
} else {
  const headers = { apikey: config.key };
  if (!config.key.startsWith('sb_publishable_')) headers.Authorization = `Bearer ${config.key}`;
  try {
    const response = await fetch(`${config.url}/rest/v1/categories?select=id,name&order=name.asc`, {
      headers, signal: AbortSignal.timeout(10000)
    });
    const result = await response.json();
    if (!response.ok) {
      console.error(`Supabase retornou HTTP ${response.status}: ${result.message || result.error || 'Erro na API.'}`);
      if (response.status === 401 || response.status === 403) console.error('Confira a chave publica e as permissoes da API/RLS.');
      if (response.status === 404 || result.code === 'PGRST205' || result.code === '42P01') console.error('Confira se supabase/001_schema.sql foi executado no SQL Editor.');
      process.exitCode = 1;
    } else if (!Array.isArray(result) || !result.length) {
      console.error('A API respondeu, mas nao retornou categorias. Confira a migracao e as politicas RLS.');
      process.exitCode = 1;
    } else {
      console.log(`Conexao de leitura OK: ${result.length} categorias acessiveis.`);
      for (const item of result) console.log(`- ${item.name}`);
      console.log('Este teste nao valida login, uploads nem moderacao.');
    }
  } catch (error) {
    console.error('Nao foi possivel conectar ao Supabase:', error.message);
    if (error.cause?.code) console.error('Detalhe:', error.cause.code);
    process.exitCode = 1;
  }
}
