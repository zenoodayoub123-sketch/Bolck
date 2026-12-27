extends RefCounted

const CODE = r"""
(function(){
if(window.bv)return;
var cfg={apiKey:"AIzaSyCxWmMrae3-TznZW9VlQtOSsC6xiC1xSqA",authDomain:"block-defff.firebaseapp.com",projectId:"block-defff",appId:"1:850488046275:web:7734286635677ec85a6876"};
var user=null,auth=null,pending=null,won=[];
function add(tag,attr){var e=document.createElement(tag);Object.assign(e,attr);document.head.appendChild(e);return e}
add('link',{rel:'stylesheet',href:'https://fonts.googleapis.com/css2?family=Tajawal:wght@500;800&display=swap'});
add('style',{textContent:'#bva{position:fixed;inset:0;z-index:50;display:none;overflow:auto;background:#14122e;color:#fff;font-family:Tajawal,sans-serif;direction:rtl;text-align:center}#bva div{max-width:340px;margin:auto;padding:40px 20px}#bva h1{font-size:32px;margin:0;color:#fff;direction:ltr}#bva input,#bva button{box-sizing:border-box;width:100%;margin-top:12px;padding:14px;border-radius:14px;border:1px solid #37336b;font:800 16px Tajawal,sans-serif}#bva input{background:#1d1a40;color:#fff}#bva button{background:#262352;color:#fff;display:flex;gap:10px;align-items:center;justify-content:center}#bva .w{background:#fff;color:#222}#bva .y{background:#6c4dff}#bva .r{background:#a82c48}#bva button:disabled{opacity:.5}#bva img{width:96px;height:96px;border-radius:50%}#bva article{margin-top:12px;padding:12px;border-radius:16px;background:#1d1a40;display:flex;flex-direction:column;align-items:center;gap:6px}#bva article img{width:48px;height:48px}#bva nav{display:flex;gap:8px;width:100%}#bva nav button{margin:0}#bva div div{padding:0}#bva header i{display:flex;align-items:center;justify-content:center;width:96px;height:96px;margin:auto;border-radius:50%;background:#6c4dff;font:800 40px Tajawal,sans-serif}#bva header h2{margin:10px 0 0}#bva header small{opacity:.6}#bva section section,#bva div section{display:flex;gap:8px;margin-top:18px}#bva section p{flex:1;margin:0;padding:12px 4px;border-radius:16px;background:#1d1a40}#bva section p b{display:block;font-size:22px}#bva section p span{font-size:12px;opacity:.7}#bva h3{margin:22px 0 0;text-align:right;font-size:15px;opacity:.7}'});
var box=document.createElement('section');box.id='bva';document.body.appendChild(box);
var G='<svg width="20" height="20" viewBox="0 0 48 48"><path fill="#4285F4" d="M46 24c0-1.600-.15-3.200-.4-4.700H24v9h12.400c-.55 2.900-2.200 5.300-4.700 6.900l7.200 5.600C43.200 36.900 46 31 46 24z"/><path fill="#34A853" d="M24 47c6 0 11.100-2 14.900-5.400l-7.2-5.600c-2 1.300-4.600 2.100-7.700 2.100-5.900 0-10.900-4-12.700-9.300l-7.4 5.700C7.600 41.9 15.200 47 24 47z"/><path fill="#FBBC05" d="M11.300 28.800c-.5-1.400-.7-3-.7-4.600s.25-3.100.7-4.600l-7.4-5.7C2.400 17 1.500 20.4 1.500 24.2s.9 7.2 2.4 10.3z"/><path fill="#EA4335" d="M24 10.300c3.300 0 6.300 1.100 8.600 3.400l6.400-6.400C35.100 3.700 30 1.500 24 1.500 15.200 1.500 7.6 6.6 3.9 13.900l7.4 5.700C13.100 14.300 18.1 10.300 24 10.300z"/></svg>';
function $(i){return document.getElementById(i)}
function say(t){$('bvm').textContent=t}
function run(p,ok){say('لحظة...');p.then(function(){say(ok||'');}).catch(function(e){say(e.code==='auth/requires-recent-login'?'سجّل خروج وادخل من جديد ثم احذف الحساب':'ما زبطت: '+e.code)})}
var API='https://blockverse-server.zenoodayoub123.workers.dev',view='me',friends=[];
function api(path,body,method){return user.getIdToken().then(function(t){return fetch(API+path,{method:method||(body?'POST':'GET'),headers:{Authorization:'Bearer '+t,'Content-Type':'application/json'},body:body&&JSON.stringify(body)})}).then(function(r){if(!r.ok)throw {code:'server '+r.status};return r.json()})}
function sync(){return api('/me',{name:user.displayName||(user.email||'لاعب').split('@')[0],photo:user.photoURL||'',best:window.bv.best||0})}
function esc(t){return String(t).replace(/[&<>"']/g,function(c){return '&#'+c.charCodeAt(0)+';'})}
function fail(e){say('ما زبطت: '+(e.code||'تأكد من الإنترنت'))}
function queue(v){try{if(v)localStorage.setItem('bvq',JSON.stringify(v));return JSON.parse(localStorage.getItem('bvq')||'{}')}catch(e){return window.bvq=v||window.bvq||{}}}
function flush(){if(!user)return Promise.resolve();return Object.keys(queue()).reduce(function(p,id){return p.then(function(){return api('/challenges/score',{id:+id,score:queue()[id]}).then(function(){var q=queue();delete q[id];queue(q)})})},Promise.resolve())}
function start(c){pending={id:c.id,seed:c.seed};box.style.display='none'}
function duels(items){$('bvl').innerHTML=items.map(function(c,i){
 var done=c.mine!==null,both=done&&c.theirs!==null;
 var text=!done?'دورك! العب 45 قطعة':!both?'نتيجتك '+Number(c.mine)+' ، بانتظار صاحبك':(c.mine>c.theirs?'ربحت 🏆 ':c.mine<c.theirs?'خسرت ':'تعادل ')+Number(c.mine)+' مقابل '+Number(c.theirs);
 return '<article><b>'+esc(c.name)+'</b><span>'+text+'</span>'+(done?'':'<button class="y" data-i="'+i+'">العب</button>')+'</article>'}).join('')||'<p>ما في تحديات لسا. افتح «الأصدقاء» واضغط «تحدّي»</p>';
 $('bvl').querySelectorAll('button').forEach(function(b){b.onclick=function(){start(items[b.dataset.i])}})}
function checkWins(){return api('/challenges').then(function(items){won=items.filter(function(c){return c.mine!==null&&c.theirs!==null&&c.mine>c.theirs}).map(function(c){return c.id});return items})}
function row(p,i){var btn=function(act,label){return '<button data-a="'+act+'" data-u="'+esc(p.uid)+'">'+label+'</button>'};
 var acts=p.state==='friend'?btn('duel','⚔️ تحدّي')+btn('remove','حذف'):p.state==='received'?btn('add','قبول')+btn('remove','رفض'):p.state==='sent'?btn('remove','إلغاء الطلب'):btn('add','إضافة صديق');
 return '<article>'+(p.photo?'<img src="'+esc(p.photo)+'" alt="">':'')+'<b>'+(i===undefined?'':(i+1)+'. ')+esc(p.name)+'</b><span>أعلى سكور: '+Number(p.best)+'</span>'+(i===undefined?'<nav>'+acts+'</nav>':'')+'</article>'}
function list(items,rank,empty){$('bvl').innerHTML=items.map(function(p,i){return row(p,rank?i:undefined)}).join('')||'<p>'+empty+'</p>';
 $('bvl').querySelectorAll('button').forEach(function(b){b.onclick=function(){if(b.dataset.a==='duel'){b.disabled=true;api('/challenges',{uid:b.dataset.u}).then(start).catch(fail)}else friend(b.dataset.a,b.dataset.u,items,rank,empty)}})}
var mem={},ready=null;
function key(n){return 'bvc:'+(user&&user.uid)+':'+n}
function cache(n,v){try{if(v!==undefined)localStorage.setItem(key(n),JSON.stringify(v));return JSON.parse(localStorage.getItem(key(n)))}catch(e){return v!==undefined?(mem[key(n)]=v):mem[key(n)]||null}}
function login(){return ready||(ready=sync().catch(function(e){ready=null;throw e}))}
// Shows the saved copy at once, then replaces it with the server's answer
function cached(n,get,show){var v=view,old=cache(n);if(old)show(old);else say('جاري التحميل...');
 login().then(get).then(function(d){cache(n,d);if(view===v&&$('bvl')){say('');show(d)}}).catch(function(e){if(!old&&view===v)fail(e)})}
function showFriends(all){friends=all;list(all,false,'ما عندك أصدقاء لسا، دوّر عليهم من البحث')}
// The button changes at once; the server catches up and a failure undoes it
function friend(a,uid,items,rank,empty){
 var p=items.find(function(x){return x.uid===uid}),was=p.state;
 p.state=a==='add'?(was==='received'?'friend':'sent'):undefined;
 function paint(){if(!$('bvl'))return;var shown=view==='friends'?items.filter(function(x){return x.state}):items;list(shown,rank,empty)}
 function keep(){var all=(cache('friends')||[]).filter(function(x){return x.uid!==uid});if(p.state)all.push(p);cache('friends',all);friends=all}
 keep();paint();
 login().then(function(){return api('/friends/'+a,{uid:uid})}).catch(function(e){p.state=was;keep();paint();if($('bvm'))fail(e)})
}
function social(){
 if(view==='challenges'){cached('duels',function(){return flush().then(checkWins)},duels);return}
 if(view==='friends'){cached('friends',function(){return api('/friends')},showFriends);return}
 if(view==='leaders'){cached('leaders',function(){return Promise.all([sync(),api('/friends')]).then(function(r){return r[1].filter(function(p){return p.state==='friend'}).concat([r[0]]).sort(function(a,b){return b.best-a.best})})},function(all){list(all,true,'')});return}
 friends=cache('friends')||[];
 login().then(function(){return api('/friends')}).then(function(all){friends=all;cache('friends',all)}).catch(function(){});
 var last=0;
 function search(){var q=$('q').value.trim(),n=++last;
  if(q.length<2){$('bvl').innerHTML='';say('اكتب حرفين على الأقل');return}
  function show(found){found.forEach(function(p){var f=friends.find(function(x){return x.uid===p.uid});p.state=f?f.state:undefined});say('');list(found,false,'ما لقينا حدا بهالاسم')}
  if(mem['q:'+q]){show(mem['q:'+q]);return}
  $('bvl').innerHTML='';say('⏳ جاري البحث...');
  login().then(function(){return api('/search?q='+encodeURIComponent(q))}).then(function(found){mem['q:'+q]=found;if(n===last&&view==='search'&&$('bvl'))show(found)}).catch(function(e){if(n===last)fail(e)})}
 $('go').onclick=search;
 $('q').onkeydown=function(e){if(e.key==='Enter')search()};
}
// Profile card: picture or initial, name, e-mail and the player's numbers
function profile(){
 var name=user.displayName||(user.email||'لاعب').split('@')[0],f=cache('friends'),d=cache('duels');
 var stat=function(v,t,id){return '<p><b'+(id?' id="'+id+'"':'')+'>'+v+'</b><span>'+t+'</span></p>'};
 return '<header>'+(user.photoURL?'<img src="'+esc(user.photoURL)+'" alt="">':'<i>'+esc(name.charAt(0))+'</i>')+'<h2>'+esc(name)+'</h2><small dir="ltr">'+esc(user.email||'')+'</small></header>'+
 '<section>'+stat(Number(window.bv.best||0),'أعلى سكور')+stat(f?f.filter(function(p){return p.state==='friend'}).length:'–','أصدقاء','bvf')+stat(d?d.filter(function(c){return c.mine!==null&&c.theirs!==null&&c.mine>c.theirs}).length:'–','تحديات رابحة')+'</section>'+
 '<h3>الحساب</h3><input id="bvn" maxlength="20" placeholder="اسمك"><button class="y" id="save">حفظ الاسم</button><button id="out">تسجيل خروج</button><button class="r" id="del">حذف الحساب</button>';
}
function draw(){
 var h='<div><h1>VOKSELTRA</h1>';
 if(!auth)h+='<p>جاري الاتصال...</p>';
 else if(user&&view!=='me')h+='<h2>'+{friends:'الأصدقاء',search:'البحث عن أصدقاء',leaders:'المتصدرين بين أصدقائك',challenges:'التحديات'}[view]+'</h2>'+(view==='search'?'<input id="q" maxlength="20" placeholder="اكتب أول الاسم"><button class="y" id="go">بحث</button>':'')+'<div id="bvl"></div>';
 else if(user)h+=profile();
 else h+='<p>سجّل دخول للأصدقاء والتحديات</p><button class="w" id="g">'+G+'المتابعة بحساب Google</button><button disabled>Facebook (قريبًا)</button><input id="em" type="email" placeholder="الإيميل" dir="ltr"><input id="pw" type="password" placeholder="كلمة السر" dir="ltr"><button class="y" id="in">دخول</button><button id="up">إنشاء حساب</button><button id="fp">نسيت كلمة السر</button>';
 box.innerHTML=h+'<p id="bvm"></p><button id="x">'+(user?'رجوع للعبة':'تابع كضيف')+'</button></div>';
 $('x').onclick=function(){box.style.display='none'};
 if(!auth)return;
 if(user&&view!=='me')social();
 else if(user){$('bvn').value=user.displayName||'';
  if(!cache('friends'))login().then(function(){return api('/friends')}).then(function(all){cache('friends',all);if($('bvf'))$('bvf').textContent=all.filter(function(p){return p.state==='friend'}).length}).catch(function(){});
  $('save').onclick=function(){run(user.updateProfile({displayName:$('bvn').value.trim()}).then(sync).then(draw))};
  $('out').onclick=function(){auth.signOut()};
  $('del').onclick=function(){if(this.dataset.sure)run(api('/me',null,'DELETE').then(function(){return user.delete()}));else{this.dataset.sure=1;this.textContent='اضغط مرة ثانية للتأكيد'}};
 }else{
  $('g').onclick=function(){run(auth.signInWithPopup(new firebase.auth.GoogleAuthProvider()))};
  $('in').onclick=function(){run(auth.signInWithEmailAndPassword($('em').value,$('pw').value))};
  $('up').onclick=function(){run(auth.createUserWithEmailAndPassword($('em').value,$('pw').value))};
  $('fp').onclick=function(){run(auth.sendPasswordResetEmail($('em').value),'أرسلنا رابط على إيميلك')};
 }
}
function load(n,next){add('script',{src:'https://www.gstatic.com/firebasejs/10.12.2/firebase-'+n+'-compat.js',onload:next})}
load('app',function(){load('auth',function(){firebase.initializeApp(cfg);auth=firebase.auth();auth.onAuthStateChanged(function(u){user=u;ready=null;mem={};if(u)login().then(flush).then(checkWins).catch(function(){});draw()})})});
window.bv={best:0,
take:function(){if(!pending&&!won.length)return '';var out=JSON.stringify({play:pending,won:won});pending=null;won=[];return out},
finish:function(id,score){var q=queue();q[id]=score;queue(q);flush().catch(function(){})},score:function(n){this.best=n;if(user)sync().catch(function(){})},open:function(v){view=v||'me';draw();box.style.display='block'},name:function(){return user?(user.displayName||user.email||''):''}};
})();
"""
