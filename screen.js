const $=s=>document.querySelector(s), form=$('#intake'), state=$('#state');
let engine,mode,lookup;
const texts={accepted:'Принят',working:'В работе',done:'Завершён',cancelled:'Отменён'};
async function file(path){const r=await fetch(path);if(!r.ok)throw Error(path);return r.text()}
const statements=new Map();
async function call(name,data={}){
 if(mode==='server'){const r=await fetch('/rpc/'+name,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(data)});const result=await r.json();if(!r.ok)throw Error(result.error);return result.value}
 if(!statements.has(name))statements.set(name,await file('actions/'+name+'.sql'));
 const sql=statements.get(name);return (await engine.query(sql,sql.includes('$1')?[JSON.stringify(data)]:[])).rows[0].result;
}
function options(sel,rows){for(const [id,title] of rows)sel.add(new Option(title,id))}
function node(t,s){const e=document.createElement(t);e.textContent=s;return e}
let selected;
const detail = $('#detail');
function button(title, fn) {
 const b=node('button',title);
 b.onclick=async()=>{b.disabled=true;try{await fn()}catch(e){state.textContent=e.message}finally{b.disabled=false}};
 return b;
}
function item(tag,text,cls){const el=node(tag,text);el.className=cls;return el}
function facts(row){
 const dl=node('dl','');
 for(const [key,value] of [['Владелец',row.client],['Инженер',row.master],['Комплектность',row.kit],['Заявленный дефект',row.symptom],['Смета',row.total+' ₽'],['Заключение',row.finding]]){
  const pair=node('div','');pair.append(node('dt',key),node('dd',value||'—'));dl.append(pair);
 }
 return dl;
}
function show(row){
 detail.replaceChildren();if(!row){detail.append(node('h2','Квитанции не найдены'));return}
 const top=item('div','','ticket-top'), title=node('div','');
 title.append(item('p','Квитанция № '+row.id,'ref'),node('h2',row.model));top.append(title,item('span',texts[row.status],'status'));
 detail.append(top,facts(row));
 const sheet=item('div','','sheet');sheet.append(node('h3',row.protocol?'Методика · '+row.protocol:'Архивная квитанция'));detail.append(sheet);
 async function change(action,data,message){
  const result=await call(action,{id:row.id,...data});if(result==null)throw Error('Обновите квитанцию и повторите операцию.');
  await refresh();state.textContent=message;
 }
 for(const test of row.sheet||[]){
  const point=item('div','','point');
  point.append(node('strong',test.measure),item('span',test.fixture+' · допуск от '+Number(test.low)+' до '+Number(test.high)+' '+test.unit,'sub'),
   item('span',test.reading==null?'Измерение ожидается':test.reading+' '+test.unit+' · '+(test.passed?'В допуске':'Вне допуска'),test.reading==null?'sub':test.passed?'pass':'fail'));
  if(row.status==='working'){
   const entry=item('form','','entry'),value=node('input','');value.type='number';value.step='0.001';value.required=true;value.placeholder='Значение, '+test.unit;value.setAttribute('aria-label',test.measure+' в '+test.unit);
   const save=node('button','Записать');entry.append(value,save);
   entry.onsubmit=async e=>{e.preventDefault();save.disabled=true;try{await change('measure',{criterion:test.criterion_id,value:value.value},'Измерение сохранено.')}catch(err){state.textContent=err.message}finally{save.disabled=false}};
   point.append(entry)
  }
  sheet.append(point)
 }
 if(row.history?.length){const log=node('details','');log.append(node('summary','Последние измерения'));for(const h of row.history)log.append(node('p',h.measure+' · '+h.reading+' '+h.unit));sheet.append(log)}
 const actions=item('div','','actions');
 if(row.status==='accepted')actions.append(button('Начать испытания',()=>change('start',{},'Квитанция передана на стенд.')));
 if(row.status==='working'){
  const f=node('input','');f.value=row.finding||'';f.placeholder='Заключение инженера';f.setAttribute('aria-label','Заключение инженера');actions.append(f);
  const release=button('Подтвердить выдачу',()=>{if(!f.value.trim())throw Error('Укажите заключение инженера.');return change('advance',{finding:f.value,qc:true},'Выдача зарегистрирована.')});
  release.disabled=!row.sheet?.length||row.sheet.some(t=>t.passed!==true);
  actions.append(button('Сохранить заключение',()=>{if(!f.value.trim())throw Error('Укажите заключение инженера.');return change('advance',{finding:f.value,qc:false},'Заключение сохранено.')}),release)
 }
 detail.append(actions)
}
async function refresh(){
 const rows=await call('queue',{search:$('#search').elements.search.value});
 const grid=$('#rows');grid.replaceChildren();
 const current=rows.find(r=>r.id===selected)||rows.find(r=>r.status==='working')||rows[0];selected=current?.id;
 for(const r of rows){
  const b=item('button',r.model,'pick');b.setAttribute('aria-current',String(r.id===selected));b.append(node('span','№ '+r.id+' · '+texts[r.status]));
  b.onclick=()=>{selected=r.id;for(const x of grid.children)x.setAttribute('aria-current',String(x===b));show(r)};grid.append(b)
 }
 show(current)
}
async function init(){
 mode=JSON.parse(await file('mode.json')).mode;
 if(mode==='browser'){const {PGlite}=await import('./vendor/index.js');engine=new PGlite();await engine.waitReady;
  for(const f of ['02_schema','03_seed','07_indexes','09_lab','10_demo_readings'])await engine.exec(await file('sql/'+f+'.sql'))}
 lookup=await call('catalog');for(const [field,key] of [['device','gear'],['master','technicians'],['service','tariffs'],['protocol','protocols']])options(form.elements[field],lookup[key]);
 await refresh();$('#open').disabled=false;state.textContent=mode==='server'?'Рабочая база · данные сохраняются':'Демонстрация · изменения хранятся до обновления страницы'
}
$('#open').onclick=()=>{$('#error').textContent='';$('#dialog').showModal()};
$('#close').onclick=()=>$('#dialog').close();
form.onsubmit=async e=>{e.preventDefault();const btn=e.submitter;btn.disabled=true;try{
 const data=Object.fromEntries(new FormData(form));data.due=data.due||null;selected=await call('create',data);
 $('#search').reset();await refresh();form.reset();$('#dialog').close();state.textContent='Оформлена квитанция № '+selected
 }catch(err){$('#error').textContent=err.message}finally{btn.disabled=false}};
$('#search').onsubmit=e=>{e.preventDefault();refresh().catch(e=>state.textContent=e.message)};
init().catch(e=>state.textContent='Ошибка запуска: '+e.message);
