extends RefCounted

const CODE = r"""
(function(){
if(window.bv)return;
var cfg={apiKey:"AIzaSyCxWmMrae3-TznZW9VlQtOSsC6xiC1xSqA",authDomain:"block-defff.firebaseapp.com",projectId:"block-defff",appId:"1:850488046275:web:7734286635677ec85a6876"};
var user=null,auth=null;
function add(tag,attr){var e=document.createElement(tag);Object.assign(e,attr);document.head.appendChild(e);return e}
add('link',{rel:'stylesheet',href:'https://fonts.googleapis.com/css2?family=Tajawal:wght@500;800&display=swap'});
add('style',{textContent:'#bva{position:fixed;inset:0;z-index:50;display:none;overflow:auto;background:linear-gradient(#0b0f2e,#2a1458);color:#fff;font-family:Tajawal,sans-serif;direction:rtl;text-align:center}#bva div{max-width:340px;margin:auto;padding:40px 20px}#bva h1{font-size:32px;margin:0;color:#ffd83d;direction:ltr}#bva input,#bva button{box-sizing:border-box;width:100%;margin-top:12px;padding:14px;border-radius:14px;border:1px solid #5c63b8;font:800 16px Tajawal,sans-serif}#bva input{background:#151a44;color:#fff}#bva button{background:#2b3278;color:#fff;display:flex;gap:10px;align-items:center;justify-content:center}#bva .w{background:#fff;color:#222}#bva .y{background:#f5a312}#bva .r{background:#a82c48}#bva button:disabled{opacity:.5}#bva img{width:96px;height:96px;border-radius:50%}'});
var box=document.createElement('section');box.id='bva';document.body.appendChild(box);
var G='<svg width="20" height="20" viewBox="0 0 48 48"><path fill="#4285F4" d="M46 24c0-1.600-.15-3.200-.4-4.700H24v9h12.400c-.55 2.900-2.200 5.300-4.700 6.900l7.200 5.600C43.200 36.900 46 31 46 24z"/><path fill="#34A853" d="M24 47c6 0 11.100-2 14.900-5.400l-7.2-5.600c-2 1.300-4.600 2.100-7.700 2.100-5.900 0-10.900-4-12.700-9.300l-7.4 5.700C7.600 41.9 15.200 47 24 47z"/><path fill="#FBBC05" d="M11.300 28.800c-.5-1.400-.7-3-.7-4.600s.25-3.100.7-4.600l-7.4-5.7C2.400 17 1.500 20.4 1.500 24.2s.9 7.2 2.4 10.3z"/><path fill="#EA4335" d="M24 10.300c3.300 0 6.300 1.100 8.600 3.400l6.400-6.400C35.100 3.700 30 1.500 24 1.500 15.200 1.500 7.6 6.6 3.9 13.900l7.4 5.700C13.100 14.300 18.1 10.300 24 10.300z"/></svg>';
function $(i){return document.getElementById(i)}
function say(t){$('bvm').textContent=t}
function run(p,ok){say('لحظة...');p.then(function(){say(ok||'');}).catch(function(e){say(e.code==='auth/requires-recent-login'?'سجّل خروج وادخل من جديد ثم احذف الحساب':'ما زبطت: '+e.code)})}
function draw(){
 var h='<div><h1>BLOCKVERSE</h1>';
 if(!auth)h+='<p>جاري الاتصال...</p>';
 else if(user)h+='<p><img id="bvi" alt=""></p><input id="bvn" maxlength="20" placeholder="اسمك"><button class="y" id="save">حفظ الاسم</button><button id="out">تسجيل خروج</button><button class="r" id="del">حذف الحساب</button>';
 else h+='<p>سجّل دخول للأصدقاء والتحديات</p><button class="w" id="g">'+G+'المتابعة بحساب Google</button><button disabled>Facebook (قريبًا)</button><input id="em" type="email" placeholder="الإيميل" dir="ltr"><input id="pw" type="password" placeholder="كلمة السر" dir="ltr"><button class="y" id="in">دخول</button><button id="up">إنشاء حساب</button><button id="fp">نسيت كلمة السر</button>';
 box.innerHTML=h+'<p id="bvm"></p><button id="x">'+(user?'رجوع للعبة':'تابع كضيف')+'</button></div>';
 $('x').onclick=function(){box.style.display='none'};
 if(!auth)return;
 if(user){$('bvn').value=user.displayName||'';if(user.photoURL)$('bvi').src=user.photoURL;else $('bvi').remove();
  $('save').onclick=function(){run(user.updateProfile({displayName:$('bvn').value.trim()}),'تم الحفظ')};
  $('out').onclick=function(){auth.signOut()};
  $('del').onclick=function(){if(this.dataset.sure)run(user.delete());else{this.dataset.sure=1;this.textContent='اضغط مرة ثانية للتأكيد'}};
 }else{
  $('g').onclick=function(){run(auth.signInWithPopup(new firebase.auth.GoogleAuthProvider()))};
  $('in').onclick=function(){run(auth.signInWithEmailAndPassword($('em').value,$('pw').value))};
  $('up').onclick=function(){run(auth.createUserWithEmailAndPassword($('em').value,$('pw').value))};
  $('fp').onclick=function(){run(auth.sendPasswordResetEmail($('em').value),'أرسلنا رابط على إيميلك')};
 }
}
function load(n,next){add('script',{src:'https://www.gstatic.com/firebasejs/10.12.2/firebase-'+n+'-compat.js',onload:next})}
load('app',function(){load('auth',function(){firebase.initializeApp(cfg);auth=firebase.auth();auth.onAuthStateChanged(function(u){user=u;draw()})})});
window.bv={open:function(){draw();box.style.display='block'},name:function(){return user?(user.displayName||user.email||''):''}};
})();
"""
