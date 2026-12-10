export const STATUSES={pending:'Pendente de análise',published:'Publicada',tracking:'Em acompanhamento',resolved:'Resolvida',unconfirmed:'Não confirmada',archived:'Arquivada',needs_changes:'Correção solicitada',rejected:'Rejeitada',hidden:'Oculta'};
export const PUBLIC=['published','tracking','resolved','unconfirmed','archived'];
export const ACTIVE=['published','tracking','unconfirmed'];
export const EDITABLE=['pending','needs_changes'];
export const CATEGORIES=[
 {id:'flood',name:'Alagamento',description:'Ruas alagadas e acúmulo de água',color:'#2377c8',icon:'waves',active:true},
 {id:'infra',name:'Infraestrutura',description:'Buracos, calçadas e pavimentação',color:'#c47b20',icon:'road',active:true},
 {id:'light',name:'Iluminação',description:'Postes e iluminação defeituosa',color:'#9b6c13',icon:'bulb',active:true},
 {id:'environment',name:'Meio ambiente',description:'Lixo irregular e árvores caídas',color:'#218354',icon:'leaf',active:true},
 {id:'traffic',name:'Trânsito',description:'Vias e sinalização',color:'#b84b53',icon:'traffic',active:true},
 {id:'public',name:'Espaços públicos',description:'Praças e equipamentos',color:'#7255af',icon:'park',active:true},
 {id:'other',name:'Outros',description:'Demais ocorrências urbanas',color:'#64748b',icon:'dots',active:true}
];
export const MIME={'image/jpeg':'image','image/png':'image','image/webp':'image','video/mp4':'video','video/webm':'video','audio/mpeg':'audio','audio/mp4':'audio','audio/ogg':'audio','audio/webm':'audio','audio/wav':'audio','audio/x-wav':'audio','audio/aac':'audio'};
export const MAX_FILES=5, LIMITS={image:5*1024*1024,video:25*1024*1024,audio:10*1024*1024};
export const FILE_EXT={'image/jpeg':'jpg','image/png':'png','image/webp':'webp','video/mp4':'mp4','video/webm':'webm','audio/mpeg':'mp3','audio/mp4':'m4a','audio/ogg':'ogg','audio/webm':'webm','audio/wav':'wav','audio/x-wav':'wav','audio/aac':'aac'};
export function validateFile(file){const mime=file.type.split(';')[0],kind=MIME[mime];if(!kind)throw Error('Formato não permitido. Use JPG, PNG, WebP, MP4, WebM, MP3, M4A, OGG, AAC ou WAV.');if(!file.size||file.size>LIMITS[kind])throw Error(`O arquivo ${file.name} excede o limite de ${LIMITS[kind]/1048576} MB ou está vazio.`);return {mime,kind};}
export function validateOccurrence(o){if(o.title.trim().length<5||o.title.trim().length>100)throw Error('O título deve ter de 5 a 100 caracteres.');if(o.description.trim().length<10||o.description.trim().length>2000)throw Error('A descrição deve ter de 10 a 2.000 caracteres.');if(!o.category_id)throw Error('Selecione uma categoria.');if(!o.address.trim()||o.address.trim().length>250)throw Error('Informe um endereço ou referência (até 250 caracteres).');if(o.latitude===null||o.longitude===null||!Number.isFinite(o.latitude)||!Number.isFinite(o.longitude)||Math.abs(o.latitude)>90||Math.abs(o.longitude)>180)throw Error('Marque uma localização válida no mapa.');return {...o,title:o.title.trim(),description:o.description.trim(),address:o.address.trim()};}
export const fmtDate=s=>s?new Date(s).toLocaleString('pt-BR',{dateStyle:'short',timeStyle:'short'}):'—';
export const dateAgo=s=>{const days=Math.max(0,Math.floor((Date.now()-new Date(s))/86400000));return days===0?'Hoje':days===1?'Ontem':`${days} dias atrás`;};
export const uid=()=>crypto.randomUUID();
export const now=()=>new Date().toISOString();
export const esc=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
export const safeColor=c=>/^#[0-9a-f]{6}$/i.test(c||'')?c:'#64748b';

// Only known in-app destinations can be restored after authentication.
export function safeReturnPath(value){return typeof value==='string'&&/^\/(?:nova|minhas|perfil|notificacoes|admin(?:\/(?:registros|contribuicoes|denuncias|categorias))?|(?:ocorrencia|editar)\/[a-zA-Z0-9-]{1,80})$/.test(value)?value:'';}
