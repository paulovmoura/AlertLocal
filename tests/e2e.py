"""Offline browser smoke test; requires Python Playwright and Chromium."""
import subprocess, time, pathlib, base64, os, re, urllib.request
from playwright.sync_api import sync_playwright, expect

root=pathlib.Path(__file__).resolve().parent.parent
server=subprocess.Popen(['node','scripts/dev.mjs'],cwd=root,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
shots=root/'tests'/'screenshots';shots.mkdir(exist_ok=True)
try:
 for _ in range(30):
  try:
   urllib.request.urlopen('http://127.0.0.1:5173/',timeout=1).close();break
  except Exception: time.sleep(.25)
 with sync_playwright() as p:
  browser=p.chromium.launch(headless=True,**({'executable_path':os.environ['CHROMIUM_EXECUTABLE']} if os.environ.get('CHROMIUM_EXECUTABLE') else {}))
  context=browser.new_context(viewport={'width':1440,'height':1000},accept_downloads=True)
  page=context.new_page(); errors=[]; page.on('pageerror',lambda e:errors.append(str(e)))
  page.route('https://tile.openstreetmap.org/**',lambda r:r.abort())
  def goto(path):
   page.goto('http://127.0.0.1:5173/#'+path);page.wait_for_selector('main:not(:has(.loading))')
  def login(who):
   goto('/login');page.locator(f'[data-user="{who}"]').click();page.wait_for_selector('main:not(:has(.loading))');expect(page.locator('.account')).to_be_visible()
  goto('/');expect(page.get_by_role('heading',name=re.compile('Sua cidade'))).to_be_visible();page.screenshot(path=str(shots/'home.png'),full_page=False)
  goto('/explorar');expect(page.locator('.map-pin').first).to_be_visible();page.locator('#list-view').click();expect(page.locator('.cards-grid .occ-card')).to_have_count(5)
  page.locator('select[name=category]').select_option('flood');page.locator('#filters button[type=submit]').click();expect(page.locator('.cards-grid .occ-card')).to_have_count(1)
  login('demo-citizen');goto('/nova');page.fill('[name=title]','Teste acadêmico de iluminação');page.select_option('[name=category_id]','light');page.fill('[name=description]','Registro fictício para verificar o fluxo da plataforma.');page.fill('[name=address]','Belém, localização ilustrativa');page.fill('#lat','-1.454');page.fill('#lng','-48.481');
  png=base64.b64decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aP6sAAAAASUVORK5CYII=')
  page.locator('input[type=file]').set_input_files({'name':'evidencia.png','mimeType':'image/png','buffer':png});expect(page.locator('.file-card')).to_have_count(1);page.locator('[data-desc]').fill('Fotografia ilustrativa');page.locator('#occ-form button[type=submit]').click();expect(page.get_by_role('heading',name='Teste acadêmico de iluminação')).to_be_visible(timeout=12000);url=page.url;expect(page.locator('.detail-head .status')).to_have_text('Pendente de análise');page.locator('.load-media').click();expect(page.locator('.media-loaded img')).to_be_visible();
  page.locator('#logout').click();page.wait_for_selector('main:not(:has(.loading))');page.goto(url);expect(page.locator('.error-box')).to_be_visible();
  login('demo-admin');goto('/admin');expect(page.get_by_role('heading',name='Painel de gestão')).to_be_visible();page.screenshot(path=str(shots/'admin.png'),full_page=False);page.goto(url);expect(page.locator('#moderate-form')).to_be_visible();page.select_option('#moderate-form select','published');page.fill('#moderate-form textarea','Registro fictício aprovado para demonstração.');page.locator('#moderate-form button[type=submit]').click();expect(page.locator('.detail-head .status')).to_have_text('Publicada');
  login('demo-neighbor');page.goto(url);expect(page.locator('#confirm')).to_be_visible();page.locator('#confirm').click();expect(page.locator('#confirm')).to_be_disabled();expect(page.locator('.confirmation-count strong')).to_have_text('1');page.locator('#follow').click();expect(page.locator('#follow')).to_have_text('Deixar de acompanhar');page.select_option('#entry-kind','update');page.fill('#entry-form textarea','Nova evidência fictícia: a iluminação continua apagada.');page.locator('#entry-form button[type=submit]').click();expect(page.locator('.timeline').get_by_text('Aguardando análise')).to_be_visible();
  login('demo-admin');goto('/admin/contribuicoes');expect(page.get_by_text('Nova evidência fictícia: a iluminação continua apagada.')).to_be_visible();page.goto(url);page.locator('.moderate-entry[data-status=approved]').last.click();expect(page.locator('.timeline .mini-tag')).to_have_count(0);page.select_option('#moderate-form select','resolved');page.locator('#moderate-form button[type=submit]').click();expect(page.locator('.detail-head .status')).to_have_text('Resolvida');
  login('demo-citizen');goto('/notificacoes');expect(page.locator('.notification-row').first).to_be_visible();page.locator('#mark-notifications').click();expect(page.locator('.notification-row.unread')).to_have_count(0);
  goto('/admin');expect(page.locator('.error-box')).to_be_visible();
  page.set_viewport_size({'width':390,'height':844});goto('/');page.screenshot(path=str(shots/'mobile.png'),full_page=False);assert page.evaluate('document.documentElement.scrollWidth <= window.innerWidth'), 'Mobile horizontal overflow'
  assert not errors, errors
  print('E2E OK: home, map/list/filter, citizen create/media, guest privacy, admin approval, unique confirmation, follow, update moderation, notification, citizen admin denial, responsive mobile.')
  browser.close()
finally:
 if server: server.terminate();server.wait(timeout=5)
