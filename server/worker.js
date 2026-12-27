import PRIVACY from "./privacy.html";
import TERMS from "./terms.html";

const PROJECT = "block-defff";
const KEYS = "https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com";
const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "Authorization, Content-Type",
  "Access-Control-Allow-Methods": "GET, POST, DELETE, OPTIONS",
};
const reply = (data, status = 200) => Response.json(data, { status, headers: CORS });
const bytes = (s) => Uint8Array.from(atob(s.replace(/-/g, "+").replace(/_/g, "/")), (c) => c.charCodeAt(0));
const json = (s) => JSON.parse(new TextDecoder().decode(bytes(s)));

// Returns the player's uid only for a valid Firebase ID token
async function verify(request) {
  try {
    const [head, body, sign] = (request.headers.get("Authorization") || "").slice(7).split(".");
    const { kid, alg } = json(head);
    const claims = json(body);
    const now = Date.now() / 1000;
    if (alg !== "RS256" || claims.aud !== PROJECT || claims.iss !== "https://securetoken.google.com/" + PROJECT) return null;
    if (!claims.sub || claims.exp < now || claims.iat > now + 60) return null;
    const { keys } = await (await fetch(KEYS, { cf: { cacheTtl: 3600 } })).json();
    const jwk = keys.find((k) => k.kid === kid);
    const key = await crypto.subtle.importKey("jwk", jwk, { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" }, false, ["verify"]);
    const ok = await crypto.subtle.verify("RSASSA-PKCS1-v1_5", key, bytes(sign), new TextEncoder().encode(head + "." + body));
    return ok ? claims.sub : null;
  } catch {
    return null;
  }
}

const hash = async (s) => Array.from(new Uint8Array(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(s))), (b) => b.toString(16).padStart(2, "0")).join("");

// Push notifications through Firebase, signed with the service account secret
const b64 = (data) => btoa(String.fromCharCode(...new Uint8Array(data))).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
const text64 = (value) => b64(new TextEncoder().encode(JSON.stringify(value)));
let access = { token: "", until: 0 };

async function accessToken(env) {
  if (access.token && Date.now() < access.until) return access.token;
  const account = JSON.parse(env.FIREBASE_SERVICE_ACCOUNT);
  const now = Math.floor(Date.now() / 1000);
  const unsigned = text64({ alg: "RS256", typ: "JWT" }) + "." + text64({
    iss: account.client_email, scope: "https://www.googleapis.com/auth/firebase.messaging",
    aud: "https://oauth2.googleapis.com/token", iat: now, exp: now + 3600,
  });
  const pem = bytes(account.private_key.replace(/-----[^-]+-----|\s/g, ""));
  const key = await crypto.subtle.importKey("pkcs8", pem, { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" }, false, ["sign"]);
  const sign = b64(await crypto.subtle.sign("RSASSA-PKCS1-v1_5", key, new TextEncoder().encode(unsigned)));
  const res = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    body: new URLSearchParams({ grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer", assertion: unsigned + "." + sign }),
  });
  if (!res.ok) throw new Error("google auth " + res.status);
  access = { token: (await res.json()).access_token, until: Date.now() + 3000000 };
  return access.token;
}

async function push(env, tokens, title, body) {
  if (!env.FIREBASE_SERVICE_ACCOUNT || !tokens.length) return;
  const auth = "Bearer " + await accessToken(env);
  await Promise.all(tokens.map(async (token) => {
    const res = await fetch(`https://fcm.googleapis.com/v1/projects/${PROJECT}/messages:send`, {
      method: "POST",
      headers: { Authorization: auth, "Content-Type": "application/json" },
      body: JSON.stringify({ message: { token, notification: { title, body }, android: { priority: "high" } } }),
    });
    // The app was removed from that phone
    if (res.status === 404) await env.DB.prepare("DELETE FROM devices WHERE token = ?").bind(token).run();
    else if (!res.ok) console.log("push failed", res.status, await res.text());
  }));
}

// Tells one side of a challenge that the other side has played
async function tell(env, id, from) {
  const c = await env.DB.prepare("SELECT c.from_uid, c.to_uid, a.name AS a, b.name AS b FROM challenges c JOIN users a ON a.uid = c.from_uid JOIN users b ON b.uid = c.to_uid WHERE c.id = ?").bind(id).first();
  if (!c) return;
  const to = from ? c.to_uid : c.from_uid;
  const found = await env.DB.prepare("SELECT token FROM devices WHERE uid = ? ORDER BY seen DESC LIMIT 5").bind(to).all();
  const tokens = found.results.map((r) => r.token);
  if (from) await push(env, tokens, "⚔️ " + c.a + " تحدّاك", "دورك هلق، فيك تكسر رقمه؟");
  else await push(env, tokens, "🏆 " + c.b + " لعب تحدّيك", "ادخل وشوف مين ربح");
}

// One reminder a day for phones that have not opened the game today
async function remind(env) {
  const day = 86400000, local = 3 * 3600000;
  const now = Date.now();
  const today = Math.floor((now + local) / day) * day - local;
  // A few at a time: a free Worker may only make about 50 requests per run
  const due = await env.DB.prepare("UPDATE devices SET reminded = ?1 WHERE token IN (SELECT token FROM devices WHERE seen < ?2 AND reminded < ?2 AND seen > ?3 LIMIT 40) RETURNING token")
    .bind(now, today, now - 14 * day).all();
  await push(env, due.results.map((r) => r.token), "🎁 هديتك ناطرتك", "خلّص مهام اليوم ولا تقطع السلسلة 🔥");
}

async function saveDevice(env, token, uid) {
  token = String(token || "");
  if (token.length < 20 || token.length > 500) return reply({ error: "token" }, 400);
  await env.DB.prepare("INSERT INTO devices (token, uid, seen) VALUES (?1, ?2, ?3) ON CONFLICT(token) DO UPDATE SET uid = ?2, seen = ?3").bind(token, uid, Date.now()).run();
  return reply({ ok: true });
}

const PAGE = `<!doctype html><html lang="ar" dir="rtl"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<body style="background:#14122e;color:#fff;font-family:sans-serif;text-align:center;padding:40px 20px">
<h2>VOKSELTRA</h2><p>تابع فقط إذا أنت ضغطت زر Google من اللعبة، ولا ترسل الكود لأي حدا.</p>
<button id="g" style="background:#6c4dff;color:#fff;border:0;border-radius:16px;padding:16px 28px;font-size:18px">المتابعة بحساب Google</button><h1 id="m"></h1>
<script src="https://www.gstatic.com/firebasejs/10.12.2/firebase-app-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.12.2/firebase-auth-compat.js"></script>
<script>
firebase.initializeApp({apiKey:"AIzaSyCxWmMrae3-TznZW9VlQtOSsC6xiC1xSqA",authDomain:"block-defff.firebaseapp.com",projectId:"block-defff"});
var m=document.getElementById("m"),s=location.hash.slice(1);
document.getElementById("g").onclick=function(){
 firebase.auth().signInWithPopup(new firebase.auth.GoogleAuthProvider()).then(function(r){var u=r.user;return u.getIdToken().then(function(t){return fetch("/pair",{method:"POST",headers:{Authorization:"Bearer "+t},body:JSON.stringify({s:s,refresh:u.refreshToken,name:u.displayName,email:u.email})})})})
 .then(function(r){if(!r.ok)throw {code:r.status};return r.json()}).then(function(d){m.textContent=d.code}).catch(function(e){m.textContent="ما زبطت: "+e.code})};
</script></body></html>`;

export default {
  async scheduled(event, env, ctx) {
    ctx.waitUntil(remind(env));
  },
  async fetch(request, env, ctx) {
    if (request.method === "OPTIONS") return new Response(null, { headers: CORS });
    const url = new URL(request.url);
    if (request.method === "GET" && (url.pathname === "/privacy" || url.pathname === "/terms")) return new Response(url.pathname === "/privacy" ? PRIVACY : TERMS, { headers: { "Content-Type": "text/html; charset=utf-8" } });
    // Google sign-in for the Android app: the browser gets a 6-digit code, the app trades it for the session
    if (request.method === "GET" && url.pathname === "/auth") return new Response(PAGE, { headers: { "Content-Type": "text/html; charset=utf-8" } });
    if (request.method === "POST" && url.pathname === "/pair/claim") {
      const b = (await request.json().catch(() => ({}))) || {};
      const id = await hash(String(b.s || ""));
      const row = await env.DB.prepare("UPDATE pairs SET tries = tries + 1 WHERE id = ? AND tries < 5 AND created > ? RETURNING *").bind(id, Date.now() - 300000).first();
      if (!row || row.code !== String(b.code || "")) return reply({ error: "code" }, 403);
      await env.DB.prepare("DELETE FROM pairs WHERE id = ?").bind(id).run();
      return reply({ refresh: row.refresh, name: row.name, email: row.email });
    }
    // Phones without an account still get the daily reminder
    if (request.method === "POST" && url.pathname === "/device/anon") {
      const b = (await request.json().catch(() => ({}))) || {};
      return saveDevice(env, b.token, null);
    }
    const uid = await verify(request);
    if (!uid) return reply({ error: "login" }, 401);
    const route = request.method + " " + url.pathname;
    const body = request.method === "POST" ? await request.json().catch(() => ({})) || {} : {};
    const db = (sql, ...args) => env.DB.prepare(sql).bind(...args);

    if (route === "POST /device") return saveDevice(env, body.token, uid);
    if (route === "POST /pair") {
      const code = String(crypto.getRandomValues(new Uint32Array(1))[0] % 1000000).padStart(6, "0");
      await env.DB.batch([
        db("DELETE FROM pairs WHERE created < ?", Date.now() - 300000),
        db("INSERT OR REPLACE INTO pairs (id, code, refresh, name, email, tries, created) VALUES (?, ?, ?, ?, ?, 0, ?)",
          await hash(String(body.s || "")), code, String(body.refresh || ""), String(body.name || "").slice(0, 20), String(body.email || "").slice(0, 100), Date.now()),
      ]);
      return reply({ code });
    }
    if (route === "POST /me") {
      const name = String(body.name || "").trim().slice(0, 20);
      if (!name) return reply({ error: "name" }, 400);
      const photo = String(body.photo || "").startsWith("https://") ? String(body.photo).slice(0, 500) : "";
      const best = Math.max(0, Math.min(10000000, Math.floor(Number(body.best) || 0)));
      await db("INSERT INTO users (uid, name, photo, best) VALUES (?1, ?2, ?3, ?4) ON CONFLICT(uid) DO UPDATE SET name = ?2, photo = ?3, best = MAX(best, ?4)", uid, name, photo, best).run();
      return reply(await db("SELECT * FROM users WHERE uid = ?", uid).first());
    }
    if (route === "DELETE /me") {
      await env.DB.batch([
        db("DELETE FROM friends WHERE from_uid = ?1 OR to_uid = ?1", uid),
        db("DELETE FROM blocks WHERE uid = ?1 OR blocked = ?1", uid),
        db("DELETE FROM reports WHERE from_uid = ?1 OR to_uid = ?1", uid),
        db("DELETE FROM challenges WHERE from_uid = ?1 OR to_uid = ?1", uid),
        db("UPDATE devices SET uid = NULL WHERE uid = ?1", uid),
        db("DELETE FROM users WHERE uid = ?1", uid),
      ]);
      return reply({ ok: true });
    }
    if (route === "GET /search") {
      const q = (url.searchParams.get("q") || "").trim().slice(0, 20).replace(/[%_\\]/g, "");
      if (q.length < 2) return reply([]);
      const found = await db("SELECT uid, name, photo, best FROM users WHERE name LIKE ?1 AND uid != ?2 AND uid NOT IN (SELECT blocked FROM blocks WHERE uid = ?2 UNION SELECT uid FROM blocks WHERE blocked = ?2) LIMIT 20", q + "%", uid).all();
      return reply(found.results);
    }
    if (route === "GET /friends") {
      const list = await db(`SELECT u.uid, u.name, u.photo, u.best,
          CASE WHEN f.status = 'accepted' THEN 'friend' WHEN f.from_uid = ?1 THEN 'sent' ELSE 'received' END AS state
        FROM friends f JOIN users u ON u.uid = CASE WHEN f.from_uid = ?1 THEN f.to_uid ELSE f.from_uid END
        WHERE f.from_uid = ?1 OR f.to_uid = ?1 ORDER BY u.best DESC`, uid).all();
      return reply(list.results);
    }

    if (route === "GET /blocks") {
      const list = await db("SELECT u.uid, u.name FROM blocks b JOIN users u ON u.uid = b.blocked WHERE b.uid = ?", uid).all();
      return reply(list.results);
    }

    if (route === "GET /challenges") {
      // The other player's score stays hidden until you have played
      const list = await db(`SELECT c.id, c.seed, u.uid, u.name,
          CASE WHEN c.from_uid = ?1 THEN c.from_score ELSE c.to_score END AS mine,
          CASE WHEN c.from_uid = ?1 AND c.from_score IS NOT NULL THEN c.to_score
               WHEN c.to_uid = ?1 AND c.to_score IS NOT NULL THEN c.from_score END AS theirs
        FROM challenges c JOIN users u ON u.uid = CASE WHEN c.from_uid = ?1 THEN c.to_uid ELSE c.from_uid END
        WHERE c.from_uid = ?1 OR c.to_uid = ?1 ORDER BY c.id DESC LIMIT 30`, uid).all();
      return reply(list.results);
    }
    if (route === "POST /challenges/score") {
      const id = Math.floor(Number(body.id) || 0);
      const score = Math.max(0, Math.min(100000, Math.floor(Number(body.score) || 0)));
      // Each side can send a score only once
      const done = await env.DB.batch([
        db("UPDATE challenges SET from_score = ?1 WHERE id = ?2 AND from_uid = ?3 AND from_score IS NULL", score, id, uid),
        db("UPDATE challenges SET to_score = ?1 WHERE id = ?2 AND to_uid = ?3 AND to_score IS NULL", score, id, uid),
      ]);
      // Notify only when a score was really saved, not on a repeat
      const from = done[0].meta.changes > 0;
      if (from || done[1].meta.changes > 0) ctx.waitUntil(tell(env, id, from).catch((e) => console.log(e.message)));
      return reply({ ok: true });
    }

    const other = String(body.uid || "");
    if (!other || other === uid) return reply({ error: "not found" }, 404);
    if (route === "POST /block") {
      // Blocking also ends the friendship and removes the shared challenges
      await env.DB.batch([
        db("INSERT OR IGNORE INTO blocks (uid, blocked) VALUES (?, ?)", uid, other),
        db("DELETE FROM friends WHERE (from_uid = ?1 AND to_uid = ?2) OR (from_uid = ?2 AND to_uid = ?1)", uid, other),
        db("DELETE FROM challenges WHERE (from_uid = ?1 AND to_uid = ?2) OR (from_uid = ?2 AND to_uid = ?1)", uid, other),
      ]);
      return reply({ ok: true });
    }
    if (route === "POST /unblock") {
      await db("DELETE FROM blocks WHERE uid = ? AND blocked = ?", uid, other).run();
      return reply({ ok: true });
    }
    if (route === "POST /report") {
      const target = await db("SELECT name, photo FROM users WHERE uid = ?", other).first();
      const reason = ["name", "photo", "cheat"].find((r) => r === body.reason);
      if (!target || !reason) return reply({ error: "not found" }, 404);
      await db("INSERT OR REPLACE INTO reports (from_uid, to_uid, reason, name, photo) VALUES (?, ?, ?, ?, ?)", uid, other, reason, target.name, target.photo).run();
      return reply({ ok: true });
    }
    if (route === "POST /challenges") {
      const friend = await db("SELECT 1 FROM friends WHERE status = 'accepted' AND ((from_uid = ?1 AND to_uid = ?2) OR (from_uid = ?2 AND to_uid = ?1))", uid, other).first();
      if (!friend) return reply({ error: "not friends" }, 403);
      // One open challenge per friend
      const open = await db("SELECT id, seed FROM challenges WHERE from_uid = ? AND to_uid = ? AND from_score IS NULL", uid, other).first();
      if (open) return reply(open);
      const seed = crypto.getRandomValues(new Uint32Array(1))[0] % 1000000000;
      return reply(await db("INSERT INTO challenges (from_uid, to_uid, seed) VALUES (?, ?, ?) RETURNING id, seed", uid, other, seed).first());
    }
    if (route === "POST /friends/add") {
      const users = await db("SELECT COUNT(*) AS n FROM users WHERE uid IN (?, ?)", uid, other).first();
      if (users.n !== 2) return reply({ error: "not found" }, 404);
      if (await db("SELECT 1 FROM blocks WHERE (uid = ?1 AND blocked = ?2) OR (uid = ?2 AND blocked = ?1)", uid, other).first()) return reply({ error: "blocked" }, 403);
      // If they already asked me, adding them accepts the request
      const back = await db("UPDATE friends SET status = 'accepted' WHERE from_uid = ? AND to_uid = ?", other, uid).run();
      if (!back.meta.changes) await db("INSERT OR IGNORE INTO friends (from_uid, to_uid) VALUES (?, ?)", uid, other).run();
      return reply({ ok: true });
    }
    if (route === "POST /friends/remove") {
      await db("DELETE FROM friends WHERE (from_uid = ?1 AND to_uid = ?2) OR (from_uid = ?2 AND to_uid = ?1)", uid, other).run();
      return reply({ ok: true });
    }
    return reply({ error: "not found" }, 404);
  },
};
