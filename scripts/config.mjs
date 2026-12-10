export function getConfig(env=process.env){
  const url=(env.SUPABASE_URL||env.VITE_SUPABASE_URL||'').trim().replace(/\/$/,'');
  const key=(env.SUPABASE_PUBLISHABLE_KEY||env.SUPABASE_ANON_KEY||env.VITE_SUPABASE_ANON_KEY||'').trim();
  if(Boolean(url)!==Boolean(key)) throw Error('Configure SUPABASE_URL e SUPABASE_PUBLISHABLE_KEY juntos.');
  if(url && (!/^https:\/\/[a-z0-9.-]+(?::\d+)?$/i.test(url))) throw Error('SUPABASE_URL precisa ser uma URL HTTPS de projeto.');
  if(key && !key.startsWith('sb_publishable_')) {
    let role; try { role=JSON.parse(Buffer.from(key.split('.')[1],'base64url').toString()).role; } catch {}
    if(role!=='anon') throw Error('Use somente chave publishable ou anon. Nunca uma chave secreta/service_role.');
  }
  const tiles=env.MAP_TILE_URL||'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  if(!tiles.startsWith('https://')||!['{z}','{x}','{y}'].every(x=>tiles.includes(x))) throw Error('MAP_TILE_URL invalida.');
  return {url,key,tiles,attribution:env.MAP_ATTRIBUTION||'OpenStreetMap',demo:!url};
}
export const configModule=()=>`export default ${JSON.stringify(getConfig())};\n`;
