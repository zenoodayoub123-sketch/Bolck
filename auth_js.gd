extends RefCounted

const CODE = r"""
(function(){
if(window.bv)return;
var cfg={apiKey:"AIzaSyCxWmMrae3-TznZW9VlQtOSsC6xiC1xSqA",authDomain:"block-defff.firebaseapp.com",projectId:"block-defff",appId:"1:850488046275:web:7734286635677ec85a6876"};
var user=null,auth=null,pending=null,won=[];
function add(tag,attr){var e=document.createElement(tag);Object.assign(e,attr);document.head.appendChild(e);return e}
add('link',{rel:'stylesheet',href:'https://fonts.googleapis.com/css2?family=Tajawal:wght@500;800&display=swap'});
add('style',{textContent:'#bva{position:fixed;inset:0;z-index:50;display:none;overflow:auto;background:linear-gradient(#0b0f2e,#2a1458);color:#fff;font-family:Tajawal,sans-serif;direction:rtl;text-align:center}#bva div{max-width:340px;margin:auto;padding:40px 20px}#bva h1{font-size:32px;margin:0;color:#ffd83d;direction:ltr}#bva input,#bva button{box-sizing:border-box;width:100%;margin-top:12px;padding:14px;border-radius:14px;border:1px solid #5c63b8;font:800 16px Tajawal,sans-serif}#bva input{background:#151a44;color:#fff}#bva button{background:#2b3278;color:#fff;display:flex;gap:10px;align-items:center;justify-content:center}#bva .w{background:#fff;color:#222}#bva .y{background:#f5a312}#bva .r{background:#a82c48}#bva button:disabled{opacity:.5}#bva img{width:96px;height:96px;border-radius:50%}#bva article{margin-top:12px;padding:12px;border-radius:16px;background:#1b2150;display:flex;flex-direction:column;align-items:center;gap:6px}#bva article img{width:48px;height:48px}#bva nav{display:flex;gap:8px;width:100%}#bva nav button{margin:0}#bva div div{padding:0}'});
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
 $('bvl').querySelectorAll('button').forEach(function(b){b.onclick=function(){if(b.dataset.a==='duel'){b.disabled=true;api('/challenges',{uid:b.dataset.u}).then(start).catch(fail)}else api('/friends/'+b.dataset.a,{uid:b.dataset.u}).then(draw).catch(fail)}})}
function social(){
 if(view==='challenges'){sync().then(flush).then(checkWins).then(duels).catch(fail);return}
 sync().then(function(me){return api('/friends').then(function(all){friends=all;
  if(view==='friends')list(all,false,'ما عندك أصدقاء لسا، دوّر عليهم من البحث');
  if(view==='leaders')list(all.filter(function(p){return p.state==='friend'}).concat([me]).sort(function(a,b){return b.best-a.best}),true,'');
 })}).catch(fail);
 if(view==='search')$('go').onclick=function(){api('/search?q='+encodeURIComponent($('q').value)).then(function(found){found.forEach(function(p){var f=friends.find(function(x){return x.uid===p.uid});if(f)p.state=f.state});list(found,false,'ما لقينا حدا بهالاسم')}).catch(fail)};
}
function draw(){
 var h='<div><h1>BLOCKVERSE</h1>';
 if(!auth)h+='<p>جاري الاتصال...</p>';
 else if(user&&view!=='me')h+='<h2>'+{friends:'الأصدقاء',search:'البحث عن أصدقاء',leaders:'المتصدرين بين أصدقائك',challenges:'التحديات'}[view]+'</h2>'+(view==='search'?'<input id="q" maxlength="20" placeholder="اكتب أول الاسم"><button class="y" id="go">بحث</button>':'')+'<div id="bvl"></div>';
 else if(user)h+='<p><img id="bvi" alt=""></p><input id="bvn" maxlength="20" placeholder="اسمك"><button class="y" id="save">حفظ الاسم</button><button id="out">تسجيل خروج</button><button class="r" id="del">حذف الحساب</button>';
 else h+='<p>سجّل دخول للأصدقاء والتحديات</p><button class="w" id="g">'+G+'المتابعة بحساب Google</button><button disabled>Facebook (قريبًا)</button><input id="em" type="email" placeholder="الإيميل" dir="ltr"><input id="pw" type="password" placeholder="كلمة السر" dir="ltr"><button class="y" id="in">دخول</button><button id="up">إنشاء حساب</button><button id="fp">نسيت كلمة السر</button>';
 box.innerHTML=h+'<p id="bvm"></p><button id="x">'+(user?'رجوع للعبة':'تابع كضيف')+'</button></div>';
 $('x').onclick=function(){box.style.display='none'};
 if(!auth)return;
 if(user&&view!=='me')social();
 else if(user){$('bvn').value=user.displayName||'';if(user.photoURL)$('bvi').src=user.photoURL;else $('bvi').remove();
  $('save').onclick=function(){run(user.updateProfile({displayName:$('bvn').value.trim()}).then(sync),'تم الحفظ')};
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
load('app',function(){load('auth',function(){firebase.initializeApp(cfg);auth=firebase.auth();auth.onAuthStateChanged(function(u){user=u;if(u)sync().then(flush).then(checkWins).catch(function(){});draw()})})});
window.bv={best:0,
take:function(){if(!pending&&!won.length)return '';var out=JSON.stringify({play:pending,won:won});pending=null;won=[];return out},
finish:function(id,score){var q=queue();q[id]=score;queue(q);flush().catch(function(){})},score:function(n){this.best=n;if(user)sync().catch(function(){})},open:function(v){view=v||'me';draw();box.style.display='block'},name:function(){return user?(user.displayName||user.email||''):''}};
})();
"""
