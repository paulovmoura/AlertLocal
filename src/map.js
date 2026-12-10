import config from './config.js';
import {esc,safeColor} from './model.js';
import {icon} from './icons.js';
const mercatorLimit=85.05112878, clamp=(n,a,b)=>Math.min(b,Math.max(a,n));
export function project(lat,lng,z){const s=256*2**z,r=clamp(lat,-mercatorLimit,mercatorLimit)*Math.PI/180;return {x:(lng+180)/360*s,y:(1-Math.log(Math.tan(r)+1/Math.cos(r))/Math.PI)/2*s};}
export function unproject(x,y,z){const s=256*2**z;return {lat:clamp(Math.atan(Math.sinh(Math.PI*(1-2*y/s)))*180/Math.PI,-mercatorLimit,mercatorLimit),lng:((x/s*360)%360+360)%360-180};}
export function mountMap(el,{rows=[],center=[-1.4558,-48.4902],zoom=13,selected=null,onPick,onSelect,compact=false}={}){
 let lat=center[0],lng=center[1],z=zoom,point=selected,drag=null,disposed=false,failed=false;const images=new Map();
 el.classList.add('map-shell');el.innerHTML=`<div class="map-canvas" tabindex="0" role="region" aria-label="Mapa interativo. Use as setas para navegar, mais e menos para zoom."><div class="map-tiles"></div><div class="map-pins"></div></div><div class="map-zoom"><button type="button" aria-label="Aumentar zoom">+</button><button type="button" aria-label="Diminuir zoom">−</button></div><div class="map-credit">© <a href="https://www.openstreetmap.org/copyright" target="_blank" rel="noopener">${esc(config.attribution)} contributors</a> · <a href="https://www.openstreetmap.org/fixthemap" target="_blank" rel="noopener">Corrigir mapa</a></div><div class="map-fallback" hidden>Mapa-base indisponível. Coordenadas e marcadores continuam acessíveis.</div>`;
 const canvas=el.querySelector('.map-canvas'),tiles=el.querySelector('.map-tiles'),pins=el.querySelector('.map-pins'),fallback=el.querySelector('.map-fallback');
 function render(){if(disposed||!el.isConnected)return;const w=canvas.clientWidth,h=canvas.clientHeight;if(!w||!h)return;const c=project(lat,lng,z),left=c.x-w/2,top=c.y-h/2,n=2**z;const need=new Set();
 for(let tx=Math.floor(left/256);tx<=Math.floor((left+w)/256);tx++)for(let ty=Math.floor(top/256);ty<=Math.floor((top+h)/256);ty++){if(ty<0||ty>=n)continue;const x=((tx%n)+n)%n,key=`${z}/${tx}/${ty}`;need.add(key);let img=images.get(key);if(!img){img=document.createElement('img');img.alt='';img.draggable=false;img.decoding='async';img.width=img.height=256;img.onerror=()=>{if(!failed){failed=true;fallback.hidden=false;}img.style.visibility='hidden';};img.onload=()=>{failed=false;fallback.hidden=true;};img.src=config.tiles.replace('{z}',z).replace('{x}',x).replace('{y}',ty);images.set(key,img);tiles.append(img);}img.style.transform=`translate(${Math.round(tx*256-left)}px,${Math.round(ty*256-top)}px)`;}
 for(const [k,img] of images)if(!need.has(k)){img.remove();images.delete(k);}pins.replaceChildren();
 const pin=(a,b,markup,color,label,cb)=>{const p=project(a,b,z),world=256*n;let x=p.x-c.x;x-=Math.round(x/world)*world;const y=p.y-top;if(x+w/2<-30||x+w/2>w+30||y<-30||y>h+30)return;const node=document.createElement(cb?'button':'div');if(cb)node.type='button';node.className='map-pin';node.style.left=`${x+w/2}px`;node.style.top=`${y}px`;node.style.setProperty('--pin',safeColor(color));node.innerHTML=markup;node.title=label;node.setAttribute('aria-label',label);if(cb)node.onclick=e=>{e.stopPropagation();cb();};pins.append(node);};
 for(const r of rows)pin(r.latitude,r.longitude,icon(r.categories?.icon||'pin',17),r.categories?.color,r.title,onSelect?()=>onSelect(r):null);
 if(point)pin(point.lat,point.lng,icon('pin',19),'#087b69','Local selecionado',null);
 }
 function pan(dx,dy){const c=project(lat,lng,z),p=unproject(c.x-dx,c.y-dy,z);lat=p.lat;lng=p.lng;render();}
 function setZoom(next){z=clamp(next,2,19);render();}
 const [plus,minus]=el.querySelectorAll('.map-zoom button');plus.onclick=()=>setZoom(z+1);minus.onclick=()=>setZoom(z-1);
 canvas.addEventListener('pointerdown',e=>{if(e.target.closest('.map-pin'))return;drag={x:e.clientX,y:e.clientY,startX:e.clientX,startY:e.clientY};canvas.setPointerCapture(e.pointerId);canvas.classList.add('dragging');});
 canvas.addEventListener('pointermove',e=>{if(!drag)return;const dx=e.clientX-drag.x,dy=e.clientY-drag.y;drag.x=e.clientX;drag.y=e.clientY;if(Math.hypot(e.clientX-drag.startX,e.clientY-drag.startY)>4)drag.moved=true;if(drag.moved)pan(dx,dy);});
 canvas.addEventListener('pointerup',e=>{if(!drag)return;const old=drag;drag=null;canvas.classList.remove('dragging');if(!old.moved&&onPick){const r=canvas.getBoundingClientRect(),c=project(lat,lng,z),p=unproject(c.x+e.clientX-r.left-r.width/2,c.y+e.clientY-r.top-r.height/2,z);point=p;onPick(p);render();}});
 canvas.addEventListener('pointercancel',()=>{drag=null;canvas.classList.remove('dragging');});canvas.addEventListener('wheel',e=>{if(e.ctrlKey){e.preventDefault();setZoom(z+(e.deltaY<0?1:-1));}},{passive:false});
 canvas.addEventListener('keydown',e=>{const actions={ArrowUp:()=>pan(0,80),ArrowDown:()=>pan(0,-80),ArrowLeft:()=>pan(80,0),ArrowRight:()=>pan(-80,0),'+':()=>setZoom(z+1),'-':()=>setZoom(z-1),Enter:()=>{if(onPick){point={lat,lng};onPick(point);render();}}};if(actions[e.key]){e.preventDefault();actions[e.key]();}});
 const ro=new ResizeObserver(render);ro.observe(canvas);render();
 return {setPoint(p){point=p;lat=p.lat;lng=p.lng;render();},destroy(){disposed=true;ro.disconnect();for(const img of images.values())img.remove();}};
}
