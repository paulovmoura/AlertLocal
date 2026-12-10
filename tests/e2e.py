"""Browser E2E against real local assets and demo adapter; requires Python Playwright and Chromium. No live writes."""
import pathlib, base64, os, re, mimetypes, sys
from urllib.parse import urlparse
from playwright.sync_api import sync_playwright, expect

root=pathlib.Path(__file__).resolve().parent.parent
origin='https://alertalocal.test'
offline='--offline' in sys.argv
shots=root/'tests'/'screenshots';shots.mkdir(exist_ok=True)
try:
 with sync_playwright() as p:
  browser=p.chromium.launch(headless=True,**({'executable_path':os.environ['CHROMIUM_EXECUTABLE']} if os.environ.get('CHROMIUM_EXECUTABLE') else {}))
  context=browser.new_context(viewport={'width':1440,'height':1000},accept_downloads=True)
  page=context.new_page();page.set_default_timeout(7000); errors=[]; page.on('pageerror',lambda e:errors.append(str(e)))
  # Serve real project assets via browser request interception, independent of DNS.
  # src/config.js stays in demo mode; no request reaches production.
  def asset(route):
   path=urlparse(route.request.url).path
   if path=='/':path='/index.html'
   file=(root/path.lstrip('/')).resolve()
   if not file.is_relative_to(root) or not file.is_file():return route.fulfill(status=404,body='Not found')
   if path=='/src/config.js':return route.fulfill(content_type='text/javascript',body="export default {url:'',key:'',demo:true,tiles:'https://tile.openstreetmap.org/{z}/{x}/{y}.png',attribution:'OpenStreetMap'};")
   route.fulfill(content_type=mimetypes.guess_type(file)[0] or 'application/octet-stream',body=file.read_bytes())
  if offline:
   # Test DOM/CSS and user flows without top-level network navigation. Only
   # browser storage/UUID and tile loading are replaced in this harness.
   html=(root/'index.html').read_text().replace('<link rel="stylesheet" href="/src/styles.css">','<style>'+(root/'src/styles.css').read_text()+'</style>')
   html=re.sub(r'<script type="module"[^>]*></script>','',html)
   html=re.sub(r'<link rel="icon"[^>]*>','',html)
   page.set_content(html)
   logo='data:image/svg+xml;base64,'+base64.b64encode((root/'public/logo.svg').read_bytes()).decode()
   pre="""const config={demo:true,tiles:'data:image/png;base64,invalid',attribution:'OpenStreetMap'};const memory=new Map();Object.defineProperty(window,'localStorage',{value:{getItem:k=>memory.get(k)??null,setItem:(k,v)=>memory.set(k,v)}});if(!crypto.randomUUID)Object.defineProperty(crypto,'randomUUID',{value:()=>{const a=crypto.getRandomValues(new Uint8Array(16));a[6]=(a[6]&15)|64;a[8]=(a[8]&63)|128;const h=[...a].map(x=>x.toString(16).padStart(2,'0')).join('');return h.slice(0,8)+'-'+h.slice(8,12)+'-'+h.slice(12,16)+'-'+h.slice(16,20)+'-'+h.slice(20);}});"""
   parts=[]
   for name in ['model','icons','data','map','media','app']:
    code=(root/'src'/f'{name}.js').read_text()
    code=re.sub(r'^import .*?;\s*','',code,flags=re.M).replace('export ','').replace('/public/logo.svg',logo)
    if name=='data':
     code=re.sub(r'^async function blobOp\(.*$',"const testBlobs=new Map();async function blobOp(action,key,value){if(action==='put')testBlobs.set(key,value);else if(action==='delete')testBlobs.delete(key);else return testBlobs.get(key);}",code,flags=re.M)
    parts.append(code)
   page.add_script_tag(content='(async()=>{'+pre+'\n'+'\n'.join(parts)+'\n})().catch(e=>{setTimeout(()=>{throw e},0)});')
  else:
   page.route(origin+'/**',asset)
   page.route('https://tile.openstreetmap.org/**',lambda r:r.abort())
  def goto(path):
   if offline:
    page.evaluate('(path)=>{location.hash=path}',path)
   else:page.goto(origin+'/#'+path)
   page.wait_for_selector('main[data-route="'+path.split('?')[0]+'"]:not(:has(.loading))')
  def go_url(url):
   goto(url.split('#',1)[1])
  def login(who):
   goto('/login');page.locator(f'[data-user="{who}"]').click();page.wait_for_selector('main:not(:has(.loading))');expect(page.locator('.account')).to_be_visible()
  goto('/');expect(page.get_by_role('heading',name=re.compile('O que acontece'))).to_be_visible();page.screenshot(path=str(shots/'home.png'),full_page=False)
  goto('/explorar');expect(page.locator('.map-pin').first).to_be_visible();page.locator('.map-focus').first.click();expect(page.locator('#map-selection')).to_be_visible();expect(page.locator('.occ-card.is-selected')).to_have_count(1);page.locator('#map-selection button').click();expect(page.locator('#map-selection')).to_be_hidden();page.locator('#toggle-results').click();expect(page.locator('.map-result-list')).to_be_hidden();page.locator('#toggle-results').click();page.locator('#list-view').click();expect(page.locator('.cards-grid .occ-card')).to_have_count(5)
  page.locator('select[name=category]').select_option('flood');page.locator('#filters button[type=submit]').click();expect(page.locator('.cards-grid .occ-card')).to_have_count(1)
  goto('/nova');expect(page.get_by_role('heading',name='Entre para continuar')).to_be_visible();page.get_by_role('link',name='Entrar na plataforma').last.click();page.locator('[data-user=demo-citizen]').click();expect(page.locator('#occ-form')).to_be_visible();page.fill('[name=title]','Teste acadêmico de iluminação');page.select_option('[name=category_id]','light');page.fill('textarea[name=description]','Registro fictício para verificar o fluxo da plataforma.');page.fill('[name=address]','Belém, localização ilustrativa');page.fill('#lat','-1.454');page.fill('#lng','-48.481');
  png=base64.b64decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aP6sAAAAASUVORK5CYII=')
  page.locator('input[type=file]').set_input_files({'name':'evidencia.png','mimeType':'image/png','buffer':png});expect(page.locator('.file-card')).to_have_count(1);page.locator('[data-desc]').fill('Fotografia ilustrativa');page.locator('#occ-form button[type=submit]').click();expect(page.get_by_role('heading',name='Teste acadêmico de iluminação')).to_be_visible(timeout=12000);url=page.url;expect(page.locator('.detail-head .status')).to_have_text('Pendente de análise');page.locator('.load-media').click();expect(page.locator('.media-loaded img')).to_be_visible();
  page.locator('#logout').click();page.wait_for_selector('main:not(:has(.loading))');go_url(url);expect(page.locator('.error-box')).to_be_visible();
  login('demo-admin');goto('/admin');expect(page.get_by_role('heading',name='Painel de gestão')).to_be_visible();page.screenshot(path=str(shots/'admin.png'),full_page=False);go_url(url);expect(page.locator('#moderate-form')).to_be_visible();page.select_option('#moderate-form select','published');page.fill('#moderate-form textarea','Registro fictício aprovado para demonstração.');page.locator('#moderate-form button[type=submit]').click();expect(page.locator('.detail-head .status')).to_have_text('Publicada');
  login('demo-neighbor');go_url(url);expect(page.locator('#confirm')).to_be_visible();page.locator('#confirm').click();expect(page.locator('#confirm')).to_be_disabled();expect(page.locator('.confirmation-count strong')).to_have_text('1');page.locator('#follow').click();expect(page.locator('#follow')).to_have_text('Deixar de acompanhar');page.select_option('#entry-kind','update');page.fill('#entry-form textarea','Nova evidência fictícia: a iluminação continua apagada.');page.locator('#entry-form button[type=submit]').click();expect(page.locator('.timeline').get_by_text('Aguardando análise')).to_be_visible();
  login('demo-admin');goto('/admin/contribuicoes');expect(page.get_by_text('Nova evidência fictícia: a iluminação continua apagada.')).to_be_visible();go_url(url);page.locator('.moderate-entry[data-status=approved]').last.click();expect(page.locator('.timeline .mini-tag')).to_have_count(0);page.select_option('#moderate-form select','resolved');page.locator('#moderate-form button[type=submit]').click();expect(page.locator('.detail-head .status')).to_have_text('Resolvida');
  login('demo-citizen');goto('/notificacoes');expect(page.locator('.notification-row').first).to_be_visible();page.locator('#mark-notifications').click();expect(page.locator('.notification-row.unread')).to_have_count(0);
  goto('/admin');expect(page.locator('.error-box')).to_be_visible();
  def assert_responsive(width,path):
   # Wait for font layout and map ResizeObserver updates, then retain the
   # original strict document-width assertion with actionable diagnostics.
   page.evaluate("async () => { await document.fonts.ready; await new Promise(r => requestAnimationFrame(() => requestAnimationFrame(r))); }")
   dims=page.evaluate("""() => ({viewport:innerWidth, document:document.documentElement.scrollWidth,
     offenders:[...document.querySelectorAll('main *')].filter(e=>{
       const r=e.getBoundingClientRect();return r.width>0 && r.right>innerWidth+1 && !e.closest('.map-canvas,.category-chips');
     }).slice(0,15).map(e=>({tag:e.tagName,id:e.id,cls:e.getAttribute('class'),right:Math.round(e.getBoundingClientRect().right),width:Math.round(e.getBoundingClientRect().width)}))})""")
   if dims['document']>dims['viewport']+1:
    slug=path.strip('/').replace('/','-') or 'home'
    page.screenshot(path=str(shots/f'overflow-{width}-{slug}.png'),full_page=True)
    raise AssertionError(f'Horizontal overflow: {width} {path} | {dims}')
  for width in [320,360,390,768,1024,1440]:
   page.set_viewport_size({'width':width,'height':844})
   for path in ['/','/explorar','/nova','/login','/perfil','/minhas']:
    goto(path);assert_responsive(width,path)
    if path=='/nova' and width<=390:
     expect(page.locator('#occ-form')).to_be_visible()
     # Exercise a long filename, the manual coordinates and GPS failure text.
     page.locator('#lat').fill('-1.455800');page.locator('#lng').fill('-48.490200')
     page.locator('input[type=file]').set_input_files({'name':'evidencia-'+('localizacao-'*15)+'.png','mimeType':'image/png','buffer':png})
     expect(page.locator('.file-card')).to_have_count(1)
     page.locator('#gps-state').evaluate("el => el.textContent = 'Localização não autorizada. Selecione no mapa.'")
     assert_responsive(width,path+'-media')
     for selector in ['#gps','#lat','#lng','.file-label','.record-btn','#occ-form button[type=submit]']:
      box=page.locator(selector).bounding_box()
      assert box and box['x']>=0 and box['x']+box['width']<=width+1, f'Control outside viewport: {width} {selector} {box}'
     if width==320:page.screenshot(path=str(shots/'mobile-form-320.png'),full_page=True)
   if width<=800:
    goto('/');expect(page.locator('.mobile-nav')).to_be_visible();page.locator('#menu').click();expect(page.locator('#sidebar')).to_have_class(re.compile('open'));page.locator('#nav-scrim').click(position={'x':width-6,'y':100});expect(page.locator('#sidebar')).not_to_have_class(re.compile('open'))
    goto('/explorar');page.locator('#map-view').click();expect(page.locator('#explore-map')).to_be_visible();assert_responsive(width,'/explorar-mapa')
    if width==390:page.screenshot(path=str(shots/'mobile-map.png'),full_page=False);goto('/');page.screenshot(path=str(shots/'mobile.png'),full_page=False)
  assert not errors, errors
  print(('OFFLINE UI OK: ' if offline else 'E2E OK: ')+'home, map/list/filter, citizen create/media, guest privacy, admin approval, unique confirmation, follow, update moderation, notification, citizen admin denial, responsive mobile.')
  browser.close()
finally:
 pass
